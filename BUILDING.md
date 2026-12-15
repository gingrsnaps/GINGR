# Developer builds

Preferred: upload the complete source tree (including hidden .github and .cargo folders) to your GINGR repository. In Actions, select GINGR v0.4.0 Windows installer, then Run workflow. Download the GINGR-v0.4.0-Windows artifact after success. The optional publish input creates a draft release, not a public release. Review and test it before publishing. Build logs are uploaded separately even on failure. No GPU gameplay validation is implied by CI.

Local fallback: extract the source and run BUILD-GINGR.cmd (Balanced, Thin LTO). Approve required developer dependencies. BUILD-FAST.cmd uses no LTO for quicker development; BUILD-MAXIMUM.cmd uses upstream fat LTO and one codegen unit. Neither guarantees better gameplay. PACKAGE-GINGR.cmd repackages a compatible Balanced build. Keep the same source directory to reuse caches. Output: dist/GINGR-v0.4.0-Setup.exe and portable ZIP. Build logs: build-logs/.
