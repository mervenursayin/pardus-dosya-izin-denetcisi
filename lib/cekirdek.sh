#!/bin/bash

# İşlem ve hataları tarih damgasıyla log dosyasına yazar
log_yaz() {
    local seviye="$1"
    local mesaj="$2"
    local tarih
    tarih=$(date '+%Y-%m-%d %H:%M:%S')
    
    mkdir -p "$(dirname "$LOG_DOSYASI")"
    echo "[$tarih] [$seviye] $mesaj" >> "$LOG_DOSYASI"
}

# Gerekli sistem araçlarının kurulu olup olmadığını denetler
bagimlilik_kontrol() {
    local araclar=("find" "grep" "awk" "sed" "whiptail" "zenity")
    for arac in "${araclar[@]}"; do
        if ! command -v "$arac" >/dev/null 2>&1; then
            echo "HATA: Gerekli paket eksik -> $arac" >&2
            log_yaz "HATA" "Eksik bagimlilik tespit edildi: $arac"
            return 1
        fi
    done
    return 0
}

# Root yetkisi gerektiren (chown vb.) işlemler öncesi yetki kontrolü
yetki_kontrol() {
    if [[ "$EUID" -ne 0 ]]; then
        echo "UYARI: Sahiplik (chown) islemi icin root (sudo) yetkisi gereklidir." >&2
        log_yaz "UYARI" "Yetkisiz chown denemesi engellendi (Kullanici: $USER)"
        return 1
    fi
    return 0
}


# Herkese yazılabilir, sahipsiz ve çalıştırılabilir betikleri tarar
riskli_dosyalari_tara() {
    local hedef="${1:-$HEDEF_DIZIN}"
    if [[ ! -d "$hedef" ]]; then
        echo "HATA: Gecersiz dizin -> $hedef" >&2
        log_yaz "HATA" "Tarama icin gecersiz dizin girildi: $hedef"
        return 1
    fi

    echo "=== HERKESE YAZILABILIR DOSYALAR (777 / o+w) ==="
    find "$hedef" -type f -perm -0002 2>>"$LOG_DOSYASI"

    echo -e "\n=== SAHIBI VEYA GRUBU OLMAYAN DOSYALAR ==="
    find "$hedef" \( -nouser -o -nogroup \) 2>>"$LOG_DOSYASI"

    echo -e "\n=== CALISTIRMA IZNI OLAN BETIKLER (Pipe + Regex) ==="
    find "$hedef" -type f -perm /111 2>>"$LOG_DOSYASI" | grep -E '\.(sh|py|pl|bash)$' | sort | uniq

    log_yaz "BILGI" "Riskli dosya taramasi tamamlandi: $hedef"
}

# Tarama sonucunu tarihli rapor dosyasına kaydeder
# Tarama sonucunu tarihli rapor dosyasına kaydeder
rapor_uret() {
    local hedef="${1:-$HEDEF_DIZIN}"
    local zaman_damgasi
    local rapor_dosyasi

    zaman_damgasi=$(date '+%Y%m%d_%H%M%S')
    rapor_dosyasi="$RAPOR_DIZINI/izin_raporu_${zaman_damgasi}.txt"
    mkdir -p "$RAPOR_DIZINI"

    if riskli_dosyalari_tara "$hedef" > "$rapor_dosyasi"; then
        echo "Rapor olusturuldu: $rapor_dosyasi"
        log_yaz "BILGI" "Rapor dosyasi uretildi: $rapor_dosyasi"
    else
        echo "HATA: Rapor olusturulamadi." >&2
        rm -f "$rapor_dosyasi"
        return 1
    fi
}

