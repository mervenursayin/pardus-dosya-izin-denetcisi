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