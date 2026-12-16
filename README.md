# GINGR v1.0.0 — By GingrSnaps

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
