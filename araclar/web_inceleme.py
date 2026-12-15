"""Codex (ya da başka yazıcı) diff'ini bir WEB modeline incelettirir — Claude tek başına onaylamasın.

Kullanım (iki adım):
  1) python -I araclar/web_inceleme.py hazirla --gorev artifacts/<gorev> [--site gemini|chatgpt] [--istem <codex-istem.md>]
     -> .playwright-mcp/istek.js üretir (web_sor.py ile). Claude: browser_run_code_unsafe filename=.playwright-mcp/istek.js
  2) python -I araclar/web_inceleme.py kaydet --gorev artifacts/<gorev> --site <site> --cevap <cevap.txt>
     -> artifacts/<gorev>/inceleme-<agac-ozeti>.md yazar (pre-commit kancası bunu arar).

Diff, git'e eklenmiş (staged) + eklenmemiş godot/ değişiklikleridir. Uzunsa (>12000 karakter) dosya başına kırpılır.
"""
import argparse, hashlib, os, subprocess, sys, datetime
sys.stdout.reconfigure(encoding="utf-8", errors="replace"); sys.stderr.reconfigure(encoding="utf-8", errors="replace")

KOK = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
WEB_SOR = os.path.join(os.path.expanduser("~"), ".claude", "skills", "ai-araclari", "web_sor.py")
SINIR = 30000


def git(*a):
    return subprocess.run(["git", *a], cwd=KOK, capture_output=True, text=True, encoding="utf-8", errors="replace").stdout


def diff_metni():
    d = git("diff", "HEAD", "--", "godot", "DURUM.md")
    # Yeni (izlenmeyen) godot dosyaları da gönderilsin (2026-12-15: shader dosyaları görünmüyordu -> yanlış CİDDİ bulgu)
    for yol in git("ls-files", "--others", "--exclude-standard", "--", "godot").split():
        if yol.endswith((".gd", ".gdshader", ".gdshaderinc", ".md", ".tscn", ".tres")):
            try:
                icerik = open(os.path.join(KOK, yol), encoding="utf-8", errors="replace").read()
            except OSError:
                continue
            d += f"\ndiff --git a/{yol} b/{yol}\nnew file\n--- /dev/null\n+++ b/{yol}\n" + "".join("+" + s + "\n" for s in icerik.splitlines())
    if len(d) <= SINIR:
        return d
    # dosya başına kırp
    parcalar, out = d.split("\ndiff --git "), []
    pay = SINIR // max(1, len(parcalar))
    for p in parcalar:
        out.append(p[:pay] + ("\n...[kırpıldı]" if len(p) > pay else ""))
    return "\ndiff --git ".join(out)


def agac_ozeti():
    """godot/ altındaki mevcut değişikliklerin özeti: kanca aynı değeri hesaplar."""
    return hashlib.sha1(git("diff", "HEAD", "--", "godot").replace("\r", "").encode("utf-8")).hexdigest()[:12]


def hazirla(a):
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
    from tarama_denetle import gecerli
    ok, msg = gecerli(a.istem or "")
    if not ok:
        sys.exit("İNCELEME HAZIRLANMADI — " + msg)
    istem_ozeti = ""
    if a.istem and os.path.exists(a.istem):
        istem_ozeti = open(a.istem, encoding="utf-8").read()[:2500]
    metin = (
        "Sen kıdemli bir Godot 4 / GDScript kod inceleyicisisin. Aşağıda başka bir yapay zekânın yazdığı DEĞİŞİKLİK (git diff) var.\n"
        "Görev tanımı (kısaltılmış) ve diff'i incele. Yalnız GERÇEK sorunları yaz: mantık hatası, görevle çelişki, silinen/bozulan davranış, "
        "test beklentisinin gevşetilmesi, GDScript parse/tip hatası (özellikle `var x := <tipsiz>`), ağ/host otoritesi hatası, güvenlik.\n"
        "Biçim: her bulgu için `- [CİDDİ|ORTA|KÜÇÜK] dosya:satır — sorun — öneri`. Sorun yoksa tek satır: `SORUN YOK`.\n"
        "En sona tek satır karar: `KARAR: ONAY` ya da `KARAR: RED`.\n\n"
        f"=== GÖREV ===\n{istem_ozeti}\n\n=== DIFF ===\n{diff_metni()}\n"
    )
    yol = os.path.join(KOK, ".playwright-mcp", "inceleme_istem.md")
    os.makedirs(os.path.dirname(yol), exist_ok=True)
    open(yol, "w", encoding="utf-8").write(metin)
    r = subprocess.run([sys.executable, "-I", WEB_SOR, a.site, "-f", yol, "--proje", KOK, "--sure", "300"],
                       capture_output=True, text=True, encoding="utf-8", errors="replace")
    sys.stderr.write(r.stderr)
    print(r.stdout.strip())
    print(f"AGAC={agac_ozeti()}  karakter={len(metin)}  -> browser_run_code_unsafe filename=.playwright-mcp/istek.js")


def kaydet(a):
    cevap = open(a.cevap, encoding="utf-8").read().strip()
    if len(cevap) < 20:
        sys.exit("HATA: cevap çok kısa, web modeli cevap vermemiş olabilir")
    oz = agac_ozeti()
    hedef = os.path.join(KOK, a.gorev, f"inceleme-{oz}.md")
    open(hedef, "w", encoding="utf-8").write(
        f"WEB_INCELEME: {a.site}\nAGAC: {oz}\nTARIH: {datetime.datetime.now():%Y-%m-%d %H:%M}\n\n{cevap}\n")
    karar = "RED" if "KARAR: RED" in cevap else ("ONAY" if "KARAR: ONAY" in cevap else "BELİRSİZ")
    print(f"{hedef}\nKARAR={karar}")


if __name__ == "__main__":
    p = argparse.ArgumentParser()
    alt = p.add_subparsers(dest="komut", required=True)
    h = alt.add_parser("hazirla"); h.add_argument("--gorev", required=True); h.add_argument("--site", default="gemini", choices=["gemini", "chatgpt"]); h.add_argument("--istem", required=True)
    k = alt.add_parser("kaydet"); k.add_argument("--gorev", required=True); k.add_argument("--site", required=True); k.add_argument("--cevap", required=True)
    a = p.parse_args()
    hazirla(a) if a.komut == "hazirla" else kaydet(a)
