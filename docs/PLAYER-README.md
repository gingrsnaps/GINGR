# GINGR v0.6.0 — By GingrSnaps

## Play

If you used Setup.exe, open GINGR from the desktop or Start Menu. If you downloaded the portable ZIP, extract the entire ZIP and open GINGR.exe. Keep all bundled files together. No compiler tools are required for these compiled distributions.

Select your own compatible game_scarlett_master.exe, complete required runtime checks in System, select optional graphics settings and click Prepare & Play. F9: performance overlay. F10: in-game settings.

## Help

Open Logs > Copy diagnostics > Report on GitHub. Use Open Logs Folder to locate additional logs. Review private information before attaching files. Include reproduction steps and hardware details. https://github.com/gingrsnaps/GINGR/issues

For updates visit https://github.com/gingrsnaps/GINGR/releases. See TROUBLESHOOTING.md for common problems.

GINGR is an independent VODKA/LARP fork, not affiliated with, endorsed by or sponsored by Rockstar Entertainment, Rockstar Games or Take-Two Interactive. No proprietary game files are supplied. Use your own lawfully obtained compatible game files. See LICENSE and UPSTREAM-README.md.

## Reset graphics cache

Close the game and stop shader preparation. In Settings → Folders, select **Reset graphics cache** beside the cache folder and confirm. GINGR moves the generated `shaders`, `images` and `dstorage` directories to a timestamped `gingr-cache-backup-*` folder inside the cache directory. Use Prepare & Play afterward; the first launch may be slower. This does not download game textures or delete saves. Backups occupy disk space. To restore, close GINGR and the game, move newly generated directories aside, then move the original directories back from the backup. Never merge or overwrite cache folders blindly. Custom paths overlapping game/data/mod folders are refused.
