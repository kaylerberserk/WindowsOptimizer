import argparse
import collections
import csv
from itertools import product
import json
from pathlib import Path
import re
import subprocess
import xml.etree.ElementTree as ET


BATCH = "All in One.cmd"
PROFILE = "Tools/NVIDIA Inspector/Kaylers_profile.nip"
DECISIONS = (".github/retired.json", ".github/nvidia-retired.json", ".github/browser-retired.json")
CHANGES = ".github/changed.json"
EVIDENCE = re.compile(r"(?:Measured|Unread|Author): \S")
PS_COMMON_PARAMS = {
    "erroraction", "warningaction", "informationaction", "verbose", "debug",
    "confirm", "whatif", "ea", "wa", "ia", "errorvariable", "warningvariable",
    "outvariable", "outbuffer", "pipelinevariable",
}
IDENT_BYTES = set(b"0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ_")
TYPES = {"DWORD": "DWord", "SZ": "String", "BINARY": "Binary"}
STATES = {
    (r"net\tcp", "Timestamps", "Disabled", "Allowed"),
    (r"net\tcp", "MemoryPressureProtection", "Disabled", "Enabled"),
    (r"net\tcp", "MaxSynRetransmissions", "2", "4"),
    (r"net\ipv4", "DhcpMediaSense", "Disabled", "Enabled"),
    (r"net\ipv6", "NeighborCacheLimit", "4096", "256"),
    (r"bcd\current", "bootuxdisabled", "*", "absent"),
    (r"plan\*", "Doublon", "Present", "absent"),
    (r"file\systemroot", "SetTimerResolution.exe", "Present", "absent"),
    (r"nic\*", "ms_server+ms_msclient", "Coupe", "Actif"),
    (r"nic\*", "ms_lltdio+ms_rspndr", "Coupe", "Actif"),
    (r"mp\defender", "ScanAvgCPULoadFactor+EnableLowCpuPriority+ScanScheduleDay", "5/True/8", "50/False/0"),
    (r"enum\*", "EnhancedPowerManagementEnabled+SelectiveSuspendEnabled+SelectiveSuspendOn+WaitWakeEnabled"
                "+IdleInWorkingState", "*", "inf"),
}
HIVES = {"hkey_local_machine": "hklm", "hkey_current_user": "hkcu", "hkey_users": "hku"}
VARIABLE = re.compile(r"%%~?([a-zA-Z])|%([^%]+)%|!([^!]+)!")
TOKEN = r'"[^"\n]*"|[^\s"&|<>()]+'
REG_ADD = re.compile(r'\breg(?:\.exe)?"?\s+add\s+(' + TOKEN + r')\s+([^&|<>\n]+)', re.I)
FSUTIL = re.compile(r'\bfsutil(?:\.exe)?"?\s+behavior\s+set\s+([a-z0-9]+(?:\s+refs)?)\s+(\d+)', re.I)
BCD_SET = re.compile(r'\bbcdedit(?:\.exe)?"?\s+/set\s+(?:"?\{current\}"?\s+)?([a-z]\w+)\s+([\w!%]+)', re.I)
FOR = re.compile(r'^[ \t]*@?for\s+(/f\s+(?:"[^"\n]*"\s+)?)?%%([a-z])\s+in\s+\(([\s\S]*?)\)[ \t]+do(?:[ \t]+|(?=\())',
                 re.I | re.M)
GUID = r"[0-9a-f]{8}(?:-[0-9a-f]{4}){3}-[0-9a-f]{12}"


def exact_string_hit(data, data_low, name):
    u16 = name.lower().encode("utf-16le")
    n16 = len(u16)
    pos = 0
    while True:
        idx = data_low.find(u16, pos)
        if idx == -1:
            break
        after_ok = idx + n16 + 2 <= len(data) and data[idx + n16:idx + n16 + 2] == b"\x00\x00"
        before_ok = idx < 2 or not (data[idx - 1] == 0 and data[idx - 2] in IDENT_BYTES)
        if after_ok and before_ok:
            return True
        pos = idx + 2
    if name.isascii():
        asc = name.lower().encode("ascii")
        na = len(asc)
        pos = 0
        while True:
            idx = data_low.find(asc, pos)
            if idx == -1:
                break
            after_ok = idx + na < len(data) and data[idx + na] == 0
            before_ok = idx == 0 or data[idx - 1] not in IDENT_BYTES
            if after_ok and before_ok:
                return True
            pos = idx + 1
    return False


