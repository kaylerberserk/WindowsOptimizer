# WindowsOptimizer

Windows 11 optimizer with three product files: `All in One.cmd` (one portable batch, strict 7-bit ASCII; CRLF in the working copy, while Git and the raw URL serve LF on purpose), `launcher.ps1` (download/elevation), and the French user `README.md`. `Tools/`, `Game Configs/`, `LICENSE` and Git metadata are resources.

Agent instructions are English; human documentation and console messages are French. Keep authored explanatory comments out of code; put necessary constraints and sources here or in [docs/batch-constraints.md](docs/batch-constraints.md). Preserve licenses, upstream notices, shebangs and tool directives.

## Route before acting

| Working on / doing | Read before acting |
|---|---|
| Local checks, CI, README counts/sizes, or batch/launcher structure | [docs/verification.md](docs/verification.md) ([contract checks](docs/verification.md#contract-checks), [measurement methods](docs/verification.md#measurement-methods)) |
| Changing format checks, normalization, startup or launcher behavior | [format contract](docs/verification.md#format-contract) |
| Adding, changing, retiring or reintroducing a setting, command or NVIDIA profile ID | [Retired settings and registry evidence](docs/verification.md#retired-settings-and-registry-evidence) before editing and before push |
| Editing the batch or launcher | Matching section of [batch constraints](docs/batch-constraints.md) and its [Sources](docs/batch-constraints.md#sources) |
| Trying the batch or one menu without touching a PC, or timing two versions | On hp-dev, from `~/projects/winopt-bench`, in a disposable Windows 11 VM: `./vmlab run network --cmd "/path/All in One.cmd"` (one menu; names: `./vmlab scenarios`), `./vmlab suite all --cmd NEW --base MAIN` (after each edit: the cheapest scenarios that reach the changed code), the same with `--full` (once, before publication: same final state everywhere?), `./vmlab ab normal-perf --a OLD --b NEW` (faster?); guide: its `docs/vm-lab.md` |
| Producing or citing experimental measurements, gains, durations, VM or gaming-PC results | Read the root `AGENTS.md` of an authorized `winopt-bench` checkout (on hp-dev: `~/projects/winopt-bench/AGENTS.md`); without bench access, report which experimental evidence is missing |

## Verification

- **Local gate before every push**: run the three static checks listed in [docs/verification.md](docs/verification.md#contract-checks) (`.github/check-batch.py` now includes full block/parenthesis/echo structure checks; use `winopt-bench`'s `./vmlab` for disposable Windows 11 replays).
- Preserve [the format contract](docs/verification.md#format-contract) across all three enforced owners. Static checks do not prove Windows execution.
- **Bench metadata**: numbered `REM n.n - ...` lines are catalogue metadata consumed by `winopt-bench`, not explanatory comments. Preserve their text and placement until producer and consumer share a replacement contract; unchanged batch execution alone does not prove catalogue/coverage compatibility.

## Project and publication contract

- **Alignment & measurements**: keep code, README and publication aligned. Measure README figures from code or HTTP, never estimates ([measurement methods](docs/verification.md#measurement-methods)).
- **Single dense batch**: preserve the deliberately single, dense, portable batch. Navigate by label, not line number; avoid extra layers/files.
- **Target scope**: Windows 11 is the only supported validation target; legacy Windows 10 paths promise no compatibility. VM coverage excludes laptops, real GPU/network hardware, effective Defender disablement, MAS and WinUtil.
- **Restoration**: restore captured state or a documented Windows fallback (deleting a value is not always the inverse operation). Tell the author before changing a value or profile axis, even if internal logic suggests another choice.
- **Evidence**: research Windows tweaks with recent web evidence (compare Microsoft docs with technical forums, reproducible tests and field reports; Microsoft docs can be incomplete, outdated or overly cautious). Keep sources in [docs/batch-constraints.md](docs/batch-constraints.md#sources), outside code and the user README.
- **Public raw URLs**: `main` publishes raw files directly to users and the launcher. Public contract paths: `launcher.ps1`, `All in One.cmd`, `Tools/Timer & Interrupt/SetTimerResolution.exe`, `Tools/NVIDIA Inspector/nvidiaProfileInspector.exe`, and `Kaylers_profile.nip`. Rename/move only with a coordinated batch/launcher/README release and `curl -sI` checks on old/new URLs (already distributed batches use `WINOPT_RELEASE_BASE_URL`; raw GitHub does not redirect).
- **Non-URL assets & uncalled files**: `Game Configs/`, `LICENSE` and `.gitignore` can move without raw-URL effects. No batch/launcher caller was found for Fortnite templates, `Tools/O&O ShutUp10/ooshutup10_kayler.cfg`, `GoInterruptPolicy.exe` or `MeasureSleep.exe` — do not assume they are dead without author agreement. Executed Valorant settings live in `::VALPS`, not the separate template (changing only one causes drift).
- **Provenance**: bundled `Tools/` binaries lack documented source/version/license provenance; do not invent it.

## Execution guards

- **Never run the full batch on a real machine** (it mutates system settings). Full runs belong in `~/vms/win11/` under `winopt-bench`'s authorization/operator rules (which open `pc-gaming` to targeted checks and fixes, never to a full batch, give each agent its own disposable VM, and distinguish VM mechanics from gaming gains).
- **Windows 10 is out of scope**: never run win11 and win10 VMs simultaneously or stop/reset another thread's VM.
- **Destructive / remote actions**: obtain explicit confirmation for published commit amendment, `reset --hard`, file deletion, `main` or remote changes unless already authorized in the current scope. Preserve unknown files as potential active work.
