#!/bin/sh
set -eu
KAYNAK=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
HEDEF=${YZ_ARACLAR:-"$HOME/.yz-araclar"}
MEVCUT=$(git config --global --get core.hooksPath || true)
if [ -n "$MEVCUT" ] && [ "$MEVCUT" != "$HEDEF/hooks" ] && [ "$MEVCUT" != "~/.yz-araclar/hooks" ]; then
  echo "UYARI: core.hooksPath zaten ayarlı: $MEVCUT; değiştirilmedi." >&2
  exit 2
fi
mkdir -p "$HEDEF"
cp -R "$KAYNAK/." "$HEDEF/"
chmod +x "$HEDEF/hooks/pre-commit" "$HEDEF"/*.sh
git config --global core.hooksPath "$HEDEF/hooks"
echo "Kuruldu: $HEDEF"
