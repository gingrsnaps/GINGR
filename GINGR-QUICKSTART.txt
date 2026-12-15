# GINGR v0.3.0

Independent VODKA/LARP-based compatibility launcher by GingrSnaps.

## Install and play

1. Download a compiled release from [GitHub Releases](https://github.com/gingrsnaps/GINGR/releases), if available. Run `GINGR-v0.3.0-Setup.exe`, or extract the portable ZIP and open `GINGR.exe`.
2. If you have the source package instead, extract it and run `BUILD-GINGR.cmd`. Approve missing build dependencies, wait for completion, then open the installer in `dist`.
3. Open GINGR, select your own compatible `game_scarlett_master.exe`, and install required runtimes under System.
4. Choose an optional graphics profile or configure settings manually. Click **Prepare & Play**.

## Source build options

| File | Purpose |
| --- | --- |
| `BUILD-GINGR.cmd` | Balanced build (Thin LTO). |
| `BUILD-FAST.cmd` | Faster compilation for testing. |
| `BUILD-MAXIMUM.cmd` | Original upstream optimization; slower compilation, not guaranteed faster gameplay. |
| `PACKAGE-GINGR.cmd` | Repackage an existing compatible Balanced build. |

Keep your build folder to reuse compilation caches. Compiled releases do not require developer tools. F9 cycles performance metrics; F10 opens in-game settings.

## Troubleshooting and reports

- Build errors: open `build-logs` and attach the newest `build-*.log`.
- Gameplay errors: open Logs in GINGR, copy diagnostics and collect `launcher.log`.
- DirectX errors: reinstall the complete release or repair the Agility SDK in System; keep the `D3D12` folder beside `vodka.exe`.
- Save errors: review the displayed error, verify Settings > Folders and retry. Do not delete game saves.
- Review logs for private information, then report the problem at [GINGR Issues](https://github.com/gingrsnaps/GINGR/issues). Include GPU, CPU, RAM, Windows and driver versions, steps to reproduce and the relevant logs.

## Legal

GINGR is an independent fork of VODKA/LARP. It is not affiliated with, endorsed by, or sponsored by Rockstar Entertainment, Rockstar Games or Take-Two Interactive. No proprietary game files are supplied. You must provide your own lawfully obtained compatible game files. Upstream attribution and licensing are retained in LICENSE and UPSTREAM-README.md.
