@echo off
rem tr-unblock: GECICI mod. Sadece simdi calisir; bilgisayari yeniden baslatinca kapanir.
rem Cift tikla. Yonetici izni isteyecek, "Evet" de.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0install.ps1" -Temporary
