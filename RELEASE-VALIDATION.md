# GINGR v4.0.0 source candidate

Base: complete v3.2.1 launch-fix archive. No external upstream source merge.

Implemented: offline device probe; phase labels in raw logs; stop-request and terminal evidence; 10-second supervisor heartbeat; hardware and argument logging; conservative preparation worker cap; queue telemetry after discovery; engine error-chain output; optional MFG default off; offline preparation excludes explicit Streamline/MFG environment; log category follows active phase; explicit log follow with post-render correction and scroll-container CSS; updated version and documentation.

Validation: 161 frontend tests passed; logs.test.mjs blocked by unavailable @tauri-apps/api. Native Rust/Windows build and WebView behavior untested. No executable included. No FPS or build-speed measurements. See docs/v4.0-tests.log.

Required next: Windows build; standalone Full preparation beyond 60 seconds; cancel and retry; verify phase exit and game spawn; test scroll follow and filters; benchmark cold/warm preparation, native FPS and memory. The original exit code 1 remains unexplained; this release does not claim to fix its root cause. Pending features are listed in README.
