# Building GINGR v1.0.0

Local Windows: extract all files, close any running GINGR/game processes and run root BUILD-GINGR.cmd. Maximum is the default. Approve dependency prompts. Successful builds publish GINGR.exe, GINGR-Setup.exe and GINGR-Portable.zip to the root; internal dist artifacts remain versioned. Build transcripts are in build-logs. Keep target for reuse. Do not distribute source as a player release.

Hosted Windows: commit the complete source including .github and .cargo, then run Actions > GINGR v1.0.0 Windows installer. Download the versioned Windows artifact after success. Optional publish creates a draft release. Test installation and gameplay before publishing. Download build logs on failure.

VERSION is the release version; update launcher manifests and the first numeric changelog heading to match. scripts/check-version.ps1 validates them before setup. Native compilation and GPU testing remain necessary.
