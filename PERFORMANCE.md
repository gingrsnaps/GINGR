# Performance and stability

Start with an optional RTX 3070 profile on the RTX 3070/i9 system. Compare 30 FPS Balanced against 40 FPS Performance using the same scene, resolution, driver and cache conditions. Keep CPU placement and memory budgets automatic. Keep the Windows pagefile system managed and use SSD storage. Avoid forced affinity, real-time priority and security changes.

Use F9 to inspect native FPS, frame time and available engine metrics. Compare cold and warm launches separately. High GPU utilization alone is not a problem; low aggregate CPU utilization can hide a saturated thread. System RAM is not a substitute for VRAM. Reduce textures only if memory pressure is confirmed, or internal resolution if GPU rendering is the bottleneck.

No new runtime performance gains have been measured for this release. The upstream scheduler, renderer, residency manager and shader preparation remain intact.

## 6.1 build benchmarking
Use Option 2 for the default no-cross-crate-LTO release. Option 6 retains fat LTO for comparison. Compare clean builds separately from repeat builds; record build-timings.csv, live-progress.csv and Cargo timing HTML. Compare native FPS and frame times in the same scene with identical settings and warm caches. No speedup is guaranteed. Do not remove game caches.
