# Durum kontrolu: servisler calisiyor mu, DNS dogru mu, ByeDPI engeli asiyor mu.
param([switch]$NoPause)
$Port = 1080
$ok = $true
function Row($name, $good, $detail) {
  $c = if ($good) { 'Green' } else { 'Red' }
  Write-Host ("{0,-32} {1}  {2}" -f $name, $(if ($good) { 'OK  ' } else { 'HATA' }), $detail) -ForegroundColor $c
  if (-not $good) { $script:ok = $false }
}

$svc = Get-Service ProxiFyreService -ErrorAction SilentlyContinue
Row 'ProxiFyre servisi' ($svc -and $svc.Status -eq 'Running') "$($svc.Status)"
Row 'ByeDPI (ciadpi)' ([bool](Get-Process ciadpi -ErrorAction SilentlyContinue)) "127.0.0.1:$Port"

$dns = (Resolve-DnsName discord.com -Type A -DnsOnly -ErrorAction SilentlyContinue | Where-Object Type -eq A | Select-Object -First 1).IPAddress
Row 'DNS (discord.com)' ($dns -and $dns -like '162.159.*') "$dns  (162.159.* beklenir; baska adres = DNS hala zehirli)"

foreach ($h in 'discord.com', 'www.roblox.com') {
  $r = curl.exe -s -o NUL -m 10 -w '%{http_code}' --socks5-hostname "127.0.0.1:$Port" "https://$h/" 2>$null
  Row "ByeDPI uzerinden $h" ($r -match '^[1-4]\d\d$') "HTTP $r"
}
if ($ok) { Write-Host "`nHer sey tamam. Discord/Roblox'u kapatip yeniden ac." -ForegroundColor Green }
else     { Write-Host "`nBir sey calismiyor: README'deki 'Sorun giderme' bolumune bak." -ForegroundColor Yellow }
if (-not $NoPause -and $Host.Name -eq 'ConsoleHost' -and [Environment]::UserInteractive -and -not $env:TR_UNBLOCK_NOPAUSE) { Read-Host "`nKapatmak icin Enter'a bas" | Out-Null }
