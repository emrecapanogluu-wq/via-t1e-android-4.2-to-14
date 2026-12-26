# 12 · Başka bir cihaza uyarlama

[English](12-porting-to-another-device.md) · **Türkçe**

Aynı işi başka bir tablette ya da telefonda, eski veya yeni bir cihazda yapmak isteyenler
için. Adımların sırası değişmez. Değişen iki şey var: kendi sistemini nasıl başlatacağın ve
hangi hazır projeyi temel alacağın.

> **Yedek bir cihaz kullan.** Yanlış bir yazma cihazı bozabilir; kilit açmak da verileri siler.

## Yol haritası

```mermaid
flowchart TD
  A["1 · Cihazı tanı"] --> B("Tam bu model için<br/>hazır ROM var mı?")
  B -->|"evet"| C["Onu kur.<br/>Uyarlama gerekmez"]
  B -->|"hayır"| D("Bootloader kilidi<br/>açılabiliyor mu?")
  D -->|"evet"| E("Treble var mı,<br/>Android 9 veya üstü mü?")
  E -->|"evet"| F["Yol A<br/>GSI dene"]
  E -->|"hayır"| G["Yol B<br/>benzer cihazdan uyarla"]
  D -->|"hayır"| H("Tam bu model için<br/>yayımlanmış yöntem var mı?")
  H -->|"evet"| G
  H -->|"hayır"| I["Dur.<br/>Başka cihaz seç"]
```

| Yol | Nedir | Emek |
|---|---|---|
| **Hazır ROM** | Tam modelin için LineageOS ya da topluluk derlemesi | En az |
| **A: GSI** | Genel sistem imajı. Telefon kendi çekirdeğini ve sürücülerini korur | Az–orta |
| **B: Uyarlama** | Aynı çipli bir proje + cihazının kendi sürücüleri. T1E'de bu gerekti | Çok |

## 1. adım: Cihazı tanı

Geri kalan her şey bu cevaplara bağlı. Bu komutlar cihazda hiçbir şeyi değiştirmez:

```sh
adb shell getprop ro.product.model
adb shell getprop ro.board.platform             # çip ailesi: asıl arama kelimen
adb shell getprop ro.build.version.release      # şu anki Android sürümü
adb shell getprop ro.product.first_api_level    # çıkış sürümü (boş olabilir)
adb shell getprop ro.product.cpu.abilist        # 32 bit, 64 bit veya x86
adb shell uname -r                              # çekirdek sürümü
adb shell getprop ro.treble.enabled             # true = Treble var
adb shell getprop ro.boot.slot_suffix           # _a veya _b = A/B bölümlü
adb shell getprop ro.boot.dynamic_partitions    # true = "super" bölümü var
```

Ucuz tabletler çoğu zaman başka bir markanın kopyasıdır. Stok `/system` içinde başka marka
adları da ara. T1E'nin aslında Ramos i9 olduğu böyle anlaşıldı.

**Bitti sayılır:** çipi, çekirdek sürümünü, çıkış sürümünü ve gerçek modeli biliyorsan.

## 2. adım: Geri dönüş yolunu hazırla

1. **Tam modelinin** stok yazılımını bul, sağlama toplamını doğrula.
2. Yalnızca senin cihazına ait bölümleri yedekle: kalibrasyon, MAC adresleri ve
   telefonlarda IMEI'yi tutan modem verisi. Stok yazılımda bunlar yoktur.
3. Flaşlama moduna yalnızca tuşlarla nasıl girildiğini öğren.
4. Geri yükleme komutlarını bir yere yaz.

**Bitti sayılır:** Android hiç açılmasa bile cihazı geri getirebiliyorsan.

## 3. adım: Bootloader'ı kontrol et

- **Kilit açılabiliyorsa:** üreticinin kendi yöntemini izle. Standart fastboot kullanan
  cihazlarda komut `fastboot flashing unlock`. Kullanıcı verilerini siler.
- **Kilit açılamıyorsa:** tam modelin için yayımlanmış bir yöntem ara. Yoksa burada dur.
  Başka modelin yöntemi cihazını bozabilir.

T1E özel bir durumdu: imzasız `boot` imajını reddediyor ama imzasız `system`'i kabul
ediyordu. Bu yüzden çekirdeğimiz `kexec` ile başlıyor. Başka cihazlarda bunu bekleme.

## 4. adım: Yol A, GSI dene

Treble destekli, Android 9 veya üstü çalışan ve kilidi açık cihazlar için.

