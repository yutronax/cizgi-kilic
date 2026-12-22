# G2 — Claude kod kilidini proje-bağımsız yap

WEB_TARAMA: artifacts/yz-global/tarama-g1.md
REFERANS: YOK - kendi araclar/yz-global/hooks/claude_kod_kilidi.py dosyamızın genelleştirilmesi

## Amaç
`araclar/yz-global/hooks/claude_kod_kilidi.py` şu an yalnız `godot/` ve Godot uzantılarını kilitliyor. Global Claude Code PreToolUse kancası olarak her repoda çalışsın.

## İstenen
1. Kilit, çalışılan reponun kökündeki `.yz-araclar.json` içinden okusun (araclar/yz-global/ayar.py kullan; repo kökü = Claude girdisindeki `cwd`, yoksa git rev-parse):
   - `kod_kilidi.yollar`: kilitli klasörler (ör. ["godot"], ["src","app"]).
   - `kod_kilidi.uzantilar`: kilitli uzantılar.
   - Alan yoksa varsayılan: yollar = repo kökü tamamı; uzantilar = yaygın kod uzantıları (.py .js .ts .tsx .jsx .gd .gdshader .tscn .tres .cs .go .rs .java .kt .c .cpp .h .rb .php .vue .svelte). Her zaman serbest: `.md .txt .json .yml .yaml .toml`, `artifacts/`, `.claude/`, `araclar/`, `~/.yz-araclar` içi.
   - `.yz-araclar.json` yoksa ve repo git değilse: kilit pasif (exit 0).
   - `"kod_kilidi": false` ise pasif.
2. Mevcut davranış korunsun: alt ajan (`agent_id`/`agent_type`) serbest; Bash/PowerShell okuyucu komut tespiti aynı mantıkla yeni yol/uzantı listesine uygulansın; red mesajı aynı. Mesajdaki `araclar/web_tarama.py` → `~/.yz-araclar/web_tarama.py`.
3. Bu repoda `.yz-araclar.json`'a `"kod_kilidi": {"yollar": ["godot"], "uzantilar": [".gd",".gdshader",".gdshaderinc",".tscn",".tres"]}` ekle — davranış değişmesin. `araclar/hooks/claude_kod_kilidi.py` global olanı çağıran ince sarmalayıcı olsun.
4. Test: `araclar/yz-global/tests/test_kod_kilidi.py` — geçici sahte repo ile: config'li kilit, config'siz varsayılan, kilit false, alt ajan serbest, .md serbest, Bash `cat src/a.py` reddi.
5. README.md'ye `kod_kilidi` alanını ve global kanca kurulumunu (~/.claude/settings.json PreToolUse örneği) ekle. kur.sh/kur.ps1 ~/.claude/settings.json'a DOKUNMASIN.

## Yapma
Global ayarlara, ~/.claude'a, DURUM.md/AGENTS.md'ye dokunma. Commit etme.

## Bitince
Değişen dosyalar + `python -m unittest discover -s araclar/yz-global/tests` sonucu, kısa.
