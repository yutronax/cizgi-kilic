#!/bin/sh
set -eu
KAYNAK=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
HEDEF=${YZ_ARACLAR:-"$HOME/.yz-araclar"}
MEVCUT=$(git config --global --get core.hooksPath || true)
# Git Bash on Windows: git yazdığı "C:/..." biçimini /c/... ile karşılaştırmak için normalize et.
yol_norm() {
  if command -v cygpath >/dev/null 2>&1; then
    cygpath -u "$1" 2>/dev/null || printf '%s' "$1"
  else
    printf '%s' "$1"
  fi
}
if [ -n "$MEVCUT" ] && [ "$(yol_norm "$MEVCUT")" != "$(yol_norm "$HEDEF/hooks")" ] && [ "$MEVCUT" != "~/.yz-araclar/hooks" ]; then
  echo "UYARI: core.hooksPath zaten ayarlı: $MEVCUT; değiştirilmedi." >&2
  exit 2
fi
mkdir -p "$HEDEF"
cp -R "$KAYNAK/." "$HEDEF/"
chmod +x "$HEDEF/hooks/pre-commit" "$HEDEF"/*.sh
git config --global core.hooksPath "$HEDEF/hooks"
echo "Kuruldu: $HEDEF"
