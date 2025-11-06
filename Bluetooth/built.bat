@echo off
setlocal

REM === CONFIGURATION ===
set "AHK_SCRIPT=toggleBluetooth.ahk"
set "OUT_EXE=toggleBluetooth.exe"

REM === LOCATE Ahk2Exe ===
set "AHK2EXE=%ProgramFiles%\AutoHotkey\Compiler\Ahk2Exe.exe"

if not exist "%AHK2EXE%" (
    echo Could not find Ahk2Exe.exe.
    echo Please check your AutoHotkey installation path.
    pause
    exit /b 1
)

REM === COMPILE ===
echo Compiling %AHK_SCRIPT% into %OUT_EXE%...
"%AHK2EXE%" /in "%AHK_SCRIPT%" /out "%OUT_EXE%"

if %errorlevel% neq 0 (
    echo Compilation failed.
    pause
    exit /b 1
)

echo Compilation completed successfully!
pause
