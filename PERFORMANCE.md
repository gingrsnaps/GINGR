# GINGR 6.3 runtime performance investigation

This candidate preserves 6.2 launch behavior, upstream fences, shader cache and saves. It does not claim a measured FPS improvement. Select Optimal explicitly to test the new conservative worker count (5 below 12 logical threads, otherwise 6); manual settings are retained. Five workers can change title async compute behavior, so compare six first. NVIDIA RTX uses DLSS, other supported adapters use FSR. Frame generation stays off and the Optimal cap is 30. Capability probes remain authoritative; 4 GB and unsupported GPUs are experimental or incompatible.

## Controlled comparison
1. Keep the same game, driver, save, scene, resolution, cache and engine settings. Back up saves with the existing launcher feature. Never delete caches to test warm performance.
2. Run original 6.2 and 6.3 for 60 seconds each after warm-up; repeat three times. Capture F9 native FPS and lows, and copy launcher.log to separately named files after each run.
3. Compare 6, 7, 8 and 5 rendering workers individually (restart as required). Compare async compute and Reflex separately. Compare 1080p versus 1440p only after CPU tests. Do not force affinity or realtime priority.
4. Run `python scripts/runtime-report.py baseline.log candidate.log` to summarize sampled hitch timings. The supplied baseline report is in docs/v6.3-baseline.json. Hitch samples are biased toward slow frames, not a complete FPS benchmark; categories overlap. New warnings are limited to one per second and report suppressed counts, so raw warning counts are not comparable.
5. Compare default and Maximum build profiles using identical settings. Default retains no cross-crate LTO; Maximum retains fat LTO. Build time and gameplay performance are separate metrics.
6. Repeat on AMD RDNA2/RDNA3 and NVIDIA RTX, low-memory and midrange systems. Check actual applied settings and save persistence. Do not publish as stable until native testing passes.

## Pending engine work
Trace thin wait producers/consumers and CPU critical paths; use upstream diagnostics feature for short captures. Profile descriptor/pipeline lookup, command recording, streaming and residency before changing synchronization. Validate pipeline readiness across driver and engine changes. Adaptive calibration, automatic cache reuse, dynamic residency changes, F9/F10 redesign and PGO are not implemented in this candidate. Preserve required fences and avoid speculative changes. No security settings are modified.
