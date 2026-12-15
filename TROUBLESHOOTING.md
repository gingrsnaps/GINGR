# Troubleshooting

- Installer: close GINGR and the game before installing again. Reinstall the complete package to restore bundled files. Do not remove game files or saves.
- DirectX 0x887E0003: check D3D12/D3D12Core.dll beside vodka.exe; use System runtime checks or reinstall the matching release.
- Save failed: read the displayed error, check Settings > Folders and retry. Do not delete settings or saves blindly.
- Stutter: try the optional Stability profile, keep frame generation off while testing, use F9, and compare the same scene after shader preparation. See PERFORMANCE.md.
- Build failure: attach the latest build-logs/build-*.log or hosted Actions log artifact. Include the build profile and exact error.
- Gameplay: Logs > Copy diagnostics, then Report on GitHub. Open Logs Folder for additional logs. Review private data before uploading. Never attach game files, saves or credentials.

## Reset graphics cache

Close the game and stop shader preparation. In Settings → Folders, select **Reset graphics cache** beside the cache folder and confirm. GINGR moves the generated `shaders`, `images` and `dstorage` directories to a timestamped `gingr-cache-backup-*` folder inside the cache directory. Use Prepare & Play afterward; the first launch may be slower. This does not download game textures or delete saves. Backups occupy disk space. To restore, close GINGR and the game, move newly generated directories aside, then move the original directories back from the backup. Never merge or overwrite cache folders blindly. Custom paths overlapping game/data/mod folders are refused.
