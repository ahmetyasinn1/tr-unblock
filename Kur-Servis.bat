@echo off
rem tr-unblock: SERVIS modu. Her bilgisayar acilisinda otomatik calisir.
rem Cift tikla. Yonetici izni isteyecek, "Evet" de.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0install.ps1"
