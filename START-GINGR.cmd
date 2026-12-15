@echo off
cd /d "%~dp0"
if not exist "%~dp0vodka-launcher.exe" (
  echo Launcher not built. Run BUILD-GINGR.cmd in the source folder first.
  pause
  exit /b 1
)
start "GINGR" "%~dp0vodka-launcher.exe"
