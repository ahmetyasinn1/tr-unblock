<#
.SYNOPSIS
  tr-unblock kurulumu: Discord ve Roblox'u (istersen tarayici da) DNS/DPI engelini asarak acar.
.DESCRIPTION
  1) ByeDPI (resmi surum, hash dogrulamali) indirilir, yerel SOCKS5 proxy olarak calisir
  2) ProxiFyre (resmi surum, hash dogrulamali) kurulur; secilen uygulamalarin trafigini ByeDPI'ya yonlendirir
  3) DNS, DoH ile Cloudflare/Google'a alinir (eski ayar yedeklenir)
  Iki mod: servis (her acilista kendiliginden baslar) ve -Temporary (sadece su an, yeniden baslatinca kapanir).
.PARAMETER Temporary
  Gecici mod: otomatik baslatma kurulmaz. Yeniden baslatinca kapanir (DNS ayari kalir). Kapatmak icin stop.ps1.
.PARAMETER Browsers
  Tarayici exe adlari (uzantisiz), ornek: -Browsers brave,msedge,chrome. Bos birakirsan sadece Discord ve Roblox.
.PARAMETER Strategy
  ByeDPI stratejisi. Varsayilan Turkcell Superbox'ta denenmis olan. Baska hat icin scan.ps1 calistir.
.PARAMETER NoDns
  DNS'e dokunma (kendi DoH/DNS cozumun varsa).
#>
[CmdletBinding()]
param(
  [switch]$Temporary,
  [string[]]$Browsers = @(),
  [string]$Strategy = '--split 1+s --tlsrec 1+s',
  [switch]$NoDns,
  [switch]$Elevated   # kendi kendini yukseltince eklenir: pencere sonunda acik kalsin
)
$ErrorActionPreference = 'Stop'

