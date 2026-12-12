# Plan

[English](README.en.md) · **Türkçe** · Ekosistem: [docs/ECOSYSTEM.tr.md](docs/ECOSYSTEM.tr.md)

**Mac'in menü çubuğunda yaşayan hafif bir yardımcı: hızlı not/link defteri ve telefonla/TV ile yerel ağda dosya paylaşımı.**
macOS 14.6+ · Apple Silicon · sürüm 2.0 · arayüz Türkçe/İngilizce (sistem diline göre)

![Ekosistem](docs/architecture-tr.png)

## Bir bakışta

| Ne yapmak istiyorsun? | Plan'da nasıl |
|---|---|
| Bir metni ya da linki kaydet | **⌃⌥N**, Hizmetler, Paylaş menüsü, Notlarım penceresi ya da sürükle-bırak |
| Notlarını düzenle ve içinde ara | **Notlarım** penceresi (menü simgesine sağ tık → Notlarım) |
| Paylaşımı aç/kapat | Menü simgesine **sol tık** ya da **⌃⌥P** |
| Dosyayı telefona / TV'ye yolla | **⌃⌥S**, Finder → Paylaş → Notlarım, ya da satırda ⋮ → Paylaş |
| Notlarını telefonda da bulundur | Paylaşım açıkken **otomatik eşitleme** |
| Mac'te kopyaladığını telefonda yapıştır | Paylaşım açıkken pano telefona gider |

## Özellikler

### 1. Menü çubuğu simgesi
- **Sol tık:** Hızlı Paylaş'ı açar/kapatır. Açıkken simge kırmızıdır.
- **Sağ tık (ya da ⌃-tık):** Notlarım · Cihazlara Gönder · Notlarıma Kaydet · Paylaşıma aç · Kısayolları Değiştir… · Dosyalarım klasörü · Notlarım klasörü · Çık.
- Uygulama Dock'ta görünmez.

