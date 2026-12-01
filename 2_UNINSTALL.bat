@echo off
net session >nul 2>&1
if errorlevel 1 (
  powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
  exit /b
)
set "DEST=%CommonProgramFiles%\OFX\Plugins"
if exist "%DEST%\iTMasterAI.ofx.bundle" (
  rmdir /s /q "%DEST%\iTMasterAI.ofx.bundle"
  echo iTMaster AI plugin removed. Restart EDIUS.
) else (
  echo iTMaster AI plugin was not found in %DEST%
)
pause
