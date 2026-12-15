## v1.3
Guided prerequisite setup with consent, PATH refresh, C++ and DXC detection. No runtime changes from v1.2. Windows execution unverified.

# GINGR change record

Implemented in source: GINGR window/wordmark and app identifier; orange theme; Windows executable picker and path resolution; hardware preset buttons using existing preset machinery (3070/i9, 3070 Stable, 6 GB, 10–12 GB, 16+ GB); conservative 30 FPS, Full preparation, FG off unless pinned, lazy pipelines off; original presets retained; Windows backend preparation gate for all launcher Play requests; cancellation and preparation outcome checks; separate Windows configuration fallback and shortcut names; disabled application updater; build wrapper and portable package instructions.

Preserved: runtime renderer, shader translator, CPU scheduling, original settings controls, F9/F10, existing logs and diagnostics, runtime dependencies, upstream licenses and source. No new runtime telemetry, overlay redesign, adaptive memory management, custom preset export, or benchmark automation implemented. No independent GitHub fork created. Internal filenames and upstream version 0.7.5 retained. The new backend gate is Windows-only and does not prevent manually invoking the standalone runtime. Preparation may legitimately defer some pipelines under upstream rules. No Windows build, GPU test, or game execution performed.

Test results are recorded in GINGR-TESTS.log. Source preview is not release-ready until remaining tests and Windows integration pass.

## v1.1 source preview additions
- Explicit frame_generation=off instead of default for hardware profiles; supported 20/30/40/60 cap choices retained. Full texture setting is explicit.
- RTX 3070 High Performance and Visual Quality profiles; Stable uses DLSS Performance. English profile names included in existing locale catalogs.
- F9 native/output legend and long-frame counts using existing bounded minute history; F10 title branding. No new sampling thread or renderer rewrite.
- Double-click BUILD-GINGR.cmd, START-GINGR.cmd, tool checks, timestamped transcript and portable outputs, checksum, output folder opening. Manual GitHub Actions Windows build workflow (not run).
- Added hardware preset regression test. Node 22 with experimental type stripping: 160/161 tests passed; logs.test.mjs could not import unavailable @tauri-apps/api. Rust, PowerShell and Windows compilation unavailable here.
- No compiled installer, renamed runtime binaries, persistent readiness fingerprint, custom preset export, new GPU/CPU sensors, session report, signed updates, expanded crash export or adaptive scheduling implemented. Existing preparation gate and diagnostic facilities preserved. No measured FPS improvement or published fork.
