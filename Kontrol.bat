@echo off
rem Calisiyor mu diye bakar. Yonetici izni gerekmez.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0check.ps1"
