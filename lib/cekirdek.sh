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