def registry_key(path, name):
    hive, sep, sub = path.casefold().partition("\\")
    hive = HIVES.get(hive, hive)
    if hive in {"hklm", "hkcu", "hku"} and sep and sub:
        return f"{hive}\\{sub}\\{name.casefold()}"


def expand(value, variables, loops):
    pieces = VARIABLE.split(value)
    choices = (loops.get(loop, ()) if loop else variables.get((percent or delayed).casefold(), ())
               for loop, percent, delayed in zip(pieces[1::4], pieces[2::4], pieces[3::4]))
    for values in product(*choices):
        yield "".join(a + b for a, b in zip(pieces[::4], (*values, "")))


def writes(batch):
    batch = re.sub(r"\^\n[ \t]*", "", batch.replace("\r\n", "\n"))
    variables = collections.defaultdict(set)
    assignments = re.findall(r'(?im)^[ \t]*@?set[ \t]+("[^\n]+"|[\w.]+=[^&|<>\n]*)[ \t]*$', batch)
    assignments += re.findall(r'(?im)^[ \t]*@?if\b[^\n]*?\bset[ \t]+("[^"\n]+")', batch)
    for assignment in assignments:
        name, sep, value = assignment.strip('"').partition("=")
        if sep:
            variables[name.casefold()].update(expand(value, variables, {}))

    loops, active = {}, collections.defaultdict(set)
    depth = 0
    for line in FOR.sub(lambda m: m[0].replace("\n", " "), batch).splitlines():
        if re.match(r"\s*(?:::|@?(?:rem|echo|set)\b)", line, re.I):
            continue
        if line.lstrip().startswith(":"):
            depth, loops = 0, {}
            continue
        loop = FOR.match(line)
        bindings = {key: values for key, (_, values) in loops.items()}
        if loop:
            query, variable, items = loop.groups()
            line = line[loop.end():]
            if query:
                values = set()
                for command in expand(items.strip("'"), variables, bindings):
                    match = re.match(r'\s*reg(?:\.exe)?\s+query\s+(' + TOKEN + r')', command, re.I)
                    if match:
                        values.add(match[1].strip('"') + r"\*")
            else:
                values = {item.strip('"') for item in re.findall(r'"[^"]*"|[^\s",;=]+', items)}
            bindings[variable] = values
            if line.lstrip().startswith("("):
                loops[variable] = (depth + 1, values)

        for tool, pattern in (("fsutil", FSUTIL), ("bcd", BCD_SET)):
            for name, value in pattern.findall(line):
                active[f"{tool}\\{' '.join(name.casefold().split())}"].add(value.casefold())
        for path, options in REG_ADD.findall(line):
            tokens = [token.strip('"') for token in re.findall(TOKEN, options)]
            data = next((value for flag, value in zip(tokens, tokens[1:]) if flag.casefold() == "/d"), "")
            for flag, name in zip(tokens, tokens[1:]):
                if flag.casefold() != "/v" or not name or name.startswith("/"):
                    continue
                for k, v in product(expand(path.strip('"'), variables, bindings),
                                    expand(name, variables, bindings)):
                    key = registry_key(k, v)
                    if key and not re.search(r"[%!]", key):
                        active[key].update(list(expand(data, variables, bindings)) or [data])
                break

        structure = re.sub(r'"[^"]*"|\^.', "", line)
        depth = max(0, depth + structure.count("(") - structure.count(")"))
        loops = {key: binding for key, binding in loops.items() if binding[0] <= depth}
    return active


def kinds(batch):
    found = collections.defaultdict(set)
    for path, options in REG_ADD.findall(batch.replace("\r\n", "\n")):
        name = re.search(r'/v\s+("[^"]+"|\S+)', options, re.I)
        kind = re.search(r"/t\s+REG_(DWORD|SZ|BINARY)\b", options, re.I)
        if name and kind:
            found[registry_key(path.strip('"'), name[1].strip('"'))].add(TYPES[kind[1].upper()])
    return found


def expected_kind(batch, key):
    name = key.rsplit("\\", 1)[1]
    for names, kind in re.findall(r"\$name -in ((?:'[^']+',?)+)\)\{return '(\w+)'\}", batch):
        if name in names.casefold().replace("'", "").split(","):
            return kind
    return "DWord"


