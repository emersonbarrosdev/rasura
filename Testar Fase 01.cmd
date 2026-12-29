@echo off
powershell.exe -NoProfile -File "%~dp0tools\fase01.ps1"
if errorlevel 1 pause
