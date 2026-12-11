@echo off
title QAZAQ ATLAS - Gemini phone demo
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0assistant_server\start.ps1"
if errorlevel 1 (
  echo.
  echo Gemini demo could not start. Check that one Android phone is connected by USB,
  echo USB debugging is allowed on the phone, and a valid Gemini API key is entered.
  pause
)