def indirect(batch):
    batch = "\n".join(line for line in batch.replace("\r\n", "\n").splitlines()
                      if not re.match(r"\s*(?:::HISTPS\b|@?(?:rem|echo)\b)", line, re.I))
    found = set()
    for options in re.findall(r"\bset\s+(?:global|security|supplemental|heuristics)\s+([^&|<>\n]+)", batch, re.I):
        found |= {"netsh:" + name for name in re.findall(r"(\w+)=", options)}
    for options in re.findall(r"\bSet-MpPreference\s+([^;|}\n]+)", batch, re.I):
        found |= {"defender:" + name for name in re.findall(r"(?:^|\s)-([a-z]\w+)", options, re.I)
                  if name.casefold() not in PS_COMMON_PARAMS}
    found |= {"defender:" + name for name in re.findall(r"\bAdd-MpPreference\s+-(\w+)", batch, re.I)}
    found |= {"binding:" + name for name in re.findall(r"'(ms_\w+)'", batch, re.I)}
    found |= {"power:" + guid for guid in re.findall(rf"\b(?:{GUID}|SUB_\w+)[\s:\"]+({GUID}|[A-Z]{{5,}}\w*)", batch)}
    found |= {"task:" + name.strip("\\") for name in re.findall(r'"(\\?Microsoft\\[^"%!*\n]+)"', batch, re.I)}
    found |= {"firewall:" + name for name in re.findall(r'firewall\s+add\s+rule\s+name="?([^"=\n]+?)"?\s+\w+=', batch, re.I)}
    found |= {"property:" + name for name in
              re.findall(r"\b(?:New|Set)-ItemProperty\b[^;|}\n]*?-Name\s+['\"]?([a-z]\w+)", batch, re.I)}
    for names in re.findall(r'"WINOPT_SVC_[234]=([^"\n]+)"', batch):
        found |= {"service:" + name for name in names.split(";") if re.fullmatch(r"[\w.-]+", name)}
    return {name.casefold() for name in found}


def recovered(key, rows):
    kind, name = key.split(":", 1)
    prefix = {"netsh": "net\\", "defender": "mp\\", "binding": "nic\\", "power": "pow\\", "task": "task\\",
              "firewall": "fw\\", "service": "hklm\\system\\currentcontrolset\\services\\", "property": "hk"}[kind]
    for row, (group, *_) in rows.items():
        if group == "D" or not row.startswith(prefix):
            continue
        path, setting = row.rsplit("\\", 1)
        if name in setting.split("+") or name in (row[len(prefix):], path[len(prefix):]) or path.endswith("\\" + name):
            return True
    return False


def overlaps(left, right):
    parts = left.rsplit("\\", 1)
    other = right.rsplit("\\", 1)
    if len(parts) != 2 or len(other) != 2:
        return left == right
    path, name = parts
    other_path, other_name = other
    a, b = path.split("\\"), other_path.split("\\")
    return name == other_name and len(a) == len(b) and all(
        x == y or ("*" in (x, y) and
                   ("class" not in a[:i] or re.fullmatch(r"[0-9]{4}", y if x == "*" else x)))
        for i, (x, y) in enumerate(zip(a, b)))


