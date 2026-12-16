# v3.2.1 source candidate validation

Baseline: GINGR v3.1.0 complete source archive. Changes: initial menu visibility, retained selected preset with modified state, responsive preset row, phase-specific cancellation, raw receipt timestamps, phase exit logging, version metadata and documentation. Dependency versions in Cargo.lock were preserved; only the launcher package version was changed.

Offline JavaScript regression suite: 161 passing, one blocked module (logs.test.mjs, missing @tauri-apps/api). Native Rust compilation, Windows PowerShell, installer and WebView visual testing are unavailable in this environment. No compiled EXE is included. No measured FPS or build-speed improvement is claimed.

Pending: transactional cross-file settings, F10 synchronization, persistent shader readiness, redundant probe elimination, automatic FPS calibration, texture warming, adaptive CPU/GPU/RAM scheduling, expanded native F9 metrics, gameplay diagnostic ZIP, installer rollback and verification automation, faster linker, new LarpCity source merger. Existing build diagnostics and compiler settings are retained. New locale entries are English fallbacks.

## v3.2.1 changes
Native launch warning policy and child phase reporting changed. New Rust regression test added; native Rust/Windows execution unavailable in packaging environment. Prior validation results refer to the baseline, not a native test of this patch.
