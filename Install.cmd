@echo off
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\deploy-local.ps1"
if errorlevel 1 (
  echo Installation failed. Review the error above.
  pause
  exit /b 1
)
pause
