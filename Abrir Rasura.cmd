@echo off
powershell.exe -NoProfile -File "%~dp0tools\godot.ps1" editor
if errorlevel 1 pause
