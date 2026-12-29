@echo off
powershell.exe -NoProfile -File "%~dp0tools\godot.ps1" jogar
if errorlevel 1 pause
