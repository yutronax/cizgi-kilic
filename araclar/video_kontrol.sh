#!/bin/sh
# Oyunu kaydeder, mp4 yapar, eşit aralıklı kareleri EVREN'e verip sorunları anlattırır.
# Kullanım: sh araclar/video_kontrol.sh <cikti_klasoru> <saniye> "<ek soru>" [oyun argümanları...]
set -e
KOK="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$1"; SN="$2"; EK="$3"; shift 3
[ $# -eq 0 ] && set -- --host --demo
mkdir -p "$OUT/kareler"; rm -f "$OUT/kareler/"*.png
ABS=$(cygpath -m "$(cd "$OUT" && pwd)")
godot --path "$KOK/godot" --write-movie "$ABS/kareler/k.png" --fixed-fps 30 --quit-after $((SN*30)) -- "$@" > "$OUT/oyun.log" 2>&1 || true
ffmpeg -y -loglevel error -framerate 30 -i "$ABS/kareler/k%08d.png" -vf "scale=960:-2" -pix_fmt yuv420p "$ABS/video.mp4"
N=$(ls "$OUT/kareler" | wc -l); SEC=""
for i in 1 2 3 4 5 6 7 8; do f=$(printf "%s/kareler/k%08d.png" "$OUT" $(( (N-1)*i/8 ))); [ -f "$f" ] && SEC="$SEC $f"; done
echo "HATA_SAYISI=$(grep -ciE 'SCRIPT ERROR|error' "$OUT/oyun.log" || true)  KARE=$N  VIDEO=$OUT/video.mp4"
python -I "$KOK/araclar/kare_kontrol.py" --soru "Bunlar oyun videosundan zaman sırasıyla 8 kare (kuş bakışı, Godot). Bir QA testçisi gibi görsel SORUNLARI madde madde anlat: hizasız/eğik modeller, istenmeyen çizgi/dikiş, titreme belirtisi, kaybolan/üst üste binen nesneler, okunmayan HUD. Kare numarası ver. $EK Sonda SORUN_YOK ya da SORUN_VAR yaz." $SEC
rm -rf "$OUT/kareler"
