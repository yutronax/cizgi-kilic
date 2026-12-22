#!/bin/sh
set -eu
HEDEF=${YZ_ARACLAR:-"$HOME/.yz-araclar"}
MEVCUT=$(git config --global --get core.hooksPath || true)
yol_norm() {
  if command -v cygpath >/dev/null 2>&1; then
    cygpath -u "$1" 2>/dev/null || printf '%s' "$1"
  else
    printf '%s' "$1"
  fi
}
if [ -n "$MEVCUT" ] && { [ "$(yol_norm "$MEVCUT")" = "$(yol_norm "$HEDEF/hooks")" ] || [ "$MEVCUT" = "~/.yz-araclar/hooks" ]; }; then
  git config --global --unset core.hooksPath
fi
echo "Git ayarı kaldırıldı. Dosyaları silmek için: $HEDEF"
