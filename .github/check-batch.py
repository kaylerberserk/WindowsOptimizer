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
RBLK_MARKER = re.compile(r"^\s*rem\s+WINOPT_REG_(START|END)\s+(RBLK_\d+)\s*$", re.I)
RBLK_REF = re.compile(r"\b(RBLK_\d+)\b")
PS_FUNC = re.compile(r"^\s*function\s+([A-Za-z0-9_-]+)\b", re.I)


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


def check_payloads(lines):
    """All ::*PS payloads must have matching loaders, Substring offsets, sentinels, and AddArgument arities."""
    payloads = {}
    for n, line in enumerate(lines, 1):
        m = re.match(r"^::([A-Z]+PS|PSHOST) (.*)$", line)
        if m:
            payloads.setdefault(m.group(1), []).append((n, m.group(2)))
    problems = []
    loaded = set()
    if "SECTARGETPS" in payloads and len(payloads["SECTARGETPS"]) != 1:
        problems.append(f"::SECTARGETPS must have exactly 1 line, found {len(payloads['SECTARGETPS'])}")
    sb_params = {}
    pending_sb = None
    for line in lines:
        if not line.startswith("::PSHOST "):
            pending_sb = None
            continue
        code = line[9:]
        m = re.match(r"^\$(\w+)\s*=\s*\{", code)
        if m:
            pending_sb = m.group(1)
            sb_params[pending_sb] = 0
        elif pending_sb and code.strip():
            pm = re.match(r"^\s*param\(([^)]*)\)", code)
            if pm:
                sb_params[pending_sb] = len([p for p in pm.group(1).split(",") if p.strip()])
            pending_sb = None
    for n, line in enumerate(lines, 1):
        if re.match(r"^\s*@?rem\b", line, re.I):
            continue
        for m in re.finditer(r"StartsWith\('::([A-Z]+PS|PSHOST) '\)", line):
            name = m.group(1)
            loaded.add(name)
            if name not in payloads:
                problems.append(f"L{n}: loader references missing payload ::{name}")
                continue
            prefix_len = len(f"::{name} ")
            sub = re.search(r"Substring\((\d+)\)", line[m.start():])
            if sub:
                offset = int(sub.group(1))
                allowed = {prefix_len, prefix_len - 1} if name == "SECTARGETPS" else {prefix_len}
                if offset not in allowed:
                    problems.append(f"L{n}: ::{name} Substring({offset}) does not match prefix length {prefix_len}")
            sent = re.search(r"\$c\[-1\]\s+-c?ne\s+'([^']+)'", line[m.start():])
            if sent:
                last_line = next((txt for _, txt in reversed(payloads[name]) if txt.strip()), "")
                if last_line != sent.group(1):
                    problems.append(f"L{n}: ::{name} sentinel {sent.group(1)!r} != last line {last_line!r}")
        for m in re.finditer(r"Get-(Payload|Block)\s+'([A-Z]+PS)'(?:\s+'([^']+)')?", line):
            kind, name, end = m.groups()
            loaded.add(name)
            if name not in payloads:
                problems.append(f"L{n}: Get-{kind} references missing payload ::{name}")
                continue
            if kind == "Block" and end:
                last_line = next((txt for _, txt in reversed(payloads[name]) if txt.strip()), "")
                if not last_line.endswith(end):
                    problems.append(f"L{n}: ::{name} Get-Block end {end!r} != last line {last_line!r}")
        arg_call = re.search(r"AddScript\(\$(\w+)\.ToString\(\)[^)]*\)(.*)", line)
        if arg_call:
            sb_name, rest = arg_call.groups()
            args = re.findall(r"\.AddArgument\(", rest)
            expected = sb_params.get(sb_name)
            if expected is not None and len(args) != expected:
                problems.append(f"L{n}: ${sb_name} expects {expected} arguments, got {len(args)}")
            for gp in re.findall(r"Get-Payload\s+'([A-Z]+PS)'", rest):
                if gp in payloads:
                    pm = next((re.match(r"^\s*param\(([^)]*)\)", txt) for _, txt in payloads[gp] if txt.strip()), None)
                    if pm:
                        p_arity = len([p for p in pm.group(1).split(",") if p.strip()])
                        if len(args) - 1 != p_arity:
                            problems.append(f"L{n}: ::{gp} param expects {p_arity} arguments, caller passed {len(args) - 1}")
    for name in sorted(payloads):
        if name not in loaded:
            problems.append(f"::{name} payload has no loader reference")
    return len(payloads), problems


