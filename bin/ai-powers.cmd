@echo off
setlocal
set "psScript=%~dp0ai-powers.ps1"
if not exist "%psScript%" (
  echo ai-powers.ps1 not found: %psScript%
  exit /b 1
)
PowerShell -NoProfile -ExecutionPolicy Bypass -File "%psScript%" %*
endlocal