def _parse_histps_row(body):
    row = re.fullmatch(r"'([RPSD])\|([^|']+)\|([^|']+)\|([^|']+)\|([^|']+)'", body)
    if not row:
        return None, None
    group, path, name, old, target = row.groups()
    prior = old.split(",")
    fields = (path, name, *prior, target)
    if any(not field.strip() or field != field.strip() for field in fields) or (
            len(prior) > 1 and "*" in prior) or "," in target or "\\" in name:
        return None, None
    path_cf = path.casefold()
    if re.fullmatch(r"hk(?:lm|cu|u)(?:\\[^\\%!*]+)+(?:\\\*)?", path_cf) or re.fullmatch(
            r"hklm\\system\\currentcontrolset\\enum\\\w+\\\*\\\*\\device parameters\\\w+", path_cf):
        key = registry_key(path_cf, name)
    elif path_cf == r"nv\base profile" and re.fullmatch(r"[0-9]{1,10}", name) and int(name) <= 0xffffffff:
        key = f"nip:{int(name)}"
    elif re.fullmatch(rf"(?:bcd\\current|net\\(?:tcp|ipv[46])|pow\\{GUID}\\{GUID}|(?:enum|nic|plan)\\\*|"
                      r"file\\systemroot|mp\\defender|fw\\[^\\*]+|cle\\hklm(?:\\[^\\*]+)+|task\\(?:[^\\*]+(?:\\[^\\*]+)*)?)", path_cf):
        key = f"{path_cf}\\{name.casefold()}"
    else:
        return None, None
    if key and group != "D":
        if path_cf.startswith("hk"):
            pattern = r"[0-9]+|x(?:[0-9A-F]{2})+"
            valid = (all(re.fullmatch(pattern, v) for v in prior) and (re.fullmatch(pattern, target) or target == "absent" or
                    (target == "ndi" and path_cf.endswith(r"\*")))) or (
                key.endswith(r"\tasks\games\sfio priority") and prior == ["High"] and target == "Normal") or (
                key.endswith(r"\dnsoverhttpsmode") and set(prior).issubset({"automatic", "allow"}) and target == "absent")
        elif path_cf.startswith("pow"):
            valid = name in ("AC", "DC") and target == "defaut" and all(v.isdecimal() for v in prior)
        else:
            valid = (path_cf, name, old, target) in STATES or (name, old, target) == ("Regle", "Active", "Inactive") or (
                path_cf.startswith("cle") and re.fullmatch(r"(?:Attributs=\d,)+Vide", old) and target == "absent") or (
                path_cf.startswith("task") and (old, target) == ("Desactivee", "Activee"))
        if not valid:
            return None, None
    return key, (group, set(prior))


def history_rows(batch):
    rows, errors = {}, []
    in_rows = False
    for number, line in enumerate(batch.splitlines(), 1):
        if not line.startswith("::HISTPS "):
            if in_rows and line.lstrip().casefold().startswith("::histps"):
                errors.append(f"HISTPS invalide ligne {number}")
            continue
        body = line[9:].strip()
        if re.fullmatch(r"\$rows\s*=\s*@\(", body, re.I):
            if in_rows:
                errors.append(f"HISTPS invalide ligne {number}")
            in_rows = True
            continue
        if body == ")":
            in_rows = False
            continue
        if not in_rows:
            if re.match(r"^'[A-Za-z]\|", body):
                errors.append(f"HISTPS hors catalogue ligne {number}")
            continue
        key, meta = _parse_histps_row(body)
        if key is None:
            errors.append(f"HISTPS invalide ligne {number}")
        elif duplicate := next((prior for prior in rows if overlaps(key, prior)), None):
            errors.append(f"HISTPS en double ligne {number} (ligne {rows[duplicate][1]}) {key}")
        else:
            group, prior = meta
            rows[key] = (group, number, prior)
    if in_rows or not rows:
        errors.append("HISTPS catalogue vide ou non fermé")
    return rows, errors


def annulables_errors(batch, rows, current):
    errors = []
    for number, line in enumerate(batch.splitlines(), 1):
        if not line.startswith("::HISTPS "):
            continue
        m = re.match(r"^\$annulables\s*=\s*\$rows\s*\+\s*@\((.*)\)\s*$", line[9:].strip())
        if not m:
            continue
        entries = re.findall(r"'[^']+'", m.group(1))
        if not entries:
            errors.append(f"HISTPS $annulables vide ligne {number}")
        seen = set()
        for entry in entries:
            key, meta = _parse_histps_row(entry)
            if key is None:
                errors.append(f"HISTPS $annulables invalide ligne {number}: {entry}")
                continue
            if any(overlaps(key, r) for r in rows):
                errors.append(f"HISTPS $annulables doublonne $rows ligne {number}: {key}")
            if key in seen:
                errors.append(f"HISTPS $annulables en double ligne {number}: {key}")
            seen.add(key)
            _, prior = meta
            if match := next((active for active in sorted(current) if overlaps(key, active)), None):
                written = current[match]
                if not (all(v.isdecimal() for v in prior | written) and prior.isdisjoint(written)):
                    errors.append(f"HISTPS $annulables recouvre une ecriture active ligne {number}: {key}")
    return errors


