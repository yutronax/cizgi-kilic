#!/bin/sh
set -eu
if [ "$#" -ne 2 ]; then echo 'Kullanım: pr_ac.sh <dal-adı> "<başlık>"' >&2; exit 2; fi
DAL=$1
BASLIK=$2
YZ_ARACLAR=${YZ_ARACLAR:-"$HOME/.yz-araclar"}
if git diff --cached --quiet; then echo "HATA: Sahnelenmiş değişiklik yok." >&2; exit 1; fi
if [ "$(git branch --show-current)" != "$DAL" ]; then git switch -c "$DAL"; fi
git -c core.hooksPath="$YZ_ARACLAR/hooks" commit -m "$BASLIK"
git push -u origin "$DAL"
gh pr create --base master --title "$BASLIK" --body 'Kontroller pre-commit kancasıyla geçti.'
