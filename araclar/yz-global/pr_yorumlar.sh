#!/bin/sh
set -eu
if [ "$#" -ne 1 ]; then echo "Kullanım: pr_yorumlar.sh <pr-no>" >&2; exit 2; fi
PR_NO=$1
YZ_ARACLAR=${YZ_ARACLAR:-"$HOME/.yz-araclar"}
ARTIFACTS=$(python -I "$YZ_ARACLAR/ayar.py" --get artifacts_dizini)
HEDEF="$ARTIFACTS/pr/$PR_NO-yorumlar.md"
mkdir -p "$ARTIFACTS/pr"
DEPO=$(gh repo view --json nameWithOwner --jq .nameWithOwner)
GENEL=$(mktemp)
SATIR=$(mktemp)
trap 'rm -f "$GENEL" "$SATIR"' EXIT
gh pr view "$PR_NO" --json comments >"$GENEL"
gh api "repos/$DEPO/pulls/$PR_NO/comments" --paginate >"$SATIR"
python - "$PR_NO" "$GENEL" "$SATIR" "$HEDEF" <<'PY'
import json, sys
pr, genel_yolu, satir_yolu, hedef = sys.argv[1:]
genel = json.load(open(genel_yolu, encoding="utf-8")).get("comments", [])
satir = json.load(open(satir_yolu, encoding="utf-8"))
yorumlar = [x for x in genel if x.get("author", {}).get("login") == "gemini-code-assist"]
yorumlar += [x for x in satir if x.get("user", {}).get("login") == "gemini-code-assist[bot]"]
with open(hedef, "w", encoding="utf-8") as f:
    f.write(f"# PR {pr} Gemini Code Assist yorumları\n\n")
    for x in yorumlar:
        yer = x.get("path") or "Genel yorum"
        satir_no = x.get("line") or x.get("original_line")
        f.write(f"### {yer}{':' + str(satir_no) if satir_no else ''}\n\n{x.get('body', '')}\n\n")
metin = "\n".join(str(x.get("body", "")).lower() for x in yorumlar)
sayim = [f"{ad}={metin.count(ad)}" for ad in ("critical", "high", "medium", "low") if ad in metin]
print(f"yorum={len(yorumlar)}" + (" " + " ".join(sayim) if sayim else ""))
PY
