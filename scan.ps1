<#
  Baska operator/hat icin calisan ByeDPI stratejisini bulur. install.ps1 en az bir kez calismis olmali (ciadpi.exe gerekir).
  Yonetici gerekmez. Calisan ilk stratejiyi yazar; sonra:  .\install.ps1 -Strategy "<yazdigi strateji>"
#>
$ciadpi = Join-Path $env:ProgramData 'tr-unblock\byedpi\ciadpi.exe'
if (-not (Test-Path $ciadpi)) { throw "ciadpi.exe yok. Once install.ps1 calistir." }
$port = 1091   # calisan servisle cakismasin
$targets = 'discord.com', 'gateway.discord.gg', 'cdn.discordapp.com', 'www.roblox.com', 'auth.roblox.com'
$ips = @{}
foreach ($t in $targets) { $ips[$t] = (Resolve-DnsName $t -Server 8.8.8.8 -Type A -DnsOnly | Where-Object Type -eq A | Select-Object -First 1).IPAddress }

$s = [ordered]@{
  'split+tlsrec'    = '--split 1+s --tlsrec 1+s'
  'split'           = '--split 1+s'
  'disorder'        = '--disorder 1'
  'disorder+tlsrec' = '--disorder 1 --tlsrec 3+s'
  'oob'             = '--oob 1'
  'disoob'          = '--disoob 1'
}
foreach ($t in 8..14) { $s["fake-ttl$t"] = "--fake -1 --ttl $t" }
foreach ($t in 9, 11, 13) { $s["split+fake-ttl$t"] = "--split 1+s --fake -1 --ttl $t" }
foreach ($t in 9, 11, 13) { $s["tlsrec+fake-ttl$t"] = "--tlsrec 1+s --fake -1 --ttl $t" }
$s['fake-md5'] = '--fake -1 --md5sig'
$s['split+fake-md5'] = '--split 1+s --fake -1 --md5sig'

foreach ($name in $s.Keys) {
  $p = Start-Process $ciadpi -ArgumentList "-i 127.0.0.1 -p $port $($s[$name])" -PassThru -WindowStyle Hidden
  Start-Sleep 1
  $ok = foreach ($t in $targets) {
    $c = curl.exe -s -o NUL -m 6 -w '%{http_code}' --socks5 "127.0.0.1:$port" --resolve "${t}:443:$($ips[$t])" "https://$t/" 2>$null
    if ($c -match '^[1-5]\d\d$') { $t }
  }
  Stop-Process $p -Force -ErrorAction SilentlyContinue
  '{0,-20} {1}/{2}' -f $name, @($ok).Count, $targets.Count
  if (@($ok).Count -eq $targets.Count) { Write-Host "`nCALISAN STRATEJI: $($s[$name])`nKur: .\install.ps1 -Strategy `"$($s[$name])`"" -ForegroundColor Green; return }
}
Write-Warning 'Hicbiri tam calismadi. Issue acarak operatoru ve ciktiyi paylas.'
