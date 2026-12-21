#!/bin/sh
set -eu

if [ "$#" -ne 1 ]; then
  echo "Kullanım: araclar/pr_yorumlar.sh <pr-no>" >&2
  exit 2
fi

PR_NO=$1
YZ_ARACLAR=${YZ_ARACLAR:-"$HOME/.yz-araclar"}
ARTIFACTS=$(python -I "$YZ_ARACLAR/ayar.py" --get artifacts_dizini)
HEDEF="$ARTIFACTS/pr/$PR_NO-yorumlar.md"
mkdir -p "$ARTIFACTS/pr"
DEPO=$(gh repo view --json nameWithOwner --jq .nameWithOwner)
SATIR=$(mktemp)
GENEL=$(mktemp)
GORUNUM=$(mktemp)
BIRLESIK=$(mktemp)
trap 'rm -f "$SATIR" "$GENEL" "$GORUNUM" "$BIRLESIK"' EXIT
gh pr view "$PR_NO" --comments >"$GORUNUM"
gh pr view "$PR_NO" --json comments >"$GENEL"
gh api "repos/$DEPO/pulls/$PR_NO/comments" --paginate >"$SATIR"
jq -s '[.[0].comments[] | select(.author.login == "gemini-code-assist")] + [.[1][] | select(.user.login == "gemini-code-assist[bot]")]' "$GENEL" "$SATIR" >"$BIRLESIK"
{
  printf '# PR %s Gemini Code Assist yorumları\n\n' "$PR_NO"
  jq -r '.[] | "### \(.path // "Genel yorum")\(if .line or .original_line then ":\(.line // .original_line)" else "" end)\n\n\(.body)\n"' "$BIRLESIK"
} >"$HEDEF"
YORUM=$(jq 'length' "$BIRLESIK")
SAYIM=$(jq -r '[.[].body | ascii_downcase] | {critical: map(select(test("critical"))) | length, high: map(select(test("high"))) | length, medium: map(select(test("medium"))) | length, low: map(select(test("low"))) | length} | to_entries | map(select(.value > 0) | "\(.key)=\(.value)") | join(" ")' "$BIRLESIK")
if [ -n "$SAYIM" ]; then
  printf 'yorum=%s %s\n' "$YORUM" "$SAYIM"
else
  printf 'yorum=%s\n' "$YORUM"
fi
