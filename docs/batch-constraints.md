# Batch and launcher constraints

> **TL;DR:** Technical constraints extracted from historical code comments for `All in One.cmd` and `launcher.ps1`. Read the relevant section before editing; [AGENTS.md](../AGENTS.md) owns format, publication and execution guards. Historical observations below are not fresh measurements.

**Sections:** [Startup/launcher](#startuplauncher) · [Profiles](#profiles) · [Helpers](#helpers) · [Interaction](#interaction) · [Safe settings](#safe-settings) · [System](#system) · [Browser policies](#browser-policies) · [Memory/storage](#memorystorage) · [History engine](#history-engine) · [PowerShell host](#powershell-host) · [NVIDIA](#nvidia) · [TCP](#tcp) · [Input](#input) · [Energy](#energy) · [Timers/storage calls](#timersstorage-calls) · [Security](#security) · [AI](#ai) · [Removal](#removal) · [Cleaning](#cleaning) · [Backup/restore](#backuprestore) · [File handling](#file-handling) · [Runtimes](#runtimes) · [External tools](#external-tools) · [Valorant](#valorant) · [Sources](#sources)

## Startup/launcher

- Resolve main once and pass the pinned URL through elevation. Standalone batches pin an immutable resource revision. When updating a bundled asset, advance that pin to a commit containing all three matching assets.

- Windows PowerShell 5.1 `Invoke-RestMethod`/`Invoke-WebRequest -OutFile` can accept a body shorter than its `Content-Length` without error, depending on where it is cut (measured on Windows 11, 2026-12-27: 300,000 of 600,000 bytes and 99 % of the batch accepted, 60 % and 75 % rejected; `WebClient` rejected the 300,000-byte body). The launcher therefore requires `::PSHOST #PSHOST_END` as the last batch line: keep it last. It refuses pinned commits older than that marker (`4554be5`). `Test-PeFile` checks that every PE section fits in the timer binary. `launcher.ps1`, the foreground installer and the background `AIO_STR_FILE` runspace all apply that section-bounds check before keeping or moving the file. Validate existing installations again before use, including files moved from the legacy folder.
- Prefetch the timer before elevation because proxies/user sessions may be unavailable under `RunAs`; retain the batch fallback.
- The launcher destination must keep the batch lookup path relative to `WINOPT_SOURCE_DIR`: `Tools/Timer & Interrupt/SetTimerResolution.exe`.
- Pass the same publication base to optional resources and launch a dedicated elevated CMD window.
- Establish a valid local working directory after elevation; the worker inherits initialized parent context.
- Integrity-token SIDs `S-1-16-12288`/`16384` avoid the Server-service dependency of `net session`.
- Try child `prompt $E` before PowerShell for ESC; it leaves the caller's `PROMPT` unchanged, and missing ANSI uses empty colors.
- Hardware text uses the console code page, not UTF-8; replace typographic apostrophes unrepresentable in OEM.
- Read `ProcessorNameString` before WMI; NVIDIA detection excludes virtual GPUs/machines.

## Profiles

- `INIT_PROFILS` owns normalization and composite flags: usage owns input/I/O/GPU latency; power owns energy/NIC/plan.
- Gaming+MaxPerf alone turns RSC and LSO off. MaxPerf disables adapter power saving for both usages (EEE, green Ethernet, the `$powerSaving` list); Normal keeps Wake-on-LAN and flow control.
- *Tout optimiser* changes Defender and the processor protections only on an explicit answer (author's request, 2026-12-26), never for the Internet usage: **A** keeps them, **B** applies `:APPLIQUER_PROFIL_SECURITE` and lightens Defender, **C** also stops Defender and falls back to **B** when Tamper Protection refuses. `AIO_SECU_AVANT` holds the state left by the script, so **A** restores only what it reduced. UAC brings no speed: it stays under **[R]**. `:ALLEGER_DEFENDER_SECTION` captures the scan settings, then lightens them (`ScanAvgCPULoadFactor=5`, low priority, no weekly scan).
- `Set-MpPreference` fails with `0x800106ba` or `0x80041013` while Defender replaces its platform (event 2014), although `WinDefend` may still report `Running`. Do not add a retry: one lasting a minute still failed in 4 of 14 VM runs (2026-12-22). `:DESACTIVER_DEFENDER_RUN` stops and tells the user to try again later.
- Read Defender through its WMI classes (`MSFT_MpComputerStatus`, `MSFT_MpPreference`): the first `Get-Mp*` call loads the whole module (2.9 s, then 0.14 s; VM, 2026-12-26). `DEFENDER_LIGHT` writes only when a scan setting differs.
- `:RESTORE_DEFENDER_PERF_SECTION` puts the captured scan settings back. Reactivating Defender calls it before writing its own protections, because the capture may predate a partial shutdown.
- The four answers map to usage/power: play `0/0`, play but economical `0/1`, office `1/1`, creation `1/0` (`:USAGE_PROFIL`). `Invoke-DetectHardware` advises one from the chassis, the game launchers, the creation programs and the graphics card; it only reads, and shows its reason. Without a readable answer every action falls back to office.
- *Tout optimiser* stores the other answers as `Choix` (five letters: extras, look, Valorant, protections, NVMe driver) beside the profile. The detection corrects them when the user changed Copilot, the animations, the protections or the NVMe driver since, so a second run never undoes that choice.
- Timer diagnostic BCD overrides are removed for every profile.
- Wait for the restore point attempt, then silently select the target power plan before sections 1–6 write `SCHEME_CURRENT`; section 7 still executes in sequence.
- Finish runtime downloads before restarting network adapters.

## Helpers

- `New-Item -Force` on an existing registry key deletes it with all its values (reproduced on a scratch key; `Ndis\Parameters` survived only because the deletion failed); test the path first.
- Filter display class keys by vendor on the full `ProviderName` (`Advanced Micro Devices`, `ATI Technologies`, `NVIDIA`): `ATI` alone matches `Corporation`, and current AMD drivers never contain `AMD` there.
- Class enumeration filters numeric `NNNN` subkeys, excluding `Configuration`/`Properties`.
- Match the adapter `InterfaceGuid` to `NetCfgInstanceId` to locate its device class key; do not infer that key from adapter order.
- Assignment consumes caret escaping before `for /f`.
- `STEP_ERRORS` aggregates helper failures; `STEP_RESULT` consumes/resets it and must not report unconditional success.
- Read `ERRORLEVEL` before `set` resets it.
- Keep `goto` routing where inline `if`/`else` assignment is ambiguous.
- Missing services may be ignored; verify existing services after writing.

## Interaction

- Every menu key is a letter: digits need Shift on AZERTY, and `choice.exe` cannot show it. Each prompt names its screen (`Usage [`, `Outils [`), because the lab drives the menus by that text. No prompt may repeat another, and no other line may end with `:`.
- The file stays 7-bit ASCII, yet screens show French accents: write `%EA%` é, `%EG%` è, `%EX%` ê, `%AG%` à, `%AX%` â, `%CC%` ç, `%IX%` î, `%OX%` ô, `%UX%` û, `%EM%` É, `%EN%` È, `%AM%` À. They hold plain letters until `DETECT_HARDWARE` returns the real ones in the console code page, which degrades them by itself where it lacks them. In `::HISTPS` text, use `{ea}`-style tokens, resolved by its `Write-Host`. The lab compares screens without accents.
- A question belongs in *Tout optimiser* only when its answer changes the result and the PC cannot tell it. Keep edits local until **[O]** confirms the summary. **[M]** discards the whole draft, including edits from the verification screen. List the app targets from the same catalogue used for removal. A tool that *Tout optimiser* already covers stays under **[R]** when undoing it alone is useful, and leaves the menus otherwise. **[A]** holds only what *Tout optimiser* must not do unasked.
- During *Tout optimiser*, each section writes to its own file under `AIO_DIR`: a resident child keeps an inherited log handle, and a second `>>` to that file fails and skips the command. `JOURNAL` joins them without colours into `%ProgramData%\WindowsOptimizer\Journal.txt`. The tools under **[A]** and **[R]** do the same: `:OUTIL_DEBUT`, the action redirected to `!AIO_LOG!`, then `:OUTIL_FIN rc "done" "refused"`, which appends to the same file. A redirected action must never pause or ask: put its question before `:OUTIL_DEBUT`. The screen shows one line per step, and a sentence without jargon for each failure.
- `:SCREEN_HEADER` draws every title. A screen fits in 79 columns and 29 rows.
- `shutdown /r /t N` with `N>0` implies `/f`: keep the restart question.
- Failed `choice.exe` (`255`, closed input) must never apply settings or loop forever.
- Let choice.exe print its own prompt with /m so input is ready when the menu becomes actionable. Visible menus reset interactive state; allow reading errors before runtime screens clear the console.
- Indicators distinguish verified `[OK]`, processed `[FAIT]`, section end `[TERMINE]`, skipped `[IGNORE]`, warnings and errors; green processing does not prove state.

## Safe settings

- Documented scope/storage does not prove runtime policy support.
- Persist the entire first baseline before any mutation; never overwrite prior entries.
- Security capture/import uses the process's default registry view, matching native `reg.exe`.
- Validate saved BCD tokens before registry import; native read failures are not absence, and baseline renewal must be explicit.

## System

- Keep `InitialKeyboardIndicators`, `PeriodInNanoSeconds`, F1/COM, Store access, and Bluetooth/Hello/RDP/Spooler/PlugPlay intact.
- Query `AppxAllUserStore` (installed and provisioned packages) before loading the Appx/DISM modules to remove legacy Cortana. Its `Config`, `Deprovisioned`, `Deleted` and `EndOfLife` keys do not prove that a package is present.
- `ShowFrequent` affects recent-file display, not indexing.
- On Normal+Eco laptops, keep the `DiagLog` autologger enabled (`Start=1`; 0 elsewhere) and `SEMgrSvc` Manual (battery E3/SRUM and modern power settings depend on them).
- Keep one `hosts` backup per distinct content, the oldest: every full run used to add an identical copy (44 found on the author's PC, 2026-12-26).
- Observed historical stock/values: `Win32PrioritySeparation` stock was `2`, Gaming `0x26`; `MsMpEngCP.exe` writes were denied even elevated; `MsMpEng.exe` `CpuPriorityClass=1` lowers its base priority from 8 to 4 after a reboot (VM, 2026-12-20). Retired on the author's decision (2026-12-23). Measured the same day (Windows 11 VM, 6 vCPU, real-time protection proven with EICAR, reboot between arms, up to 5 boots per arm on a busy host): with every vCPU busy, starting a new unsigned program took 24 s in all 12 launches at low priority, against a median under 1 s for 46 launches at normal priority in the confirmation run (some reached 4 to 17 s). Low priority did not slow the opening of new files, rereading known files cost under 0.1 ms in both arms, and frame times did not separate. No in-game gain is measured. `csrss.exe` runs at base priority 13 either way, but `CpuPriorityClass=3` moves its priority class from Normal to High and `IoPriority=3` its I/O priority from 2 to 3 after a reboot (VM, 2026-12-22). Earlier Gaming versions wrote both. the author reports lower input lag on the gaming PC (2026-12-21, unblinded). Do not retire them again on the base priority alone; MMCSS stock observed Medium/Normal/Priority 2/GPU Priority 8.
- `DisableCoInstallers=1` (`HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Device Installer`) was retired on 2026-12-30: skipping co-installers can break legitimate hardware driver installations with zero gaming gain. `::HISTPS` offers individual review of legacy `1` values (`D`), and `Restore-SavedOverrides` retains backward-compatible restoration for existing `SOFTWARE\WindowsOptimizer\DeviceInstaller` captures.
- Preserve both CSRSS priorities and their absence. Do not copy personal values to new machines. The four independent legacy DWORD overrides for MsMpEng and TCP require explicit review as described in the [user instructions](../README.md). Never touch MsMpEngCP.
- The `SERVICES` action in `::PSHOST` (also used standalone via `:PS_ONCE` when `WINOPT_PS_PIPE` is absent) saves each modified service's initial `Start` `REG_DWORD` once under `HKLM\SOFTWARE\WindowsOptimizer\Services` (value name = service name, never overwritten on later passes) before writing the new value; `[V]` reports the count and `[V]` -> `[D]` -> `[D]` (`Restore-SavedOverrides`) restores and verifies each service, cleaning the key once empty and retaining only failed or invalid entries.
- `:SET_EXISTING_SERVICE_START` is excluded from that capture because only `:ACTIVER_DEFENDER_SECTION` calls it to reactivate Defender services (capturing a disabled `Start=4` would make `[V]` -> `[D]` -> `[D]` offer to re-disable Defender).

## Browser policies

- Do not force `HardwareAccelerationModeEnabled`, `QuicAllowed` or `DnsOverHttpsMode` as mandatory policies: all three already default to enabled/`automatic` natively in Edge and Chrome on Windows 11, cannot be set as `Recommended` in Edge, and mandatory writes grey out user controls (e.g. preventing users from toggling graphics acceleration off for DRM screen sharing or choosing a custom Secure DNS provider). Legacy mandatory values are cleaned in `::HISTPS` (`R`).
- `EfficiencyModeEnabled` in Edge is deprecated by Microsoft in favor of `BatterySaverModeAvailability`; retired from `::BROWSERPS` and cleaned in `::HISTPS` (`R`) and `eco` migration.
- All user-toggleable browser performance/background settings (`NetworkPredictionOptions`, `SleepingTabsEnabled`, `BatterySaverModeAvailability`, `HighEfficiencyModeEnabled`, `StartupBoostEnabled`, `BackgroundModeEnabled`, `NewTabPagePrerenderEnabled`) support Chromium's `\Recommended` registry subkey (`SOFTWARE\Policies\Microsoft\Edge\Recommended`, `SOFTWARE\Policies\Google\Chrome\Recommended`) and are written there by `::BROWSERPS` and `::SAFEPS background` (covering `NetworkPredictionOptions=2` symmetrically on both Edge and Chrome) so users can override any toggle in browser settings without being locked out. `::SAFEPS` owns the `privacy` and `background` groups exclusively (no duplicate `reg add` in `:OPTIMISATIONS_SYSTEME`, so edition-aware `AllowTelemetry` and `[V]` drift checks stay consistent) and `::BROWSERPS setup` runs only after `SAFE_SETTINGS apply`. `::SAFEPS` retains `legacyBackground` definitions so backups created before the move to `\Recommended` remain restorable. `NewTabPagePrerenderEnabled` affects only new tabs.

## Memory/storage

- Use installed capacity (sum of DIMMs), falling back to visible RAM. Round up in GiB to keep 8 GiB + 1 byte above the boundary. All profiles enable memory compression and page combining through 8 GiB, disable both above it and check both via Get-MMAgent. Unknown RAM leaves all three memory choices alone. The 2026-12-31 threshold is a requested policy. Paging pressure on a 16 GiB system warrants monitoring and does not establish a performance benefit.
- Stock Prefetcher was `3`, `SfTracingState` `1`. Windows rewrites the latter at each boot (a `0` was back to `1` after one restart, VM, 2026-12-23), so no profile writes it. Every profile writes `EnablePrefetcher=3` and `EnableSuperfetch=3` (the value SysMain itself writes); Gaming `1`/`1` was retired without a measured gain.
- NTFS observed `LastAccess=-2147483646`, `8.3=2`, others `0`; stock long paths disabled.
- Gaming writes `NtfsDisableLastAccessUpdate=0x80000001`, `NtfsDisable8dot3NameCreation=1`, `NtfsMemoryUsage=2` and `NtfsMftZoneReservation=2`; Normal writes the stock values. `NtfsDisableCompression=1` was retired on 2026-12-30 because it breaks Windows `CompactOS` without proven gaming gain (only offer a reset during individual review). Mechanism read in `ntfs.sys` build 26300 with Microsoft symbols: `NtfsMemoryUsage=2` doubles the extent-map cache limits (16000/8000 to 32000/16000) and the free ERESOURCE limit, any other value counts as `1`; `NtfsMftZoneReservation` multiplies an MFT zone capped at 200 MB, `0` counts as `1`. Keep the high bit of the last-access value: a plain `1` was reset to `0x80000002` at the next boot in the VM (26100.9949). The stock last-access policy is managed by Windows and depends on the size of the system volume. No gaming gain is measured.
- Keep Windows TRIM scheduling.
- *Tout optimiser* starts manual TRIM in the persistent host or the runtime worker. Both background paths enable delete notifications first because they can run before section 3. Standalone execution uses section 3 directly. The Storage module contains scripts and needs `-ExecutionPolicy Bypass`.
- Native NVMe driver (`nvmedisk.sys`), requested for every usage except Internet. Proof on an emulated NVMe system disk, build 26300.9457, 2026-12-26, one restart per row, driver read from the device service:

  | Values set to `1` under `HKLM\SYSTEM\CurrentControlSet\Policies\Microsoft\FeatureManagement\Overrides` | Driver after restart |
  |---|---|
  | `735209102`, `1853569164`, `156965516` (the published recipe) | `disk` |
  | `1853569164`, `3244671118` | `disk` |
  | `735209102`, `1853569164`, `3244671118` | `disk` |
  | `1853569164`, `156965516`, `3244671118` | `nvmedisk` |
  | all four | `nvmedisk` |
  | none | `disk` |

  `3244671118` is feature 60786016 and `735209102` is `NativeNVMeStackForGeClient`, kept for 24H2/25H2. Windows started from that disk with BitLocker active (TPM, PCR 7 and 11) in both directions without asking for the recovery key, and in safe mode; however, on public PCs with varied OEM/TPM/PCR policies, switching the boot storage driver can still trigger a BitLocker recovery prompt, so `Get-NvmeState` checks `Test-OsBitLockerActive` (`Get-BitLockerVolume` with `manage-bde -status` fallback) and returns `'bitlocker'` (refusing automatic swap with exit code `4` in `NVME_NATIF`) when BitLocker is active on `$env:SystemDrive`. On 2026-12-27, from a Windows never touched by another tool, **[R] → [N]** alone switched the system disk to `nvmedisk` after one restart, and back to `disk` after the next. Microsoft does not support this opt-in on Windows 11 and may block it: the values then change nothing. `Get-NvmeState` therefore requires `stornvme`, `nvmedisk.sys`, both SafeBoot entries, build 26100 and inactive BitLocker, and **[V]** reads the device service of the exact system disk instead of trusting a value.

## History engine

- A Windows 11 lab image already contained the machine-wide privacy value `TailoredExperiencesWithDiagnosticDataEnabled=0` and both `explorer.exe` connection limits (4 for HTTP 1.0, 2 for HTTP 1.1) before any optimization. These values alone cannot identify a previous installation. Keep them in D for explicit review only. The active per-user privacy setting is a separate address.

- The `::HISTPS` catalogue must not match a clean Windows or a setting that the current script enables. Removed on 2026-12-22: `RPSessionInterval=1`, which `Enable-ComputerRestore` itself writes (observed in the VM, 26100.9949; restoration of an older cleanup still accepts that row), `StoragePolicy\01=1`, present on a clean Windows, and `ssh-agent\Start=4`, whose target deleted the start type of the service. Removed on 2026-12-25: `StoragePolicy\04=1` and `StoragePolicy\08=1` (standard Windows 11 Storage Sense values whose absence falls back to enabled via `StorageUsage.dll!GetStoragePolicyDefaultValue`; kept in `$annulables`). `HiberbootEnabled=0` is skipped when `HibernateEnabled=0` because Fast Startup is a no-op without hibernation.
- Leftovers of the 423 published versions since 2025-12-13 were injected in a VM and compared with a new user (2026-12-23, 26100.9949). Facts behind the special rows:
  - `CacheIsPowerProtected=1` under the disk's device parameters makes Windows report the disk as power protected after a restart (`Get-StorageAdvancedProperty`), so a power cut can lose data. A disk with `UserWriteCacheSetting` is only listed as D: Device Manager writes both.
  - `PowerSettings\501a4d13-... ee12f906-...` (two GUIDs joined by a space, 2026-02-27 to 2026-03-22) stops `powercfg /q` halfway: 119 lines instead of 277. Deleting its value is not enough, the key itself must go.
  - Device power values: deleting them is not the inverse. The installed INF defines some (`input.inf` sets `EnhancedPowerManagementEnabled=1`), and they do not come back after a restart, so the engine reads the INF. `IdleInWorkingState` is the exception: the driver writes it again when the device restarts, so it is deleted.
  - Audit grey area (`ENUM\*`): `Get-Goal` leaves HID and USB buses alone and only rewrites other devices whose four tracked values are all zero (`d0/d0/d0/d0` or `d0/b00/d0/d0`, written by old optimizer versions) using `Get-InfTraces`. Stock VM observations show `SelectiveSuspendEnabled=1` on some devices whereas `input.inf` specifies `SelectiveSuspendEnabled=0`. Because the pre-legacy state was not captured, the INF remains the deterministic fallback for zeroed tuples only; non-zero devices are left untouched. Reconciling `SelectiveSuspendEnabled=1` (stock VM) against `input.inf=0` requires device-level hardware/driver evidence before changing the rule.
  - UAC: earlier versions also wrote `ConsentPromptBehaviorAdmin=0` and `PromptOnSecureDesktop=0`, and the reactivation forgot them. The slider's lowest position writes the same pair with `EnableLUA=1`; both are P, so they are reset once, and `Test-Own` skips them when `EnableLUA=0`.
  - Automatic pre-pass (`SUIVI_PROFIL pre`), profile recording (`SUIVI_PROFIL save`) and `Substring(2)` undo compatibility across `P -> R` reclassifications are specified in [docs/verification.md](verification.md#retired-settings-and-registry-evidence).
  - Adapter bindings: file sharing is re-enabled only when the four bindings an old version disabled are still all off.
  - `UserPreferencesMask=9012038010000000` is also Windows' own "best performance" preset: skipped when `DESACTIVER_ANIMATIONS=1`, `VisualFXSetting` is `2` or window animations are off.
  - Undo must work after a restart: the driver rewrites `IdleInWorkingState`, so `Same` ignores it when comparing a device state.
  - A P row counts as already cleaned only when it was applied, undone or failed after a write (`Essai`). An interrupted batch (`enCours` without `Essai`) is resumed. Machine-wide P rows are remembered across all accounts, `HKCU` rows per account.
  - A batch in which nothing was written is deleted. When an undo can restore nothing more, the user may archive it to reach the previous one.
  - Bindings are ignored when `ms_tcpip` is off too: Windows does that itself on an adapter given to a Hyper-V switch or a team. The firewall rule is ignored when `mpssvc` is disabled, and `SetTimerResolution.exe` stays while a process, Startup shortcut, Run value or task uses it.
  - `HKCU\...\Explorer\SessionInfo` exists only for an account with an open desktop; the full run uses it to warn when it was elevated with another account.
  - `RawMouseThrottleEnabled=0` stays in class `D` (diagnostic only) in `::HISTPS`: users with 1000+ Hz gaming mice legitimately configure it, so *Tout optimiser* must not delete it automatically.
- `ssh-agent`, ICMP redirects and source routing are not restored: the first is disabled on a stock Windows, the others are common hardening.

## PowerShell host

- `::PSHOST ` runs one persistent PowerShell 5.1 host per batch session over a pre-listening named pipe (`set /p`) with a 6-slot `RunspacePool` (5 worker slots plus the parent-PID watchdog, `InitialSessionState.CreateDefault()` + `ExecutionPolicy=Bypass`, without passing `$Host`) for parallel jobs: *Tout optimiser* (`HOSTS_DEF`, `MEM`, `TRIM`, `RESV`, `STR_FILE`, `NIC_CHAIN`, `TCP`, `RECALL`, `TIMER`) and the cleanup (`SERVICES`, `CLEANMGR`). DISM calls share the `$shared.Dism` semaphore. `TCP` starts early only when the runtimes are already installed, because a download must not run while the TCP stack changes. `NETSH_TCP` and `AIO_NIC_CHAIN` run in their own runspace, outside the pool, with a local scope: a shared worker kept stale adapter state between a Gaming and a Normal pass (2026-12-24). Pass worker scriptblocks as strings (`[scriptblock]::Create(...)`) so PowerShell 5.1 cmdlets stay bound to the worker runspace. Each action has one implementation. Without a pipe, or when it breaks, `:PS_REQUEST` runs the same payload once in a standalone `powershell.exe` (`WINOPT_PS_ONCE`): `ASYNC` then returns 1, and `AWAIT <job> <action>` runs that action instead. Only `REG_BLOCK` and `POWERCFG_ACDC` keep native lines as fallback, because the batch lines are their source. `AIO_NIC_CHAIN` keeps its own binding loop beside `NIC_BINDINGS`: change both. After an engine change, compare every scenario with `vmlab suite all`, then again with `--no-host`.
- `HISTPS` runs in its own runspace. `Start-Warm` first plays it read-only there (`$amorce`, 40 rows at a time) while the user reads the menu, so the final check of *Tout optimiser* and [V] find it compiled. Create its script block inside that runspace: a block created by the host stays bound to the host. Start the warm-up with a local scope, otherwise `$amorce` survives and the real check does nothing.
- `REG_BLOCK` replays the native lines of a `RBLK_n` region in one call. A line followed by `|| set` makes the block return 1 on refusal: the batch then runs the native lines and keeps its own error count. Group registry writes only from five lines on.
- `:SET_POWERCFG_ACDC` takes several quoted `"subgroup setting value"` triplets per call; `winopt-bench` reads them.
- `call` and `goto` scan the file from the current line to the end, then from the top: about 4 us per line, up to 35 ms per jump (VM, 2026-12-24). Keep the `::` payloads at the end of the file, `:PS_CALL` and its neighbours just before them, and a helper after its main callers. `:OPTIMISATIONS_SYSTEME` to `:APPLIQUER_PROFIL_SECURITE` must stay contiguous and in order, without helpers: the profile follow-up reads that zone.

## NVIDIA

- Limit the managed latency values to display class keys whose provider matches NVIDIA. The profiles never write the retired `MaxFrameLatency`; `::HISTPS` removes it.
- `GameDVR_FSEBehavior` is `0` since 2026-12-19, `2` before. Windows accepts 0 to 3 and defaults to 0 (`resourcepolicyserver.dll` 10.0.26100.9278, setting table). The change was not compared in a game. Only `d3d9.dll` consumes it, and only when `HonorUserFSEBehaviorMode` and `FSEBehaviorMode` are both nonzero; this script always wrote both as `0`, so `2` never acted. `dxgi.dll` (DirectX 11 and 12) does not query it.
- Gaming requests VRR in the existing DirectX profile. Windows applies it to eligible games on supported driver/display combinations.
- Use `Windows\Temp` when elevated user `TEMP` might be unmapped; environment-based PowerShell copies preserve exclamation marks.
- Use the bundled 2.4.0.29 DRS service for individual DWORD writes. `:PREPARER_NPI` stages both local copies and `curl --max-time 60` downloads to `.tmp` files and verifies `nvidiaProfileInspector.exe` via `Test-PeFile` section-bounds and exact SHA-256 (`NPI_VALIDATE`, update the hash when updating the bundled binary) before moving or loading it. Skip customized IDs. `Kaylers_profile.nip` keeps `Power management mode = Prefer maximum performance` (`274197361 = 1`, historical measurement lacked a required guard) and unlimited Shader Cache (`11306135`); on 2026-12-30, `Low Latency Mode = Ultra` (`390467`/`8102046`/`277041152`, historical display median alone cannot establish input latency), `Vertical Sync = Force Off` (`11041231`) and `Texture filtering - Quality = High Performance` (`13510289`) were retired. `::NPIPS` verifies `274197361 = 1` on apply and resets unchanged recorded values only for IDs still in `$targets` on restore. A failed receipt write after saving requires manual recovery. Never infer ownership of legacy overrides from the value alone.

## TCP

- `MinRto` belongs to `set supplemental`, not `set global`.
- Obsolete window-scaling heuristic `wsh` differs from supported `forcews`.
- `initialRTO` concerns SYN establishment, not established connections: every profile uses `1000/4`, the observed 25H2 client state, not a universal default (Microsoft's older reference lists 3000). Two retransmissions would abandon a slow server after about 7 s (1+2+4) for no gaming benefit.
- Stock congestion provider observed `cubic`. Gaming (`usage=0`) sets `bbr2` in `::TCPPS` (kept without an in-game A/B test on the author's decision, 2026-12-21); Normal keeps `cubic`.
- Keep global RSS enabled. Only select a base when no global or nonzero adapter base or earlier receipt exists, on one processor package with uniform logical/core counts and at most 64 logical processors. Skip USB masks and their presumed SMT siblings. Processor numbering is a heuristic, not a CPPC rank. Eco requires a receipt and keeps divergent state. The NetAdapterCx Balanced profile can ignore base overrides. Inspect actual indirection before drawing conclusions.
- Gaming+MaxPerf keeps `*InterruptModeration='1'` while setting `ITR`/`TxIntDelay`/`*InterruptModerationRate`/`InterruptModerationRate`/`RxIntDelay` to the lowest accepted value without setting or removing Realtek `InterruptModerationLevel` or `IntMitiInterval`; this avoids dropping moderation support on drivers that require it enabled. Eco avoids mutating stock `WakeOnPattern`, `SelectiveSuspend`, `PowerManagement` and checksums to prevent unnecessary Wi-Fi restarts.
- Preserve `PacketCoalescingFilter`. It targets selected broadcast and multicast traffic such as ARP and SSDP. The existing TCP RSC settings are separate.
- The network menu and *Tout optimiser* request `ecncapability=disabled` in both usage profiles and report command failure. This setting applies to TCP congestion signalling. The manual Energy menu does not change it.
- Normal+Eco laptops enable TCP pacing `always`; other Normal profiles keep `off`, applied by `:APPLIQUER_PACING_TCP` from network and energy paths. ECN stays disabled and congestion provider stays `cubic`. Local Wi-Fi paired tests (11 rounds): throughput median +4.5 %, 9/11 better; ping median -0.8 ms, 9/11 better; web TTFB mixed (7/11 better overall, but 2/5 better and +5.7 ms mean on the 5 clean-link confirmation rounds).
- The energy tool **[R]** -> `[P]` keeps the current usage (saved answer, else the detected advice) and changes only the power axis, so pacing never inherits a Gaming default on an office PC.
- `LanmanServer` `Size=1` is the client default; `FastSendDatagramThreshold=65536` equals the static default in `afd.sys` on build 26300.10253, already above the largest UDP datagram, so no profile writes it. `Tcp1323Opts` is translated by `tcpipreg.sys`: `1` becomes `2` and any other value becomes `0`, so the former `3` never meant what the old documentation says. No profile writes it.
- Leave QoS, NLA and TCP acknowledgement overrides alone. Only individual review can remove the historical DWORDs, including on disconnected interfaces. The catalogue covers both stacks for migration. It does not imply that each location is consumed. TCP acknowledgements cannot establish an effect on UDP.

## Input

- Normal+Eco laptops retain Windows pointer behavior; other historical profiles keep 1:1 motion.
- Every profile preserves both class-driver input queues including absence. `MouseClassServiceCallback` (`mouclass.sys`) copies events straight into a pending read; the queue only stores what no read is waiting for and drops the excess. A smaller queue (20, 32 and 64 were shipped before) cannot lower latency, it only loses events sooner. Preserve `Win8DpiScaling` and `LogPixels` in both usage profiles. A single observed DPI cannot establish the scaling configuration of every display.
- Observed stock (not portable defaults): acceleration `1/6/10`, `KeyboardDataQueueSize=100`, `MouseDataQueueSize` absent, absolute-pointer values `0`, `StickyKeys=510`, `ToggleKeys=62`, `FilterKeys` and HID overrides absent.
- `SET_DEVICE_MSI_PROFILE Audio` enables `MSISupported=1` on PCI HD Audio controllers (`PCI\*` with `Service=HDAudBus` or `Class=MEDIA` and an existing `MessageSignaledInterruptProperties` key) in Gaming, capturing the exact prior state in `msi_Audio_baseline.clixml` and restoring it in Normal.
- On non-VM Gaming desktops with one processor package, 4–64 logical CPUs and uniform counts, IRQ selection skips existing masks, avoids LP0 and prefers separate candidates for the mouse controller and PCI adapters without active multi-queue RSS. Do not change devices with existing placement or a prior receipt. Verify the applied mask before undo. Preserve unrelated registry entries and retain old receipts without verifiable ownership.
- `Write-GamingHealth` in `::HISTPS` runs read-only during `[V]` (`bilan`) and `[V]` -> `[D]` -> `[A]` (`audit`) without modifying `$bilan.Code` and gates hardware/IRQ checks on non-VM systems to avoid false positives in disposable VMs. It also checks for active `GameInputRawInputProxy.exe` (and its parent `XboxService.exe`) and recurring 7-day `Application Error` (Event ID 1000) crash-loops (`>= 10` occurrences of the top faulting executable).

## Energy

- No profile writes `CoalescingTimerInterval`. The kernel configuration table resolves it under `Control\Power` alone, in seconds, to group disk writes, and only `PopCheckResiliencyScenarios` starts that timer (deep idle): it never touches timer precision. The nine historical locations are reviewed individually.
- `SleepStudyDisabled` stays only under `Session Manager\Power`, the single path the kernel reads.
- `ASPMOptOut` is read by `pci.sys` from each device's hardware key. The sampled paths did not consult `Services\pci\Parameters`. The power plan already sets PCI Express link power management to off.
- NVIDIA `LOWLATENCY` and `Node3DLowLatency` are internal task and engine names in `nvlddmkm.sys`. The three `PowerMizer*` values are in no NVIDIA binary, and the driver's own INF deletes them (`nv_dch_delreg`). MSI Afterburner has an option that writes the three `PowerMizer*` values and `PerfLevelSrc=0x2222`, then reads `PerfLevelSrc` back: no profile writes or deletes them. The GTX 1070 stayed in P0 at 1987 MHz without them (gaming PC, driver 582.66, 2026-12-23), so `DisableDynamicPstate` alone holds the lock. `D3PCLatency` and `F1TransitionLatency` are latency tolerances of power components that this GTX 1070 does not register (DxgKrnl trace, 2026-12-23); `1` means 0.1 us, with no expected gain elsewhere. `RmDisableRegistryCaching` sets a bit no driver code was found to read. The three are cleaned.
- `MinimumDpcRate` is a floor: `KiInsertQueueDpc` interrupts at once for a low-importance DPC while the DPC rate is below it. Lowering it from the default `3` to `1` delays those DPCs more often. `DisableTsx` only acts on processors with Intel TSX control (`KeFeatureBits2` bit 15); no AMD Ryzen has it. No profile writes either.
- `GPU Priority` and `SFIO Priority` have no reader: Microsoft documents both as unused, no Windows binary contains them, and a VM trace with a positive control saw no read while CPU, I/O and GPU priority stayed unchanged for 0 to 31 and Idle to High. `Scheduling Category` and `Priority` do act, after an MMCSS driver restart. The history cleaner leaves `SFIO Priority` as found (requester decision, 2026-12-25).
- Preserve OEM/custom plans, global hibernation/fast-start preferences and driver-owned WDF values.
- Eco captures existing non-Balanced Windows power mode overlays (AC/DC) once under `HKLM\SOFTWARE\WindowsOptimizer\PowerOverlay` before clearing them to Balanced via the documented powrprof APIs (`const GUID *` pointer) and registry values (`[V]` reports the saved state and `[V]` -> `[D]` -> `[D]` restores them with readback verification); it also sets Wi-Fi power saving AC=0/DC=2 explicitly, then reactivates `SCHEME_CURRENT` so the value-index writes apply. Power-mode API failures set the energy section result instead of reporting `[FAIT]`. In *Tout optimiser*, `AIO_NIC_CHAIN` is awaited before `:RESTAURER_ECONOMIES_ENERGIE` so `powercfg /setactive` never races with an adapter restart, and `AIO_NIC_CHAIN` enumerates live adapters after `::NICPS` completes.
- MaxPerf pins the minimum processor state to 100 % on AC and DC. Eco resets `SCHEDPOLICY` to `5` on the Balanced plan except for Gaming usage. Gaming keeps `SCHEDPOLICY` `2` on AC and DC; only Gaming+Eco on a laptop keeps `5` on DC. MaxPerf rewrites it so the manual energy path matches. Eco restores the captured Defender scan settings, then drops the capture so the next MaxPerf run captures afresh.
- `PowerRestoreDefaultPowerSchemes` deletes all plans.
- Ultimate Performance `e9a42b02` was hidden/nonactivatable on 25H2 until duplicated to a fixed GUID; keep reuse idempotent.
- MaxPerf writes `PERFEPP`/`PERFEPP1` `0`, `PERFBOOSTMODE` `2` and `IDLEDISABLE` `0` on AC and DC. EPP only acts with CPPC v2 and autonomous mode enabled; Aggressive boost differs from Enabled only without autonomous mode.
- USB power plan changes use one final activation. On non-VM Gaming desktops in MaxPerf, capture the three Device Parameters DWORDs per HID device before writing. Leave HID WMI power state untouched. Both recovery paths keep the receipt on missing devices, incomplete captures, divergent values or failed readback. Legacy WMI state was not captured and cannot be inferred.
- Leave PCI USB controller `Device Parameters` D3cold settings and any prior CLIXML capture untouched. The retired override could write before saving the baseline and discard it after a failed restore.
- Leave NVMe NOPPME to the plan and driver. The standardized feature controls whether a drive may exceed the current non-operational power budget for background work. The NVMe latency-tolerance settings remain separate.
- Every profile writes `DisablePagingExecutive=1` above 8 GiB of RAM; detected capacities through 8 GiB use `0`. On Windows 11 (VM, 2026-12-20) `1` took the pageable kernel and driver counters (`SystemCodeTotalBytes`, `SystemDriverTotalBytes`) to 0 after a reboot. This proves that the value is read, not a gaming gain.
- Keep hardcoded `SUB_PROCESSOR` where localized aliases fail; optional GPU driver keys may be absent without error.
- Thread Director `Attributes` controls visibility, not scheduling (`2` visible, stock `1`); Eco hides it.
- `SCHEDPOLICY` affects hybrid CPUs only; do not confuse Core Parking GUIDs ending `583` (E/class 0) and `584` (P/class 1), or Energy Saver `de830923...` with PCIe ASPM `ee12f906...` in its PCI Express subgroup.
- Observed stock (not universally inferred): `VetoPolicy=0`, `Attributes=1` for Thread Director/P/E parking and `2` for PCIe visibility.

## Timers/storage calls

- Keep the `SetProcessInformation` opt-out (`PROCESS_POWER_THROTTLING_IGNORE_TIMER_RESOLUTION`) in the calibration: right after sign-in, Windows 11 ignores timer requests from a hidden process, so every measurement returned `ERROR` (VM, 2026-12-26: 3 failures out of 3 without it, 4 successes out of 4 with it).
- `TIMER_PREP` loads and compiles the calibration ahead, in its own process, which then waits for `TIMER_CAL`; `:CALIBRATE_TIMER_DIRECT` is the fallback. Keep it out of the persistent host: parallel jobs and garbage collection there would delay the measured sleeps.
- Measure and launch immediately in Performance Max, including *Tout optimiser*. Use one Startup shortcut. Schedule another measurement at sign-in after changes requiring a restart, background jobs or an inconclusive run. Only a confirmed result may replace `timer_resolution.txt` and set a direct shortcut. Keep using the last verified measurement on a technical error, report a launch failure if none exists, and never pass a status code or a preset to SetTimerResolution. Eco removes the state and shortcut.
- Scan the available grid from the hardware floor (at least 0.500 ms) through 0.550 ms every 0.001 ms, in random order, 10 sleeps per value. Check the granted resolution before and after each block (tolerance 0.0005 ms). Pool late-wake rates monotonically with PAVA. Locate the first point within `max(5 percentage points, 2 * SE)` of the plateau from 0.535 ms. Remeasure its neighbors, the 0.008 ms margin and the plateau anchors in 3 shuffled rounds of 20 sleeps, recompute the edge, then check the candidate on 64 fresh sleeps. A hardware floor at or above 0.550 ms gets its own 50-sleep test.
- With a noisy plateau (>40% late), a target reaching the ceiling, or failed confirmation, request the finalist with the lowest average excess wait capped at 1 ms per observation (`RETRY`). A competing request limits the available grid or leaves just the observed grant to verify (`LOCKED`). At sign-in retry a locked measurement once after 10 s and report remaining blockers. Neither provisional result becomes a direct shortcut. The independent `winopt-bench` sweep is a diagnostic and does not issue provisional settings.
- On the reference PC (Ryzen 5 5600X, 2026-12-22 / 2026-12-24 / 2026-12-25) late wakes go from 60 % at `0.503 ms` to 3 % at `0.505 ms` and ~1 % at `0.513 ms` idle (~16–19 % in Fortnite, cliff shifted to ~`0.511 ms`); live idle PR #89 calibration landed at `0.512 ms` (`0.024 ms` mean, `0.001 ms` stdev, untested in game). Keep the rule relative: the background rate varies between sessions. Predicting that curve from wake phases measured at one resolution overestimated late wakes 3 to 5 times.
- With `GlobalTimerResolutionRequests=1` the finest request wins for every process. A game that requests 0.5 ms (seen from `sl.interposer.dll`) overrides SetTimerResolution while it runs. BCD configuration cannot prove that a reboot occurred. Never recreate the shared RunOnce key.

- Do not activate the disabled 80-byte `TimerCoalescing` override: boot crash `0x1E`/Recovery `0xC0000001` was attributed to the Windows initialization path, with no reliable registry workaround; let Windows manage it.
- MaxPerf Dynamic Tick tuning is experimental/hardware dependent; Eco removes it and restores legacy-disabled HPET.
- Create timer destination before transfer; hidden `Start-Process` kept `SetTimerResolution` alive where batch `start` did not.
- Never pipe a batch helper to PowerShell `Out-Null`: `cmd` treats it as an unknown program and may terminate the remaining script.
- `New-ItemProperty -Name` takes one string in PS 5.1; loop over names.
- `:FOR_STORAGE_CLASS` only removes `EnableHIPM`, `EnableDIPM`, `EnableHDDParking` and `IoLatencyCap` left by earlier versions.
- Leave the Primary NVMe idle timeout to the plan: Microsoft does not document `0`, and Ultimate Performance already has a 0 ms latency tolerance on AC (VM, build 26300), which rules out idle states. MaxPerf writes that tolerance (primary and secondary) to `0` on AC and DC, because the plan keeps 50 ms on DC.

## Security

- Internal Force PerfMax wins; Gaming keeps VBS/HVCI, Normal restores snapshot or the observed 25H2 fallback. In Normal fallback (`RBLK_31`, when no baseline exists), existing HVCI `Enabled`, `WasEnabledBy` and BCD `hypervisorlaunchtype` are preserved rather than deleted; only Gaming and Performance Max delete `hypervisorlaunchtype` (after capturing the baseline). Converge every managed option across previous profiles.
- Microsoft “Configure added LSA protection” maps `RunAsPPL=1` to UEFI lock and `2` to protection without lock (new Windows 11 22H2+ installations default).
- Registry/policy cannot remove an existing UEFI variable; recovery needs Microsoft's `LsaPplConfig.efi`.
- Keep `RunAsPPL=2`; captured `RunAsPPLBoot` may be `2`, fallback leaves it absent.
- No profile switches CFG or SEHOP off: the Gaming and Performance Max security modes return both to the Windows default. `KernelSEHOPEnabled` is absent from `ntoskrnl.exe` 26300.10253, and SEHOP only concerns 32-bit programs. `FeatureSettingsOverride=33554435` adds bit 25 (Intel GDS microcode) to the documented `3`; on AMD the kernel only reports that bit, so one value serves both vendors.
- Restore only CFG/SEHOP choices without resetting unrelated mitigations; HVCI may keep the vulnerable-driver blocklist active.
- Defender reactivation must mirror direct `Start=4` writes even when SCM rejects a loaded-driver change; report effective state on both paths.
- The `hosts` block makes Defender flag the file (`SettingsModifier:Win32/PossibleHostsFileHijack`); Microsoft documents a Defender exclusion for a deliberately modified `hosts` file.
- Do not exclude hosts automatically. Remove an existing exact-path exclusion only with explicit confirmation.
- Telemetry block reversibility: `[R] -> [H] -> [C]` (`:RECUPERATION_HOSTS_BLOCK` -> `HOSTS_UNBLOCK` in `::PSHOST`) removes only the `# Telemetry Block Start` / `# Telemetry Block End` block via `$sbHosts` with `$unblock = $true`. It reuses Latin-1 (`28591`), pre-write backup under `Hosts\hosts_<guid>.bak`, staged replacement with a backup of the displaced file, `IsReadOnly`/attribute preservation, and `ipconfig /flushdns`. User entries (including standalone `0.0.0.0` lines outside markers) and unclosed `# Telemetry Block Start` lines without a matching End marker are never deleted; an absent block returns `3` with no backup or write. Re-enabling Copilot uses the same backup and removal path for its own historical markers. Match markers on entire lines only. Refuse writes for nested, mismatched or unpaired markers. Wait for the background telemetry edit before touching Copilot markers. Preserve standalone entries even when applying telemetry blocking again.

## AI

- Use official Notepad `DisableAIFeatures` registry value (ADMX policy `DisableAIFeaturesInNotepad`); legacy Copilot policy does not block the modern app.
- Anchor registry readback patterns so `0x1` does not match `0x10`/`0x18`; preserve native stderr and do not blame an unproved component.
- Recall `AllowRecallEnablement=0` and `DisableAIDataAnalysis=1` delete saved snapshots: every invoking screen must disclose deletion.
- Optional DISM component removal/reboot status must not invalidate successful primary policy application.
- Do not broaden changes to voice, typing or general permissions.
- Edge/Chrome `GenAILocalFoundationalModelSettings=1` stops the on-device model download and Chrome deletes an existing model; re-enabling only removes the policy, so the browser may download it again.

## Removal

- `timeout` fails with redirected stdin; use the existing `ping` delay.
- `rd` needs `for /d` enumeration for wildcards.
- Any OneDrive User Shell Folders reference protects the whole folder: KFM may place Desktop/Documents/Pictures there, including cloud-only files.
- Uninstaller exit codes do not prove deletion; stop Explorer before deleting locked icon caches and restart it.
- Edge system/provisioned package state must be verified; Edge Update policies are mainly guaranteed on domain-joined devices.
- Remove provisioned apps before installed packages, use exact package identities, and decide success from final state rather than intermediate errors (legacy Win10 column/package behavior is not a support promise).

## Cleaning

- Keep `WINOPT_PS_DIR` under `%ProgramData%\WindowsOptimizer\tmp` (falling back to `%TEMP%` and `%SystemRoot%\Temp`) so `cleanmgr`'s `Temporary Files` sweep cannot delete the session IPC directory or `out.txt` before final free-space calculation. `CLEAN_AIO` protects the running batch, its parent directories and the active `$workDir`, while pruning orphaned `winopt_ps_*` directories older than `$limit` across `%ProgramData%\WindowsOptimizer\tmp`, `%TEMP%` and `%SystemRoot%\Temp`.

- After stopping Explorer, call `:RELANCER_EXPLORATEUR`: Windows usually restarts it alone, and a second `start explorer.exe` opens a folder window (VM capture, 2026-12-26).
- `CLEAN_LIGHT` runs unattended inside *Tout optimiser*, so it only deletes what nobody can miss: temporary files created and written before both the last boot and yesterday (no running program can own them), crash reports older than 30 days and the Delivery Optimization cache. It skips reparse points and never calls `:NETTOYAGE_AVANCE_WINDOWS`, which would delete `Windows.old` when `SKIP_PAUSE=1`.
- Keep account snapshots even when Windows omits their sequence from a successful listing. Verify the XML in the destination directory and publish without replacement. Code 4 means the Windows point exists but its account snapshot could not be saved. Check the SID, record structure and (for new files) point creation time before offering account recovery. Recheck the selected sequence, time and availability before invoking Windows. Older snapshots still supply account settings but cannot prove a successful BCD read, so leave BCD alone for those files.
- `AIO_POINT` reuses a restore point of this script younger than 24 hours; `POINT_RESTAURER` only accepts points named `WindowsOptimizer_` or `Optimizations_` (older versions). *Tout optimiser* creates it before `SELECT_TARGET_POWER_SCHEME`: a point taken later restored the already changed power plan (VM, 2026-12-26). Windows restores neither the user hive (`HKCU`) nor the BCD (same VM, exports compared before, after and restored). `$sbCompte` therefore saves, to `Backups\Retour-<sequence>.xml` just before the point, five BCD values and every exact `HKCU` path/name pair the batch names (absent values are recorded as absent). `POINT_RESTAURER` puts back only those pairs, only where they differ and for the same account: values of other programs, even in the same key, must survive. The OneDrive keys that the batch deletes whole come back only if they are still missing. Settings the batch owns return to their saved value even if the user changed them later, as the screen announces. Write path and name of any new `HKCU` setting literally on the same line (a `for %%V in (...)` list is followed); add pairs built at run time to the list in `$sbCompte`.
- `RETIRER_APPLIS` removes, for the current user only, the apps in `$extras`. Never add Clipchamp, Get Help, Quick Assist, Office Hub, Family or Maps: people use them without knowing their name.
- Preserve Diagnosis/WER roots and ACLs, Windows Update `DataStore`/`ReportingEvents.log`, active System/Application/Security event logs, recovery `$SysReset`/`$Windows.~BT`/`$Windows.~WS`, ESD/user recovery data, performance caches and Recall snapshots.
- Old Windows installation deletion requires confirmation.
- Do not stop `cryptsvc` unnecessarily; `net stop /y` avoids hidden dependency prompts.
- The cleanup runs `cleanmgr` in the background from the *Windows.old* answer on, beside deletions that do not touch its folders, and waits for it before the icon cache and DISM.
- `cleanmgr /sagerun` covers all disks and ignores `/d`; select an unused `StateFlags` id in `0..65535`, never overwrite a user's profile or force a fixed fallback, and skip if no free candidate.
- `cleanmgr` can miss its own end-of-work message: every thread waits, no CPU, until something reaches its window (users report that moving the mouse is enough). Observed in 4 of 72 cleanup runs (Windows 11 VM, 2026-12-24), each lost the full 120 s limit. The wait loop therefore posts `WM_NULL` to its threads every second: 7 stalls of 7 ended within 0.4 s, then 0 stall in 150 runs, against 8 in 283 without it. Keep both the wake-up and the 120 s limit.
- Keep worker logs outside the shared console and strip ANSI from text logs.

## Backup/restore

- Retain the five newest batch copies.
- `Tout optimiser` adds the `runas` verbs in section 1, then may apply the Windows defaults in the same run: restore the verbs only outside `AIO_MODE=1` (**[R]** -> `[K]` -> `[A]`).
- Capture both `runas` verbs before changing ownership; require complete native exports plus atomic hash-bound receipts.
- Preserve unverifiable legacy/partial captures and refuse writes.
- Verify hashes/scope before import, retain captures on refusal/readback mismatch, mark restoration before resumable cleanup and remove the receipt last.
- `reg import` may announce success on stderr; inspect its native code.

## File handling

- Preserve `WINOPT_SELF_BACKUP_SOURCE` set with delayed expansion off, including `!` in paths and exit text.
- Keep `EnableExtensions` until `exit /b` closes `SETLOCAL`; balance `pushd`/`popd` on every path, including `pushd` failure.
- Hosts Latin-1 (`28591`) is byte-preserving; ASCII would corrupt bytes above 127.
- Ownership removal needs `takeown` AND `icacls` DACL grants; locale determines `/d y` or `o`, and `*S-1-5-32-544` resolves administrators across languages.

## Runtimes

- VC14 `Installed=1` can survive uninstall with Visual Studio C++ present (StackOverflow #67493523); require the main DLL too. Minimum `14.40` supports VS17.10+ `std::mutex` changes.
- Use the correct x86/x64 registry views; no x64 package on 32-bit Windows.
- `curl >=7.66` supports parallel missing-package downloads with individual fallback; one signature validation returns reject bits `1=x86`/`2=x64`, unusable results reject both.
- Keep installer logs outside cleaned download directories.
- DirectX detection covers all June 2010 DLLs in each architecture, not one per family; `d3dcompiler_47`, `xaudio2_8/9`, `xinput1_4` belong to Windows.
- `curl`/BITS/PowerShell remain ordered download fallbacks.

## External tools

- Download to an admin-only named `ProgramData` subdirectory to prevent same-user substitution before execution.
- MAS/WinUtil lack Authenticode signatures; the URL allowlist is the trust boundary, and signature checking only rejects an invalid certificate. Never overstate that protection.

## Valorant

- Refuse writes while the game can save settings; never force termination.
- Preserve here-string settings, first backup, encoding detection, read-only attribute and write verification; the separate template is not an extraction source.

## Sources

- [MMAgent options](https://learn.microsoft.com/en-us/powershell/module/mmagent/enable-mmagent) and [device-specific registry keys](https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/wdm/nf-wdm-ioopendeviceregistrykey). The API describes the controls, not an optimal RAM threshold or device policy.

- [Microsoft’s native NVMe announcement for Windows Server 2025](https://techcommunity.microsoft.com/blog/WindowsServerNewsandBestPractices/announcing-native-nvme-in-windows-server-2025-ushering-in-a-new-era-of-storage-p/4477353) and [community notes on client build compatibility](https://github.com/SysAdminDoc/win11-nvme-driver-patcher#windows-version-compatibility). Microsoft documents the opt-in for Server only.

- [Edge NetworkPredictionOptions](https://learn.microsoft.com/en-us/deployedge/microsoft-edge-policies/networkpredictionoptions) (2026-12-26). A mandatory policy overrides the user setting. Old versions also wrote it, and the other background and Edge suggestion policies, as mandatory values: the historical catalogue removes them once, with an undo, unless the preferences receipt shows that the user chose them (`Test-Own`). On 2026-12-26 a VM seeded with 259 historical values ended *Tout optimiser* with only the values this version writes, those of class `D` and those kept on purpose (display scale, Storage Sense defaults, boot trace). An extension can independently [disable prefetching](https://github.com/gorhill/uBlock/wiki/Dashboard%3A-Settings).

- [BCDEdit /deletevalue](https://learn.microsoft.com/en-us/windows-hardware/drivers/devtest/bcdedit--deletevalue) (2026-12-21). Removing a boot option can involve BitLocker or Secure Boot. The historical diagnostic leaves boot entries intact.

- `cleanmgr` waiting until the mouse moves: [Microsoft Q&A](https://learn.microsoft.com/en-us/answers/questions/2197296/disk-cleanup-(cleanmgr)-wont-close-at-end-until-th) and [Ten Forums](https://www.tenforums.com/threads/cleanmgr-sagerun-in-batch-scripts.197231/) (2026-12-24). Neither names a cause; the wake-up was proven in the VM.

Audit of PR #55 (consulted 2026-12-19):

- [Microsoft RSS processor reservation](https://learn.microsoft.com/en-us/windows-hardware/drivers/network/reserving-processors-for-applications), [RSS driver profiles](https://learn.microsoft.com/en-us/windows-hardware/drivers/network/standardized-inf-keywords-for-rss) and [RTL8125 discussion on Blur Busters](https://forums.blurbusters.com/viewtopic.php?p=107012). The community example is tied to a specific adapter and queue configuration.
- [PacketCoalescingFilter](https://learn.microsoft.com/en-us/powershell/module/nettcpip/set-netoffloadglobalsetting#-packetcoalescingfilter), [netsh TCP](https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/netsh-interface) and [RFC 3168](https://www.rfc-editor.org/rfc/rfc3168.html).
- [NVM Express 2.3, §5.2.26.1.10](https://nvmexpress.org/wp-content/uploads/NVM-Express-Base-Specification-Revision-2.3-2025.08.01-Ratified.pdf#page=435), [StorNVMe power management](https://learn.microsoft.com/en-us/windows-hardware/design/component-guidelines/power-management-for-storage-hardware-devices-nvme) and [ArchWiki notes on controller support and background work](https://wiki.archlinux.org/title/Solid_state_drive/NVMe#Non-Operational_Power_State_Permissive_Mode).
- [Microsoft per-monitor DPI](https://learn.microsoft.com/en-us/windows/win32/api/winuser/nf-winuser-getdpiforwindow) and [DirectX graphics settings](https://devblogs.microsoft.com/directx/navigating-the-redesigned-graphics-settings-page/).
- [NVIDIA latency guide](https://www.nvidia.com/en-gb/geforce/guides/system-latency-optimization-guide/) and [Inspector settings](https://github.com/Leguama/Nvidia-Profile-Inspector-XML-file/blob/main/CustomSettingNames.xml) (2026-12-20). Base Profile Ultra was observed with DWORD 0x0005F543=2, 0x007BA09E=1 and 0x10835000=1. Readback establishes the global settings only. Reflex can override driver latency control.

Consulted 2026-10-16 and compared with settings; Windows tests establish paths/storage, not RAM/FPS gains or universal policy support.

- [Windows diagnostics levels/editions](https://learn.microsoft.com/en-us/windows/client-management/mdm/policy-csp-system#allowtelemetry), [connections/personalization](https://learn.microsoft.com/en-us/windows/privacy/manage-connections-from-windows-operating-system-components-to-microsoft-services).
- [Widgets](https://learn.microsoft.com/en-us/windows/client-management/mdm/policy-csp-newsandinterests), [modern Copilot and legacy policy limits](https://learn.microsoft.com/en-us/windows/client-management/manage-windows-copilot).
- Edge [diagnostics](https://learn.microsoft.com/en-us/deployedge/microsoft-edge-policies/diagnosticdata), [personalization](https://learn.microsoft.com/en-us/deployedge/microsoft-edge-policies/personalizationreportingenabled), [background](https://learn.microsoft.com/en-us/deployedge/microsoft-edge-policies/backgroundmodeenabled); [Chrome BackgroundModeEnabled](https://chromeenterprise.google/policies/background-mode-enabled/).
- Edge and Chrome AI policies (consulted 2026-12-14): Edge [EdgeHistoryAISearchEnabled](https://learn.microsoft.com/en-us/deployedge/microsoft-edge-browser-policies/edgehistoryaisearchenabled), [ComposeInlineEnabled](https://learn.microsoft.com/en-us/deployedge/microsoft-edge-browser-policies/composeinlineenabled), [NewTabPageBingChatEnabled](https://learn.microsoft.com/en-us/deployedge/microsoft-edge-browser-policies/newtabpagebingchatenabled), [BuiltInAIAPIsEnabled](https://learn.microsoft.com/en-us/deployedge/microsoft-edge-browser-policies/builtinaiapisenabled), [AIGenThemesEnabled](https://learn.microsoft.com/en-us/deployedge/microsoft-edge-browser-policies/aigenthemesenabled), [ShareBrowsingHistoryWithCopilotSearchAllowed](https://learn.microsoft.com/en-us/deployedge/microsoft-edge-browser-policies/sharebrowsinghistorywithcopilotsearchallowed), [GenAILocalFoundationalModelSettings](https://learn.microsoft.com/en-us/deployedge/microsoft-edge-browser-policies/genailocalfoundationalmodelsettings); Chrome [GenerativeAI policy definitions](https://github.com/chromium/chromium/tree/main/components/policy/resources/templates/policy_definitions/GenerativeAI). Edge `CopilotCDPPageContext` is obsolete after 132; Chrome `GenAiDefaultSettings` is cloud-only and `HistorySearchSettings`/`AutofillPredictionSettings` are deprecated in M157, so none is written.
- Privacy group additions (consulted 2026-12-14): [Start HideRecommendedPersonalizedSites](https://learn.microsoft.com/en-us/windows/client-management/mdm/policy-csp-start#hiderecommendedpersonalizedsites) (Pro, Enterprise, Education), Edge [ShowRecommendationsEnabled](https://learn.microsoft.com/en-us/deployedge/microsoft-edge-browser-policies/showrecommendationsenabled), [SpotlightExperiencesAndRecommendationsEnabled](https://learn.microsoft.com/en-us/deployedge/microsoft-edge-browser-policies/spotlightexperiencesandrecommendationsenabled), [DefaultBrowserSettingsCampaignEnabled](https://learn.microsoft.com/en-us/deployedge/microsoft-edge-browser-policies/defaultbrowsersettingscampaignenabled), [ShowAcrobatSubscriptionButton](https://learn.microsoft.com/en-us/deployedge/microsoft-edge-browser-policies/showacrobatsubscriptionbutton). `EdgeShoppingAssistantEnabled`, `ShowMicrosoftRewards` and `NewTabPageContentEnabled` are now preserved rather than written; deprecated `WalletDonationEnabled` is not written.
- Recall deletion obligations: [manage-recall](https://learn.microsoft.com/windows/client-management/manage-recall), [policy-csp-windowsai](https://learn.microsoft.com/windows/client-management/mdm/policy-csp-windowsai).
- Additional code-comment references retained: Microsoft “Configure added LSA protection”; Microsoft powercfg “energy-saver-settings”; Intel EEE wake-latency guidance; Microsoft “Hosts file is detected as malware in Windows Defender” (https://support.microsoft.com/en-us/topic/hosts-file-is-detected-as-malware-in-windows-defender-4320fa8b-0d54-1129-db85-61f095144521); [StackOverflow #67493523](https://stackoverflow.com/questions/67493523). These transferred references were not revalidated in this comment-only change.
- [New-Item](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.management/new-item?view=powershell-5.1) (consulted 2026-12-19): with `-Force`, an existing registry key is overwritten with an empty one. [NVMe power management](https://learn.microsoft.com/en-us/windows-hardware/design/component-guidelines/power-management-for-storage-hardware-devices-nvme) (consulted 2026-12-19): idle timeout, latency tolerance and per-scheme defaults.
- Community cross-checks: [Win11Debloat](https://github.com/Raphire/Win11Debloat), [WinUtil](https://github.com/ChrisTitusTech/winutil). Their lists establish neither necessity nor performance gains.
- [PowerSetUserConfiguredACPowerMode](https://learn.microsoft.com/en-us/windows/win32/api/powrprof/nf-powrprof-powersetuserconfiguredacpowermode) and [PowerSetUserConfiguredDCPowerMode](https://learn.microsoft.com/en-us/windows/win32/api/powrprof/nf-powrprof-powersetuserconfigureddcpowermode) (consulted 2026-12-17): Balanced is GUID_POWER_MODE_NONE 00000000-0000-0000-0000-000000000000; power modes were previously called overlays. Both APIs take a `const GUID *` pointer; value-index writes need [powercfg /setactive](https://learn.microsoft.com/en-us/windows-server/administration/performance-tuning/hardware/power/power-performance-tuning) to apply (consulted 2026-12-17).
- [TCP ACK registry entry](https://learn.microsoft.com/en-us/troubleshoot/windows-server/networking/registry-entry-control-tcp-acknowledgment-behavior) (consulted 2026-12-17): `TcpAckFrequency` is documented under `Tcpip\Parameters\Interfaces\<GUID>` only.
- [PerfEnergyPreference](https://learn.microsoft.com/en-us/windows-hardware/customize/power-settings/options-for-perf-state-engine-perfenergypreference) and [PerfBoostMode](https://learn.microsoft.com/en-us/windows-hardware/customize/power-settings/options-for-perf-state-engine-perfboostmode) (consulted 2026-12-19): ranges, meaning and applicability.
- [netsh interface tcp](https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/netsh-interface) (consulted 2026-12-17): `pacingprofile=off|initialwindow|slowstart|always|default` and `ecncapability` values.