def check_rblk(lines):
    """Every REM WINOPT_REG_START/END RBLK_n block must be paired and referenced by a caller."""
    starts, ends, refs, problems = {}, {}, set(), []
    open_block = None
    for n, line in enumerate(lines, 1):
        m = RBLK_MARKER.match(line)
        if m:
            kind, name = m.group(1).upper(), m.group(2)
            if kind == "START":
                if name in starts:
                    problems.append(f"L{n}: duplicate WINOPT_REG_START {name} (first L{starts[name]})")
                if open_block is not None:
                    problems.append(f"L{n}: nested WINOPT_REG_START {name} inside {open_block}")
                starts[name] = n
                open_block = name
            else:
                if name in ends:
                    problems.append(f"L{n}: duplicate WINOPT_REG_END {name} (first L{ends[name]})")
                if open_block != name:
                    problems.append(f"L{n}: WINOPT_REG_END {name} does not match open block {open_block or 'none'}")
                ends[name] = n
                open_block = None
        elif not COMMENT.match(line):
            refs.update(RBLK_REF.findall(line))
    if open_block is not None:
        problems.append(f"L{starts[open_block]}: unclosed WINOPT_REG_START {open_block}")
    for name in sorted(set(starts) - set(ends)):
        problems.append(f"L{starts[name]}: WINOPT_REG_START {name} has no WINOPT_REG_END")
    for name in sorted(set(ends) - set(starts)):
        problems.append(f"L{ends[name]}: WINOPT_REG_END {name} has no WINOPT_REG_START")
    for name in sorted(set(starts) - refs):
        problems.append(f"L{starts[name]}: {name} is never called")
    for name in sorted(refs - set(starts)):
        problems.append(f"RBLK target {name} has no WINOPT_REG_START block")
    return len(starts), problems


def check_ps_functions(lines):
    """Every PowerShell function defined in ::*PS/::PSHOST payloads must be referenced."""
    ps_code, funcs = [], []
    for n, line in enumerate(lines, 1):
        m = re.match(r"^::([A-Z]+PS|PSHOST) (.*)$", line)
        if not m:
            continue
        block, code = m.group(1), m.group(2)
        ps_code.append(code)
        fm = PS_FUNC.match(code)
        if fm:
            funcs.append((n, block, fm.group(1)))
    body = "\n".join(ps_code)
    problems = [
        f"L{n}: ::{block} function {name} is never called"
        for n, block, name in funcs
        if len(re.findall(r"\b" + re.escape(name) + r"\b", body, re.I)) <= 1
    ]
    return len(funcs), problems


def check_hist_accents(lines):
    """Every {xx} accent token in ::HISTPS strings must exist in its replacement table."""
    table, used, problems = set(), [], []
    for n, line in enumerate(lines, 1):
        if not line.startswith("::HISTPS "):
            continue
        code = line[9:]
        found_tbl = re.findall(r"@\('(\{[A-Za-z]{2}\})',\s*\d+\)", code)
        if found_tbl:
            table.update(found_tbl)
            continue
        for m in re.finditer(r"\{([A-Za-z]{2})\}", code):
            used.append((n, m.group(0)))
    if table:
        for n, tok in used:
            if tok not in table:
                problems.append(f"L{n}: ::HISTPS unknown accent token {tok} (not in replacement table)")
    return len(used), problems


def locate_label(path, target):
    try:
        lines = Path(path).read_bytes().decode("ascii", errors="replace").splitlines()
    except OSError as error:
        print(f"[FAIL] cannot read {path}: {error}")
        return 43
    want = target.lstrip(":").upper()
    labels = [(n, m.group(1)) for n, line in enumerate(lines, 1) if (m := LABEL.match(line))]
    for idx, (start, name) in enumerate(labels):
        if name.upper() == want:
            end = labels[idx + 1][0] - 1 if idx + 1 < len(labels) else len(lines)
            print(f":{name} L{start}-L{end} ({end - start + 1} lines)")
            return 0
    print(f"[FAIL] label :{want} not found in {path}")
    return 1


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
    payload_count, payload_problems = check_payloads(lines)
    rblk_count, rblk_problems = check_rblk(lines)
    ps_func_count, ps_func_problems = check_ps_functions(lines)
    accent_count, accent_problems = check_hist_accents(lines)
    all_problems = (
        problems + struct_problems + engine_problems + progress_problems
        + payload_problems + rblk_problems + ps_func_problems + accent_problems
    )
    for problem in all_problems:
        print(f"[FAIL] {problem}")
    if all_problems:
        return 1
    print(f"[OK] labels: {count} unique, every goto/call target exists, every label reachable")
    print("[OK] structure: paren depth 0, no orphan ')', no label/unsafe echo in block")
    print(f"[OK] engine: {calls} PowerShell calls, every action and variable known to both sides")
    print(f"[OK] progress: {bars} bars, every announced total matches its steps")
    print(f"[OK] payloads: {payload_count} ::*PS/::PSHOST blocks, {ps_func_count} PS functions, {rblk_count} RBLK blocks, {accent_count} accent tokens")
    return 0


if __name__ == "__main__":
    args = sys.argv[1:]
    if len(args) >= 2 and args[0] == "--label":
        sys.exit(locate_label(args[2] if len(args) > 2 else "All in One.cmd", args[1]))
    sys.exit(main(args[0] if args else "All in One.cmd"))
