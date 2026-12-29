@echo off
title Asterhall Circuits
if not exist "%~dpn0.ps1" (
  echo Decompresse tout le mod avant de lancer ce fichier.
  echo Extract the whole mod before running this file.
  pause
  exit /b 1
)
"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -ExecutionPolicy Bypass -File "%~dpn0.ps1"
