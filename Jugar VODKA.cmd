@echo off
title VODKA - GTA VI (Xbox Series S)
powershell.exe -NoProfile -ExecutionPolicy Bypass -STA -File "%~dp0launcher\vodka-amigo.ps1" %*
if errorlevel 1 (
  echo.
  echo Algo fallo: lee el mensaje de arriba.
  pause
)
