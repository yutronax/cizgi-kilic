"""Codex'e görev vermeden ÖNCE "kod nerede değişecek" sorusunu bir WEB modeline sordurur ve kaydeder.

Kullanım:
  DeepWiki (tek adım, doğrudan kaydeder; repo GitHub'da güncel ve dizinli olmalı):
    python -I araclar/web_tarama.py deepwiki --gorev artifacts/<gorev> --ad <kisa-ad> --soru "..."
  Gemini / ChatGPT web (iki adım):
    1) python -I araclar/web_tarama.py hazirla --gorev artifacts/<gorev> --ad <kisa-ad> --soru "..." [--grep desen ...] [--site gemini|chatgpt]
       -> .playwright-mcp/istek.js ; Claude: browser_run_code_unsafe filename=.playwright-mcp/istek.js
    2) python -I araclar/web_tarama.py kaydet --gorev artifacts/<gorev> --ad <kisa-ad> --site <site> --cevap <cevap.txt>
Çıktı: artifacts/<gorev>/tarama-<ad>.md  (ilk satır `WEB_TARAMA: <site>`).
Codex istemi bu dosyayı `WEB_TARAMA: artifacts/<gorev>/tarama-<ad>.md` satırıyla anmak ZORUNDA
(araclar/codex_calistir.sh ve araclar/web_inceleme.py bunu denetler).
--grep: betik `git grep -n -C2` çıktısını soruya ekler (web modeli yerel repoyu göremez; Claude kodu okumaz, betik taşır).
"""
import argparse, datetime, json, os, subprocess, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from ayar import ayarlar, repo_koku
sys.stdout.reconfigure(encoding="utf-8", errors="replace"); sys.stderr.reconfigure(encoding="utf-8", errors="replace")

KOK = str(repo_koku())
AYAR = ayarlar(KOK)
WEB_SOR = os.path.join(os.path.expanduser("~"), ".claude", "skills", "ai-araclari", "web_sor.py")
REPO = "yutronax/cizgi-kilic"
SINIR = 20000


def yaz(gorev, ad, site, metin):
    if len(metin.strip()) < 20:
        sys.exit("HATA: cevap çok kısa; web modeli cevap vermemiş olabilir")
    hedef = os.path.join(KOK, gorev, f"tarama-{ad}.md")
    os.makedirs(os.path.dirname(hedef), exist_ok=True)
    open(hedef, "w", encoding="utf-8").write(
        f"WEB_TARAMA: {site}\nTARIH: {datetime.datetime.now():%Y-%m-%d %H:%M}\n\n{metin.strip()}\n")
    rel = os.path.relpath(hedef, KOK).replace("\\", "/")
    print(f"{rel}\nCodex istemine ekle:  WEB_TARAMA: {rel}")


def grep_metni(desenler):
    out = []
    for d in desenler or []:
        kapsam = AYAR.get("inceleme_yollari") or []
        komut = ["git", "grep", "-n", "-C2", "-E", d]
        if kapsam:
            komut += ["--", *kapsam]
        r = subprocess.run(komut, cwd=KOK,
                           capture_output=True, text=True, encoding="utf-8", errors="replace")
        out.append(f"### git grep -E '{d}'\n{r.stdout[:SINIR // max(1, len(desenler))]}")
    return "\n".join(out)


def deepwiki(a):
    govde = json.dumps({"jsonrpc": "2.0", "id": 1, "method": "tools/call", "params": {"name": "ask_wiki_question",
            "arguments": {"repoName": REPO, "question": a.soru + "\nGive exact file paths, function names and approximate lines."}}})
    r = subprocess.run(["curl", "-s", "-m", "240", "-X", "POST", "https://mcp.deepwiki.com/mcp", "-H", "Content-Type: application/json",
                        "-H", "Accept: application/json, text/event-stream", "-d", govde], capture_output=True, text=True, encoding="utf-8", errors="replace")
    for sat in r.stdout.splitlines():
        if sat.startswith("data:"):
            d = json.loads(sat[5:]); res = d.get("result", {})
            if res.get("isError"):
                sys.exit("DeepWiki hata: " + json.dumps(res)[:300] + "\n(dizin eski/yok olabilir -> hazirla ile Gemini/ChatGPT kullan)")
            yaz(a.gorev, a.ad, "deepwiki", (res.get("structuredContent") or {}).get("result", ""))
            return
    sys.exit("DeepWiki cevap yok")


def hazirla(a):
    metin = (
        "Bir Godot 4 (GDScript) projesinde değişiklik yapılacak. Kodu yazmadan önce DEĞİŞİKLİĞİN NEREDE yapılacağını belirle.\n"
        f"Repo (herkese açık): https://github.com/{REPO}\n"
        "Aşağıdaki soru ve (varsa) betiğin çıkardığı kod parçalarına göre cevap ver. Biçim: her madde `dosya:satır — fonksiyon — ne değişmeli — risk`. "
        "Emin olmadığın yeri açıkça 'belirsiz' diye yaz, uydurma.\n\n"
        f"=== SORU ===\n{a.soru}\n\n=== KOD PARÇALARI ===\n{grep_metni(a.grep)}\n")
    yol = os.path.join(KOK, ".playwright-mcp", "tarama_istem.md")
    os.makedirs(os.path.dirname(yol), exist_ok=True)
    open(yol, "w", encoding="utf-8").write(metin)
    r = subprocess.run([sys.executable, "-I", WEB_SOR, a.site, "-f", yol, "--proje", KOK, "--sure", "300"],
                       capture_output=True, text=True, encoding="utf-8", errors="replace")
    sys.stderr.write(r.stderr); print(r.stdout.strip())
    print(f"karakter={len(metin)} -> browser_run_code_unsafe filename=.playwright-mcp/istek.js ; sonra: kaydet --ad {a.ad} --site {a.site}")
    return r.returncode


if __name__ == "__main__":
    p = argparse.ArgumentParser(); alt = p.add_subparsers(dest="k", required=True)
    for ad in ("deepwiki", "hazirla"):
        s = alt.add_parser(ad); s.add_argument("--gorev", required=True); s.add_argument("--ad", required=True); s.add_argument("--soru", required=True)
        if ad == "hazirla":
            s.add_argument("--grep", nargs="*"); s.add_argument("--site", default="gemini", choices=["gemini", "chatgpt", "aistudio"])
    k = alt.add_parser("kaydet"); k.add_argument("--gorev", required=True); k.add_argument("--ad", required=True); k.add_argument("--site", required=True); k.add_argument("--cevap", required=True)
    a = p.parse_args()
    sonuc = {"deepwiki": deepwiki, "hazirla": hazirla, "kaydet": lambda a: yaz(a.gorev, a.ad, a.site, open(a.cevap, encoding="utf-8").read())}[a.k](a)
    raise SystemExit(sonuc or 0)
