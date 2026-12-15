# GINGR V2 packaging preview

Read GINGR-QUICKSTART.txt first. This is source, not a compiled installer. The hosted Windows workflow is the recommended build route. The legacy local build requires the upstream development toolchain and NSIS.

## V2.1 NSIS setup fix
BUILD-GINGR.cmd now detects NSIS, offers to install NSIS.NSIS via winget with consent, discovers standard and registry install paths, and verifies makensis /VERSION before building. Existing tools are reused. If winget fails, install NSIS from https://nsis.sourceforge.io/Download and retry. Windows execution remains untested.
