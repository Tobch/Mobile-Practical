@echo off
rem MediBook work journal - Windows launcher. Keep this window open while you work.
rem It snapshots only lib\, test\ and pubspec.yaml of this project. Ctrl+C to stop.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0worklog.ps1"
