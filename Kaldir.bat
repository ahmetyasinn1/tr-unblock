@echo off
rem tr-unblock'u tamamen kaldirir (gorev, ByeDPI, ProxiFyre, DNS ayari). Yonetici izni ister.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0uninstall.ps1"
