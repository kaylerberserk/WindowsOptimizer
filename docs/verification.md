# Verification and measurement methods

Read this owner through the root [AGENTS.md](../AGENTS.md#verification) before choosing validation, citing or producing metrics, or deciding batch/launcher structure changes. The root owns authorization and publication boundaries; this file owns the detailed format contract; these procedures grant no additional execution permission.

## Format contract

`44` means non-ASCII/NUL, `42` invalid line endings, `43` unreadable file. The format contract exists in three enforced owners: in the batch (using `%WINOPT_SELF%` and suppressed output), in [Contract checks](#contract-checks) and in `.github/check-batch.py` (with `.editorconfig` as editor CRLF guidance for `*.cmd`). Update the three enforced owners in the same commit. Published LF returning `42` is expected: `.gitattributes` stores LF in Git and checks out CRLF; raw GitHub serves LF. The batch validates before its first GOTO/CALL, normalizes a temporary copy, relaunches and propagates its exit code. The launcher also explicitly normalizes CRLF. Preserve both paths; `44` is rejected without repair. Do not change attributes to force CRLF blobs, add UTF-8/chcp 65001, accents or typographic quotes to the batch.

## Contract checks

CI runs [`.github/check-batch.py`](../.github/check-batch.py) on non-draft pull requests touching the batch, launcher, `.gitattributes`, checker, or workflow (plus daily scheduled and manual runs), alongside its unit suite (`.github/test_check_batch.py`), [`.github/check-powershell.ps1`](../.github/check-powershell.ps1) under Windows PowerShell 5.1, and `launcher.ps1 -VerifyOnly` on `windows-latest` (same-repository pull requests only: the job verifies the upstream raw URL, which does not serve fork commits); locally before every push, run:

```bash
python3 .github/check-batch.py "All in One.cmd"
python3 -B -m unittest discover -s .github -p 'test_*.py' -v
pwsh -NoProfile -File .github/check-powershell.ps1
```

It applies the format contract below to the working copy (same exit codes `44`, `42`, `43`), then exits `1` on a physical line longer than 8191 characters, a duplicate label, a `goto`/`call :` target that does not exist, a dynamic (`%`/`!`) target, a label that is neither referenced nor reached by fall-through from a line other than an unconditional `goto`/`exit`, an orphan `)`, an unclosed parenthesized block, a label inside a block, an unescaped `)` in an `echo` or `::` line inside a block, an `errorlevel` test repeated right after a `set` that reset it, a mismatch between the batch and `::PSHOST` (unknown or never called action, variable read but never sent), a `::*PS` payload mismatch (missing loader, invalid `Substring` offset, mismatched sentinel, duplicate `::SECTARGETPS`, or wrong `AddArgument`/`param` arity), or a progress bar whose announced `X_TOTAL` differs from its `X_STEP` increments. `rem`, `::`, `echo` and `set` lines are ignored for jump checking. It is static: no PowerShell, launcher or Windows execution.

`check-powershell.ps1` parses `launcher.ps1`, every `::*PS ` payload and every inline `powershell -Command`. The batch discards their error output, so a syntax error there would otherwise look like an ordinary failed setting.

This checker is self-contained and replaces the retired `~/vms/winopt-lab/check.sh --local`, `validate.py`, and `echo_paren.py` scripts. For disposable Windows 11 execution, menu replay, and state comparison on hp-dev, use `winopt-bench` (`./vmlab`, documented in `~/projects/winopt-bench/docs/vm-lab.md`).

Before publishing batch changes, scan the file in a disposable VM with Defender active and compare it with the published one: `MpCmdRun.exe -Scan -ScanType 3 -File <path> -DisableRemediation` must report `found no threats`. No other check reports a detection, and a blocked file cannot start. Remove the code that causes a detection; never obfuscate it or ask users for an exclusion. `Add-MpPreference -ExclusionPath` on `hosts` in the history engine raised `Trojan:PowerShell/Kimsuky.DA!MTB`.

Working-copy format must return `0` with this Windows PowerShell check:

```powershell
powershell -NoProfile -Command "try{$s=[Text.Encoding]::GetEncoding(28591).GetString([IO.File]::ReadAllBytes('All in One.cmd'));if($s-match'[\x00\x80-\xFF]'){exit 44};if($s-match'(?<!\r)\n|\r(?!\n)'){exit 42};exit 0}catch{exit 43}"
```

On Windows, test the local and published launcher separately, each in a temporary directory containing only `launcher.ps1`:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\launcher.ps1 -VerifyOnly
```

It downloads/verifies without launching the batch and reports its source and an informational SHA-256; no hash is pinned. Parsing on Linux is a quick local check; the Windows job is the 5.1 proof.

For comment-only edits, compare the effective noncomment batch command stream byte-for-byte, including labels and inline PowerShell. Check comment/continuation boundaries before deletion. Parse PowerShell with its real parser and compare significant tokens and AST structure before/after, including strings and here-strings. `::SAFEPS `, `::SECREGPS `, `::SECTARGETPS `, `::VALPS `, `::PSHOST `, `::TIMERPS `, `::NICPS `, `::HISTPS `, `::BROWSERPS `, `::NPIPS `, `::TRIMPS `, `::DXPS `, `::NETSTATEPS ` and `::TCPPS ` are executable self-read payload prefixes, not batch comments. Preserve extraction, substring offsets, completeness checks and the unique SECTARGETPS definition. Classify nested comments with the PowerShell parser; preserve executable payloads and data fixtures.

## Measurement methods

Run from the repository root with `f="All in One.cmd"`. Strip CR (`tr -d '\r'`) before end-anchored patterns. Recompute when code changes; historical figures belong in Git. These repository structure methods belong here; experiments belong to winopt-bench.

- VC++ minimum: inspect `:VC14_REG_OK` (`VC_REG_MINOR`) and `:DETECT_VC14_RUNTIME`; timer: search `5275`; memory-compression threshold: inspect `:SET_MEMORY_POWER_PROFILE` and `RAM_GB`.
- Advanced cleaning steps: the number in `set /a "CLEAN_TOTAL=<n>"`; `check-batch.py` keeps it equal to the calls.
- PowerShell invocation count: `grep -viE '^\s*(@?rem|::)(\s|$)' "$f" | grep -oiE 'powershell(\.exe)?"? +-' | wc -l`. Count a loop/helper once; `where powershell` and echoed mentions are not invocations. Case-sensitive comment filtering is not comparable. This count alone does not measure latency.
- Privacy registry writes: within `:OPTIMISATIONS_SYSTEME`, use the command range between the `echo` containing `Desactivation de la telemetrie et des publicites...` and the `echo` containing `Preparation du reglage des services Windows...`. Count `reg add` excluding Autologger and the ContentDeliveryManager loop body, then add the `for %%V in (` values. Count WMI autologgers from `for %%L in (` and explicit `Autologger\...` names without duplicates. Keep these counting methods independent of explanatory comments.
- Disabled tasks: `tr -d '\r' < "$f" | sed -n '/^set "WINOPT_TELEMETRY_TASKS="/,/^) do set "WINOPT_TELEMETRY_TASKS/p' | grep -c '^\s*"Microsoft'`. Actual availability requires `Get-ScheduledTask`, or an existing stock capture: `iconv -f UTF-16 -t UTF-8 ~/vms/win11/states/0_stock/tasks.txt` (`\Path\Name|State`).
- Runtime sizes: final `content-length` from `curl -sIL <url>` for batch URLs matching `directx_Jun2010_redist.exe|vc_redist`. `aka.ms` VC++ URLs track current packages; sizes change.
- Registry comparisons and menu replays: use `winopt-bench`'s `./vmlab diff TAG_A TAG_B` (or `./vmlab suite sections --cmd <new> --base <old>`), which stores runs under `~/vms/win11/lab/<tag>/`.
- Durations: compare revisions via `./vmlab ab <scenario> --a <old> --b <new> --rounds 5` (never cite reused `--base` durations or treat VM duration as gaming gain).

## Execution methods and traps

On hp-dev only, use `winopt-bench` (`./vmlab` for disposable Windows 11 menu replay, state diff, and A/B timing; `./bench` for setting experiments under `winopt-bench/AGENTS.md` guards). The legacy `~/vms/winopt-lab/{vm.sh,lab.sh,suite.sh,drive.py,check.sh}` helpers are retired and replaced by `vmlab`, `bench`, and `.github/check-batch.py`.

- Verify syntax, parentheses, encoding and logic by execution; a scratch-key helper test finds issues parsing cannot. Revalidate established methods; corroborate independent advice, but reproducible defects/costly limits need not recur before correction. Remove advice only with evidence of harm, replacement or uselessness.
- Drive real console prompts via `vmlab` (`windows/lab/pilot.ps1`): buffered input may be consumed by children; SSH choice.exe rejects digits and NIC restart kills SSH. UI calls such as SystemParametersInfo need interactive sessions (service/SSH error 1459; a temporary `/it` task can test them when authorized).
- When output is hidden and progress stops, inspect live children for input waits. Read fresh-stock state, never infer defaults from already optimized pc-gaming.
- Verify stored state rather than exit codes: bcdedit deletion can return 1 for absence; UCPD/policy may reject writes without useful status. reg add creates missing paths, so absence is not a no-op proof; inspect the actual refusal.
- Produce Windows files through heredocs/programs: shell redirection to nul may otherwise become a Unix path. Escape `^(`/`^)` in echo inside blocks; global balance misses premature closure. Test isolated blocks with echo substitutes.
- Extract test fragments only by labels anchored at line start, never a call :LABEL match. Before sending one, check size, absence of HKLM/HKCR/powercfg, and that every call targets the fragment; unanchored extraction previously executed whole sections on pc-gaming.
- Reset the VM via `vmlab reset` (copy-on-write warm snapshot); legacy `savevm` snapshots are not used.
- After the Gaming protections profile and a reboot, VBS/HVCI run in the VM and slow it. Account for that before blaming the script for a slow run.

## Retired settings and registry evidence

Start with what was already tried. Between March and December 2026, 57 of 469 settings went back to a value that an earlier commit had abandoned, some of them five times. This lists every past value change in under a second:

```bash
git log --first-parent -i -G'<ValueName or powercfg GUID>' --format='%h %ad %s' --date=short origin/main -- "All in One.cmd"
```

Going back to an earlier value needs evidence that the commit which abandoned it did not have.

To learn whether anything in Windows knows a value name, run `./vmlab readers --cmd "/path/All in One.cmd"` from `winopt-bench`: it searches every program, driver, policy and app file of a Windows 11 VM in about three minutes. `in_no_file` lists candidates, not verdicts: graphics drivers, Chrome and newer Windows builds are not in the VM, and some components assemble the name (`SubscribedContent-<id>Enabled`) or read it from the registry: `Explorer\VisualEffects` names `ListviewShadow` and `ListviewAlphaSelect` for the Performance Options window, so no file holds them although they are real settings. Search the exported registry data too.

Compare the final writers and restorers across every profile with the historical settings. Run `python3 .github/registry-audit.py --inventory origin/main` on a full clone for literal DWORD candidates. Inspect the actual commands and types in Git, including merged branches. Comments, a matching value or a default from one VM cannot establish ownership. Trace PowerShell, aliases, loops, services, tasks, BCD, power settings, storage, network driver properties and the global NVIDIA profile by ID. A change of data at the same address is still an active setting. Review its migration in the owning profile.

Maintain the single embedded `::HISTPS` catalogue in the same change. Remove a row when its setting returns. On a later retirement reassess all previously shipped values. Each row is `class|path|name|old1,old2|target`. Use R for technical changes, S for Windows protections weakened by an old version, P for preferences and D for detection only. **Tout optimiser** cleans R and P without a question (owner's decision, 2026-12-23) and saves the batch for `[V]` then `[4]`. R is cleaned at every run, so an R value must not be a plausible user or driver choice. P is cleaned automatically once: a P value found again after an earlier cleanup or undo is treated as the user's choice and left to `[V]` then `[2]`. Keep D for values Windows itself writes (`StoragePolicy\04`), values another tool keeps writing (Afterburner, the NVIDIA profile) and choices whose loss would hurt (fast startup on dual boot, display scale, NumLock, hypervisor, network hardening). A row may share the address of an active setting only when its old values differ from every value still written (`RunAsPPL` 0 against 2). Use an exact value and type, a reviewed fallback, confirmed absence (`absent`), a driver default (`ndi`), a per-scheme default (`defaut`) or the installed INF (`inf`). Besides registry paths, a row can address `ENUM` (device power values), `TASK`, `NIC` (bindings), `NET`, `BCD`, `FW` (firewall rule), `MP` (Defender preferences), `PLAN` (duplicated power plan, exported before removal) `CLE` (a whole key an old version created by mistake) and `FILE`; each has one reader in `Get-State` and one writer in `Set-State`, so undo works the same way. Preserve ambiguous data, custom plans, security choices and unowned NVIDIA overrides. Exercise the menu in a disposable Windows 11 session with stock, matching, different and reintroduced settings. Test refusal, repeated cleanup, restoration and conflict recovery. A changed row can invalidate older receipts.

After **Tout optimiser**, the engine stores under `HKLM\SOFTWARE\WindowsOptimizer\Profil\<SID>` what it reads back for every literal `reg add` and service listed between `:OPTIMISATIONS_SYSTEME` and `:APPLIQUER_PROFIL_SECURITE`, plus the display and network class values, the TCP provider and the active plan. `[V]` compares against that receipt, so a new literal setting is followed without a second list. Keep literal `reg add` lines inside that range, and check that `[V]` reports no change right after a profile and again after a restart.

Run `python3 .github/registry-audit.py --base "$(git merge-base origin/main HEAD)"` before pushing. CI checks the row structure, overlaps, recognizable `reg add` commands (including resolvable variables and loops), `fsutil behavior set` and `bcdedit /set`, SAFEPS collisions and NVIDIA IDs. It also refuses the removal of a `netsh` setting, a power setting GUID, a scheduled task, a followed service, a Defender preference, an adapter binding, a named firewall rule or a value written with `Set-ItemProperty`, unless a non-D row covers it or `.github/retired.json` records `<kind>:<name>` (`netsh`, `power`, `task`, `service`, `defender`, `binding`, `firewall`, `property`). It reads names, not values: compare changed values by hand. A retired registry value whose type the engine would not recognise is refused too: eight text values stayed on users' PCs because the engine expected numbers. The five NTFS settings retired on 2026-07-15 escaped every review because they were `fsutil` commands. For removals outside optional cleanup, including D, record the lower-case full path and name or `nip:<decimal ID>` with a reason in `.github/retired.json`, `.github/browser-retired.json` or `.github/nvidia-retired.json`. Remove obsolete decisions on reintroduction and update the reason on a new retirement. A changed value of a setting that stays active, or of an NVIDIA ID, needs the same kind of entry in `.github/changed.json`. Every new or updated reason starts with `Measured:` (effect compared on the affected workload), `Unread:` (no reader found, with the scan or trace used) or `Author:` (explicit decision, with its date); CI rejects anything else. An argument from a default or from another counter is not evidence: `csrss.exe` was retired because its base priority stayed at 13, while its priority class and I/O priority did change. CI cannot see values written by embedded payloads (`DXPS`, `TCPPS`, `NICPS`) or swapped between profiles, so review those by hand under the same rule. Resolve indirect writes manually. Never assume that removing a write restores the previous state.

Use `python3 .github/registry-audit.py --procmon capture.csv --binary driver.sys > report.json` offline with private exports from [Process Monitor](https://learn.microsoft.com/en-us/sysinternals/downloads/procmon). Repeat --binary for additional files. Keep captures and reports outside Git. Record build, drivers, scenario, filters, losses and time window. Separate boot, device initialization and workload captures from timed runs. Check a known query as a positive control. The reader streams English comma-separated CSV and matches RegQueryValue by exact path ignoring case. Review HKU aliases, numbered control sets, dynamic device paths, enumeration and missing events separately. Inspect the event stack in the PML to identify a driver. A process name or a [literal string](https://learn.microsoft.com/en-us/sysinternals/downloads/strings) cannot establish kernel attribution. SUCCESS shows a query succeeded, NAME NOT FOUND shows a lookup attempt. Neither establishes an effect. No match is inconclusive. Require a reversible comparison with the actual workload before claiming a benefit.
