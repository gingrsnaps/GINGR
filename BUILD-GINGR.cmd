@echo off
setlocal
cd /d "%~dp0"
title GINGR - Build and Installation Manager
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0GINGR-BUILD.ps1" -Interactive
set "RESULT=%ERRORLEVEL%"
echo.
if "%RESULT%"=="0" (echo GINGR build manager finished.) else (echo Build failed. Review build-logs and GINGR-Build-Diagnostics.zip.)
pause
exit /b %RESULT%
