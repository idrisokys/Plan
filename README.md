# Plan

[English](README.en.md) · **Türkçe** · Ekosistem: [docs/ECOSYSTEM.tr.md](docs/ECOSYSTEM.tr.md)

**Plan, Mac menü çubuğunda çalışan küçük bir uygulamadır. Not ve link kaydeder. Yerel ağda telefona ve TV'ye dosya gönderir.**

Gereksinimler: macOS 14.6 veya üstü, Apple Silicon. Sürüm: 2.0. Arayüz Türkçe veya İngilizcedir. Sistem dilini izler.

![Ekosistem](docs/architecture-tr.png)

## Hızlı başvuru

| İş | Nasıl |
|---|---|
| Metin veya link kaydet | **⌃⌥N** tuşlarına bas. Hizmetler, Paylaş menüsü, Notlarım penceresi veya sürükle-bırak da kullanılabilir. |
| Notları düzenle veya ara | **Notlarım** penceresini aç. Menü simgesine sağ tıkla ve Notlarım'ı seç. |
| Paylaşımı aç veya kapat | Menü simgesine **sol tıkla** veya **⌃⌥P** tuşlarına bas. |
| Telefona veya TV'ye dosya gönder | **⌃⌥S** tuşlarına bas. Finder, Paylaş, Notlarım veya satırda ⋮ ve Paylaş da kullanılabilir. |
| Notları telefonda da tut | Paylaşımı aç. Notlar otomatik eşitlenir. |
| Mac'te kopyaladığını telefonda yapıştır | Paylaşımı aç. Pano telefona gider. |

## Özellikler

### 1. Menü çubuğu simgesi
- **Sol tık:** Hızlı Paylaş'ı açar veya kapatır. Paylaşım açıkken simge kırmızıdır.
- **Sağ tık (veya ⌃-tık):** Menüyü açar. Menüde şu öğeler vardır: Notlarım, Cihazlara Gönder, Notlarıma Kaydet, Paylaşıma Aç, Kısayolları Değiştir…, Dosyalarım Klasörü, Notlarım Klasörü, Çık.
- Uygulama Dock'ta görünmez.

### 2. Not ve link kaydetme
- **⌃⌥N:** Seçili metni veya linki kaydeder. Seçim yoksa panodaki metni kaydeder.
- **Hizmetler:** Metni seç. Sonra Hizmetler'i ve **Notlarıma Kaydet**'i seç. Giriş yoksa Sistem Ayarları › Klavye › Klavye Kısayolları › Hizmetler bölümünden aç.
- **Paylaş menüsü:** Safari veya başka bir uygulamada Paylaş'ı ve **Notlarım**'ı seç. Plan öğeyi kaydeder. Pencere açmaz.
- **Notlarım penceresi:** Alttaki alana yaz. Kaydetmek için **Enter** tuşuna bas. Yeni satır için Shift+Enter tuşlarına bas. Linki pencereye de sürükleyebilirsin.
- **Adres şeması:** Kaydetmek için `plan://add?t=…` kullan. Notlarım'da aramak için `plan://search?q=…` kullan.

Plan metni link, not veya `.txt` dosyası olarak kaydeder. Kayıt yöntemi türü belirler:

| Yöntem | Link | `.txt` | Not |
|---|---|---|---|
| ⌃⌥N | Metinde boşluk yoktur ve `.` veya `/` vardır. Plan `https://` ekler. | Metin link değildir ve 116 karakterden uzundur. | Diğer tüm metinler |
| Pencere (Enter) | Metinde `http(s)://` vardır. | Metin 116 karakterden uzundur. Tek parça link bunun dışındadır. | Diğer tüm metinler |
| Hizmetler, Paylaş, sürükle-bırak | Metinde `http(s)://` vardır. | Yok | Diğer tüm metinler |

⌃⌥N, Hizmetler ve Paylaş menüsü ana klasöre kaydeder. Pencere, açık olan klasöre kaydeder.

### 3. Notlarım penceresi
Pencere 350 × 650 pikseldir. Teması koyudur. Ekranın sağ üstünde açılır. Veriler `~/Link` klasöründedir. Klasörü menüden değiştirebilirsin.
- **Öğe açma:** Link, seçili tarayıcıda açılır. Kısa nota tıklarsan metin kopyalanır. `.txt` dosyası pencerede açılır. İçeriği kopyalamak için satıra basılı tut.
- **Tarayıcı:** Linkler için **Safari** veya **Quetta** seçmek için alttaki simgeyi kullan.
- **Arama:** Alttaki alana yaz. Büyüteçe tıkla veya ⌘F tuşlarına bas. Plan tüm klasörlerde arar. Arama Türkçe karakterleri ve aksanları yok sayar.
- **Satır menüsü ⋮:** Sabitle, Düzenle (ad), Taşı, Yeni klasör, Paylaş, Sil.
- **Düzenleme modu:** Halka düğmesine tıkla veya ⌘E tuşlarına bas. Sonra bir veya daha fazla satır seç.
- **Silme:** Plan öğeleri silmez. Ana klasördeki gizli `~/.onemsiz` klasörüne taşır.

### 4. Küresel kısayollar
| Kısayol | Eylem | Erişilebilirlik izni |
|---|---|:---:|
| **⌃⌥N** | Seçili metni veya linki Notlarım'a kaydet | Gerekir |
| **⌃⌥S** | Seçili dosyaları veya klasörleri cihazlara gönder | Gerekir |
| **⌃⌥P** | Hızlı Paylaş'ı aç veya kapat | Gerekmez |

