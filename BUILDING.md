# Build GINGR v0.5.0 (maintainers only)

## Hosted Windows build — preferred

Upload the contents of the GINGR source folder to the root of your GitHub repository, including hidden .github and .cargo folders. Commit them. Open Actions > GINGR v0.5.0 Windows installer > Run workflow. Optionally select publish to create a draft release. Wait for success, then download the GINGR-v0.5.0-Windows artifact from the run summary and extract it. Test the installer on Windows before publishing the draft. If the workflow fails, download GINGR-build-logs or inspect the failed step. No installer is produced by merely extracting source.

## Local Windows build — fallback

Extract all source files to a writable folder. Open developer/BUILD-GINGR.cmd. Approve any missing developer dependencies when prompted. Compilation may take substantial time. Keep the same source folder to reuse caches. After success open dist/GINGR-v0.5.0-Setup.exe. The portable ZIP is also in dist/. Do not distribute the compiler CMD files to players.

- BUILD-GINGR.cmd: Balanced, Thin LTO; default.
- BUILD-FAST.cmd: no LTO; faster development builds, not guaranteed faster gameplay.
- BUILD-MAXIMUM.cmd: upstream fat LTO; slowest compilation, benchmark before choosing.
- PACKAGE-GINGR.cmd: package an existing compatible Balanced build; does not compile changed source.

Build failures: attach the newest build-logs/build-*.log. Never attach game files or credentials. Native Windows compilation and GPU testing are required before release.
