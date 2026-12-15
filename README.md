# GINGR v0.5.0 — By GingrSnaps

**This download is SOURCE CODE, not the Windows installer. There is no GINGR.exe or Setup.exe in this archive.**

## Players: install and play

1. Open [GINGR Releases](https://github.com/gingrsnaps/GINGR/releases).
2. If available, download `GINGR-v0.5.0-Setup.exe` and run it. Do not download Source code if you only want to play.
3. If no installer is listed, a maintainer must build and publish it first. There is no one-click player installation from this source archive.
4. Open GINGR, select your own compatible `game_scarlett_master.exe`, complete required runtime checks, choose graphics settings and click Prepare & Play.

F9 opens the performance overlay; F10 opens in-game settings.

## Maintainers: create the installer

See [BUILDING.md](BUILDING.md). Compiler CMD files are in `developer/`, not player downloads. A successful build creates `dist/GINGR-v0.5.0-Setup.exe` and `dist/GINGR-v0.5.0-Portable.zip`.

## Report a problem

In GINGR, open Logs, choose Copy diagnostics and Report on GitHub. Open Logs Folder for additional logs. For build failures attach the latest `build-logs/build-*.log` or the Actions build log. Review private information before sharing. Include reproduction steps, GPU, CPU, RAM, Windows and driver version. [Report an issue](https://github.com/gingrsnaps/GINGR/issues).

## Legal

GINGR is independent, based on VODKA/LARP, and is not affiliated with, endorsed by or sponsored by Rockstar Entertainment, Rockstar Games or Take-Two Interactive. No proprietary game files are supplied. Use your own lawfully obtained compatible game files. See LICENSE and UPSTREAM-README.md for upstream licensing and credits.

## Reset graphics cache

Close the game and stop shader preparation. In Settings → Folders, select **Reset graphics cache** beside the cache folder and confirm. GINGR moves the generated `shaders`, `images` and `dstorage` directories to a timestamped `gingr-cache-backup-*` folder inside the cache directory. Use Prepare & Play afterward; the first launch may be slower. This does not download game textures or delete saves. Backups occupy disk space. To restore, close GINGR and the game, move newly generated directories aside, then move the original directories back from the backup. Never merge or overwrite cache folders blindly. Custom paths overlapping game/data/mod folders are refused.
