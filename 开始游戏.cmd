@echo off
setlocal
cd /d "%~dp0"
if not exist "build\FallenStellar.swf" (
    echo Build the game with python scripts\build.py first. See README.md.
    pause
    exit /b 1
)
set "player=%~dp0.tools\ruffle\ruffle.exe"
if not exist "%player%" (
    where ruffle.exe >nul 2>&1
    if errorlevel 1 (
        echo Ruffle Desktop is missing. See README.md.
        pause
        exit /b 1
    )
    set "player=ruffle.exe"
)
if not exist "saves" mkdir "saves"
if not exist "build\profile" mkdir "build\profile"
start "" "%player%" --no-gui --width 1080 --height 680 --config "%~dp0build\profile" --cache-directory "%~dp0build\profile" --save-directory "%~dp0saves" "%~dp0build\FallenStellar.swf"