1. İşlemcine uyan imajı seç (`arm64`, `arm` veya `x86_64`).
2. Güncel [GSI yönergelerini](https://source.android.com/docs/core/tests/vts/gsi) ve
   üreticinin flaşlama notlarını izle.
3. Güvenmeden önce arama, kamera, ses, parmak izi ve uykuyu dene.

**Bitti sayılır:** ana ekran geldiyse. Birkaç parça çalışmıyorsa onları düzelt. Hiç
açılmıyorsa Yol B'ye geç.

## 5. adım: Yol B, benzer cihazdan uyarla

1. **Temel bul:** **aynı çipte** çalışan ve istediğin Android sürümünde olan bir proje.
2. **Önce hiç değiştirmeden derle.** Bir Linux makinede yap; derleme ortamının çalıştığını
   gösterir.
3. **Kendi cihazını ekle:** önce ekran, dokunmatik, depolama ve şarj; sonra Wi-Fi ve ses;
   en son kameralar. Sürücüler üreticinin çekirdek kaynağından gelir.
4. **Mümkünse kalıcı yazmadan dene,** örneğin `fastboot boot` ile.
5. **Kur, günlüğü oku, son hatayı düzelt, tekrarla.** Her seferinde tek şey değiştir.

**Bitti sayılır:** ana ekran geliyor ve yeniden başlatınca da açılıyorsa.

## Cihazın yaşına göre ne değişir

Cihazın **ilk çıktığı** sürüme bak. Güncelleme almak, yeni yapıyı her zaman getirmez.

| Çıkış sürümü | Fark | Senin için anlamı |
|---|---|---|
| **4.x – 7** | Treble yok. Sürücüler ve sistem iç içe. Eski 3.x/4.x çekirdek | Yalnızca Yol B. T1E'deki gibi çekirdeğe yeni özellik taşımak gerekebilir |
| **8 – 9** | Treble: sürücüler sistemden ayrı | Android 9'dan itibaren GSI denenebilir |
| **10 – 11** | `system` ve `vendor` tek bir `super` bölümünün içinde | Bootloader'dan değil `fastbootd`'den yazılır |
| **12** | 5.10 ve üstü çekirdekli cihazlarda genel çekirdek (GKI) | Sürücüler çekirdek modülüdür. Üreticinin `vendor_boot`'unu koru |
| **13 ve üstü** | Genel ramdisk `init_boot`'a taşındı | Root araçları `boot`'u değil `init_boot`'u yamalar |

## Hedef Android sürümüne göre ne değişir

Sınırı çoğu zaman çekirdek belirler:

| Hedef | Beklenen çekirdek |
|---|---|
| **Android 14** (LineageOS 21) | Bizim 3.10 çekirdek çalışıyor; ama [ek yamalarla](../platform/) ve eBPF olmadan. Uygulama başına veri sınırı bu yüzden yok |
| **Android 15** (LineageOS 22) | LineageOS 22.2, 4.4 ve 4.9 çekirdekli birçok cihazı hâlâ destekliyordu |
| **Android 16** (LineageOS 23) | 5.4 ya da eBPF özellikleri eklenmiş daha eski bir çekirdek ister. 2025 sonunda bu iş 4.14'e kadar yapılmıştı |

Daha düşük bir hedef çoğu zaman daha iyi seçimdir. 2 GB veya daha az RAM'de eski bir Android
sürümü uygulamalara daha çok bellek bırakır.

## Telefon mu, tablet mi?

| Telefonda ek olarak | Neden önemli |
|---|---|
| Modem, SIM, arama, VoLTE | Genellikle en zor kısım. Günlük kullanımdan önce acil aramayı kontrol et |
| IMEI ve modem kalibrasyonu | Önce yedekle; başka telefondan asla kopyalama |
| Parmak izi, NFC, birden çok kamera | Üreticinin kapalı sürücülerine bağlıdır |
| Banka uygulamaları | Birçoğu kilidi açık ya da rootlu cihazda çalışmaz |

Araçlar da markaya göre değişir. Birçok cihaz `fastboot` kullanır; Samsung'un kendi Download
modu vardır. Kilit açma kuralları marka, model ve ülkeye göre farklıdır.

## Yapay zekâ ile çalışırken

İlk adımda topladığın bilgilerle başla. Şunu yapıştırabilirsin:

```text
Bu cihaza daha yeni bir Android sürümü kurmak istiyorum. Yedek cihaz; verileri silinebilir.

Model / gerçek model:
Çip (ro.board.platform):
Şu anki Android / çıkış sürümü:
Çekirdek (uname -r):
Treble / A-B bölüm / dinamik bölüm:
Bootloader: kilitli / açık / bilinmiyor
Stok yazılım var mı: evet / hayır
Alınan yedekler:

Kurallar:
1. Önce tam bu model için, sonra aynı çip için hazır ROM ara.
2. Önerdiğin her dosya ve komutun kaynağını göster.
3. O komutu ben onaylamadan cihaza hiçbir şey yazma.
4. Başka modelin bootloader veya donanım yazılımı dosyasını asla kullanma.
5. Her denemede tek şey değiştir; "çalıştı" demeden önce cihaz günlüğünü göster.
```

Denenenleri tarihli bir günlükte tut. Yapay zekâ araçlarıyla yaptığımız hatalar
[10. bölümde](10-ai-workflow.md) (İngilizce).

## Ne zaman durmalı

- Bootloader kilitli ve tam modelin için yöntem yok.
- Stok yazılımı bulamıyorsun.
- Çekirdek kaynağı da aynı çipli bir proje de yok.

## Her cihaz için geçerli kurallar

1. Başka modelin bootloader'ını veya düşük seviye yazılımını asla yazma.
2. Değiştirilmiş sistem kuruluyken bootloader'ı yeniden kilitleme.
3. Daha eski bir bootloader yazma. Geri alma koruması cihazın açılmasını engelleyebilir.
4. Başkasının yamaladığı boot imajını, aynı model için bile olsa, yazma.

## Kaynaklar

[GSI](https://source.android.com/docs/core/tests/vts/gsi) ·
[Dinamik bölümler](https://source.android.com/docs/core/ota/dynamic_partitions/implement) ·
[Genel boot bölümü](https://source.android.com/docs/core/architecture/partitions/generic-boot) ·
[Cihaz kilit durumu](https://source.android.com/docs/security/features/verifiedboot/device-state) ·
[Magisk kurulumu](https://topjohnwu.github.io/Magisk/install.html) ·
[LineageOS 23 duyurusu, topluluk kopyası](https://community.e.foundation/t/lineage-23-primetime-release/76174)

Bilmediğin kelimeler için: [Sözlük](glossary.md) (İngilizce).
