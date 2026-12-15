# v0.5.0 validation

Source-only release. No Windows executable is included. Native compilation, installer execution, hosted workflow and GPU/gameplay testing are pending. No GitHub changes were pushed.

Changes: separate source/player README, developer-only CMD shortcuts, version alignment, version-derived artifact names, hosted launcher test gate, removal of upstream promotional issue links. Existing engine and hardware profiles retained. No measured FPS gains or new CPU/GPU/RAM engine optimizations are claimed.

Local targeted tests: 28 preset/settings tests passed; log test suite could not load in the available environment (see developer/v0.5.0-tests.log). Hosted full suite has not been run. Do not publish until Windows build and installation succeed.

Added graphics cache reset IPC and UI with backup-only moves, busy guard, protected path checks and readiness invalidation. Native Rust compilation and interactive reset testing are pending. No new automated test results claimed for this change.
