# v6.2 launch policy (supersedes older launch notes below)

Default Prepare & Play performs explicit preparation once per launcher session and then uses upstream Play. The launch menu offers Play (upstream compatibility), which directly invokes the engine without an extra probe or preparation child; use this for diagnosis or an already prepared cache. No persistent readiness is claimed. System runtime repair remains available. Windows minimization waits for a visible engine-owned root window; this is not proof of rendering. Keep saves and caches intact. Older release notes below describe historical behavior.

# GINGR v6.3.0 — Runtime Performance — Source Candidate
**By GingrSnaps | Powered by VODKA / LARP**

GINGR is an independent Windows compatibility launcher. It requires your own lawfully obtained compatible game files. This source candidate is not a compiled release.

## Quick start: choose your download
- **Installer:** download `GINGR-Setup.exe` (or versioned setup) from [Releases](https://github.com/gingrsnaps/GINGR/releases) when available. Open it, follow prompts and launch GINGR. No compiler needed.
- **Portable:** extract the entire portable ZIP and open GINGR.exe. Keep all accompanying files.
- **Source:** extract the entire source ZIP, open the root GINGR folder and double-click BUILD-GINGR.cmd. Press Enter to build and open the installer. Approve required dependency installation. No EXE exists until compilation succeeds.

## Building from source
Close running GINGR and game processes first. Use an SSD with ample free space (30 GiB or more is a planning estimate, not a guarantee). Internet is required for missing dependencies. The menu defaults to option 2 (Performance-ready, Optimized compiler); option 1 also uses Optimized, option 6 selects Maximum, option 3 builds Optimized without installing, option 4 is Fast testing, option 5 repackages a matching clean Optimized build. Option 0 exits. Advanced options retain native output; the default filters routine messages while retaining native output in the diagnostic session.

The progress bar represents estimated stage milestones, not elapsed-time percentage. During Cargo compilation, diagnostics sample approximately every three seconds; Simple console prints approximately every 15 seconds and Advanced prints every sample with reported task counts, current target, elapsed time, CPU activity and time since output. The overall percentage is a bounded task-weighted estimate, not a time prediction; it may remain unchanged during final linking. CPU core-equivalents measure sampled CPU seconds per wall-clock second, not GPU use. RAM is summed process working set and can double-count shared pages. 105/106 and 489/490 are Cargo task counts. Final LLVM optimization or linking can be expensive. Check Task Manager for increasing CPU time in rustc or link before cancelling. A dead-code warning alone does not mean compilation failed. Only verified root publication counts as completion.

Performance-ready uses opt-level 3, no cross-crate LTO and sixteen codegen units for the engine. Maximum uses Fat LTO and one unit; Fast uses no LTO and thirty-two units. The launcher independently uses no LTO, sixteen units and optimization level 2. Runtime performance differences have not been benchmarked. The manager selects a conservative job count from available RAM and logical CPU count, unless CARGO_BUILD_JOBS is set. GPU acceleration is not applicable to ordinary Rust compilation.

The default shared Cargo target is `%LOCALAPPDATA%\GINGR\BuildCache\v2-target`; keep it for reuse. Cargo decides which artifacts are reusable. Changing checkout paths, compiler versions or profiles can trigger rebuilds. Shader replacement outputs remain in the source target folder. Do not delete gameplay caches to accelerate compilation.

After successful publication the root contains GINGR.exe, GINGR-Setup.exe, GINGR-Portable.zip and supporting runtime files. Share the installer or entire portable ZIP, not the standalone launcher. Keep your previous working installer.

## First launch
1. Select your own `game_scarlett_master.exe`.
2. Verify the required DirectX Agility SDK under System. Optional upscalers are needed only for selected features.
3. Select a graphics preference on Play. Expand Advanced graphics for individual controls, or use Settings for additional controls.
4. Click Prepare & Play. Initial shader preparation may take considerable time. Mandatory preparation remains enabled.
5. F9 cycles performance metrics; F10 opens supported in-game settings.

## Hardware and graphics
Windows x64 and the upstream x86-64-v3 CPU baseline and DirectX 12 capabilities are required. The main testing target is compatible mid-range hardware with 6–12 GB VRAM and 16–32 GB RAM; this is not a guarantee of support. AMD, Intel and older GPUs require compatibility testing. See UPSTREAM-README.md for engine requirements.

| Mode | Purpose |
|---|---|
| Low-Spec | Reduce memory and world complexity |
| Maximum FPS | Prioritize native rendering speed |
| Balanced | Mainstream starting point |
| High Quality | Preserve more visual detail |
| Maximum Quality | Higher-end hardware |
| Maximum Stability | Conservative resource pressure |

Start with Balanced on a compatible mid-range PC, 1080p, Series S, supported quality upscaling and frame generation off. Reduce texture detail if VRAM is constrained, world density if CPU-limited, and internal resolution if GPU-limited. Low-Spec and 720p are options for limited hardware. Keep Windows pagefile system-managed. FPS caps are targets, not guarantees. Existing upstream CPU scheduling and GPU memory management are retained; no new adaptive runtime resource manager is implemented.

## Troubleshooting and recovery
- No EXE: check whether Cargo is still running, then inspect the latest build summary and native output. Do not clear caches or delete a working installation.
- DirectX 0x887E0003: verify or repair Agility SDK in System; the error is not proof that the GPU is unsupported. The installed `vodka.exe probe-graphics` command can test device creation without loading the game.
- Graphics corruption: close game and preparation, then Settings > Folders > Reset graphics cache. Generated shaders, images and DirectStorage caches are moved to backup. Original game files and saves are not reset. Repreparation may be necessary. See TROUBLESHOOTING.md for recovery.
- Settings errors: review the displayed message, check folder access, and retry. Do not delete saves.
- Updating: close GINGR, retain a backup of your saves and previous installer. Root publication attempts rollback on failure; full installer rollback is not implemented.

## Diagnostics
After completion or a handled failure, the root `GINGR-Build-Diagnostics.zip` contains the timestamped session: transcript, filtered-mode native output, separate engine/launcher stdout and stderr logs, live-progress.csv, compiler process CPU seconds and memory samples, hardware, toolchain, stage timings, current-session Cargo HTML reports when available, error and summary files. A forcibly closed console may leave only the session in build-logs. Review all logs for private paths before sharing. No automatic upload. Gameplay: Logs > Copy diagnostics or Open Logs Folder. Attach relevant logs, hardware, driver and reproduction steps to [Issues](https://github.com/gingrsnaps/GINGR/issues).

## Support GINGR
Donations are optional; all features remain available without payment. Verify the destination and network before sending. Addresses supplied by the project owner; ownership has not been independently verified.
- BTC (Bitcoin mainnet): `bc1qs55elv22k5sg6xw7cqc5z8h72g9afvkj9pnc4n`
- ETH (Ethereum mainnet): `0x567BEe1c3163E4A3397d34758f9B81c184E17EFa`
- SOL (Solana mainnet): `4spF8qZPw9fWwBVsu4ucpcbjKzChr7ctYABqbzyxE8zr`

## Development and legal
See BUILDING.md, PERFORMANCE.md, TROUBLESHOOTING.md and RELEASE-VALIDATION.md. The Windows workflow can produce draft release artifacts; test before publishing. GINGR is not affiliated with Rockstar Entertainment, Rockstar Games or Take-Two Interactive. No proprietary game files are distributed. Upstream licenses and attribution are retained in LICENSE and UPSTREAM-README.md. LarpCity source merger remains pending; see docs/LARPCITY-INTEGRATION.md.

## v3.0 reference system and diagnostic recovery
The reference PC is i9-10900K (10 cores/20 threads), RTX 3070 8 GiB, 32 GiB RAM. Begin at 1080p, Balanced, Series S, DLSS Quality, 75% crowd/traffic, 100% draw distance, 30 native FPS cap, automatic workers and Full preparation. This is a recommendation, not a benchmark or minimum FPS guarantee. Use F9 in representative gameplay; 30 FPS corresponds to 33.33 ms per frame. If GPU-bound reduce internal resolution; if CPU-bound reduce crowd/traffic; if VRAM pressure appears reduce texture detail. Change one setting at a time. Do not force all textures into VRAM. Option 2 uses existing Full preparation when a graphics preset is selected; it does not implement new texture warming or automatic calibration.

If the console title begins with Select, press Esc. The build manager attempts to disable QuickEdit and restore it on exit. No blue progress overlay is required. Simple output is throttled; Advanced output retains compiler messages. The last Cargo task may take minutes. Check `build-logs/<timestamp>/latest-progress.json`, `monitor-heartbeat.txt`, `process-events.jsonl` (Cargo exit status), `observed-processes.jsonl` (sampled process presence, not exact exit events), and raw stderr/stdout. If no ZIP is generated, copy the entire timestamped folder after the build stops. Do not delete the cache or previous installation. The independent monitor can continue writing while the foreground console is paused. A zero CPU sample alone is not proof of failure.

## Release status
This is a source candidate, not a verified Windows executable. The changed compiler profile requires a fresh build. No native timing or gameplay improvement is claimed. See RELEASE-VALIDATION.md for outstanding work.

## v3.1 launcher changes
On Windows the main Prepare & Play button performs mandatory preparation and launches the game. The menu now offers Prepare shaders only, Launch options and Mods instead of duplicate launch actions. On wrapped platforms the distinct Play and Prepare & Play routes remain available. Preparation is still checked on each Windows launch; a warm cache does not mean the check can safely be skipped.

Graphics presets show a check mark and the selected name, including while settings are saving. After manual changes the label becomes Custom mix; reapply a preset to restore its values. Save failed means the selection is not confirmed. Preset identity is stored locally and checked against current settings. System displays CPU model and RAM if the backend reports them. An unavailable HAGS check is informational, not proof of a compatibility failure.

Logs use alternating rows and severity accents, retaining existing filters, copy diagnostics and Open Logs Folder. For a gameplay issue use Logs > Copy diagnostics and Open Logs Folder to retrieve launcher.log and relevant session logs. For compilation issues send GINGR-Build-Diagnostics.zip or the newest timestamped build-logs folder if the ZIP was not created. Review personal paths before sharing. Do not send game files, saves or credentials. Existing build monitoring and compiler profiles are unchanged. No native FPS or compilation speed improvement has been measured in this revision.

## v3.2 — verify installation and graphics settings
The sidebar must show **v6.2.0** after installing. Close all old launcher instances before installing. Open the new installation directly rather than an old desktop shortcut. Check the shortcut target and Windows installed-app entry if the sidebar still shows v3.0.0. To compare the installed launcher with the root build (adjust paths if using a custom installation):

```powershell
Get-FileHash .\GINGR.exe -Algorithm SHA256
Get-ChildItem "$env:LOCALAPPDATA\GINGR" -Filter *.exe | Get-FileHash -Algorithm SHA256
```

Compare the matching launcher binaries, not the engine or installer. A different hash can indicate a different build; retain the prior installer and do not delete game files, saves or caches. The Windows menu should show Prepare shaders only, Launch options and Mods, with Prepare & play as the primary action. The Linux menu retains its separate actions. Select a graphics preset, wait for saving to finish, then open Settings to inspect the saved values. The selected preset is retained locally; Modified means the current configuration differs from the captured selection or preset values. Save failed takes precedence over confirmation. Existing local selections from older builds may require selecting a preset again. This does not yet implement an atomic transaction across both configuration files or live F10 synchronization.

### Preparation and gameplay troubleshooting
Your reference log reported 25,985 discovered shaders and stopped at 10,255 processed (39.46%). That is processing progress, not overall launch progress. A successful graphics probe is not a successful game launch. Keep Full preparation enabled and allow it to complete. The engine may reuse compatible cache entries; the launcher still performs mandatory preparation and the separate graphics probe on Windows. Do not force all textures into VRAM. A separate probe is retained for compatibility safety until cache validation can be tested. No new texture warming or adaptive FPS calibration is included.

Raw launcher logs now append `received_unix_ms` to each received line. This is launcher receipt time in Unix milliseconds, not the original engine event time; multiple lines can share a timestamp. Phase exit records include the process ID and exit status. Cancellation before the gameplay process starts is distinguished from stopping a running game process. A spawned game process is not proof that a playable frame was rendered.

### What to send for a problem
1. For compilation: root `GINGR-Build-Diagnostics.zip`, or the newest complete `build-logs/<session>/` directory if no ZIP exists. Include `latest-progress.json`, `process-events.jsonl`, `monitor-heartbeat.txt`, `live-progress.csv`, `engine-stderr.log`, `launcher-stderr.log`, `build-summary.json` when present.
2. For launcher/gameplay: use Logs > Open Logs Folder, copy `launcher.log`, and use Copy diagnostics. Include a screenshot of the sidebar version and the selected preset, the exact steps, and whether you canceled preparation. Review paths and personal information before sharing.
3. For settings: record the preset, the specific modified value, whether the save failed, and the value after restarting the launcher. Do not send saves or original game files.
4. For FPS: include F9 native FPS, frame time, GPU/CPU readings when available, resolution, preset, and a representative gameplay scenario. A 30 FPS cap does not guarantee 30 FPS. Change one setting at a time.

### Release status
This is a source candidate, not a verified Windows executable. The existing compiler profile and engine resource management remain unchanged from v3.1. See RELEASE-VALIDATION.md for tested and pending work. English fallback strings are used for new labels in non-English locales.

## v6.2.0 — Game does not launch

Full preparation remains the default. A successful native preparation with usable shaders may report deferred pipeline checks; Play now continues with a warning. Failed process exits, invalid or absent summaries, zero usable shaders and cache write errors still stop launch. The progress display distinguishes the preparation child from the overall Play request.

After installing, verify v6.2.0 in the sidebar. Click Prepare & play once and wait for the preparation to finish. In Logs → Open Logs Folder, inspect launcher.log for `Mandatory preparation started`, `Mandatory preparation accepted; launching game process`, `Spawned Play pid=` and `Phase Play exited`. If the handoff never appears, send the complete latest launcher.log, including the preparation summary and exit status. If the game child starts but exits, send the same log and any crash report. Keep existing saves and caches. Do not repeatedly cancel and restart preparation.

This is a source candidate; Windows compilation and gameplay remain unverified.

## v4.0 launch investigation and recovery

The reference failure occurred before gameplay: preparation exited with code 1 after about 59 seconds, with 24,539 discovered shaders and 1,357 processed. This is not proof of a timeout or memory exhaustion. The source supervisor has no fixed 60-second preparation deadline. The new offline graphics probe avoids presentation plugins; the actual gameplay device is still validated by the engine at startup. New installations default to MFG Unlocker off; existing configurations are preserved. Turn it off manually for troubleshooting.

Preparation uses a conservative initial worker cap based on detected logical CPU count, installed RAM and GPU vendor, with upstream dynamic memory limits retained. A 20-thread, 32 GB NVIDIA machine starts with at most eight workers. This is a stability experiment, not a measured speed improvement. Full preparation remains the default. Valid cache entries remain on disk; no new persistent readiness manifest is implemented. Do not delete saves or shader caches.

### First launch and diagnostics

1. Extract into a fresh directory and run BUILD-GINGR.cmd. Choose default Option 2. Install GINGR-Setup.exe only after the build reports success. Confirm v6.2.0 in the sidebar.
2. Select Balanced (Series S, 1080p, DLSS Quality, frame generation off), or Maximum Stability for diagnosis. Target 30 native FPS; actual performance must be measured. Disable optional mods and MFG Unlocker for the first test.
3. Select Prepare shaders only, wait for completion, then Prepare & play. Do not click the primary button again while active: it becomes Cancel/Stop. A repeat preparation can reuse compatible entries but still scans archives.
4. Open Logs > Open Logs Folder. Auto-scroll is now an explicit follow preference; turn it off before reading older lines. Jump to latest returns to the end. Copy diagnostics for redacted sharing. Raw launcher.log includes local paths; inspect before sharing.
5. Send the complete launcher.log from the failed attempt, including Phase arguments, Session hardware, Phase heartbeat, QUEUE, COMPILE_LIMIT, Phase exited and Operation terminal lines. Include any engine crash report. A heartbeat indicates supervision, not proof of useful CPU work. A queue byte count is queued container memory, not total process RAM.
6. For build failures, send GINGR-Build-Diagnostics.zip from the extracted project root and the timestamped build-logs directory if needed. A compiler task count is not a time estimate; the final executable may spend minutes optimizing/linking. Do not interrupt solely because the count is unchanged.

### Release boundaries

This is a source candidate, not a verified Windows release. The graphics probe, preparation worker limits, log-follow changes and diagnostics require native testing. No new adaptive gameplay optimizer, texture preloading system, persistent readiness manifest, automatic recovery, installer rollback, full diagnostic ZIP for gameplay, or additional upstream merge is included. Existing F9/F10, build dashboard, presets, donation controls and upstream resource management are retained. See RELEASE-VALIDATION.md.

## v5.0 automatic configuration and limitations

Optimal (Auto) is a new selectable preset. On a fresh Windows setup, before the first preparation or play, the launcher attempts to apply it if hardware detection is complete, no preset has been selected and the title settings are empty. Existing installations and nonempty settings are deliberately preserved; select Optimal manually once after upgrading. The profile uses the existing supported engine choices and targets 30 native FPS, not a measured guarantee. The browser screen dimensions are only a display heuristic, not native monitor enumeration. A detected wide screen of at least 3440×1440 with at least 7 GiB VRAM selects 3440×1440 and ultrawide; otherwise it selects 1080p. Mixed DPI, smaller ultrawide and multi-monitor setups may need manual correction.

For RTX 3070 / i9-10900K / 32 GB, begin with Series S, DLSS Quality at 1080p or Balanced at wide output, FG off, full preparation, automatic gameplay workers. Do not enable unsigned or unsupported optional runtimes. Use System → Install recommended and the existing PC recommendations; review administrator/reboot prompts.

### Startup and diagnostics

The supplied v4 log shows three successful D3D12 probes and three IPC stop requests, not a confirmed compiler crash. The longest run reached 22,818/25,985 work items after 952 seconds. Leave preparation running; the ETA is a rough estimate and late shaders may take much longer. Full preparation remains mandatory; no unsafe bypass or simultaneous engine launch is introduced.

Open Logs → Open Logs Folder and collect the complete launcher.log, including the final preparation summary, exit status and gameplay process start. For build failures attach GINGR-Build-Diagnostics.zip from the build output. Review logs for private paths before sharing. Keep saves and cache intact; use the existing Saves page backup/import/restore features with the game closed.

### Release status

This is a partial v5 source candidate. Native Windows compilation, installation and gameplay are not verified. Persistent cache readiness, adaptive calibration, native monitor enumeration, transactional settings rollback, automatic runtime installation, progressive engine loading, save backup automation and new overlay telemetry are not implemented. See RELEASE-VALIDATION.md.

## v6.2.0: Native compiler recovery

Extract the full archive to a new folder and double-click `BUILD-GINGR.cmd`. Press Enter for option 2 (Performance-ready). The build manager initializes the x64 Visual Studio compiler environment and checks C11 atomics, Windows SDK linking, AVX2 compilation and key bundled native sources before compiling the engine. No game files or saves are required to build.

If the native check fails, open Visual Studio Installer, select Modify on your C++ Build Tools installation, and install/update Desktop development with C++, MSVC x64/x86 tools and a recent Windows SDK. Restart if requested, then rerun the build. Do not delete the shader cache or saves. Custom CC/CFLAGS/CL and LARP source overrides are recorded for troubleshooting; remove unintended overrides from your environment before retrying.

If Cargo fails, the console displays the error context and switches to a failed status while remaining jobs drain. Open the offered diagnostics folder or find `build-logs/<session>/native-preflight.log`, `engine-stderr.log`, `engine-stdout.log`, `build.log` and `build-summary.json`. Share `GINGR-Build-Diagnostics.zip` after reviewing private paths. A successful build produces the installer and portable archive in the project root. Players need only the compiled distribution, not development tools.

The exact original compiler failure is not known because the detailed stderr was not supplied. The preflight checks are preventive, not proof that the original failure is resolved. Windows build and gameplay validation remain required.

## v6.2.0 compiler hotfix
MSVC 14.51 reported C1189: C atomic support is not enabled. Both the preflight and libdeflate now explicitly enable `/experimental:c11atomics` for native MSVC. No SDK reinstall is indicated by that error alone. Extract into a fresh folder and run BUILD-GINGR.cmd (option 2). If compilation fails, share native-preflight.log and engine-stderr.log from build-logs/<session>, or GINGR-Build-Diagnostics.zip. Opus failure is not yet diagnosed. Windows compilation is unverified. Preserve saves and caches.

## 6.2.0 cross-vendor candidate

Use BUILD-GINGR.cmd, option 2. Fresh installations attempt Optimal before launch when hardware is available and settings are empty; upgrades preserve manual settings. Select Optimal once to adopt new defaults. RTX uses DLSS, other GPUs use FSR with Reflex off. These are starting heuristics, not measured performance. AMD RDNA2+ remains experimental under upstream; older GPUs and Intel are unverified. A supported CPU and D3D12 capabilities are required. Low-memory systems start conservatively at 720p, stronger systems can use 1440p or supported 3440x1440. The screen probe is browser-based; manually correct the output if needed. Native 30 FPS is a target, not a guarantee. Keep full preparation enabled. Do not delete saves or caches to troubleshoot compiler errors. See RELEASE-VALIDATION.md for unfinished work. The independent release audit is optional for maintainers (Python 3.11+); end users do not need Python. The Windows build still checks all six version declarations itself.

## 6.2.0 build recovery
Extract to a new folder and run BUILD-GINGR.cmd, option 2. The guided build uses a new checkout/toolchain-specific target directory and leaves v2-target untouched. Native sources are verified against the bundled manifest and resolved from the current checkout. The first build will be slower. If it fails, share GINGR-Build-Diagnostics.zip after reviewing private paths. Native dependency errors now appear in native-dependencies-stderr.log. No automatic destructive cache cleanup or retry is performed. Windows compilation and gameplay remain unverified.

## v6.3 runtime investigation
See PERFORMANCE.md for controlled tests and scripts/runtime-report.py for offline log comparison. Existing manual settings are preserved; select Optimal explicitly to test new defaults.
