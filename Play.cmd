@echo off
setlocal
set "ENGINE=%USERPROFILE%\Downloads\Godot_v4.7-stable_win64.exe\Godot_v4.7-stable_win64.exe"
if exist "%ENGINE%" (
  start "" "%ENGINE%" --path "%~dp0."
  exit /b
)
where godot.exe >nul 2>nul
if not errorlevel 1 (
  start "" godot.exe --path "%~dp0."
  exit /b
)
echo Import project.godot in Godot 4.7 and press F5.
pause
