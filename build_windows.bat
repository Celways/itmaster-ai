@echo off
REM iTMaster AI - Windows x64 build script (Visual Studio 2022). NOT RUN by the author: no Windows machine was available.
REM Run from a "x64 Native Tools Command Prompt for VS 2022" or normal cmd with VS 2022 installed.
setlocal
cd /d "%~dp0"
if not exist third_party\openfx\include\ofxCore.h (
  git clone --depth 1 https://github.com/AcademySoftwareFoundation/openfx.git third_party\openfx || goto :fail
)
cmake -S . -B build -G "Visual Studio 17 2022" -A x64 || goto :fail
cmake --build build --config Release || goto :fail
ctest --test-dir build -C Release --output-on-failure || goto :fail

REM Assemble the OFX bundle: iTMasterAI.ofx.bundle\Contents\Win64\iTMasterAI.ofx
set BUNDLE=dist\iTMasterAI.ofx.bundle\Contents\Win64
if exist dist rmdir /s /q dist
mkdir "%BUNDLE%" || goto :fail
copy /y build\Release\iTMasterAI.ofx "%BUNDLE%\iTMasterAI.ofx" || goto :fail
echo.
echo Build OK. Bundle is in dist\iTMasterAI.ofx.bundle
echo Next: compile installer\iTMaster_AI_Setup.iss with Inno Setup 6 (iscc.exe) if you want a Setup.exe.
exit /b 0
:fail
echo BUILD FAILED. Send me the error text above.
exit /b 1
