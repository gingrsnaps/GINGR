# v0.6.0 validation

Implemented: root Maximum build shortcut, version preflight before dependency setup, changelog correction, staged root publication with per-file hash verification and rollback attempt, quieter Git initialization, cache reset error display, missing localization keys (English fallback), documentation and hosted workflow version updates. Existing VODKA/LARP runtime, graphics profiles and recoverable cache reset retained.

Local launcher tests: 160 passed, one test file blocked by missing @tauri-apps/api dependency. See docs/v0.6.0-tests.log. No Windows PowerShell, Rust/MSVC compilation or GPU testing available here. Root publication and installer require Windows validation. No binary included. No measured FPS gains claimed.

Deferred: persistent shader readiness, selective cache repair/restore UI, crash-loop recovery, advanced telemetry, automatic diagnostic ZIP, launcher redesign, adaptive resource allocation and gameplay benchmarks. Existing cache reset moves all three supported generated directories to backup; restoration remains manual.
