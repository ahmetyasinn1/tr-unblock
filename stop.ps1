# Gecici durdurma: ByeDPI ve ProxiFyre'i simdi durdurur. Otomatik baslatma ayarina dokunmaz
# (servis modundaysan yeniden baslatinca tekrar acilir; tamamen kapatmak icin Kaldir.bat).
param([switch]$Elevated)
$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) { Start-Process powershell -Verb RunAs -ArgumentList '-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', "`"$PSCommandPath`"", '-Elevated'; return }
try {
  Stop-Service ProxiFyreService -Force -ErrorAction SilentlyContinue
  Get-Process ciadpi -ErrorAction SilentlyContinue | Stop-Process -Force
  Write-Host 'Durduruldu. Discord/Roblox artik engelli haline doner.' -ForegroundColor Green
  Write-Host 'Tekrar baslatmak icin Kur-Gecici.bat veya Kur-Servis.bat.'
}
catch { Write-Host "HATA: $($_.Exception.Message)" -ForegroundColor Red }
finally { if ($Elevated) { Read-Host "`nKapatmak icin Enter'a bas" | Out-Null } }
