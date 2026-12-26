<p align="center">
  <img src=".github/assets/banner.png" alt="VIA T1E (Ramos i9) — Android 4.2.2'den Android 14'e" width="100%">
</p>

# VIA T1E (Ramos i9) · Android 4.2.2 → Android 14 (LineageOS 21)

<p align="center">
  <a href="README.md">English</a> &nbsp;·&nbsp; <strong>Türkçe</strong>
</p>

<p align="center">
  <img alt="Android 14" src="https://img.shields.io/badge/Android-14%20(LineageOS%2021)-3DDC84">
  <img alt="Nereden" src="https://img.shields.io/badge/nereden-4.2.2%20(2013)-9e9e9e">
  <img alt="Platform" src="https://img.shields.io/badge/platform-Intel%20Atom%20Z2580%20%C2%B7%20x86-0071C5">
  <img alt="GPU" src="https://img.shields.io/badge/GPU-PowerVR%20SGX544-5A2D81">
  <img alt="Durum" src="https://img.shields.io/badge/durum-a%C3%A7%C4%B1l%C4%B1yor%20%26%20kullan%C4%B1labilir-3DDC84">
  <img alt="Lisans" src="https://img.shields.io/badge/lisans-MIT%20%2F%20GPL--2.0-orange">
</p>

2013'te **Android 4.2.2** ile çıkıp bir daha güncelleme almamış 8.9"lik Intel Atom
"Clover Trail+" tableti **Casper VIA T1E**'ye **Android 14** kurma projesi.

Bu tablet için adıyla hazır bir Android 14 yok. Bu depo, sıfırdan kaynaktan nasıl
**derlendiğini, portlandığını, flaşlandığını, hata ayıklandığını ve ayarlandığını**
aşama aşama belgeliyor — ve benzer bir cihaz için başkasının aynı yolu nasıl
izleyebileceğini anlatıyor.

> **Sonuç:** Android 14 T1E'de derleniyor, kuruluyor ve açılıyor; **donanım hızlandırmalı
> grafik** (gerçek PowerVR SGX544 sürücüsü, yazılım değil), **donanımsal H.264 video
> çözme** ve **ARM uygulama çevirisi** çalışıyor. Ses, Wi-Fi, Bluetooth, dokunmatik,
> uyku/uyanma, şarj, ekran döndürme ve Play Store çalışıyor.

> **Not:** Ayrıntılı teknik dokümanlar (`docs/`) **İngilizce**dir; başka cihaza uyarlama
> rehberi Türkçe de var. Bu sayfa genel bir özettir.

## Nereden başlamalı

| Ne istiyorsun | Ne okumalısın |
|---|---|
| **Başka bir tablet veya telefonda** yapmak | [Uyarlama rehberi](docs/12-porting-to-another-device.tr.md) (Türkçe): karar şeması ve beş adım |
| **T1E veya Ramos i9'da** yapmak | [Yedek](docs/03-backup-and-recovery.md) → [Derleme](rom/README.md) → [Root ve bootloader](docs/05-root-and-bootloader.md) → [Kontrol listesi](docs/first-run-checklist.md) |
| **Kendi modeline** bakmak | [Benzer cihazlar](docs/related-devices.md): Ramos i9, Flipkart XT901, Acer A1-830, Zenfone 5 |
| **Neyin çalıştığını** görmek | [Test sonuçları](docs/09-test-results.md) |
| Bir **kelimeye** bakmak | [Sözlük](docs/glossary.md) |

Burada kurulmaya hazır bir ROM dosyası yok; içinde dağıtma hakkımız olmayan Google ve Intel/ASUS dosyaları olurdu.
[`rom/build.sh`](rom/README.md) açık kaynakları indirir, tüm yamaları uygular ve ROM'u derler.

## Ekran görüntüleri

Doğrudan tabletten alındı.

