@echo off
setlocal
set "psScript=%~dp0init.ps1"
if not exist "%psScript%" (
  echo init.ps1 not found: %psScript%
  exit /b 1
)
PowerShell -NoProfile -ExecutionPolicy Bypass -File "%psScript%" %*
endlocal
