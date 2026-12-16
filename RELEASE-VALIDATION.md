# v0.7.0 validation

Source release candidate only. Windows Rust/MSVC compilation, installer execution and GPU testing are unavailable in this environment. The actual cause of the reported SDK rejection remains unconfirmed. The new hash gate and native probe are intended to diagnose it, not a verified fix. Four hardware-aware heuristic profiles replace named GPU presets; no measured FPS improvement is claimed. CPU model and installed RAM are added on Windows; Linux reports these as unknown. Physical topology, dynamic VRAM, calibration, persistent shader readiness, selective cache restore, transactional settings, advanced telemetry, diagnostic ZIP and full UI redesign remain deferred. Existing cache reset and root Maximum build retained. See docs/v0.7.0-tests.log for local tests.

Local frontend tests: 160 passed; logs test file blocked by missing Tauri API dependency. New localization strings use English fallback.
