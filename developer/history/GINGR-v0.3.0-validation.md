# v0.3.0 implementation status

Implemented: optional RTX 3070/40/50 presets; supported 75% crowd/traffic values; save error visibility and disk readback; preset match suppressed during saves/errors; manual GINGR GitHub links; version alignment; pinned Agility SDK core and license included by release script; missing core preflight; CI archive hash check; simplified README.

Targeted JS tests: see GINGR-v0.3.0-tests.log. Windows compilation, installer execution, SDK download, GPU initialization and gameplay not tested in this environment. Source only. The upstream runtime repair UI remains available. The dormant upstream updater implementation is retained behind the disabled update gate; manual links point to GINGR. Existing generic upstream presets are retained. RTX 40/50 options are conservative starting points, not hardware-specific benchmark results.

Not implemented: cross-file transactional rollback, persistent shader readiness, new GPU telemetry, automatic GPU-specific capability gating, full launcher redesign, new crash recovery or diagnostic export format, signed installer, performance benchmarks. Existing upstream functionality remains. No repository changes were pushed.
