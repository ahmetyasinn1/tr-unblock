@echo off
rem tr-unblock'u simdi durdurur (kalici kaldirmaz). Yonetici izni ister.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0stop.ps1"
