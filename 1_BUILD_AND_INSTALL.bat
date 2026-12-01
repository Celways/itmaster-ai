@echo off
setlocal EnableExtensions
cd /d "%~dp0"
set "LOG=%~dp0build_log.txt"

REM ---- ask for Administrator permission (needed to write to Program Files) ----
net session >nul 2>&1
if errorlevel 1 (
  echo Asking for Administrator permission...
  powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
  exit /b
)

echo iTMaster AI build started %date% %time% > "%LOG%"
echo.
echo === iTMaster AI: build and install ===
echo A full log is saved to build_log.txt

REM ---- check required tools ----
where cmake >nul 2>&1
if errorlevel 1 goto :nocmake
set "VSW=%ProgramFiles(x86)%\Microsoft Visual Studio\Installer\vswhere.exe"
if not exist "%VSW%" goto :novs
set "VSPATH="
for /f "usebackq delims=" %%i in (`"%VSW%" -latest -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath`) do set "VSPATH=%%i"
if not defined VSPATH goto :novs
echo Found Visual Studio at: %VSPATH%
echo Found Visual Studio at: %VSPATH% >> "%LOG%"
if not exist "third_party\openfx\include\ofxCore.h" goto :nosdk

REM ---- configure, build, test ----
echo [1/4] Configuring...
cmake -S . -B build -G "Visual Studio 17 2022" -A x64 >> "%LOG%" 2>&1
if errorlevel 1 goto :fail
echo [2/4] Building (1-3 minutes)...
cmake --build build --config Release >> "%LOG%" 2>&1
if errorlevel 1 goto :fail
echo [3/4] Running self-tests...
ctest --test-dir build -C Release --output-on-failure >> "%LOG%" 2>&1
if errorlevel 1 (echo     Some self-tests FAILED - see build_log.txt. Continuing anyway.) else (echo     Self-tests passed.)

REM ---- install ----
set "SRC=%~dp0build\bundle\iTMasterAI.ofx.bundle"
if not exist "%SRC%\Contents\Win64\iTMasterAI.ofx" goto :nobundle
set "DEST=%CommonProgramFiles%\OFX\Plugins"
echo [4/4] Installing to: %DEST%
if not exist "%DEST%" mkdir "%DEST%"
if exist "%DEST%\iTMasterAI.backup" rmdir /s /q "%DEST%\iTMasterAI.backup"
if exist "%DEST%\iTMasterAI.ofx.bundle" ren "%DEST%\iTMasterAI.ofx.bundle" iTMasterAI.backup
xcopy "%SRC%" "%DEST%\iTMasterAI.ofx.bundle\" /e /i /y /q >> "%LOG%" 2>&1
if errorlevel 1 goto :fail
echo.
echo ==============================================================
echo  DONE. Plugin installed to:
echo  %DEST%\iTMasterAI.ofx.bundle
echo.
echo  Now close EDIUS completely, start it again, and look in the
echo  Effect palette (Video Filters) for "iTMaster AI".
echo  See START_HERE.txt for what to do if it does not appear.
echo ==============================================================
goto :end

:nocmake
echo.
echo CMake is not installed. Download it from https://cmake.org/download/
echo and tick "Add CMake to the system PATH" in the installer. Then run this file again.
goto :end
:novs
echo.
echo Visual Studio 2022 with "Desktop development with C++" was not found.
echo Install "Visual Studio 2022 Community" (or Build Tools) and tick that workload.
echo Then run this file again.
goto :end
:nosdk
echo.
echo The folder third_party\openfx is missing. Re-extract the whole zip file.
goto :end
:nobundle
echo.
echo The plugin file was not created. Open build_log.txt and send it to me.
goto :end
:fail
echo.
echo FAILED. Please send me the file build_log.txt (in this folder).
:end
echo.
pause
