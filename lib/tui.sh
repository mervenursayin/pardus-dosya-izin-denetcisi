#!/bin/bash

# Whiptail tabanlı Terminal Kullanıcı Arayüzü (TUI)
tui_baslat() {
    while true; do
        local secim
        secim=$(whiptail --title "Pardus Dosya Izin Denetcisi (TUI)" \
            --menu "Yapmak istediginiz islemi secin:" 18 65 7 \
            "1" "Riskli Dosyalari Tara" \
            "2" "Rapor Uret ve Dosyaya Kaydet" \
            "3" "Dosya Izni / Sahibi Degistir (chmod/chown)" \
            "4" "Dizine Izin Sablonu Uygula (755:644 vb.)" \
            "5" "Gunluk Otomatik Raporu Cron'a Ekle" \
            "6" "Otomatik Raporu Cron'dan Kaldir" \
            "0" "Cikis" 3>&1 1>&2 2>&3)

        # İptal veya ESC tuşuna basılırsa çık
        if [[ $? -ne 0 ]] || [[ "$secim" == "0" ]]; then
            break
        fi

        case "$secim" in
            "1")
                local hedef
                hedef=$(whiptail --inputbox "Taranacak dizin yolunu girin:" 10 60 "$HEDEF_DIZIN" 3>&1 1>&2 2>&3) || continue
                local gecici_cikti
                gecici_cikti=$(mktemp)
                if riskli_dosyalari_tara "$hedef" > "$gecici_cikti" 2>&1; then
                    whiptail --title "Tarama Sonuclari" --scrolltext --textbox "$gecici_cikti" 20 75
                else
                    whiptail --title "Hata" --msgbox "$(cat "$gecici_cikti")" 10 60
                fi
                rm -f "$gecici_cikti"
                ;;
            "2")
                local hedef
                hedef=$(whiptail --inputbox "Raporlanacak dizin yolunu girin:" 10 60 "$HEDEF_DIZIN" 3>&1 1>&2 2>&3) || continue
                local sonuc
                sonuc=$(rapor_uret "$hedef" 2>&1)
                whiptail --title "Rapor Durumu" --msgbox "$sonuc" 10 65
                ;;
            "3")
                local dosya izin sahip sonuc
                dosya=$(whiptail --inputbox "Hedef dosya yolunu girin:" 10 60 "$HEDEF_DIZIN/herkese_yazilabilir.txt" 3>&1 1>&2 2>&3) || continue
                izin=$(whiptail --inputbox "Yeni izin kodu (bos birakilabilir, orn: 644):" 10 60 "644" 3>&1 1>&2 2>&3) || continue
                sahip=$(whiptail --inputbox "Yeni sahip (bos birakilabilir, orn: root:root):" 10 60 "" 3>&1 1>&2 2>&3) || continue
                sonuc=$(izin_ve_sahip_degistir "$dosya" "$izin" "$sahip" 2>&1)
                whiptail --title "Islem Sonucu" --msgbox "$sonuc" 10 65
                ;;
            "4")
                local hedef sablon sonuc
                hedef=$(whiptail --inputbox "Sablon uygulanacak dizin:" 10 60 "$HEDEF_DIZIN" 3>&1 1>&2 2>&3) || continue
                sablon=$(whiptail --menu "Uygulanacak izin sablonunu secin:" 15 60 3 \
                    "755:644" "Standart (Dizin: 755, Dosya: 644)" \
                    "750:640" "Grup Ozel (Dizin: 750, Dosya: 640)" \
                    "700:600" "Tam Gizli (Dizin: 700, Dosya: 600)" 3>&1 1>&2 2>&3) || continue
                sonuc=$(sablon_uygula "$hedef" "$sablon" 2>&1)
                whiptail --title "Sablon Sonucu" --msgbox "$sonuc" 10 65
                ;;
            "5")
                local sonuc
                sonuc=$(cron_ekle 2>&1)
                whiptail --title "Cron Ekleme" --msgbox "$sonuc" 10 65
                ;;
            "6")
                local sonuc
                sonuc=$(cron_kaldir 2>&1)
                whiptail --title "Cron Kaldirma" --msgbox "$sonuc" 10 65
                ;;
        esac
    done
}