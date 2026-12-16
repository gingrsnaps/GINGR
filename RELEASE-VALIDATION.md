# GINGR 6.0.0 source candidate

Implemented: corrected changelog metadata; independent read-only version audit; version validation inside diagnostic session; separated SDK and C11 probes; actual native dependency compilation before full engine; conservative cross-vendor Optimal settings with supported 720p/1080p/1440p/3440x1440 outputs; explicit Reflex off for non-RTX. Existing guarded first-run automation, save management, shader preparation and upstream engine preserved.

Not implemented: automatic version synchronization, native physical monitor detection, capability-based vendor runtime installation, AMD driver fixes beyond existing upstream, persistent readiness manifest, progressive loading, runtime calibration, transactional settings, automatic backups, new F9/F10, new UI, installer rollback. Existing upstream functions are not newly validated. No LarpCity binary merge.

Validation: see docs/v6.0-tests.log and docs/v6.0-version-audit.json. One test module blocked by missing Tauri API. Windows compiler, PowerShell, installer, and gameplay unavailable here. Original Opus failure unresolved until actual compiler logs. AMD experimental; no FPS guarantee. Browser screen dimensions are not native monitor enumeration. No compiled executable included.

## 6.0.1
Static release audit and bundled native source hash verification performed. Windows PowerShell, MSVC, Cargo compilation, installer and gameplay not executed in the packaging environment. No new graphics changes. Automatic targeted retry and separate per-library logs are not implemented.