def defender_symmetry_errors(batch):
    errors = []
    actions = {}
    current = None
    for line in batch.splitlines():
        if not line.startswith("::PSHOST "):
            continue
        code = line[9:]
        m = re.match(r"^ {8}'(DEFENDER_(?:OFF|ON|LIGHT|UNLIGHT))'\s*\{$", code)
        if m:
            current = m.group(1)
            actions[current] = []
        elif current and re.match(r"^ {8}\}$", code):
            current = None
        elif current:
            actions[current].append(code)
    def mp_params(name):
        text = "\n".join(actions.get(name, ()))
        m = re.search(r"\bSet-MpPreference\s+([^;\n]+)", text)
        if not m:
            return set()
        return {p.casefold() for p in re.findall(r"(?:^|\s)-([a-z]\w+)", m.group(1), re.I)
                if p.casefold() not in PS_COMMON_PARAMS}
    if "DEFENDER_OFF" in actions and "DEFENDER_ON" in actions:
        off, on = mp_params("DEFENDER_OFF"), mp_params("DEFENDER_ON")
        if off != on:
            errors.append(f"Set-MpPreference DEFENDER_OFF/DEFENDER_ON ecart: "
                          f"only_off={sorted(off - on)} only_on={sorted(on - off)}")
    if "DEFENDER_LIGHT" in actions and "DEFENDER_UNLIGHT" in actions:
        light = mp_params("DEFENDER_LIGHT")
        light_text = "\n".join(actions["DEFENDER_LIGHT"])
        unlight_text = "\n".join(actions["DEFENDER_UNLIGHT"])
        lm = re.search(r"\$m\s*=\s*\[ordered\]@\{([^}]+)\}", light_text)
        light_cap = {k.casefold() for k in re.findall(r"([A-Za-z]\w+)\s*=", lm.group(1))} if lm else set()
        um = re.search(r"foreach\s*\(\$n\s+in\s+([^)]+)\)", unlight_text)
        unlight = {k.casefold() for k in re.findall(r"'([A-Za-z]\w+)'", um.group(1))} if um else set()
        if light != light_cap or light != unlight:
            errors.append(f"Set-MpPreference DEFENDER_LIGHT/UNLIGHT ecart: "
                          f"set={sorted(light)} cap={sorted(light_cap)} unlight={sorted(unlight)}")
    return errors


def settings(data):
    encoding = "utf-16" if data.startswith((b"\xff\xfe", b"\xfe\xff")) else "utf-8-sig"
    root = ET.fromstring(data.decode(encoding))
    return {"nip:" + str(int(item.findtext("SettingID"))): {item.findtext("SettingValue")}
            for item in root.iter("ProfileSetting")}


def check(base, batch, current, rows, errors):
    def previous(path):
        return subprocess.check_output(["git", "show", f"{base}:{path}"])

    def decided(file):
        if not Path(file).is_file():
            return {}, {}
        decisions = json.loads(Path(file).read_text(encoding="utf-8"))
        prior = {}
        if subprocess.run(["git", "cat-file", "-e", f"{base}:{file}"], stderr=subprocess.DEVNULL).returncode == 0:
            prior = json.loads(previous(file))
        fresh = {key: reason for key, reason in decisions.items() if prior.get(key) != reason}
        for key, reason in fresh.items():
            if not isinstance(reason, str) or not EVIDENCE.match(reason):
                errors.append(f"Preuve absente (Measured:, Unread: ou Author:) {key}")
        return decisions, fresh

    before = previous(BATCH).decode("ascii")
    old = writes(before) | settings(previous(PROFILE))
    current = current | settings(Path(PROFILE).read_bytes())
    _, changed = decided(CHANGES)
    for key in sorted(old.keys() & current.keys() - changed.keys()):
        if old[key] != current[key]:
            errors.append(f"Valeur modifiée sans preuve {key} : "
                          f"{','.join(sorted(old[key]))} -> {','.join(sorted(current[key]))}")
    legacy = {key for key, (group, *_) in rows.items() if group != "D"}
    covered, retired = set(), set()
    for file in DECISIONS:
        decisions, fresh = decided(file)
        retired.update(decisions)
        covered.update(fresh)
    for key in sorted(old.keys() - current.keys() - covered):
        if key not in legacy and (r"\*" + "\\" in key or
                                  not any(overlaps(key, historic) for historic in legacy)):
            errors.append(f"Retrait sans décision de récupération {key}")
    types = kinds(before)
    for key in sorted(old.keys() - current.keys() - covered):
        for historic in sorted(legacy):
            if overlaps(key, historic) and types[key] - {expected_kind(batch, historic)}:
                errors.append(f"Type non reconnu par la récupération {key} : {','.join(sorted(types[key]))}")
    for key in sorted(indirect(before) - indirect(batch) - covered):
        if not recovered(key, rows):
            errors.append(f"Retrait sans décision de récupération {key}")
    # The preferences menu never applies its `legacy*` groups; Test-Own keeps the values a saved choice still owns.
    owned = "".join(re.findall(r"(?m)^::HISTPS .*recommended-\*\.json.*$", batch))
    for group, hive, path, name, value in re.findall(
            r"(?m)^::SAFEPS '([^|]+)\|(HKLM|HKCU)\|([^|]+)\|([^|]+)\|([^'|]+)", batch):
        key = registry_key(hive + "\\" + path, name)
        if group.startswith("legacy") or f"'{name}'" in owned:
            continue
        if key in rows and value in rows[key][2]:
            errors.append(f"Préférence encore gérée dans la récupération {key}")
    for key in sorted(rows.keys() | retired):
        if match := next((active for active in sorted(current) if overlaps(key, active)), None):
            written = current[match]
            if key in rows and key not in retired and all(v.isdecimal() for v in rows[key][2] | written) and (
                    rows[key][2].isdisjoint(written)):
                continue
            errors.append(f"Écriture encore active dans la récupération {key}" +
                          (f" ({match})" if match != key else ""))
    errors.extend(annulables_errors(batch, rows, current))
    errors.extend(defender_symmetry_errors(batch))
    if errors:
        print("\n".join(errors))
        raise SystemExit(1)


