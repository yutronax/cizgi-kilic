#!/bin/sh
set -eu
HEDEF=${YZ_ARACLAR:-"$HOME/.yz-araclar"}
MEVCUT=$(git config --global --get core.hooksPath || true)
if [ "$MEVCUT" = "$HEDEF/hooks" ] || [ "$MEVCUT" = "~/.yz-araclar/hooks" ]; then
  git config --global --unset core.hooksPath
fi
echo "Git ayarı kaldırıldı. Dosyaları silmek için: $HEDEF"
