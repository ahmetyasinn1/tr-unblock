# tr-unblock'u tamamen kaldirir: gorev, ByeDPI, ProxiFyre, DNS ayari.
param([switch]$Elevated)
$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) { Start-Process powershell -Verb RunAs -ArgumentList '-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', "`"$PSCommandPath`"", '-Elevated'; return }
$Root = Join-Path $env:ProgramData 'tr-unblock'
try {
  Unregister-ScheduledTask -TaskName 'tr-unblock-byedpi' -Confirm:$false -ErrorAction SilentlyContinue
  Get-Process ciadpi -ErrorAction SilentlyContinue | Stop-Process -Force
  Stop-Service ProxiFyreService -Force -ErrorAction SilentlyContinue

  $u = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*', 'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*' -ErrorAction SilentlyContinue |
       Where-Object { $_.DisplayName -eq 'ProxiFyre' -and $_.QuietUninstallString } | Select-Object -First 1
  if ($u) { cmd /c $u.QuietUninstallString | Out-Null }

  # DNS: otomatige (DHCP/modem) dondur
  foreach ($n in Get-NetAdapter -Physical | Where-Object Status -eq 'Up') { Set-DnsClientServerAddress -InterfaceIndex $n.ifIndex -ResetServerAddresses }
  Clear-DnsClientCache

  Remove-Item $Root -Recurse -Force -ErrorAction SilentlyContinue
  Write-Host 'Kaldirildi. DNS ayari otomatige dondu. Bu klasoru silebilirsin.' -ForegroundColor Green
}
catch { Write-Host "HATA: $($_.Exception.Message)" -ForegroundColor Red }
finally { if ($Elevated) { Read-Host "`nKapatmak icin Enter'a bas" | Out-Null } }