$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
  $a = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', "`"$PSCommandPath`"", '-Elevated')
  if ($Temporary) { $a += '-Temporary' }
  if ($Browsers.Count) { $a += @('-Browsers', ($Browsers -join ',')) }
  if ($PSBoundParameters.ContainsKey('Strategy')) { $a += @('-Strategy', "`"$Strategy`"") }
  if ($NoDns) { $a += '-NoDns' }
  Start-Process powershell -Verb RunAs -ArgumentList $a
  return
}

$Root = Join-Path $env:ProgramData 'tr-unblock'
$ByeDpiUrl  = 'https://github.com/hufrea/byedpi/releases/download/v0.17.3/byedpi-17.3-x86_64-w64.zip'
$ByeDpiHash = '70d2c94147193cb915f9c6eb5144b8d404dacbcfa90bda2383b6b211afafa456'
$PfUrl      = 'https://github.com/wiresock/proxifyre/releases/download/v2.7.0/ProxiFyre-2.7.0-win-x64-setup.exe'
$PfHash     = '7c039aad30b967a9a5acc773cd066f7474477a56bea896a9c044916b733f6465'
$PfDir      = Join-Path $env:ProgramFiles 'ProxiFyre'
$Port       = 1080
$TaskName   = 'tr-unblock-byedpi'

function Step($m) { Write-Host "==> $m" -ForegroundColor Cyan }
function Get-Verified($url, $hash, $out) {
  Invoke-WebRequest $url -OutFile $out -UseBasicParsing
  $got = (Get-FileHash $out -Algorithm SHA256).Hash.ToLower()
  if ($got -ne $hash) { Remove-Item $out -Force; throw "Hash uyusmuyor: $url`n beklenen $hash`n gelen    $got" }
}

try {
  New-Item -ItemType Directory -Force $Root | Out-Null
  Write-Host ("Mod: " + $(if ($Temporary) { 'GECICI (yeniden baslatinca kapanir)' } else { 'SERVIS (her acilista otomatik baslar)' })) -ForegroundColor Yellow

  # Ag paketlerini bozan guvenlik yazilimlari (ozellikle Avast/AVG) bu yontemi engelliyor
  $av = Get-CimInstance -Namespace root/SecurityCenter2 -ClassName AntiVirusProduct -ErrorAction SilentlyContinue | Where-Object displayName -match 'Avast|AVG'
  if ($av) {
    Write-Warning "Avast/AVG bulundu. Bunlarin ag suruculeri Discord/Roblox baglantisini bozuyor; KAPATMAK YETMEZ, kaldirmak gerekir (README: 'Kurulumdan once')."
  }

  Step 'ByeDPI indiriliyor'
  $zip = Join-Path $Root 'byedpi.zip'
  Get-Verified $ByeDpiUrl $ByeDpiHash $zip
  Get-Process ciadpi -ErrorAction SilentlyContinue | Stop-Process -Force
  Expand-Archive $zip -DestinationPath (Join-Path $Root 'byedpi') -Force
  Remove-Item $zip
  $ciadpi = Join-Path $Root 'byedpi\ciadpi.exe'
  if (-not (Test-Path $ciadpi)) { throw 'ciadpi.exe bulunamadi' }

  Step 'ProxiFyre kuruluyor'
  if (-not (Test-Path (Join-Path $PfDir 'ProxiFyre.exe'))) {
    $setup = Join-Path $Root 'proxifyre-setup.exe'
    Get-Verified $PfUrl $PfHash $setup
    $p = Start-Process $setup -ArgumentList '/quiet', '/norestart' -Wait -PassThru
    Remove-Item $setup -Force
    if ($p.ExitCode -notin 0, 3010) { throw "ProxiFyre kurulumu basarisiz (cikis kodu $($p.ExitCode))" }
  }

  Step 'ProxiFyre kurali yaziliyor'
  $apps = @('\Local\Discord\', '\Local\Roblox\Versions\') + $Browsers
  $cfg = [ordered]@{
    logLevel = 'Error'; bypassLan = $true
    proxies  = @([ordered]@{
      id = 'byedpi'; appNames = $apps
      socks5ProxyEndpoint = "127.0.0.1:$Port"; username = ''; password = ''
      socks5Transport = 'TCP'; tlsServerName = ''; tlsPinnedSha256 = ''; tlsAllowInvalidCertificate = $false
      supportedProtocols = @('TCP'); supportedAddressFamilies = @('IPv4')
    })
    excludes = @()
    dns      = [ordered]@{ mode = 'Direct'; proxyId = 'byedpi'; serverOverride = $null }
  }
  $cfg | ConvertTo-Json -Depth 6 | Set-Content (Join-Path $PfDir 'app-config.json') -Encoding UTF8

  if ($Temporary) {
    Step 'ByeDPI simdi baslatiliyor (otomatik baslatma KURULMUYOR)'
    Unregister-ScheduledTask -TaskName $TaskName -Confirm:$false -ErrorAction SilentlyContinue
    Start-Process $ciadpi -ArgumentList "-i 127.0.0.1 -p $Port $Strategy" -WindowStyle Hidden
    Set-Service ProxiFyreService -StartupType Manual
  } else {
    Step 'ByeDPI acilista otomatik baslayacak sekilde ayarlaniyor'
    $act = New-ScheduledTaskAction -Execute $ciadpi -Argument "-i 127.0.0.1 -p $Port $Strategy"
    $trg = New-ScheduledTaskTrigger -AtStartup
    $set = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -ExecutionTimeLimit ([TimeSpan]::Zero) -RestartCount 5 -RestartInterval (New-TimeSpan -Minutes 1)
    Register-ScheduledTask -TaskName $TaskName -Action $act -Trigger $trg -Settings $set -User 'SYSTEM' -RunLevel Highest -Force | Out-Null
    Start-ScheduledTask -TaskName $TaskName
    Set-Service ProxiFyreService -StartupType Automatic
  }
  Start-Sleep 2

  Step 'ProxiFyre servisi baslatiliyor'
  Restart-Service ProxiFyreService -Force

  if (-not $NoDns) {
    Step 'DNS DoH ile Cloudflare/Google yapiliyor (yedek: dns-backup.json)'
    $nics = Get-NetAdapter -Physical | Where-Object Status -eq 'Up'
    $bk = foreach ($n in $nics) { [pscustomobject]@{ Alias = $n.Name; Servers = @((Get-DnsClientServerAddress -InterfaceIndex $n.ifIndex).ServerAddresses) } }
    $bkf = Join-Path $Root 'dns-backup.json'
    if (-not (Test-Path $bkf)) { $bk | ConvertTo-Json | Set-Content $bkf }
    foreach ($d in @(@('1.1.1.1', 'https://cloudflare-dns.com/dns-query'), @('1.0.0.1', 'https://cloudflare-dns.com/dns-query'),
                     @('8.8.8.8', 'https://dns.google/dns-query'), @('8.8.4.4', 'https://dns.google/dns-query'),
                     @('2606:4700:4700::1111', 'https://cloudflare-dns.com/dns-query'), @('2001:4860:4860::8888', 'https://dns.google/dns-query'))) {
      if (-not (Get-DnsClientDohServerAddress -ServerAddress $d[0] -ErrorAction SilentlyContinue)) {
        Add-DnsClientDohServerAddress -ServerAddress $d[0] -DohTemplate $d[1] -AllowFallbackToUdp $false -AutoUpgrade $true
      }
    }
    # Modemin (IPv6) DNS'i de dahil hepsi degistirilir: yoksa zehirli cevap yarisi kazanabilir
    foreach ($n in $nics) { Set-DnsClientServerAddress -InterfaceIndex $n.ifIndex -ServerAddresses '1.1.1.1', '8.8.8.8', '2606:4700:4700::1111', '2001:4860:4860::8888' }
    Clear-DnsClientCache
  }

  Step 'Kontrol'
  & (Join-Path $PSScriptRoot 'check.ps1') -NoPause
  if ($Temporary) { Write-Host "`nGecici mod: bilgisayari yeniden baslatinca kapanir. Simdi kapatmak icin Durdur.bat." -ForegroundColor Yellow }
}
catch {
  Write-Host "`nHATA: $($_.Exception.Message)" -ForegroundColor Red
}
finally {
  if ($Elevated) { Read-Host "`nKapatmak icin Enter'a bas" | Out-Null }
}
