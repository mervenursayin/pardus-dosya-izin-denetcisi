#!/bin/bash

BETIK_DIZINI="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
AYAR_DOSYASI="$BETIK_DIZINI/ayarlar.conf"

if [[ ! -f "$AYAR_DOSYASI" ]]; then
    echo "HATA: ayarlar.conf bulunamadi!" >&2
    exit 1
fi

# shellcheck source=ayarlar.conf
source "$AYAR_DOSYASI"
# shellcheck source=lib/cekirdek.sh
source "$BETIK_DIZINI/lib/cekirdek.sh"
# shellcheck source=lib/tui.sh
source "$BETIK_DIZINI/lib/tui.sh"
# shellcheck source=lib/gui.sh
source "$BETIK_DIZINI/lib/gui.sh"

if ! bagimlilik_kontrol; then
    exit 1
fi

yardim_goster() {
    echo "Kullanim: $0 [SECENEK] [PARAMETRELER]"
    echo "  --tara [dizin]              Riskli dosyalari tarar"
    echo "  --rapor [dizin]             Tarama sonucunu rapor dosyasina yazar"
    echo "  --degistir <dosya> [izin] [sahip]  Izin (chmod) veya sahip (chown) degistirir"
    echo "  --sablon [dizin] [755:644]  Onceden tanimli izin sablonu uygular"
    echo "  --cron-ekle                 Gunluk otomatik raporu crontab'a ekler"
    echo "  --cron-kaldir               Otomatik raporu crontab'dan kaldirir"
    echo "  --tui                       Terminal arayuzunu (whiptail) acar"
    echo "  --gui                       Grafik arayuzu (zenity) acar"
}

case "$1" in
    --tara)
        riskli_dosyalari_tara "$2"
        ;;
    --rapor)
        rapor_uret "$2"
        ;;
    --degistir)
        izin_ve_sahip_degistir "$2" "$3" "$4"
        ;;
    --sablon)
        sablon_uygula "$2" "$3"
        ;;
    --cron-ekle)
        cron_ekle
        ;;
    --cron-kaldir)
        cron_kaldir
        ;;
    --tui)
        tui_baslat
        ;;
    --gui)
        gui_baslat
        ;;
    *)
        yardim_goster
        exit 1
        ;;
esac