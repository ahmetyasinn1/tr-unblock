# tr-unblock

Türkiye'de engellenen **Discord** ve **Roblox**'u **VPN kullanmadan** açar. Sadece seçilen uygulamaların trafiğine dokunur, geri kalan internet normal gider. Çift tıkla kurulur, çift tıkla kaldırılır.

> **Denendiği hat:** Turkcell 5G Superbox, Ethernet, Windows 11. Diğer operatörlerde de çalışması beklenir ama garanti değildir (bkz. [Başka operatör](#başka-operatör-ya-da-çalışmıyorsa)).

---

## ⬇️ İndir

**[tr-unblock.zip dosyasını indir](https://github.com/ahmetyasinn1/tr-unblock/releases/latest/download/tr-unblock.zip)** (hazır paket, tek tıkla iner). Tüm sürümler: [Releases](https://github.com/ahmetyasinn1/tr-unblock/releases).

Kaynak kod bu repoda açık, kendin de okuyup derleyebilirsin. Yukarıdaki zip, kurulum dosyalarının hazır halidir.

## Hızlı başlangıç

1. Yukarıdaki **tr-unblock.zip**'i indir ve bir klasöre **çıkar** (zip'in içinden doğrudan açma).
2. **Kurulumdan önce** [şu listeye](#kurulumdan-önce-bunlara-bak) bak. Avast/AVG kuruluysa önce onu kaldırman gerekiyor.
3. Birini çift tıkla ve açılan "Yönetici olarak çalıştırılsın mı?" penceresine **Evet** de:

| Dosya | Ne yapar | Ne zaman seç |
|---|---|---|
| **`Kur-Servis.bat`** | Kurar. **Her bilgisayar açılışında kendiliğinden çalışır.** | Kalıcı çözüm istiyorsan (çoğu kişi için bu) |
| **`Kur-Gecici.bat`** | Kurar ama **sadece şu an çalışır**; bilgisayarı yeniden başlatınca kapanır. | Önce denemek istiyorsan, ya da nadiren kullanıyorsan |

4. Pencerede `Her sey tamam` yazıyorsa bitti. **Discord ve Roblox'u kapatıp yeniden aç.**

İkisi de aynı işi görür; fark sadece otomatik başlama.

Tarayıcıdan da (Roblox sitesi, Discord web) girmek istersen: bir PowerShell açıp şunu yaz:

```powershell
powershell -ExecutionPolicy Bypass -File .\install.ps1 -Browsers brave,msedge,chrome
```

(Geçici mod için sonuna `-Temporary` ekle. Tarayıcı adlarından kullandıklarını bırak.)

## Diğer dosyalar

| Dosya | Ne yapar |
|---|---|
| **`Kontrol.bat`** | Çalışıyor mu diye bakar (yönetici gerekmez). |
| **`Durdur.bat`** | Şu an durdurur. Servis modundaysan yeniden başlatınca tekrar açılır. |
| **`Kaldir.bat`** | **Tamamen kaldırır.** Her şeyi siler, DNS'i eski haline getirir. Sonra klasörü de silebilirsin. |
| `scan.ps1` | Başka operatör için çalışan ayarı bulur. |

## Kaldırma

`Kaldir.bat`'a çift tıkla, **Evet** de. Şunları siler: otomatik başlatma görevi, ByeDPI, ProxiFyre ve DNS ayarını (modemin verdiğine) geri çevirir. Bu klasörde durması sorun değil.

---

## Kurulumdan önce bunlara bak

### Avast / AVG: kaldırman gerekiyor, kapatmak yetmez

Bu yöntem ağ paketlerini Windows düzeyinde yakalayıp yönlendirir (ProxiFyre bunu yapar). **Avast'ın ağ sürücüleri** (`aswStm`, `aswbidsdriver`, `aswNetHub`) paketleri aynı noktada işlediği için araya giriyor, yönlendirilen bağlantı karşı tarafa hiç ulaşmıyor. Sonuç: Discord "güncelleme başarısız" ekranında kalıyor, Roblox açılıyor ama oyuna girilmiyor.

Bunu bir Turkcell hattında doğruladık: Avast'ın "korumaları kapat" seçeneği **işe yaramadı**, çünkü sürücüler yüklü kalıyor ve çalışmaya devam ediyor. **Avast kaldırılınca** her şey çalıştı. Windows Defender ile sorun yok; Avast'ı kaldırınca Defender kendiliğinden devreye girer.

> Başka antivirüs/güvenlik yazılımlarının (ağ sürücüsü olanların) da aynı etkiyi yapabileceğini **varsayıyoruz ama test etmedik**. Sadece Avast için doğruladık.

### VPN / WARP / WireGuard programları

Cloudflare WARP, WireSock, başka bir VPN açıksa onları **bağla/kapat** (bağlantıyı kes). Bunlar da trafiği kendi sanal adaptörlerinden geçirdiği için karışabilir. Kaldırman gerekmiyor, sadece kurulum ve kullanım sırasında bağlı olmasınlar. (Bunu da Avast kadar kesin doğrulamadık.)

### Discord ve Roblox'u kapat

Kurulumdan sonra **yeniden başlat**: ağ kuralı yeni açılan uygulamalara uygulanır. Zaten açık olan Discord/Roblox eski bağlantılarıyla devam eder.

### Windows uyarıları

ProxiFyre ve ByeDPI "imzasız" yazılımlar, Windows "Bilinmeyen yayıncı" ya da SmartScreen uyarısı gösterebilir. Betik onları resmi GitHub sürümlerinden indirir ve **SHA-256 hash'ini doğrular**; hash uyuşmazsa kurulum durur.

---

## Nasıl çalışıyor

Engel üç parçalı. Her parçanın bir çözümü var:

```
Discord / Roblox  ──►  ProxiFyre  ──►  ByeDPI (127.0.0.1:1080)  ──►  İnternet
 (proxy bilmez)     (trafiği yakalar)   (paketi bölerek DPI'ı atlatır)
```

1. **DNS zehirlemesi.** Operatörün DNS'i `discord.com` ve `roblox.com` için sahte bir adres veriyor. **Çözüm:** DNS, DoH (şifreli DNS) ile Cloudflare/Google'a alınır. IPv6 DNS de değiştirilir; yoksa modemin zehirli IPv6 cevabı yarışı kazanabiliyor.
2. **SNI tabanlı DPI.** Bağlantı başında site adını görüp bağlantıyı sıfırlıyor. **Çözüm:** [ByeDPI](https://github.com/hufrea/byedpi) paketi parçalara bölüp (`--split 1+s --tlsrec 1+s`) site adını okunamaz hale getirir. Yerel bir SOCKS5 proxy olarak çalışır.
3. **Uygulamalar proxy ayarını okumuyor.** Discord ve Roblox kendi bağlantı kütüphanesini kullanıyor. **Çözüm:** [ProxiFyre](https://github.com/wiresock/proxifyre) seçilen uygulamaların trafiğini ağ düzeyinde yakalayıp ByeDPI'ya yönlendirir. Sadece listedeki uygulamalar etkilenir.

Hiçbir program bu repoda yok; hepsi resmi sürümlerinden indirilir.

### Servis modu ile geçici mod arasındaki fark

| | Servis | Geçici |
|---|---|---|
| ByeDPI | Windows açılışında görev olarak başlar | Şimdi başlar, yeniden başlatınca gider |
| ProxiFyre | Otomatik başlar | Elle başlar (manuel) |
| DNS ayarı | Kalıcı | Kalıcı (kaldırınca eski haline döner) |
| Kapatmak için | `Kaldir.bat` (kalıcı) ya da `Durdur.bat` (şimdilik) | `Durdur.bat` ya da yeniden başlat |

İkisini istediğin zaman birbiriyle değiştirebilirsin: diğerinin `.bat` dosyasına çift tıkla.

---

## Sorun giderme

Önce **`Kontrol.bat`**'ı çalıştır. Hangi satır `HATA` diyorsa:

| Satır | Anlamı | Çözüm |
|---|---|---|
| `ProxiFyre servisi HATA` | Servis çalışmıyor | `Kur-Servis.bat`'ı tekrar çalıştır |
| `ByeDPI (ciadpi) HATA` | Proxy çalışmıyor | Aynı |
| `DNS (discord.com) HATA` | DNS hâlâ zehirli | Kurulumu yönetici olarak yap (betik kendisi ister). Başka bir VPN/DNS programı DNS'i geri değiştiriyor olabilir |
| `ByeDPI üzerinden ... HATA` | DPI aşılamadı | Bu operatörde farklı ayar gerekebilir, aşağıya bak |

- **Discord "update failure" ekranında takılıyor / Roblox oyuna girmiyor ama `Kontrol.bat` hep OK:** Avast/AVG ya da benzeri bir güvenlik yazılımı ağ paketlerini bozuyor. [Avast bölümüne](#avast--avg-kaldırman-gerekiyor-kapatmak-yetmez) bak.
- **Roblox güncellenince bozulur mu?** Kural klasör yoluyla eşleşir (`\Local\Roblox\Versions\`), güncellemeden etkilenmemeli.

### Başka operatör ya da çalışmıyorsa

ByeDPI'nın hangi ayarının çalıştığı operatöre göre değişir. `scan.ps1` farklı ayarları dener ve çalışanı yazar:

```powershell
powershell -ExecutionPolicy Bypass -File .\scan.ps1
# bulduğunu kur:
powershell -ExecutionPolicy Bypass -File .\install.ps1 -Strategy "<scan.ps1'in yazdığı ayar>"
```

Hiçbiri çalışmazsa bir *issue* aç; operatörünü ve `scan.ps1` çıktısını ekle.

## Bilinen sınırlar

- **Discord sesli sohbet** ve **Roblox oyun içi** UDP trafiği ByeDPI'dan geçmez, doğrudan gider. Turkcell'de Roblox oyununa girilebildi; **sesli sohbeti test etmedik**.
- Sadece Windows 10/11 (x64). IPv6 hedefleri yönlendirilmez (uygulamalar IPv4'e düşer).
- Antivirüs yazılımları ProxiFyre/ByeDPI'yı şüpheli bulabilir (ağ trafiğini yönlendirdikleri için). Gerekirse `C:\ProgramData\tr-unblock` ve `C:\Program Files\ProxiFyre` için istisna ekle.

## Lisans ve uyarı

- Bu repodaki betikler **MIT** lisanslı. ProxiFyre **AGPL-3.0**, ByeDPI **MIT**; ayrı projelerdir ve bu repoda dağıtılmaz.
- Erişim engellerini aşmanın hukuki durumu ülkene ve kullanım şekline göre değişebilir. **Kendi sorumluluğunda kullan.**

---

**English:** Windows scripts (double-click `.bat` installers) that restore access to Discord and Roblox on Turkish ISPs without a VPN: DoH fixes DNS poisoning, ByeDPI defeats SNI-based DPI, ProxiFyre routes only the chosen apps through it. Two modes: a service that starts at every boot and a temporary one that ends on restart. Tested on a Turkcell 5G Superbox. Security suites that ship their own network drivers (notably Avast/AVG) break the packet redirection and must be uninstalled, not just paused.