def inventory(ref, active, history, baseline):
    git = lambda *args: subprocess.check_output(["git", *args])
    if git("rev-parse", "--is-shallow-repository").strip() == b"true":
        raise ValueError("Historique Git incomplet")
    commit = git("rev-parse", "--verify", "--end-of-options", ref + "^{commit}").decode().strip()
    log = {}
    changes = git("log", "-m", "--full-history", "--raw", "--no-abbrev", "--diff-filter=AM",
                  "--format=%H", commit, "--", BATCH)
    for line in changes.decode().splitlines():
        if line.startswith(":"):
            log.setdefault(line.split()[3], sha)
        elif line:
            sha = line
    if not log:
        raise ValueError("Aucune révision du batch")
    old = {}
    pattern = re.compile(r'(?im)^[^\n]*?\breg add "(HK(?:CU|LM)\\[^"%!]+)" /v "?([\w.]+)"? /t REG_DWORD /d (0x[\da-f]+|\d+)(?=\s|$)')
    dynamic = [k for k in active if "\\*" in k]
    for blob, sha in log.items():
        data = git("cat-file", "blob", blob).decode("utf-8-sig", "replace")
        data = re.sub(r"(?im)^[ \t]*(?:::|@?rem\b).*", "", data)
        for path, name, value in pattern.findall(data):
            key = (path + "\\" + name).casefold()
            if key in active or ("\\class\\" in key and any(overlaps(key, k) for k in dynamic)):
                continue
            row = old.setdefault(key, {"last": sha, "path": path, "name": name, "values": [],
                                       "recovery_menu": key in history, "stock": "unknown"})
            number = int(value, 16 if value.lower().startswith("0x") else 10)
            if number <= 0xffffffff and number not in row["values"]:
                row["values"].append(number)
    if baseline:
        for record in json.loads(baseline.read_text(encoding="utf-8-sig")):
            key = (record["k"] + "\\" + record["v"]).casefold()
            if key in old and isinstance(record.get("present"), bool):
                old[key]["stock"] = "present" if record["present"] else "absent"
    return {"reference": commit, "revisions": len(log), "candidates": list(old.values())}


def probe(catalogue):
    import base64
    encoded = base64.b64encode(json.dumps(catalogue["candidates"]).encode()).decode()
    print(r"""$ErrorActionPreference='Stop'
$items=[Text.Encoding]::UTF8.GetString([Convert]::FromBase64String('PAYLOAD'))|ConvertFrom-Json
$bases=@{HKLM=[Microsoft.Win32.RegistryKey]::OpenBaseKey('LocalMachine','Registry64');HKCU=[Microsoft.Win32.RegistryKey]::OpenBaseKey('CurrentUser','Registry64')}
try{
 $report=foreach($item in $items){
  $key=$null
  $status='absent'
  try{
   $key=$bases[$item.path.Substring(0,4)].OpenSubKey($item.path.Substring(5),$false)
   if($key -and $key.GetValueNames() -contains $item.name){
    $status='different'
    if($key.GetValueKind($item.name) -eq 'DWord' -and $item.values -contains ([long]$key.GetValue($item.name) -band 4294967295)){$status='match'}
   }
  }catch{$status='unreadable'}finally{if($key){$key.Dispose()}}
  [pscustomobject]@{path=$item.path;name=$item.name;status=$status;stock=$item.stock;menu=$item.recovery_menu;last=$item.last}
 }
 ConvertTo-Json -InputObject @($report | Where-Object { $_ }) -Compress
}finally{foreach($base in $bases.Values){$base.Dispose()}}""".replace("PAYLOAD", encoded))


