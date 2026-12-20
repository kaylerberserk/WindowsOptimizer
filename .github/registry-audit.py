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
DECISIONS = (".github/retired.json", ".github/nvidia-retired.json")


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


def trace(path, targets, binaries):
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
            if key in targets:
                hits[key][(row["Process Name"], row["Result"])] += 1
    if not queries:
        raise ValueError("Aucune opération RegQueryValue dans la capture")
    strings = collections.defaultdict(list)
    for binary in binaries:
        data = binary.read_bytes().lower()
        for name in {key.rsplit(chr(92), 1)[1] for key in targets}:
            if any(name.encode(enc) in data for enc in ("ascii", "utf-16le")):
                strings[name].append(binary.name)
    print(json.dumps({"queries": queries, "targets": [
        {"path": key, "queries": [{"process": proc, "result": result, "count": n}
                                  for (proc, result), n in hits[key].items()],
         "literal_candidates": strings[key.rsplit(chr(92), 1)[1]]}
        for key in sorted(targets)]}, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    mode = parser.add_mutually_exclusive_group(required=True)
    mode.add_argument("--base")
    mode.add_argument("--procmon", type=Path)
    parser.add_argument("--binary", type=Path, action="append", default=[])
    args = parser.parse_args()
    source = Path(BATCH).read_text(encoding="ascii")
    active = writes(source)
    history = {f"{path}\\{name}".casefold() for path, name in re.findall(
        r"(?m)^::HISTPS '(HK(?:LM|CU)\\[^|]+)\|([^|]+)\|\d+'$", source)}
    if args.base:
        check(args.base, active, history)
    else:
        trace(args.procmon, active | history, args.binary)
