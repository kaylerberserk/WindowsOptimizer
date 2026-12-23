#!/usr/bin/env python3
import re
import sys
from pathlib import Path

LABEL = re.compile(r"^:([A-Za-z0-9_.\-]+)\s*$")
COMMENT = re.compile(r"^\s*@?(rem\b|::)", re.I)
TEXT = re.compile(r"^\s*@?(echo|set)\b", re.I)
JUMP = re.compile(r"\b(goto|call)\s*(:?)([^\s&|()<>^\"]+)", re.I)
RESET = re.compile(r"\s*(if (?:!errorlevel! \w+|errorlevel) \d+) set ", re.I)
STEP = re.compile(r'\s*set /a "(\w+)_STEP\+=1"', re.I)
TOTAL = re.compile(r'\s*set /a "(\w+)_TOTAL=(\d+)"', re.I)
TERMINAL = re.compile(r"^\s*@?(goto\s*:?\S+|exit(\s+/b)?(\s+\S+)?)\s*$", re.I)
BUILTIN = {"EOF"}
MAX_CMD_LINE = 8191


def check_format(data):
    for i, byte in enumerate(data):
        if byte == 0 or byte > 127:
            return 44, f"non-ASCII/NUL byte 0x{byte:02x} at offset {i}"
        if byte == 10 and (i == 0 or data[i - 1] != 13):
            return 42, f"bare LF at offset {i}"
        if byte == 13 and (i + 1 >= len(data) or data[i + 1] != 10):
            return 42, f"bare CR at offset {i}"
    return 0, "7-bit ASCII, every line CRLF"


def check_labels(lines):
    labels, problems, referenced = {}, [], set()
    for n, line in enumerate(lines, 1):
        if len(line) > MAX_CMD_LINE:
            problems.append(f"L{n}: line length {len(line)} exceeds cmd.exe limit ({MAX_CMD_LINE})")
        m = LABEL.match(line)
        if m:
            name = m.group(1).upper()
            if name in labels:
                problems.append(f"L{n}: duplicate label :{m.group(1)} (first L{labels[name]})")
            labels.setdefault(name, n)
    for n, line in enumerate(lines, 1):
        if COMMENT.match(line) or TEXT.match(line) or LABEL.match(line):
            continue
        for verb, colon, target in JUMP.findall(line):
            if verb.lower() == "call" and not colon:
                continue
            if "%" in target or "!" in target:
                problems.append(f"L{n}: dynamic {verb.lower()} target {target} cannot be checked")
                continue
            name = target.upper()
            if name in BUILTIN:
                continue
            referenced.add(name)
            if name not in labels:
                problems.append(f"L{n}: {verb.lower()} target :{target} does not exist")
    previous = None
    for n, line in enumerate(lines, 1):
        m = LABEL.match(line)
        if m:
            name = m.group(1).upper()
            falls_in = previous is not None and not TERMINAL.match(previous)
            if name not in referenced and not falls_in:
                problems.append(f"L{n}: label :{m.group(1)} is unreachable (no goto/call, no fall-through)")
            continue
        if line.strip() and not COMMENT.match(line):
            previous = line
    return len(labels), problems


def _strip_cmd_quoted_and_escaped(line):
    out, i, inq = [], 0, False
    while i < len(line):
        ch = line[i]
        if inq:
            if ch == '"':
                inq = False
        elif ch == '^':
            i += 1
        elif ch == '"':
            inq = True
        else:
            out.append(ch)
        i += 1
    return "".join(out)


def check_structure(lines):
    problems = []
    depth = 0
    open_stack = []
    for n, line in enumerate(lines, 1):
        stripped = line.strip()
        if LABEL.match(line.rstrip()):
            if depth != 0:
                problems.append(f"L{n}: label {stripped} inside parenthesized block (depth={depth})")
                depth = 0
                open_stack.clear()
            continue
        if COMMENT.match(line):
            if depth > 0 and re.match(r"^\s*::", line):
                unq = _strip_cmd_quoted_and_escaped(line)
                if ")" in unq:
                    problems.append(f"L{n}: unescaped ')' in :: comment inside block (depth={depth})")
            continue
        unq = _strip_cmd_quoted_and_escaped(line)
        if depth > 0 and re.match(r"^\s*@?echo\b", unq, re.I) and ")" in unq:
            problems.append(f"L{n}: unescaped ')' in echo inside block (depth={depth})")
            continue
        opens = unq.count("(")
        closes = unq.count(")")
        delta = opens - closes
        if depth == 0 and delta < 0:
            problems.append(f"L{n}: orphan ')' (depth=0)")
            continue
        if depth + delta < 0:
            problems.append(f"L{n}: orphan ')' (depth={depth}, delta={delta})")
            depth = 0
            open_stack.clear()
            continue
        if delta > 0:
            open_stack.extend([n] * delta)
        elif delta < 0:
            del open_stack[delta:]
        depth += delta
    if depth != 0:
        first_open = open_stack[0] if open_stack else 0
        problems.append(f"L{first_open}: unclosed block at EOF (final paren depth={depth})")
    for n, (line, following) in enumerate(zip(lines, lines[1:]), 1):
        test = RESET.match(line)
        if test and following.strip().lower().startswith(test.group(1).lower() + " "):
            problems.append(f"L{n + 1}: same errorlevel test as L{n}, where set already reset it to 0")
    return problems


