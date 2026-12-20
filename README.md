# 🛡️ Pardus Dosya İzin Denetçisi (BLM0365 Dönem Projesi)

Bu proje, **BLM0365 Linux Araçları ve Kabuk Programlama** dersi 2026-2027 Güz Dönemi kapsamında **Pardus** işletim sistemi için geliştirilmiş modüler bir sistem yönetim ve güvenlik denetim aracıdır.

Aracın temel amacı; belirlenen dizin ağaçlarında güvenlik zafiyeti oluşturabilecek dosya izinlerini tespit etmek, hatalı izin ve sahiplikleri düzeltmek, kurumsal izin şablonları uygulamak ve bu işlemleri **CLI (Komut Satırı)**, **TUI (Terminal Arayüzü - Whiptail)** ve **GUI (Grafik Arayüz - Zenity)** olmak üzere üç farklı kipte tek bir çekirdek yapı üzerinden sunmaktır.

---

## 🎥 Tanıtım ve Kullanım Videosu

Projenin Pardus üzerindeki kurulumunu, kod yapısını ve üç çalışma kipinin (CLI, TUI, GUI) canlı testlerini içeren tanıtım videosuna aşağıdaki bağlantıdan ulaşabilirsiniz:

* **YouTube Video Bağlantısı:** [(https://www.youtube.com/@MerveNur_Say%C4%B1n)]

---

## 📌 Seçilen Modül ve Temel İşlevler (Modül 3.7: Dosya İzin Denetçisi)

1. **Riskli Dosya Taraması:**
   * Herkese yazılabilir (`777` / `o+w`) dosyaların tespiti.
   * Sistemde geçerli bir sahibi veya grubu bulunmayan (`-nouser` / `-nogroup`) sahipsiz dosyaların tespiti.
   * Çalıştırma iznine (`+x`) sahip betik dosyalarının (`.sh`, `.py`, `.pl`, `.bash`) düzenli ifadeler ve pipe zinciriyle listelenmesi.
2. **İzin ve Sahiplik Yönetimi:**
   * Seçilen dosya veya dizinlerin erişim izinlerini (`chmod`) ve sahiplik bilgilerini (`chown`) güvenli yetki kontrolleriyle güncelleme.
3. **Hazır İzin Şablonları Uygulama:**
   * Belirlenen bir dizin ağacındaki tüm alt dizinlere ve dosyalara standart güvenlik şablonları (`755:644`, `750:640`, `700:600`) uygulama.
4. **Raporlama ve Otomatik Zamanlama (`cron`):**
   * Tarama sonuçlarını tarih damgalı metin dosyalarına (`.txt`) kaydetme ve günlük otomatik denetim görevini `crontab`'a ekleyip kaldırma.

---

## 📂 Proje Dizin Yapısı

Kod tekrarını önlemek amacıyla iş mantığı ile kullanıcı arayüzleri birbirinden ayrılmıştır; üç çalışma kipi de aynı çekirdek fonksiyonları çağırır:

```text
pardus-dosya-izin-denetcisi/
├── denetci.sh              # Ana çalıştırılabilir betik ve CLI parametre yönlendiricisi
├── ayarlar.conf            # Varsayılan hedef dizin, log yolu ve izin şablonları yapılandırması
├── lib/
│   ├── cekirdek.sh         # Tarama, raporlama, chmod/chown, şablon, log ve cron fonksiyonları
│   ├── tui.sh              # Whiptail tabanlı terminal kullanıcı arayüzü (TUI)
│   └── gui.sh              # Zenity tabanlı grafik kullanıcı arayüzü (GUI)
├── ekran_goruntuleri/      # CLI, TUI ve GUI kiplerine ait Pardus ekran görüntüleri
├── raporlar/               # Üretilen tarih damgalı denetim raporları ve denetci.log
└── test_ortami/            # İzin ve sahiplik testleri için örnek çalışma dizini

⚙️ Gereksinimler ve Kurulum Adımları

Proje Pardus 25.2 (XFCE) ortamında geliştirilmiş ve test edilmiştir.
1. Sistem Bağımlılıklarının Kurulumu

Aracın sorunsuz çalışması için aşağıdaki paketlerin sistemde yüklü olması gerekir:

    bash, findutils, grep, coreutils (Sistemde varsayılan olarak gelir)

    whiptail (TUI arayüzü için)

    zenity (GUI arayüzü için)

    cron (Zamanlanmış raporlama görevleri için)

Eksik paketleri tek komutla kurmak için:
sudo apt update && sudo apt install -y git whiptail zenity cron

2. Projenin İndirilmesi ve Çalıştırılması

git clone [https://github.com/mervenursayin/pardus-dosya-izin-denetcisi.git](https://github.com/mervenursayin/pardus-dosya-izin-denetcisi.git)
cd pardus-dosya-izin-denetcisi
chmod +x denetci.sh

🚀 Kullanım Kılavuzu ve Ekran Görüntüleri
1. Komut Satırı Kipi (CLI)
![CLI Kullanımı](ekran_goruntuleri/cli_kullanim.png)

Arayüz açmadan doğrudan parametrelerle çalışır; otomasyon ve cron görevleri için uygundur:

Bash

# Yardım menüsünü görüntüler
./denetci.sh --help

# Varsayılan veya belirtilen dizindeki riskli dosyaları tarar
./denetci.sh --tara ./test_ortami

# Tarama sonuçlarını raporlar/ klasörüne tarih damgasıyla kaydeder
./denetci.sh --rapor ./test_ortami

# Belirli bir dosyanın iznini ve sahibini değiştirir
./denetci.sh --degistir ./test_ortami/herkese_yazilabilir.txt 644

# Bir dizine hazır izin şablonu uygular (Dizin: 755, Dosya: 644)
./denetci.sh --sablon ./test_ortami 755:644

# Günlük otomatik raporu crontab'a ekler / kaldırır
./denetci.sh --cron-ekle
./denetci.sh --cron-kaldir

```
2. Terminal Kullanıcı Arayüzü (TUI - Whiptail)
![TUI Menüsü](ekran_goruntuleri/tui_menu.png)

SSH bağlantılarında veya grafik ortamın bulunmadığı sunucularda etkileşimli terminal menüsü sunar:
```Bash

./denetci.sh --tui
```
3. Grafik Kullanıcı Arayüzü (GUI - Zenity)
![CLI Kullanımı](ekran_goruntuleri/gui_pencere.png)

Masaüstü kullanıcıları için dosya/dizin seçici pencereler ve görsel bildirimlerle kolay kullanım sağlar:
```Bash

./denetci.sh --gui
```
## 📋 Zorunlu Özellikler ve Kod Karşılıkları Tablosu

Proje yönergesinin 4. bölümünde belirtilen tüm zorunlu teknik gereksinimlerin kod içerisindeki dosya ve satır karşılıkları aşağıda listelenmiştir:

| No | Zorunlu Özellik | İlgili Dosya | Satır Aralığı | Kod İçerisindeki Karşılığı ve Açıklama |
| :--- | :--- | :--- | :--- | :--- |
| **1** | **Üç çalışma kipi** | `denetci.sh`<br>`lib/tui.sh`<br>`lib/gui.sh` | `denetci.sh: 36-65`<br>`tui.sh: 4-71`<br>`gui.sh: 4-100` | `--tara/--rapor` (CLI), `--tui` (`whiptail`) ve `--gui` (`zenity`) kipleri parametre ile seçilir ve aynı çekirdek fonksiyonları çağırır. |
| **2** | **Cron ile zamanlama** | `lib/cekirdek.sh` | `Satır 150-186` | `cron_ekle()` (Satır 150) ve `cron_kaldir()` (Satır 170) fonksiyonları ile `--rapor` işlevi `crontab`'a eklenip çıkarılır. |
| **3** | **Günlük (log) tutma** | `lib/cekirdek.sh` | `Satır 4-12` | `log_yaz()` fonksiyonu ile tüm işlemler ve hata çıktıları (`2>>`) zaman damgasıyla `raporlar/denetci.log` dosyasına kaydedilir. |
| **4** | **Fonksiyonlar (En az 3)** | `lib/cekirdek.sh` | `Satır 4-186` | `log_yaz`, `bagimlilik_kontrol`, `yetki_kontrol`, `riskli_dosyalari_tara`, `rapor_uret`, `izin_ve_sahip_degistir`, `sablon_uygula`, `cron_ekle`, `cron_kaldir` (9 fonksiyon). |
| **5** | **Koşul ve döngüler** | `denetci.sh`<br>`lib/cekirdek.sh`<br>`lib/tui.sh`<br>`lib/gui.sh` | `denetci.sh: 36-65`<br>`cekirdek.sh: 17-24`<br>`tui.sh: 5-70`<br>`gui.sh: 5-99` | `case` (CLI ve menü seçimi), `if` (hata/yetki kontrolleri), `for` (bağımlılık denetimi) ve `while` (arayüz menü döngüleri). |
| **6** | **Dizi (Bash Array)** | `ayarlar.conf`<br>`lib/cekirdek.sh` | `ayarlar.conf: 7`<br>`cekirdek.sh: 16` | `IZIN_SABLONLARI=("755:644" "750:640" "700:600")` ve `araclar=("find" "grep" ...)` dizileri. |
| **7** | **Pipe zinciri (En az 3)** | `lib/cekirdek.sh` | `Satır 54` | `find "$hedef" -type f -perm /111 \| grep -E '\.(sh\|py\|pl\|bash)$' \| sort \| uniq` (4 komutlu pipe zinciri). |
| **8** | **Düzenli ifade (Regex)** | `lib/cekirdek.sh` | `Satır 54, 93, 134` | Betik uzantılarını filtrelemek için `grep -E` ve izin/şablon formatlarını (`^[0-7]{3,4}$`) doğrulamak için regex kullanımı. |
| **9** | **Ayarlar dosyası** | `ayarlar.conf`<br>`denetci.sh` | `ayarlar.conf: 1-8`<br>`denetci.sh: 13` | Hedef dizin, rapor dizini, log dosyası ve varsayılan şablon ayarları `ayarlar.conf` dosyasından `source` ile okunur. |
| **10** | **Hata ve yetki kontrolü** | `lib/cekirdek.sh`<br>`denetci.sh` | `cekirdek.sh: 15-36`<br>`denetci.sh: 6-9, 20-22` | Eksik paket (`command -v`), root yetkisi (`$EUID`), geçersiz dizin/parametre ve komut çıkış kodları kontrol edilerek anlaşılır hata mesajları verilir. |

