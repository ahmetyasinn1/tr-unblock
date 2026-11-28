# tr-unblock

Türkiye'de engellenen **Discord** ve **Roblox**'u, VPN kullanmadan, Windows'ta bilgisayar açıldığında kendiliğinden çalışacak şekilde açar. Sadece seçilen uygulamaların trafiğine dokunur, geri kalan internet normal gider.

> Denendiği hat: **Turkcell 5G Superbox** (Ethernet, Windows 11). Diğer operatörlerde çalışması beklenir ama garanti değildir; strateji farklı olabilir (aşağıda `scan.ps1`).

## Nasıl çalışıyor

Engel iki katmanlı. Aşağıdaki iki sorunu da çözmek gerekiyor:

1. **DNS zehirlemesi:** Operatör DNS'i Discord/Roblox için sahte adres döndürüyor. → DNS, DoH ile Cloudflare/Google'a alınır.
2. **SNI tabanlı DPI:** Bağlantının başında sitenin adına bakıp bağlantıyı sıfırlıyor. → [ByeDPI](https://github.com/hufrea/byedpi) paketi bölerek bu kontrolü atlatır. Yerel bir SOCKS5 proxy olarak çalışır.
3. **Uygulamaları ByeDPI'ya bağlamak:** Discord ve Roblox proxy ayarını okumuyor. [ProxiFyre](https://github.com/wiresock/proxifyre) seçilen uygulamaların trafiğini ağ düzeyinde ByeDPI'ya yönlendirir.

Hiçbir program bu repoda yok. Betik hepsini resmi GitHub sürümlerinden indirir ve **SHA-256 hash'ini doğrular**.

## Kurulum

PowerShell'i aç (yönetici olması gerekmez, betik kendisi izin ister):

```powershell
git clone https://github.com/<kullanici>/tr-unblock
cd tr-unblock
powershell -ExecutionPolicy Bypass -File .\install.ps1
```

Tarayıcıdan da Roblox/Discord'a girmek istersen:

```powershell
powershell -ExecutionPolicy Bypass -File .\install.ps1 -Browsers brave,msedge,chrome
```

Kurulum bitince Discord/Roblox'u kapatıp yeniden aç. Durumu kontrol etmek için: `.\check.ps1`

## Kaldırma

```powershell
powershell -ExecutionPolicy Bypass -File .\uninstall.ps1
```

Görevi, ByeDPI'yı, ProxiFyre'ı siler ve DNS'i otomatiğe döndürür.

## Sorun giderme

- **Avast / AVG varsa:** Avast'ın ağ sürücüleri (`aswStm`, `aswbidsdriver`, `aswNetHub`) ProxiFyre'ın yönlendirdiği paketleri bozuyor; Discord ve Roblox bağlanmıyor. Bunu bir Turkcell hattında doğruladık: Avast kaldırılınca çalıştı. Başka güvenlik yazılımlarında da benzeri olabilir. Windows Defender'la sorun yok.
- **Roblox açılıyor ama oyuna girilmiyor / Discord "update failure" ekranında kalıyor:** `check.ps1` çalıştır. DNS satırı `162.159.*` göstermiyorsa DNS hâlâ zehirli; modem IPv6 DNS'i dağıtıyor olabilir. `install.ps1` IPv6 DNS'i de değiştirir, yönetici olarak çalıştırıldığından emin ol.
- **Hiçbir şey açılmıyor:** `.\scan.ps1` farklı stratejileri dener. Bulduğu stratejiyi `install.ps1 -Strategy "..."` ile kur.
- **Roblox güncellenince bozulursa:** ProxiFyre kuralı klasör yolu ile eşleşir (`\Local\Roblox\Versions\`), güncellemeden etkilenmemeli.

## Bilinen sınırlar

- **Discord sesli sohbet** (UDP) ve **Roblox oyun içi UDP** trafiği ByeDPI üzerinden gitmez; doğrudan gider. Bizim denemede oyuna girilebildi; sesli sohbeti test etmedik.
- Sadece Windows 10/11 (x64). IPv6 hedefleri yönlendirilmez (engellenir, uygulamalar IPv4'e düşer).
- ByeDPI ve ProxiFyre imzasızdır; Windows "Bilinmeyen yayıncı" uyarısı verebilir.

## Notlar

- ProxiFyre **AGPL-3.0**, ByeDPI **MIT** lisanslıdır. Bu repodaki betikler MIT lisanslıdır ve onları değiştirmez.
- Erişim engelini aşmanın hukuki durumu ülkene ve kullanım şekline göre değişebilir. Kendi sorumluluğunda kullan.

---

**English:** Windows scripts that restore access to Discord and Roblox on Turkish ISPs without a VPN (fixes DNS poisoning with DoH, defeats SNI-based DPI with ByeDPI, and routes only the chosen apps through it with ProxiFyre). Tested on a Turkcell 5G Superbox. Security suites with their own network drivers (notably Avast) can break the packet redirection.
