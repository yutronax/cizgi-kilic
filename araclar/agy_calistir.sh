#!/bin/sh
# Antigravity CLI (agy) yazıcısı — Codex kotası dolunca 2. sıra (kullanıcı kararı 2026-12-15: Codex → agy → Haiku).
# Codex sarıcısıyla aynı kural: istem web taramasına bağlı değilse çalışmaz.
# Kullanım: sh araclar/agy_calistir.sh <istem.md> <cikti.md>
set -e
KOK=$(cd "$(dirname "$0")/.." && pwd)
# Referans kod kuralı (kullanıcı kararı 2026-12-18): istemde REFERANS: <repo/url> ya da REFERANS: YOK - <gerekçe> satırı zorunlu.
grep -qE "^REFERANS: *(https?://|github\.com/|YOK *- *.{10,})" "$1" || { echo "CODEX ÇALIŞTIRILMADI: istemde REFERANS: <github/url> ya da REFERANS: YOK - <gerekçe> satırı yok (önce referans kod bul)." >&2; exit 5; }
python -I "$KOK/araclar/tarama_denetle.py" "$1" || { echo "AGY ÇALIŞTIRILMADI: önce web taraması (araclar/web_tarama.py)." >&2; exit 3; }
A="$LOCALAPPDATA/agy/bin/agy.exe"
[ -x "$A" ] || { echo "AGY YOK: $A bulunamadı. Haiku'ya ver." >&2; exit 4; }
set +e
cd "$KOK"
"$A" -p "$(cat "$KOK/araclar/yazici_kisa.txt" "$1")" --model gemini-4-hydrogen-low --effort low --mode accept-edits --sandbox --settings "$KOK/araclar/agy_izin.json" \
  --output-format text --print-timeout 30m > "$2" 2> "${2%.md}.err.txt"
KOD=$?
if grep -qiE "quota|rate limit|usage limit|limit reached|exhausted" "${2%.md}.err.txt" "$2"; then
  echo "AGY KOTA DOLU — bu turu Haiku alt ajanına ver (effort low)." >&2
  exit 4
fi
if grep -q "no output produced" "$2" "${2%.md}.err.txt"; then echo "AGY ÇIKTI YOK (izin reddi?) — err dosyasına bak." >&2; exit 5; fi
echo "agy exit=$KOD"
exit $KOD
