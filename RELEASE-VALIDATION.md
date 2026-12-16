# v6.2 release candidate validation

- Source comparison: restored upstream environment.rs byte-for-byte; removed extra mandatory probe and preparation from Play; explicit UI preparation handoff retained.
- Version audit: six fields agree.
- Frontend tests: see docs/v6.2-tests.log; one module blocked by unavailable Tauri dependency.
- Windows Rust compilation, installer, visible window detection and gameplay NOT tested here.
- No persistent shader manifest, automatic Safe Mode, transactional save rollback, adaptive calibration, launcher-only build, or new GPU fixes implemented.
- Direct compatibility Play intentionally permits launching without explicit preparation; upstream engine owns startup. Default UI still prepares for unverified session. No guarantee of 30 FPS.
- New UI strings use English fallback in non-English catalogs.

## Windows acceptance
Build option 2, install, verify version. Try default Prepare & Play; if it fails, use launch menu Play (upstream compatibility). Compare launcher.log phase arguments, working directory, PID, exit status and window detection. Test F9/F10, saves, cold/warm cache and AMD/NVIDIA separately. Do not delete caches or saves. Report exact logs if either route fails.
