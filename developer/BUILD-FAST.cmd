@echo off
setlocal
cd /d "%~dp0.."
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0..\GINGR-BUILD.ps1" -BuildProfile Fast
set "RESULT=%ERRORLEVEL%"
echo Build exit code: %RESULT%
pause
exit /b %RESULT%
