#!/bin/bash

# Betiğin bulunduğu dizini bul ve yapılandırmayı yükle
BETIK_DIZINI="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
AYAR_DOSYASI="$BETIK_DIZINI/ayarlar.conf"

if [[ ! -f "$AYAR_DOSYASI" ]]; then
    echo "HATA: ayarlar.conf bulunamadi!" >&2
    exit 1
fi

source "$AYAR_DOSYASI"
source "$BETIK_DIZINI/lib/cekirdek.sh"

# Başlangıçta bağımlılıkları denetle
if ! bagimlilik_kontrol; then
    exit 1
fi

log_yaz "BILGI" "Denetci baslatildi (Parametre: ${1:-yok})"
echo "Sistem kontrolleri basarili. Log kaydedildi: $LOG_DOSYASI"