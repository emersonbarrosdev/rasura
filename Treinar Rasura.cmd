@echo off
powershell.exe -NoProfile -File "%~dp0tools\godot.ps1" treino
if errorlevel 1 pause
