import argparse
import collections
import csv
import json
from pathlib import Path
import re
import subprocess
import xml.etree.ElementTree as ET


BATCH = "All in One.cmd"
PROFILE = "Tools/NVIDIA Inspector/Kaylers_profile.nip"
DECISIONS = (".github/retired.json", ".github/nvidia-retired.json", ".github/browser-retired.json")
IDENT_BYTES = set(b"0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ_")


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


def writes(batch):
    pattern = r'(?im)^[^\n]*?\breg add "(HK(?:LM|CU)\\[^"%!]+)" /v "?([\w.]+)"?(?=\s|$)'
    return {f"{path}\\{name}".casefold() for path, name in re.findall(pattern, batch)}


def settings(data):
    encoding = "utf-16" if data.startswith((b"\xff\xfe", b"\xfe\xff")) else "utf-8-sig"
    root = ET.fromstring(data.decode(encoding))
    return {"nip:" + str(int(item.text)) for item in root.iter("SettingID")}


def check(base, current, legacy):
    def previous(path):
        return subprocess.check_output(["git", "show", f"{base}:{path}"])

    old = writes(previous(BATCH).decode("ascii")) | settings(previous(PROFILE))
    current = current | settings(Path(PROFILE).read_bytes())
    covered = set()
    for file in DECISIONS:
        if not Path(file).is_file():
            continue
        decisions = json.loads(Path(file).read_text(encoding="utf-8"))
        prior = {}
        if subprocess.run(["git", "cat-file", "-e", f"{base}:{file}"], stderr=subprocess.DEVNULL).returncode == 0:
            prior = json.loads(previous(file))
        covered.update(key for key, reason in decisions.items()
                       if isinstance(reason, str) and reason.strip() and prior.get(key) != reason)
    missing = old - current - legacy - covered
    if missing or legacy & current:
        for key in sorted(missing):
            print("Retrait sans décision de récupération", key)
        for key in sorted(legacy & current):
            print("Écriture encore active dans la récupération", key)
        raise SystemExit(1)


def inventory(ref, active, history, baseline):
    git = lambda *args: subprocess.check_output(["git", *args])
    if git("rev-parse", "--is-shallow-repository").strip() == b"true":
        raise ValueError("Historique Git incomplet")
    commit = git("rev-parse", "--verify", "--end-of-options", ref + "^{commit}").decode().strip()
    log = git("log", "--first-parent", "--format=%H", commit, "--", BATCH).decode().splitlines()
    if not log:
        raise ValueError("Aucune révision du batch")
    old = {}
    pattern = re.compile(r'(?im)^[^\n]*?\breg add "(HK(?:CU|LM)\\[^"%!]+)" /v "?([\w.]+)"? /t REG_DWORD /d (0x[\da-f]+|\d+)(?=\s|$)')
    for sha in log:
        data = git("show", f"{sha}:{BATCH}").decode("utf-8-sig", "replace")
        for path, name, value in pattern.findall(data):
            key = (path + "\\" + name).casefold()
            if key in active:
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
    active = writes(source)
    history = {f"{path}\\{name}".casefold() for path, name in re.findall(
        r"(?m)^::HISTPS '(HK(?:LM|CU)\\[^|]+)\|([^|]+)\|\d+'$", source)}
    if args.base:
        check(args.base, active, history)
    elif args.inventory:
        report = inventory(args.inventory, active, history, args.stock)
        if args.emit_probe:
            probe(report)
        else:
            print(json.dumps(report, indent=2))
    else:
        targets = active | history
        if args.catalogue:
            for item in json.loads(args.catalogue.read_text(encoding="utf-8-sig"))["candidates"]:
                targets.add((item["path"] + "\\" + item["name"]).casefold())
        trace(args.procmon, targets, args.binary, args.control_set, args.sid, args.literals)
