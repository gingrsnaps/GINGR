# GINGR v0.6.0 — By GingrSnaps

Based on VODKA / LARP.

## Install or build

**Players:** download `GINGR-v0.6.0-Setup.exe` from [GitHub Releases](https://github.com/gingrsnaps/GINGR/releases) when published. Run it and open GINGR. No compilers are needed. For the portable release, extract all files and open `GINGR.exe`.

**Source package:** no EXE is included. Extract the entire archive, double-click `BUILD-GINGR.cmd` in the root and approve any required development dependency prompts. This uses Maximum release optimization (Fat LTO, one code generation unit). The first build can take a long time. Keep the folder and target cache for repeat builds.

After a successful local build, the same root folder contains `GINGR.exe`, `GINGR-Setup.exe` and `GINGR-Portable.zip`. Keep the runtime files beside GINGR.exe. Share only the installer or complete portable ZIP with players, not the standalone launcher EXE. Close GINGR and the game before rebuilding. Hosted build instructions are in BUILDING.md.

## Play

Select your own compatible `game_scarlett_master.exe`, complete required runtime checks, choose optional graphics settings and click Prepare & Play. F9 cycles the performance overlay; F10 opens in-game settings.

## Report a problem

Open Logs > Copy diagnostics or Open Logs Folder. Use Report on GitHub to submit an issue. For build failures, attach the newest `build-logs/build-*.log`. Include reproduction steps, CPU, GPU, RAM, Windows and driver version. Review logs for private information before sharing. [GitHub issues](https://github.com/gingrsnaps/GINGR/issues).

## Reset graphics cache

Close the game and stop shader preparation. In Settings → Folders, select **Reset graphics cache** beside the cache folder and confirm. GINGR moves the generated `shaders`, `images` and `dstorage` directories to a timestamped `gingr-cache-backup-*` folder inside the cache directory. Use Prepare & Play afterward; the first launch may be slower. This does not download game textures or delete saves. Backups occupy disk space. To restore, close GINGR and the game, move newly generated directories aside, then move the original directories back from the backup. Never merge or overwrite cache folders blindly. Custom paths overlapping game/data/mod folders are refused.

## Legal

GINGR is independent, based on VODKA/LARP, and is not affiliated with, endorsed by or sponsored by Rockstar Entertainment, Rockstar Games or Take-Two Interactive. No proprietary game files are supplied. Use your own lawfully obtained compatible game files. See LICENSE and UPSTREAM-README.md.
