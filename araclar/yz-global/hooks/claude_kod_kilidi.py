import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from ayar import ayarlar, repo_koku

sys.stdout.reconfigure(encoding="utf-8")

VARSAYILAN_UZANTILAR = {".py", ".js", ".ts", ".tsx", ".jsx", ".gd", ".gdshader", ".tscn", ".tres", ".cs", ".go", ".rs", ".java", ".kt", ".c", ".cpp", ".h", ".rb", ".php", ".vue", ".svelte"}
SERBEST_UZANTILAR = {".md", ".txt", ".json", ".yml", ".yaml", ".toml"}
SERBEST_DIZINLER = {"artifacts", ".claude", "araclar"}
OKUYUCU = re.compile(r"(^|[;&|(\s])(cat|sed|head|tail|grep|egrep|rg|awk|less|more|type|Get-Content|gc|Select-String|nl|bat|xxd|od)\b", re.I)


def red(neden):
    print(json.dumps({"hookSpecificOutput": {"hookEventName": "PreToolUse", "permissionDecision": "deny",
        "permissionDecisionReason": "KOD KİLİDİ (kullanıcı kararı): Claude proje kodunu okumaz/düzenlemez. " + neden +
        " İşi Haiku/Codex'e ver ya da web modeline (~/.yz-araclar/web_tarama.py, aistudio) sor; sen yalnız kural, gönderim ve test doğrulaması yap."}}, ensure_ascii=False))
    sys.exit(0)


def _kok_bul(girdi):
    cwd = girdi.get("cwd")
    if cwd:
        aday = Path(str(cwd)).expanduser().resolve()
        if (aday / ".yz-araclar.json").is_file() or (aday / ".git").exists():
            return aday
    try:
        return repo_koku(cwd)
    except (OSError, RuntimeError):
        return None


def _goreli(yol, kok):
    aday = Path(str(yol).strip().strip("'\"")).expanduser()
    if not aday.is_absolute():
        aday = kok / aday
    try:
        return aday.resolve().relative_to(kok).as_posix()
    except (OSError, ValueError):
        return None


def _kilitli(yol, kok, yollar, uzantilar):
    try:
        cozulmus = Path(str(yol).strip().strip("'\"")).expanduser().resolve()
        if cozulmus.is_relative_to((Path.home() / ".yz-araclar").resolve()):
            return False
    except (OSError, ValueError):
        pass
    goreli = _goreli(yol, kok)
    if not goreli:
        return False
    parcalar = Path(goreli).parts
    if parcalar and parcalar[0].lower() in SERBEST_DIZINLER:
        return False
    uzanti = Path(goreli).suffix.lower()
    if uzanti in SERBEST_UZANTILAR or uzanti not in uzantilar:
        return False
    return not yollar or any(goreli == yol or goreli.startswith(yol + "/") for yol in yollar)


def main():
    try:
        girdi = json.loads(sys.stdin.buffer.read().decode("utf-8", "replace"))
    except Exception:
        return
    if girdi.get("agent_id") or girdi.get("agent_type"):
        return
    kok = _kok_bul(girdi)
    if kok is None:
        return
    kilit = ayarlar(kok).get("kod_kilidi", {})
    if kilit is False:
        return
    kilit = kilit if isinstance(kilit, dict) else {}
    yollar = [str(y).strip("/\\").replace("\\", "/") for y in kilit.get("yollar", []) if str(y).strip("/\\")]
    uzantilar = {str(u).lower() if str(u).startswith(".") else "." + str(u).lower() for u in kilit.get("uzantilar", VARSAYILAN_UZANTILAR)}
    ad = girdi.get("tool_name", "")
    arac_girdisi = girdi.get("tool_input", {}) or {}
    if ad in ("Read", "Edit", "Write", "NotebookEdit"):
        yol = str(arac_girdisi.get("file_path", ""))
        if _kilitli(yol, kok, yollar, uzantilar):
            red(f"{ad} {yol}")
    elif ad in ("Grep", "Glob"):
        hedefler = [str(arac_girdisi.get(k, "")) for k in ("path", "glob", "pattern")]
        yol = hedefler[0].rstrip("/\\")
        desen = hedefler[1] or hedefler[2]
        birlesik = f"{yol}/{desen.lstrip('*')}" if yol and desen else ""
        if any(_kilitli(hedef, kok, yollar, uzantilar) for hedef in [*hedefler, birlesik] if hedef):
            red(f"{ad} {' '.join(hedefler).strip()}")
    elif ad in ("Bash", "PowerShell"):
        komut = str(arac_girdisi.get("command", ""))
        if OKUYUCU.search(komut):
            adaylar = re.findall(r"(?<![\w.-])(?:[A-Za-z]:[\\/])?[^\s;&|()'\"]+\.[A-Za-z0-9]+", komut)
            if any(_kilitli(aday, kok, yollar, uzantilar) for aday in adaylar):
                red("kabuk komutu kod dosyası okuyor")


if __name__ == "__main__":
    main()