def trace(path, targets, binaries, control_set, sid, literals):
    hits = collections.defaultdict(collections.Counter)
    with path.open("rb") as stream:
        encoding = "utf-16" if stream.read(2) in (b"\xff\xfe", b"\xfe\xff") else "utf-8-sig"
    with path.open(encoding=encoding, newline="") as stream:
        rows = csv.DictReader(stream, strict=True)
        if not {"Process Name", "Operation", "Result", "Path"} <= set(rows.fieldnames or []):
            raise ValueError("Export CSV Procmon en anglais requis")
        queries = 0
        for row in rows:
            if row["Operation"] != "RegQueryValue":
                continue
            queries += 1
            key = row["Path"].casefold()
            if control_set:
                key = key.replace("hklm\\system\\" + control_set.casefold() + "\\", "hklm\\system\\currentcontrolset\\", 1)
            if sid and key.startswith("hku\\" + sid.casefold() + "\\"):
                key = "hkcu\\" + key[len(sid) + 5:]
            if key in targets:
                hits[key][(row["Process Name"], row["Result"])] += 1
    if not queries:
        raise ValueError("Aucune opération RegQueryValue dans la capture")
    strings = collections.defaultdict(list)
    scans = collections.Counter()
    if literals:
        for record in literals.read_text(encoding="utf-8-sig").splitlines():
            if not record.strip():
                continue
            file, status, names = record.split("|", 2)
            scans[status] += 1
            if status == "ok" and names:
                for name in names.split(","):
                    strings[name.casefold()].append(file.split("\\")[-1])
    for binary in binaries:
        raw = binary.read_bytes()
        data_low = raw.lower()
        for name in {key.rsplit(chr(92), 1)[1] for key in targets}:
            if exact_string_hit(raw, data_low, name):
                strings[name].append(binary.name)
    print(json.dumps({"queries": queries, "scans": scans, "targets": [
        {"path": key, "queries": [{"process": proc, "result": result, "count": n}
                                  for (proc, result), n in hits[key].items()],
         "literal_candidates": sorted(set(strings[key.rsplit(chr(92), 1)[1]]))}
        for key in sorted(targets)]}, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    mode = parser.add_mutually_exclusive_group(required=True)
    mode.add_argument("--base")
    mode.add_argument("--procmon", type=Path)
    parser.add_argument("--binary", type=Path, action="append", default=[])
    mode.add_argument("--inventory")
    parser.add_argument("--stock", type=Path)
    parser.add_argument("--emit-probe", action="store_true")
    parser.add_argument("--control-set")
    parser.add_argument("--sid")
    parser.add_argument("--literals", type=Path)
    parser.add_argument("--catalogue", type=Path)
    args = parser.parse_args()
    if (args.emit_probe or args.stock) and not args.inventory:
        parser.error("--inventory requis")
    if args.control_set and not re.fullmatch("ControlSet[0-9]{3}", args.control_set, re.I):
        parser.error("ControlSetNNN attendu")
    source = Path(BATCH).read_text(encoding="ascii")
    rows, errors = history_rows(source)
    if args.base:
        check(args.base, source, writes(source), rows, errors)
        raise SystemExit(0)
    if errors:
        parser.error("\n".join(errors))
    active = writes(source)
    history = {key for key, (group, *_) in rows.items()
               if key.startswith(("hklm\\", "hkcu\\")) and group != "D"}
    if args.inventory:
        report = inventory(args.inventory, active, history, args.stock)
        if args.emit_probe:
            probe(report)
        else:
            print(json.dumps(report, indent=2))
    else:
        targets = active.keys() | history
        if args.catalogue:
            for item in json.loads(args.catalogue.read_text(encoding="utf-8-sig"))["candidates"]:
                targets.add((item["path"] + "\\" + item["name"]).casefold())
        trace(args.procmon, targets, args.binary, args.control_set, args.sid, args.literals)
