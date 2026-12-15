@echo off
setlocal
cd /d "%~dp0"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0GINGR-BUILD.ps1" -BuildProfile Maximum
set "RESULT=%ERRORLEVEL%"
echo Build exit code: %RESULT%
pause
exit /b %RESULT%
