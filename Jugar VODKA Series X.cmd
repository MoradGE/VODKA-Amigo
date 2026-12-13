@echo off
title VODKA - GTA VI (Xbox Series X)
powershell.exe -NoProfile -ExecutionPolicy Bypass -STA -File "%~dp0launcher\vodka-amigo.ps1" -SeriesX %*
if errorlevel 1 (
  echo.
  echo Algo fallo: lee el mensaje de arriba.
  pause
)
