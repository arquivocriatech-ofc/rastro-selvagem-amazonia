@echo off
setlocal
cd /d "%~dp0"
set "EDITOR=Ferramentas\Godot\Godot_v4.5.1-stable_win64.exe"
set "IMPORT=Ferramentas\Godot\Godot_v4.5.1-stable_win64_console.exe"
if not exist "%EDITOR%" (
  where godot.exe >nul 2>&1
  if errorlevel 1 (
    echo Godot 4.5.1 Standard necessaria. Confira o README.md ou abra Jogo\project.godot na Godot.
    pause
    exit /b 1
  )
  set "EDITOR=godot.exe"
  set "IMPORT=godot.exe"
)
if not exist "%IMPORT%" set "IMPORT=%EDITOR%"
if not exist "Jogo\.godot\imported\mapa.png-*.ctex" (
  "%IMPORT%" --headless --path "Jogo" --import
  if errorlevel 1 (
    pause
    exit /b 1
  )
)
start "" "%EDITOR%" --path "%~dp0Jogo"
