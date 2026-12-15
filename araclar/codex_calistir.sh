#!/bin/sh
# Codex'i YALNIZ web taramasına bağlı bir istemle çalıştırır (kullanıcı kararı 2026-12-15).
# Kullanım: sh araclar/codex_calistir.sh <istem.md> <cikti.md>
set -e
KOK=$(cd "$(dirname "$0")/.." && pwd)
python -I "$KOK/araclar/tarama_denetle.py" "$1" || { echo "CODEX ÇALIŞTIRILMADI: önce web taraması (araclar/web_tarama.py)." >&2; exit 3; }
C=$(ls "$LOCALAPPDATA"/OpenAI/Codex/bin/*/codex.exe | head -1)
set +e
"$C" exec -s workspace-write --skip-git-repo-check --ephemeral -c model_reasoning_effort=low -C "$KOK" -o "$2" - < "$1" > "${2%.md}.err.txt" 2>&1
KOD=$?
if grep -qiE "usage limit|rate limit|quota" "${2%.md}.err.txt"; then
  echo "CODEX KOTA DOLU — hiçbir dosya değişmedi. Bu turu agy ile çalıştır: sh araclar/agy_calistir.sh <istem> <cikti> (o da dolarsa Haiku). $(grep -oiE 'try again at [0-9: APM]+' "${2%.md}.err.txt" | head -1)" >&2
  exit 4
fi
echo "codex exit=$KOD"
exit $KOD
