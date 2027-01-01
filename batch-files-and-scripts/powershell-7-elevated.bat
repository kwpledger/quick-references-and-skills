@echo off
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command ^
  "Start-Process -FilePath 'wt.exe' -Verb RunAs -ArgumentList '-p \"PowerShell 7\"'"
