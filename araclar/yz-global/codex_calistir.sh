#!/bin/sh
# Codex'i YALNIZ web taramasına bağlı bir istemle çalıştırır (kullanıcı kararı 2026-12-15).
# Kullanım: sh araclar/codex_calistir.sh <istem.md> <cikti.md>
set -e
KOK=$(git rev-parse --show-toplevel)
YZ_ARACLAR=${YZ_ARACLAR:-"$HOME/.yz-araclar"}
# Referans kod kuralı (kullanıcı kararı 2026-12-18): istemde REFERANS: <repo/url> ya da REFERANS: YOK - <gerekçe> satırı zorunlu.
grep -qE "^REFERANS: *(https?://|github\.com/|YOK *- *.{10,})" "$1" || { echo "CODEX ÇALIŞTIRILMADI: istemde REFERANS: <github/url> ya da REFERANS: YOK - <gerekçe> satırı yok (önce referans kod bul)." >&2; exit 5; }
python -I "$YZ_ARACLAR/tarama_denetle.py" "$1" || { echo "CODEX ÇALIŞTIRILMADI: önce web taraması." >&2; exit 3; }
C=$(ls "$LOCALAPPDATA"/OpenAI/Codex/bin/*/codex.exe | head -1)
set +e
cat "$YZ_ARACLAR/yazici_kisa.txt" "$1" > "$KOK/.git/codex_istem.tmp"
"$C" exec -s danger-full-access --skip-git-repo-check --ephemeral -c model_reasoning_effort=low -c model_verbosity=low -C "$KOK" -o "$2" - < "$KOK/.git/codex_istem.tmp" > "${2%.md}.err.txt" 2>&1
KOD=$?
if grep -qiE "usage limit|rate limit|quota" "${2%.md}.err.txt"; then
  echo "CODEX KOTA DOLU — hiçbir dosya değişmedi. Bu turu agy ile çalıştır: sh araclar/agy_calistir.sh <istem> <cikti> (o da dolarsa Haiku). $(grep -oiE 'try again at [0-9: APM]+' "${2%.md}.err.txt" | head -1)" >&2
  exit 4
fi
echo "codex exit=$KOD"
exit $KOD