Bir kısayolu değiştirmek, sıfırlamak veya kapatmak için menü simgesine sağ tıkla ve **Kısayolları Değiştir…** seçeneğini seç.

### 5. Hızlı Paylaş: dosya ve pano
Hızlı Paylaş, MyLauncher ve ATV Basic ile aynı protokolü kullanır. Aynı ağda çalışır. Bulut veya hesap kullanmaz.
- **Gönderme:** **⌃⌥S** tuşlarına bas. Finder, Paylaş, Notlarım veya satırda ⋮ ve Paylaş da kullanılabilir. Sonra listeden bir cihaza tıkla. Liste açılınca paylaşım açılır.
- Gönderim başarıyla bitince paylaşım kapanır.
- Plan `.url` ve `.txt` dosyalarını karşı cihazın Link klasörüne gönderir. Diğer tüm dosyaları Download klasörüne gönderir.
- **Alma:** Plan gelen dosyaları **Dosyalarım klasörüne** koyar. Varsayılan klasör İndirilenler'dir.
- **Pano:** Paylaşım açıkken Mac'te kopyaladığın metinler ve linkler Android cihazların panosuna da gider.

### 6. Otomatik eşitleme
Paylaşım açıkken Plan her cihazla bir kez eşitlenir. Bu, cihaz görünür olduktan yaklaşık 2 saniye sonra olur. Cihaz kaybolup yeniden görünürse Plan tekrar eşitlenir.
- Her cihaz **kendi** notlarını gönderir. Karşı cihaz bu notları **gönderen cihazın adını taşıyan bir klasöre** koyar.
- Bir öğeyi silersen Plan öğeyi karşı cihazdaki klasöründen de siler. Plan, karşı cihaza ait dosyalara dokunmaz.
- Plan yalnızca yeni veya değişen dosyaları aktarır.

## Diğer cihazlar

| Cihaz | Dosya gönderme | Not eşitleme | Pano |
|---|:---:|:---:|:---:|
| MyLauncher (Android 10 veya üstü) | ✅ Çift yönlü | ✅ Otomatik | ✅ Mac'ten telefona |
| ATV Basic (Android TV) | ✅ Çift yönlü | — | — |

Daha fazla bilgi için bkz. [docs/ECOSYSTEM.tr.md](docs/ECOSYSTEM.tr.md).

## Derleme ve test
Ön koşullar: Xcode veya Command Line Tools ve Rust (rustup).
```bash
./build.sh            # Plan.app ve Plan-macOS.zip üretir (arm64, ad-hoc imzalı)
scripts/build_rust.sh # Yalnızca Rust çekirdeğini derler. swift build veya swift test'ten ÖNCE bir kez çalıştır
swift test            # Notlarım depolama testlerini çalıştırır
cd qshare_core && cargo test      # Protokol ve eşitleme testlerini çalıştırır (127.0.0.1 üzerinde uçtan uca)
cd rust/plan_core && cargo test   # Arama testlerini çalıştırır
```

## Proje yapısı
```
Package.swift            # Plan (uygulama) ve PlanTests
Info.plist, version.env  # Tek Info.plist. Sürüm version.env'de
build.sh                 # Plan.app ve Plan-macOS.zip üretir
scripts/build_share.sh   # Paylaş eklentisini derler (build.sh çağırır)
ShareExtension/          # Safari ve Paylaş menüsü eklentisi (tr ve en InfoPlist.strings)
Resources/               # Simgeler, tr ve en ServicesMenu.strings
Sources/Plan/
├── App.swift            # Giriş noktası: Notlarım penceresi, menü çubuğu simgesi, AppDelegate, Hizmetler
├── QuickCapture.swift   # Küresel kısayol ve seçili metni yakalama
├── ShortcutSettings.swift # Kısayol değiştirme penceresi
├── QuickShare.swift     # Hızlı Paylaş: Bonjour ve durum (ağ ve dosya işini Rust yapar)
├── SharePanel.swift     # Dosyalar için cihaz seçme paneli
└── Notlarim/            # Models, Store, Services, ViewModel, Views, Support
rust/plan_core/          # Not arama (yalnızca std)
qshare_core/             # Paylaşım ve eşitleme çekirdeği (MyLauncher ve ATV Basic ile ortak)
```

**Rust çekirdeği:** Rust (yalnızca std) ağır işleri yapar. Arayüze dokunmaz. Swift, Rust'a C ABI ile bağlanır. Rust şu işleri yapar: arama, Türkçe ve aksan duyarsız sadeleştirme, alma sunucusu (`/u /m /f /x /d`, hızlı paketler `/b /g`), gönderme ve eşitleme. Swift, Bonjour'u (`_qshare._tcp`) ve arayüzü yönetir. Üç depo, `qshare_core` için ayrı birer kopya tutar. Tek kaynaktan yönetmek için git submodule kullan.

**Yerelleştirme:** Tüm metinler `L("türkçe", "english")` işlevinden geçer (`Notlarim/Support/Localization.swift`). Hizmetler girişi `Resources/{tr,en}.lproj` içindedir. Paylaş eklentisinin adı `ShareExtension/{tr,en}.lproj` içindedir.