### 2. Not ve link kaydetme
- **⌃⌥N:** seçili metni/linki kaydeder (seçim yoksa panodakini).
- **Hizmetler:** metin seç → Hizmetler → **"Notlarıma Kaydet"** (ilk seferde Sistem Ayarları › Klavye › Klavye Kısayolları › Hizmetler'den açman gerekebilir).
- **Paylaş menüsü:** Safari ve diğer uygulamalarda Paylaş → **Notlarım**. Pencere açılmadan kaydeder.
- **Notlarım penceresi:** alttaki alana yaz + **Enter** (Shift+Enter yeni satır), ya da linki pencereye sürükle.
- **Adres şeması:** `plan://add?t=…` (kaydet) ve `plan://search?q=…` (Notlarım'da ara).

Metnin link, not ya da `.txt` olacağı kayıt yoluna göre biraz değişir:

| Yol | Link | `.txt` | Not |
|---|---|---|---|
| ⌃⌥N | Boşluksuz ve `.` ya da `/` içeriyorsa (`https://` eklenir) | Link değilse ve 116 karakterden uzunsa | Diğerleri |
| Pencere (Enter) | `http(s)://` içeriyorsa | 116 karakterden uzunsa (tek parça link hariç) | Diğerleri |
| Hizmetler, Paylaş, sürükle-bırak | `http(s)://` içeriyorsa | — | Diğerleri |

⌃⌥N, Hizmetler ve Paylaş menüsü ana klasöre; pencere, o an açık olan klasöre kaydeder.

### 3. Notlarım penceresi
350 × 650, koyu tema, ekranın sağ üstüne yerleşir. Veriler `~/Link` klasöründedir (menüden değiştirilebilir).
- **Açma:** link seçili tarayıcıda açılır, kısa nota tıklayınca metin kopyalanır, `.txt` pencerede açılır. Satıra uzun basmak içeriği kopyalar.
- **Tarayıcı:** alttaki simge linklerin **Safari** mi **Quetta** mı ile açılacağını seçer.
- **Arama:** alttaki alana yaz → büyüteç (ya da ⌘F). Tüm klasörlerde arar; Türkçe/aksan duyarsızdır.
- **Satır menüsü ⋮:** Sabitle · Düzenle (ad) · Taşı · Yeni klasör · Paylaş · Sil.
- **Düzenleme modu** (halka düğmesi / ⌘E): birden çok satır seç, **↑ / ↓** tuşlarıyla sırala.
- **`.txt`:** ⌘E düzenle, ⌘S kaydet, ⌘F metinde ara.
- **Sil:** öğeler kalıcı silinmez, ana dizindeki gizli `~/.onemsiz` klasörüne taşınır.

### 4. Küresel kısayollar
| Kısayol | Eylem | Erişilebilirlik izni |
|---|---|:---:|
| **⌃⌥N** | Seçili metin/link'i Notlarım'a kaydet | gerekir |
| **⌃⌥S** | Seçili dosya/klasörleri cihazlara gönder | gerekir |
| **⌃⌥P** | Hızlı Paylaş'ı aç/kapat | gerekmez |

Sağ tık → **Kısayolları Değiştir…** ile her biri değiştirilebilir, sıfırlanabilir ya da kapatılabilir.

### 5. Hızlı Paylaş — dosya ve pano
MyLauncher ve ATV Basic ile aynı protokol: aynı ağda, bulutsuz, hesapsız.
- **Gönder:** ⌃⌥S, Finder → Paylaş → Notlarım ya da ⋮ → Paylaş → açılan listeden cihaza tıkla. Liste açılınca paylaşım kendiliğinden açılır.
- **Gönderim başarıyla bitince paylaşım kendiliğinden kapanır.**
- Yalnızca `.url`/`.txt` gönderiyorsan karşı cihazın Link klasörüne, diğer dosyalar Download klasörüne gider.
- **Al:** gelen dosyalar **Dosyalarım klasörüne** düşer (varsayılan İndirilenler).
- **Pano:** paylaşım açıkken Mac'te kopyalanan metin/link Android cihazların panosuna da gider.

### 6. Otomatik eşitleme
Paylaşım açıkken Plan, ağda görünen her cihazla yaklaşık 2 sn sonra bir kez eşitlenir; cihaz kaybolup yeniden görünürse tekrar eşitlenir.
- Her cihaz **kendi** notlarını gönderir; bunlar karşı tarafta **gönderen cihazın adını taşıyan klasöre** yazılır.
- Sildiğin öğe karşı cihazdaki "senin adlı" klasörden de silinir. Karşı cihazın kendi dosyalarına dokunulmaz.
- Yalnızca yeni ya da değişen dosyalar aktarılır.

## Diğer cihazlarla

| Cihaz | Dosya gönder | Notlar eşitleme | Pano |
|---|:---:|:---:|:---:|
| MyLauncher (Android 10+) | ✅ çift yönlü | ✅ otomatik | ✅ Mac → telefon |
| ATV Basic (Android TV) | ✅ çift yönlü | — | — |

Ayrıntılar: [docs/ECOSYSTEM.tr.md](docs/ECOSYSTEM.tr.md).

## Derleme ve test
```bash
./build.sh            # Xcode/Command Line Tools + Rust (rustup) gerekir; Plan.app + Plan-macOS.zip (arm64, ad-hoc imzalı)
scripts/build_rust.sh # yalnızca Rust çekirdeği (swift build / swift test'ten ÖNCE bir kez)
swift test            # Notlarım depolama katmanı testleri
cd qshare_core && cargo test      # protokol + eşitleme (127.0.0.1 üzerinde uçtan uca)
cd rust/plan_core && cargo test   # arama
```

## Proje yapısı
```
Package.swift            # Plan (uygulama) + PlanTests
Info.plist, version.env  # tek Info.plist; sürüm version.env'de
build.sh                 # Plan.app + Plan-macOS.zip
scripts/build_share.sh   # Paylaş eklentisini derler (build.sh çağırır)
ShareExtension/          # Safari/Paylaş menüsü eklentisi (tr/en InfoPlist.strings)
Resources/               # simgeler, tr/en ServicesMenu.strings
Sources/Plan/
├── App.swift            # giriş: Notlarım penceresi, menü çubuğu simgesi, AppDelegate, Hizmetler
├── QuickCapture.swift   # küresel kısayol + seçili metni yakalama
├── ShortcutSettings.swift # kısayol değiştirme penceresi
├── QuickShare.swift     # Hızlı Paylaş: Bonjour + durum (ağ/dosya işi Rust'ta)
├── SharePanel.swift     # gelen dosyalar için cihaz seçme paneli
└── Notlarim/            # Models, Store, Services, ViewModel, Views, Support
rust/plan_core/          # not arama (std-only)
qshare_core/             # paylaşım/eşitleme çekirdeği (MyLauncher ve ATV Basic ile ortak)
```

**Rust çekirdeği:** ağır işler arayüze dokunmadan Rust'ta (yalnızca std) çalışır, Swift'e C ABI ile bağlanır. Arama, Türkçe/aksan duyarsız sadeleştirme, alma sunucusu (`/u /m /f /x /d`, hızlı paket `/b /g`), gönderme ve eşitleme Rust'tadır; Bonjour (`_qshare._tcp`) ve arayüz Swift'te kalır. `qshare_core` üç depoda ayrı kopyalar olarak durur; tek kaynaktan yönetmek için git submodule önerilir.

**Yerelleştirme:** tüm metinler `L("türkçe", "english")` ile (`Notlarim/Support/Localization.swift`); Hizmetler girişi `Resources/{tr,en}.lproj`, Paylaş eklentisi adı `ShareExtension/{tr,en}.lproj`.