# Seçilen dosyanın izinlerini (chmod) ve sahibini (chown) değiştirir
izin_ve_sahip_degistir() {
    local hedef_dosya="$1"
    local yeni_izin="$2"
    local yeni_sahip="$3"

    if [[ ! -e "$hedef_dosya" ]]; then
        echo "HATA: Dosya bulunamadi -> $hedef_dosya" >&2
        log_yaz "HATA" "Degisiklik icin dosya bulunamadi: $hedef_dosya"
        return 1
    fi

    # İzin değiştirme (girildiyse)
    if [[ -n "$yeni_izin" ]]; then
        if [[ ! "$yeni_izin" =~ ^[0-7]{3,4}$ ]]; then
            echo "HATA: Gecersiz izin formati (Ornek: 644 veya 755)" >&2
            return 1
        fi
        if chmod "$yeni_izin" "$hedef_dosya" 2>>"$LOG_DOSYASI"; then
            echo "Izin guncellendi ($yeni_izin): $hedef_dosya"
            log_yaz "BILGI" "chmod $yeni_izin uygulandi -> $hedef_dosya"
        else
            echo "HATA: chmod islemi basarisiz oldu." >&2
            return 1
        fi
    fi

    # Sahip değiştirme (girildiyse ve root yetkisi varsa)
    if [[ -n "$yeni_sahip" ]]; then
        if ! yetki_kontrol; then
            return 1
        fi
        if chown "$yeni_sahip" "$hedef_dosya" 2>>"$LOG_DOSYASI"; then
            echo "Sahip guncellendi ($yeni_sahip): $hedef_dosya"
            log_yaz "BILGI" "chown $yeni_sahip uygulandi -> $hedef_dosya"
        else
            echo "HATA: chown islemi basarisiz oldu." >&2
            return 1
        fi
    fi
}

# Bir dizine önceden tanımlı şablonu (dizinler:dosyalar, örn: 755:644) uygular
sablon_uygula() {
    local hedef_dizin="${1:-$HEDEF_DIZIN}"
    local sablon="${2:-$VARSAYILAN_SABLON}"
    local dizin_izni="${sablon%%:*}"
    local dosya_izni="${sablon##*:}"

    if [[ ! -d "$hedef_dizin" ]]; then
        echo "HATA: Hedef dizin bulunamadi -> $hedef_dizin" >&2
        return 1
    fi

    if [[ ! "$sablon" =~ ^[0-7]{3}:[0-7]{3}$ ]]; then
        echo "HATA: Gecersiz sablon formati (Beklenen: 755:644)" >&2
        return 1
    fi

    if find "$hedef_dizin" -type d -exec chmod "$dizin_izni" {} + 2>>"$LOG_DOSYASI" && \
       find "$hedef_dizin" -type f -exec chmod "$dosya_izni" {} + 2>>"$LOG_DOSYASI"; then
        echo "Sablon basariyla uygulandi ($sablon) -> $hedef_dizin"
        log_yaz "BILGI" "Sablon ($sablon) uygulandi: $hedef_dizin"
    else
        echo "HATA: Sablon uygulanirken hata olustu." >&2
        return 1
    fi
}

# Rapor üretme işlevini crontab'a ekler (Her gün 09:00)
cron_ekle() {
    local betik_yolu
    betik_yolu="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/denetci.sh"
    local cron_satiri="0 9 * * * $betik_yolu --rapor"

    if crontab -l 2>/dev/null | grep -Fq "$betik_yolu --rapor"; then
        echo "BILGI: Cron gorevi zaten tanimli."
        return 0
    fi

    if (crontab -l 2>/dev/null; echo "$cron_satiri") | crontab - 2>>"$LOG_DOSYASI"; then
        echo "Cron gorevi eklendi: $cron_satiri"
        log_yaz "BILGI" "Crontab gorevi eklendi: $cron_satiri"
    else
        echo "HATA: Cron gorevi eklenemedi." >&2
        return 1
    fi
}

# Betiğe ait cron görevini crontab'dan kaldırır
cron_kaldir() {
    local betik_yolu
    betik_yolu="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/denetci.sh"

    if ! crontab -l 2>/dev/null | grep -Fq "$betik_yolu --rapor"; then
        echo "BILGI: Kaldirilacak aktif cron gorevi bulunamadi."
        return 0
    fi

    if crontab -l 2>/dev/null | grep -Fv "$betik_yolu --rapor" | crontab - 2>>"$LOG_DOSYASI"; then
        echo "Cron gorevi kaldirildi."
        log_yaz "BILGI" "Crontab gorevi kaldirildi"
    else
        echo "HATA: Cron gorevi kaldirilamadi." >&2
        return 1
    fi
}