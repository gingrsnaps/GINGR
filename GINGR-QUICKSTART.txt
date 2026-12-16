# GINGR v1.1.0 — By GingrSnaps

A Windows compatibility launcher based on VODKA / LARP. You need your own compatible game files and supported hardware.

## 1. Install GINGR

**If you downloaded the installer:** open `GINGR-Setup.exe` (or the versioned installer from [GitHub Releases](https://github.com/gingrsnaps/GINGR/releases)). Follow the prompts and launch GINGR. No compiler is required.

**If you downloaded the source ZIP:** it contains no EXE yet. Extract the entire ZIP, open the GINGR folder and double-click `BUILD-GINGR.cmd`. Approve required build dependencies. The first Maximum build can take a long time. When successful, `GINGR.exe`, `GINGR-Setup.exe` and `GINGR-Portable.zip` appear in that same folder. Keep all accompanying runtime files. Share the installer or complete portable ZIP, not GINGR.exe alone. Close the game and launcher before rebuilding.

## 2. Set up and play

1. Open GINGR and select your own `game_scarlett_master.exe`.
2. Open System and verify the required DirectX SDK. Install optional upscaler runtimes only if you intend to use their features.
3. On Play, choose Low-Spec, Maximum FPS, Balanced, High Quality, Maximum Quality or Maximum Stability. The settings use detected GPU memory, CPU logical cores and available hardware information. They are conservative starting points, not measured FPS predictions. Your output resolution is preserved. Advanced settings remain available.
4. Click Prepare & Play. The Windows runtime checks its DirectX SDK and attempts device initialization before shader preparation. Preparation can take time, particularly on the first launch.
5. F9 cycles performance metrics; F10 opens in-game settings.

## 3. If the game does not start

Open System and verify the Agility SDK. Error `0x887E0003` means the DirectX SDK configuration was rejected, not necessarily that your GPU is unsupported. Repair the SDK and retry. If it persists, open Logs and copy diagnostics. For an additional test, open PowerShell in the installed GINGR folder and run `.\vodka.exe probe-graphics`. This uses the actual runtime without loading game files. A matching DLL hash does not guarantee device initialization.

## 4. Reset graphics cache

Close the game and stop preparation. In Settings > Folders choose Reset graphics cache and confirm. Generated shaders, images and DirectStorage caches are moved to a timestamped backup. The next Prepare & Play may take longer. Game files and saves are not reset; original textures are not downloaded. Backups consume disk space. See TROUBLESHOOTING.md for recovery guidance.

## 5. Report a problem

Open Logs > Copy diagnostics or Open Logs Folder. For build errors use the newest file in `build-logs`. Review logs for private information and attach them to [GitHub Issues](https://github.com/gingrsnaps/GINGR/issues). Include your CPU, GPU, RAM, Windows version, driver and steps to reproduce.

## Low-end computers

Start with Low-Spec and select 1280×720 manually if necessary. This mode reduces texture detail, crowd density and draw distance. It does not bypass CPU or DirectX requirements. Frame generation is off by default. A 20 or 30 FPS cap is a target, not a guarantee.

## Compatibility and legal

Windows x64 with the upstream CPU and DirectX requirements is necessary. NVIDIA, AMD and Intel are not guaranteed compatible merely because a profile is offered. AMD and other experimental configurations may have limitations. No proprietary game files are included. GINGR is independent of Rockstar Entertainment, Rockstar Games and Take-Two Interactive. See LICENSE and UPSTREAM-README.md for upstream attribution. Developer instructions: BUILDING.md.

## 6. Build manager and long compilation times

Double-click BUILD-GINGR.cmd. Press Enter for Maximum release and open the installer after success, or choose option 2 for Optimized release (Thin LTO, eight code generation units). Option 3 builds Maximum without opening the installer; option 4 is a fast test build; option 5 repackages a clean, previously compiled Maximum build. Maximum uses Fat LTO and one code generation unit. Optimized may compile faster, but gameplay differences have not been benchmarked. The last Cargo task (for example 105/106) can take much longer than earlier tasks; task count is not elapsed-time percentage. Do not cancel solely because output is quiet. Check Task Manager for rustc/link activity. Keep the same extracted folder and target directory to reuse eligible outputs. Do not clear gameplay caches to speed compilation.

## 7. Build diagnostics

Each build creates a timestamped session in build-logs and a root GINGR-Build-Diagnostics.zip after completion or a caught failure. It contains a transcript, hardware and toolchain details, stage timings, process CPU seconds and working sets, available RAM samples and Cargo timing reports when present. Timing reports may be from a previous build if the current build failed early. Review the archive before sharing: logs may contain local paths and other personal information. Nothing is uploaded automatically. If the console is forcibly closed, the session logs may remain even if the ZIP was not generated. The process sampler runs in the background; use Task Manager for live activity.

## 8. Updating and sharing

Close GINGR and the game before rebuilding. Keep a copy of your last working installer and saves. The root publication script stages and verifies files before replacement and attempts rollback on publication failure. This is not a guarantee of installer rollback. Share GINGR-Setup.exe or the entire portable ZIP, never the standalone launcher. A compiled installer does not require development tools. The source candidate does not include compiled executables.