| Ana ekran | Ayarlar |
|---|---|
| ![T1E'de Android 14 ana ekranı](.github/assets/screens/home.png) | ![Ayarlar; cihaz adı VIA T1E](.github/assets/screens/settings.png) |
| **İlk kurulum** | **Klavye** |
| ![LineageOS karşılama ekranı](.github/assets/screens/setup.png) | ![Ekran klavyesi](.github/assets/screens/keyboard.png) |

---

## Bir bakışta

| ✓ Çalışıyor | ◐ Kısmi | ✗ Açık / yok |
|---|---|---|
| Android 14 açılıyor | Kameralar (deneysel) | Bekleme tüketimi (~193 mA) |
| Grafik — gerçek SGX544 (donanım) | Yakıt göstergesi doğruluğu | Açılış sonrası ilk dakikalar |
| Donanımsal H.264 video | Mikrofon / kulaklık | Döndürmede YouTube takılması |
| Ses · Wi-Fi · Bluetooth | Ağ politikası / eBPF | 1 GiB `system`'de GApps |
| Dokunmatik · uyku/uyanma · şarj | — | GPS / pusula / modem (yok) |
| Play Store · ARM uygulamalar | — | — |

Stok 4.2.2 ile bu derleme:

| | Stok (2013) | Bu derleme |
|---|---|---|
| Android | 4.2.2 | **14** |
| Çekirdek | Linux 3.4.34 | Linux 3.10.107 |
| Taban | Üretici yazılımı | LineageOS 21, kaynaktan derlendi |
| Grafik | SGX544, eski sürücü | SGX544, güncel DDK (donanım) |
| Video | donanımsal H.264 | donanımsal H.264 |
| ARM uygulama | Houdini çevirisi | Houdini çevirisi |

---

## Cihaz

| | |
|---|---|
| **Pazarlanan ad** | Casper VIA T1E (Türkiye) |
| **Aslında** | **Ramos i9** ("CA") rebrandı |
| **İşlemci** | Intel Atom **Z2580** "Clover Trail+" — x86, 32-bit, 2 çekirdek / 4 iş parçacığı, 2.0 GHz'e kadar |
| **GPU** | PowerVR **SGX544MP2** |
| **RAM** | 2 GB |
| **Ekran** | 8.9" **1920×1200** IPS, panel `LTL089CL02` (MIPI-DSI) |
| **Dokunmatik** | FocalTech `ft5x0x`, 10 nokta |
| **Wi-Fi / BT** | Broadcom **BCM4330** |
| **Ses** | Cirrus Logic **CS42L73** |
| **Kameralar** | OmniVision **OV5645** (arka) + **OV2675** (ön) |
| **Güç** | Şarj `SMB347`, yakıt göstergesi `MAX17047` |
| **Depolama** | eMMC, `system` bölümü **1 GiB** |
| **Stok** | Android **4.2.2**, Linux **3.4.34**, OSIP imzalı boot, `droidboot` 0.5 |
| **Yeni** | LineageOS **21** (Android 14), Linux **3.10.107** |

## Tek paragrafta nasıl yapıldı

T1E'nin kendi cihaz ağacı olmadığı için **aynı işlemci ailesinden bir telefon
projesi** temel alındı:
[`furkngld/lineage-21.0-asus-T00F`](https://github.com/furkngld/lineage-21.0-asus-T00F)
(ASUS Zenfone 5). O proje bu çip için en zor kısımları zaten çözmüştü: gerçek SGX544
grafik sürücüsü, donanımsal video çözme ve Houdini ARM çevirisi. Bizim işimiz
**cihaza özel port**tu — T1E'nin paneli, dokunmatiği, sensörleri, Wi-Fi'si, sesi,
şarjı ve kameraları. ROM bir Linux derleme sunucusunda derlendi, stok bootloader'da
root alındı, özel çekirdek **kexec** ile çalıştırıldı; zamanın çoğu ilk açılış ve
donanım devreye alma hatalarını ayıklamakla geçti.

<p align="center"><img src=".github/assets/steps.tr.svg" width="100%" alt="Sekiz adım: tanı, temel seç, sürücü ekle, derle, root al, kexec ile başlat, hata ayıkla, ayarla"></p>

```mermaid
timeline
  title Aralık 2026
  24 Dec : Cihazın Ramos i9 olduğu bulundu : Stok ROM ve bölümler yedeklendi : Çekirdek taşındı ve ilk ROM derlendi
  25 Dec : Stok Android üzerinde root : Android 14 ana ekranı : Ses, Bluetooth, donanımsal video
  26 Dec : Uyku ve dokunmatik düzeldi : eMMC hataları düzeldi : Bellek ve uygulama açılış ayarı
```

## Ölçülen sonuçlar

Kaydırma sırasında takılan kare oranı (ana ekran): 1920×1200'de %23–24, 1280×800'de
%4–6. Soğuk açılış: Opera 2,8 → 1,7 sn, YouTube 4,8 → 3,0 sn (3 ölçümün ortancası).

<p align="center"><img src=".github/assets/chart-jank.tr.svg" width="100%" alt="Çözünürlüğe göre takılan kare oranı"></p>
<p align="center"><img src=".github/assets/chart-launch.tr.svg" width="100%" alt="Soğuk açılış süreleri: Opera ve YouTube"></p>

## Dokümanlar (İngilizce)

| # | Aşama |
|---|---|
| 01 | [Cihaz tanıma](docs/01-device-identification.md) |
| 02 | [Donanım ve bölümler](docs/02-hardware-specs.md) |
| 03 | [Yedek ve kurtarma ağı](docs/03-backup-and-recovery.md) |
| 04 | [Android 14'ü derleme](docs/04-building-android-14.md) |
| 05 | [Root ve bootloader](docs/05-root-and-bootloader.md) |
| 06 | [İlk açılış hataları](docs/06-first-boot-debugging.md) |
| 07 | [Donanımı devreye alma](docs/07-hardware-bringup.md) |
| 08 | [Performans ayarı](docs/08-performance-tuning.md) |
| 09 | [Test sonuçları](docs/09-test-results.md) |
| 10 | [AI destekli iş akışı + verilen promptlar](docs/10-ai-workflow.md) |
| 11 | [Açılış logosu](docs/11-boot-logo.md) |
| 12 | [Başka bir cihaza port rehberi](docs/12-porting-to-another-device.tr.md) |
|  — | [Sözlük (root, bootloader, kexec…)](docs/glossary.md) |

**Ayrıca:** [İlk kurulum kontrol listesi](docs/first-run-checklist.md) ·
[SSS](FAQ.md) ·
[Kaynaklar ve teşekkürler](SOURCES.md) ·
[Güvenlik notları](SECURITY.md) ·
[İndirmeler](RELEASES.md) ·
[Katkı](CONTRIBUTING.md)


## Denemeden önce

- **Bu bir cihazı tuğlalaştırabilir.** Her şey, verisi önemsiz yedek bir tablette
  yapıldı. Önce [kurtarma ağını](docs/03-backup-and-recovery.md) hazırla.
- **Başka bir modelin `IFWI`/`DnX`/`droidboot`'unu asla flaşlama.** Düşük seviye
  firmware cihaza özeldir; yanlışı gerçekten geri dönüşü olmayan tek hatadır.
- **Bu bir geliştirme/hata-ayıklama derlemesidir** (SELinux permissive, adb açık,
  root var) — günlük kullanım için sertleştir: [SECURITY.md](SECURITY.md).
- Yayınlanan ikili dosyalar (çekirdek, recovery, boot) [Releases](../../releases)
  sayfasında; ROM `.zip`'i, system imajları, stok firmware ve Google uygulamaları
  (telif + boyut) **dahil değildir** — kendi ROM'unu kaynaktan derlersin.

## Projeye yardım

T1E, Ramos i9 veya benzer bir tabletin mi var? Bir
[cihaz bildirimi](https://github.com/emrecapanogluu-wq/via-t1e-android-4.2-to-14/issues/new?template=device-report.yml) gönder; Türkçe yazabilirsin.
Açık sorunlar [katkı sayfasında](CONTRIBUTING.md). Rehber işine yaradıysa yıldız vermen
başkalarının bulmasını kolaylaştırır.

## Lisans

[LICENSE](LICENSE): dokümanlar/scriptler/araçlar MIT; çekirdek yamaları GPL-2.0;
cihaz-ağacı yaması üst projenin lisansını taşır. Bu proje bağımsız ve ticari olmayan
bir çalışmadır; Casper, Ramos, ASUS, Google veya LineageOS ile bağlantılı değildir.

---

<p align="center">
  <a href="docs/12-porting-to-another-device.tr.md">Kendi cihazına port et</a> &nbsp;·&nbsp;
  <a href="FAQ.md">SSS</a> &nbsp;·&nbsp;
  <a href="SOURCES.md">Kaynaklar</a> &nbsp;·&nbsp;
  <a href="docs/glossary.md">Sözlük</a> &nbsp;·&nbsp;
  <a href="../../releases">İndirmeler</a>
</p>
