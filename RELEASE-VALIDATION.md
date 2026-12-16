# v5.0.0 validation

Implemented: Optimal preset, guarded first-run application, supported-resolution heuristic, optional runtime detail disclosure, rough ETA wording, version alignment. Existing LARP/VODKA engine, saves and build paths preserved. No new engine optimization or measured FPS improvement.

161 frontend tests passed; one logs module blocked by missing @tauri-apps/api. Windows Rust build and gameplay not tested. New locale strings use English fallback. Existing settings writes are separate queues, not atomic across files. First-run automation is intentionally conservative and may require manual selection if settings already exist or detection is pending.

Pending: native monitor enumeration, cache readiness and resumability verification, progressive loading, adaptive workers and FPS calibration, automatic runtime/system changes, save backup automation, settings transaction rollback, expanded F9/F10, diagnostic ZIP and installer rollback.
