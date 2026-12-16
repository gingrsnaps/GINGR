# v5.0.1 validation

Source candidate based on v5.0.0. Changes are limited to build orchestration, diagnostics, release metadata and documentation. No engine or graphics behavior changes. The original Cargo exit 101 root cause remains unknown without engine-stderr.log. Native preflight checks MSVC directly, not every possible Cargo compiler override. No Windows PowerShell, MSVC or native game execution available in the packaging environment. No compiled EXE included. Existing v5.0 frontend test results are historical, not new test runs.
