# GINGR v2.1.0 — Performance & Accessibility Edition
**By GingrSnaps | Powered by VODKA / LARP**

GINGR is an independent Windows compatibility launcher. It requires your own lawfully obtained compatible game files. This source candidate is not a compiled release.

## Quick start: choose your download
- **Installer:** download `GINGR-Setup.exe` (or versioned setup) from [Releases](https://github.com/gingrsnaps/GINGR/releases) when available. Open it, follow prompts and launch GINGR. No compiler needed.
- **Portable:** extract the entire portable ZIP and open GINGR.exe. Keep all accompanying files.
- **Source:** extract the entire source ZIP, open the root GINGR folder and double-click BUILD-GINGR.cmd. Press Enter to build and open the installer. Approve required dependency installation. No EXE exists until compilation succeeds.

## Building from source
Close running GINGR and game processes first. Use an SSD with ample free space (30 GiB or more is a planning estimate, not a guarantee). Internet is required for missing dependencies. The menu defaults to Optimized; option 2 selects Maximum, option 3 builds Optimized without installing, option 4 is Fast testing, option 5 repackages a matching clean Optimized build. Option 0 exits. Advanced options retain native output; the default filters routine messages while retaining native output in the diagnostic session.

The progress bar represents estimated stage milestones, not elapsed-time percentage. During Cargo compilation, the display updates approximately every three seconds with reported task counts, current target, elapsed time, CPU activity and time since output. The overall percentage is a bounded task-weighted estimate, not a time prediction; it may remain unchanged during final linking. CPU core-equivalents measure sampled CPU seconds per wall-clock second, not GPU use. RAM is summed process working set and can double-count shared pages. 105/106 and 489/490 are Cargo task counts. Final LLVM optimization or linking can be expensive. Check Task Manager for increasing CPU time in rustc or link before cancelling. A dead-code warning alone does not mean compilation failed. Only verified root publication counts as completion.

Optimized uses Thin LTO and eight codegen units for the engine. Maximum uses Fat LTO and one unit; Fast uses no LTO and sixteen units. The launcher independently uses no LTO, sixteen units and optimization level 2. Runtime performance differences have not been benchmarked. The manager selects a conservative job count from available RAM and logical CPU count, unless CARGO_BUILD_JOBS is set. GPU acceleration is not applicable to ordinary Rust compilation.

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
