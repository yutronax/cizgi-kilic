"""Claude (ana oturum) proje kodunu OKUYAMAZ — kullanıcı kararı 2026-12-15.

Claude'un işi: kurallar, görev gönderimi (Codex/Haiku/web modelleri) ve test doğrulaması.
Engellenen: godot/ altındaki kod dosyalarını (.gd .gdshader .gdshaderinc .tscn .tres) Read/Grep/Glob
ile ya da Bash'te cat/sed/head/tail/grep/awk/less/more/type/Get-Content ile okumak veya düzenlemek.
Serbest: testleri/oyunu çalıştırmak (godot ...), git, araclar/ betikleri, DURUM.md, artifacts/ metinleri.
Alt ajanlar (Haiku/Codex yazıcıları) etkilenmez: girdide agent_id varsa izin verilir.
"""
import json, re, sys
sys.stdout.reconfigure(encoding="utf-8")

KOD = r"godot[\\/][^\s'\"]*\.(gd|gdshader|gdshaderinc|tscn|tres)\b"
OKUYUCU = r"(^|[;&|(\s])(cat|sed|head|tail|grep|egrep|rg|awk|less|more|type|Get-Content|gc|Select-String|nl|bat|xxd|od)\b"


def red(neden):
    print(json.dumps({"hookSpecificOutput": {"hookEventName": "PreToolUse", "permissionDecision": "deny",
        "permissionDecisionReason": "KOD KİLİDİ (kullanıcı kararı): Claude proje kodunu okumaz/düzenlemez. " + neden +
        " İşi Haiku/Codex'e ver ya da web modeline (araclar/web_tarama.py, aistudio) sor; sen yalnız kural, gönderim ve test doğrulaması yap."}},
        ensure_ascii=False))
    sys.exit(0)


try:
    v = json.load(sys.stdin)
except Exception:
    sys.exit(0)
if v.get("agent_id") or v.get("agent_type"):
    sys.exit(0)  # alt ajan: yazıcı rolünde, serbest
ad = v.get("tool_name", "")
g = v.get("tool_input", {}) or {}
if ad in ("Read", "Edit", "Write", "NotebookEdit"):
    yol = str(g.get("file_path", ""))
    if re.search(KOD, yol.replace("\\", "/") if False else yol, re.I):
        red(f"{ad} {yol}")
elif ad in ("Grep", "Glob"):
    hedef = " ".join(str(g.get(k, "")) for k in ("path", "glob", "pattern", "type"))
    if re.search(r"godot", hedef, re.I) and (re.search(r"\.(gd|gdshader|gdshaderinc|tscn|tres)\b|\bgd\b", hedef, re.I) or re.search(r"godot[\\/]?$|godot[\\/](ai|shaders|tests)", str(g.get("path", "")), re.I)):
        red(f"{ad} {hedef.strip()}")
elif ad in ("Bash", "PowerShell"):
    k = str(g.get("command", ""))
    if re.search(OKUYUCU, k, re.I) and (re.search(KOD, k, re.I) or re.search(r"(cd\s+[^;&]*godot[^;&]*&&.*\.(gd|gdshader)\b)", k, re.I)):
        red("kabuk komutu kod dosyası okuyor")
sys.exit(0)