def check_progress(lines):
    """A progress bar announces X_TOTAL steps: it must equal the X_STEP increments, one per call when a label owns them."""
    calls, steps, totals, label = {}, {}, {}, ""
    for n, line in enumerate(lines, 1):
        found = LABEL.match(line)
        if found:
            label = found.group(1).upper()
        for verb, _, target in JUMP.findall(line) if not COMMENT.match(line) else ():
            if verb.lower() == "call":
                calls[target.upper()] = calls.get(target.upper(), 0) + 1
        total, step = TOTAL.match(line), STEP.match(line)
        if total:
            totals[total.group(1).upper()] = n, int(total.group(2)), label
        if step:
            steps.setdefault(step.group(1).upper(), []).append(label)
    problems = []
    for name, (n, announced, owner) in totals.items():
        done = sum(1 if label == owner else calls.get(label, 0) for label in steps.get(name, ()))
        if done != announced:
            problems.append(f"L{n}: {name}_TOTAL={announced} but the bar advances {done} times: set {name}_TOTAL={done}")
    return len(totals), problems


def check_engine(lines):
    """Batch and embedded PowerShell engine must agree: an unknown action or a variable never sent fails without a message."""
    calls, sent, actions, read = {}, {"OP", "ACTION", "JOB"}, {"PS_CALL": set(), "PS_ASYNC": set()}, {}
    table = None
    for n, line in enumerate(lines, 1):
        if line.startswith("::PSHOST "):
            code = line[9:]
            if code.startswith("function "):
                table = {"Invoke-Action": "PS_CALL", "Start-AsyncJob": "PS_ASYNC"}.get(re.split(r"[ (]", code)[1])
            case = re.match(r" {8}(?:\{ \$_ -in )?((?:'[A-Z_]+',?)+)(?: \})? \{", code)
            if table and case:
                actions[table].update(re.findall(r"[A-Z_]+", case.group(1)))
            for name in re.findall(r"\$v\['(\w+)'\]", code):
                read.setdefault(name, n)
        elif not COMMENT.match(line):
            call = re.search(r"call :(PS_CALL|PS_ASYNC \w+|PS_AWAIT \w+) ([A-Z_]+)", line)
            if call:
                calls.setdefault((call.group(1).split()[0], call.group(2)), n)
            sent.update(re.findall(r"^\s*echo ([A-Z_]\w*)=!", line))
    problems = [f"L{n}: {verb} action {name} does not exist in ::PSHOST"
                for (verb, name), n in calls.items() if name not in actions["PS_ASYNC" if verb == "PS_ASYNC" else "PS_CALL"]]
    problems += [f"L{n}: ::PSHOST reads {name}, which :PS_REQUEST never sends" for name, n in read.items() if name not in sent]
    called = {name for _, name in calls}
    problems += [f"::PSHOST action {name} is never called" for name in sorted((actions["PS_CALL"] | actions["PS_ASYNC"]) - called)]
    return len(calls), problems


def main(path):
    try:
        data = Path(path).read_bytes()
    except OSError as error:
        print(f"[FAIL] cannot read {path}: {error}")
        return 43
    code, message = check_format(data)
    print(f"[{'OK' if code == 0 else 'FAIL'}] format: {message}")
    if code:
        return code
    lines = data.decode("ascii").split("\r\n")
    count, problems = check_labels(lines)
    struct_problems = check_structure(lines)
    calls, engine_problems = check_engine(lines)
    bars, progress_problems = check_progress(lines)
    all_problems = problems + struct_problems + engine_problems + progress_problems
    for problem in all_problems:
        print(f"[FAIL] {problem}")
    if all_problems:
        return 1
    print(f"[OK] labels: {count} unique, every goto/call target exists, every label reachable")
    print("[OK] structure: paren depth 0, no orphan ')', no label/unsafe echo in block")
    print(f"[OK] engine: {calls} PowerShell calls, every action and variable known to both sides")
    print(f"[OK] progress: {bars} bars, every announced total matches its steps")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1] if len(sys.argv) > 1 else "All in One.cmd"))
