#!/bin/bash

# Zenity tabanlı Grafik Kullanıcı Arayüzü (GUI)
gui_baslat() {
    while true; do
        local secim
        secim=$(zenity --list \
            --title="Pardus Dosya Izin Denetcisi (GUI)" \
            --text="Yapmak istediginiz islemi secin:" \
            --width=520 --height=340 \
            --column="Kod" --column="Islem Aciklamasi" \
            "1" "Riskli Dosyalari Tara" \
            "2" "Rapor Uret ve Dosyaya Kaydet" \
            "3" "Dosya Izni / Sahibi Degistir (chmod/chown)" \
            "4" "Dizine Izin Sablonu Uygula (755:644 vb.)" \
            "5" "Gunluk Otomatik Raporu Cron'a Ekle" \
            "6" "Otomatik Raporu Cron'dan Kaldir" 2>/dev/null)

        # Pencere kapatılırsa veya İptal'e basılırsa döngüden çık
        if [[ -z "$secim" ]]; then
            break
        fi

        case "$secim" in
            "1")
                local hedef
                hedef=$(zenity --file-selection --directory \
                    --title="Taranacak Dizini Secin" \
                    --filename="$HEDEF_DIZIN/" 2>/dev/null) || continue
                local gecici_cikti
                gecici_cikti=$(mktemp)
                if riskli_dosyalari_tara "$hedef" > "$gecici_cikti" 2>&1; then
                    zenity --text-info --title="Tarama Sonuclari ($hedef)" \
                        --width=650 --height=420 --filename="$gecici_cikti" 2>/dev/null
                else
                    zenity --error --title="Tarama Hatasi" --text="$(cat "$gecici_cikti")" 2>/dev/null
                fi
                rm -f "$gecici_cikti"
                ;;
            "2")
                local hedef
                hedef=$(zenity --file-selection --directory \
                    --title="Raporlanacak Dizini Secin" \
                    --filename="$HEDEF_DIZIN/" 2>/dev/null) || continue
                local sonuc
                if sonuc=$(rapor_uret "$hedef" 2>&1); then
                    zenity --info --title="Rapor Uretildi" --text="$sonuc" 2>/dev/null
                else
                    zenity --error --title="Rapor Hatasi" --text="$sonuc" 2>/dev/null
                fi
                ;;
            "3")
                local dosya izin sahip sonuc
                dosya=$(zenity --file-selection \
                    --title="Izni/Sahibi Degistirilecek Dosyayi Secin" \
                    --filename="$HEDEF_DIZIN/" 2>/dev/null) || continue
                izin=$(zenity --entry --title="Izin Kodu (chmod)" \
                    --text="Yeni izin kodunu girin (bos birakilabilir, orn: 644):" \
                    --entry-text="644" 2>/dev/null) || continue
                sahip=$(zenity --entry --title="Sahip Bilgisi (chown)" \
                    --text="Yeni sahip bilgisini girin (bos birakilabilir, orn: root:root):" 2>/dev/null) || continue
                if sonuc=$(izin_ve_sahip_degistir "$dosya" "$izin" "$sahip" 2>&1); then
                    zenity --info --title="Islem Basarili" --text="$sonuc" 2>/dev/null
                else
                    zenity --error --title="Islem Hatasi" --text="$sonuc" 2>/dev/null
                fi
                ;;
            "4")
                local hedef sablon sonuc
                hedef=$(zenity --file-selection --directory \
                    --title="Sablon Uygulanacak Dizini Secin" \
                    --filename="$HEDEF_DIZIN/" 2>/dev/null) || continue
                sablon=$(zenity --list --title="Izin Sablonu Secimi" \
                    --text="Uygulanacak izin sablonunu secin:" \
                    --width=450 --height=250 \
                    --column="Sablon" --column="Aciklama" \
                    "755:644" "Standart (Dizin: 755, Dosya: 644)" \
                    "750:640" "Grup Ozel (Dizin: 750, Dosya: 640)" \
                    "700:600" "Tam Gizli (Dizin: 700, Dosya: 600)" 2>/dev/null) || continue
                if sonuc=$(sablon_uygula "$hedef" "$sablon" 2>&1); then
                    zenity --info --title="Sablon Uygulandi" --text="$sonuc" 2>/dev/null
                else
                    zenity --error --title="Sablon Hatasi" --text="$sonuc" 2>/dev/null
                fi
                ;;
            "5")
                local sonuc
                if sonuc=$(cron_ekle 2>&1); then
                    zenity --info --title="Cron Zamanlama" --text="$sonuc" 2>/dev/null
                else
                    zenity --error --title="Cron Hatasi" --text="$sonuc" 2>/dev/null
                fi
                ;;
            "6")
                local sonuc
                if sonuc=$(cron_kaldir 2>&1); then
                    zenity --info --title="Cron Zamanlama" --text="$sonuc" 2>/dev/null
                else
                    zenity --error --title="Cron Hatasi" --text="$sonuc" 2>/dev/null
                fi
                ;;
        esac
    done
}