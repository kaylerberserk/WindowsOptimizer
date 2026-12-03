# WindowsOptimizer

Windows 11 optimizer with three product files: `All in One.cmd` (one portable batch, strict 7-bit ASCII/CRLF), `launcher.ps1` (download/elevation), and the French user `README.md`. `Tools/`, `Game Configs/`, `LICENSE` and Git metadata are resources.

Agent instructions are English; human documentation and console messages are French. Keep authored explanatory comments out of code; put necessary constraints and sources here or in [docs/batch-constraints.md](docs/batch-constraints.md). Preserve licenses, upstream notices, shebangs and tool directives.

## Route before acting

| Working on / doing | Read before acting |
|---|---|
| Local checks, CI, README counts/sizes, or batch/launcher structure | [docs/verification.md](docs/verification.md) ([contract checks](docs/verification.md#contract-checks), [measurement methods](docs/verification.md#measurement-methods)) |
| Changing format checks, normalization, startup or launcher behavior | [format contract](docs/verification.md#format-contract) |
| Editing any batch or launcher area (`startup/launcher`, `profiles`, `helpers`, `interaction`, `safe settings`, `system`, `browser policies`, `memory/storage`, `nvidia`, `tcp`, `input`, `energy`, `timers/storage calls`, `security`, `ai`, `removal`, `cleaning`, `backup/restore`, `file handling`, `runtimes`, `external tools`, `valorant`) | Matching section of [docs/batch-constraints.md](docs/batch-constraints.md) and its [Sources](docs/batch-constraints.md#sources) |
| Producing or citing experimental measurements, gains, durations, VM or gaming-PC results | Root `AGENTS.md` of an authorized `winopt-bench` checkout (on hp-dev: `~/projects/winopt-bench/AGENTS.md`); without bench access, report which experimental evidence is missing |

## Verification & format contract

- **Local gate before every push**: run the three static checks listed in [docs/verification.md](docs/verification.md#contract-checks).
- **CI**: runs [`.github/check-batch.py`](.github/check-batch.py) (format and labels), [`.github/test_check_batch.py`](.github/test_check_batch.py) (checker tests), PowerShell AST parsing of `launcher.ps1`, and on GitHub `windows-latest` `launcher.ps1 -VerifyOnly`. The external HP lab check is partial static proof, not PowerShell or batch execution proof.
- **Strict 7-bit ASCII/CRLF**: `.editorconfig` configures CRLF for `*.cmd`; never add UTF-8/`chcp 65001`, accents or typographic quotes, nor force CRLF blobs in `.gitattributes`. Update all three enforced format-contract owners together.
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

- **Never run the full batch on a real machine** (it mutates system settings). Full runs belong in `~/vms/win11/` under `winopt-bench`'s authorization/operator rules (which exclude `pc-gaming` until explicitly requested, require one VM operator, and distinguish VM mechanics from gaming gains).
- **Windows 10 is out of scope**: never run win11 and win10 VMs simultaneously or stop/reset another thread's VM.
- **Destructive / remote actions**: obtain explicit confirmation for published commit amendment, `reset --hard`, file deletion, `main` or remote changes unless already authorized in the current scope. Preserve unknown files as potential active work.
