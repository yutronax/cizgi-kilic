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
    """Kanca ile ortak özet (araclar/agac_ozeti.py) — izlenmeyen yeni dosyalar dahil."""
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
    from agac_ozeti import ozet
    return ozet(index=False)


TUR_SINIRI = 3
GOZ = (".gd", ".gdshader", ".gdshaderinc", ".md", ".tscn", ".tres")


def _goz_dizini(gorev):
    return os.path.join(KOK, ".git", "inceleme-goz", os.path.basename(gorev.rstrip("/\\")))


def _goz_al(gorev):
    """İncelenen godot dosyalarının anlık kopyası: sonraki tur yalnız farkı (son tur diff'i) gönderir."""
    import shutil
    d = _goz_dizini(gorev)
    shutil.rmtree(d, ignore_errors=True)
    yollar = git("diff", "--name-only", "HEAD", "--", "godot").split() + git("ls-files", "--others", "--exclude-standard", "--", "godot").split()
    for yol in yollar:
        kaynak = os.path.join(KOK, yol)
        if os.path.isfile(kaynak):
            os.makedirs(os.path.dirname(os.path.join(d, yol)), exist_ok=True)
            shutil.copyfile(kaynak, os.path.join(d, yol))


def son_tur_diff(gorev):
    """Önceki incelenen anlık kopya ile şimdiki dosyalar arasındaki fark (yoksa None)."""
    d = _goz_dizini(gorev)
    if not os.path.isdir(d):
        return None
    out = []
    yollar = set(git("diff", "--name-only", "HEAD", "--", "godot").split() + git("ls-files", "--others", "--exclude-standard", "--", "godot").split())
    for kok, _, dosyalar in os.walk(d):
        for f in dosyalar:
            yollar.add(os.path.relpath(os.path.join(kok, f), d).replace(os.sep, "/"))
    for yol in sorted(yollar):
        if not yol.endswith(GOZ):
            continue
        eski = os.path.join(d, yol); yeni = os.path.join(KOK, yol)
        r = subprocess.run(["git", "diff", "--no-index", "--ignore-cr-at-eol", "--", eski if os.path.exists(eski) else os.devnull, yeni if os.path.exists(yeni) else os.devnull],
                           cwd=KOK, capture_output=True, text=True, encoding="utf-8", errors="replace")
        if r.stdout.strip():
            out.append(f"### {yol}\n" + r.stdout)
    return "\n".join(out) if out else "(önceki incelemeden beri godot/ değişmedi)"


def tur_sayisi(gorev):
    """Bu turdaki inceleme sayısı: henüz commit edilmemiş (izlenmeyen) inceleme dosyaları — önceki işlerin kayıtları sayılmaz."""
    izlenmeyen = git("ls-files", "--others", "--exclude-standard", "--", gorev).split()
    return len([f for f in izlenmeyen if os.path.basename(f).startswith("inceleme-") and f.endswith(".md")])


def hazirla(a):
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
    from tarama_denetle import gecerli
    ok, msg = gecerli(a.istem or "")
    if not ok:
        sys.exit("İNCELEME HAZIRLANMADI — " + msg)
    oz = agac_ozeti()
    if os.path.exists(os.path.join(KOK, a.gorev, f"inceleme-{oz}.md")) and not a.zorla:
        sys.exit(f"İNCELEME HAZIRLANMADI — bu ağaç ({oz}) zaten incelendi; kod değişmemiş (yazıcı kotası dolmuş olabilir). Yeniden incelemek için --zorla.")
    istem_ozeti = ""
    if a.istem and os.path.exists(a.istem):
        istem_ozeti = open(a.istem, encoding="utf-8").read()[:2500]
    metin = (
        "Sen kıdemli bir Godot 4 / GDScript kod inceleyicisisin. Aşağıda başka bir yapay zekânın yazdığı DEĞİŞİKLİK (git diff) var.\n"
        "Görev tanımı (kısaltılmış) ve diff'i incele. Yalnız GERÇEK sorunları yaz: mantık hatası, görevle çelişki, silinen/bozulan davranış, "
        "test beklentisinin gevşetilmesi, GDScript parse/tip hatası (özellikle `var x := <tipsiz>`), ağ/host otoritesi hatası, güvenlik.\n"
        "Biçim: her bulgu için `- [CİDDİ|ORTA|KÜÇÜK] dosya:satır — sorun — öneri`. Sorun yoksa tek satır: `SORUN YOK`.\n"
        "CİDDİ = oyun/test bozuk, veri kaybı, güvenlik, görevle açık çelişki. ORTA/KÜÇÜK = iyileştirme. Yalnız CİDDİ varsa RED ver.\n"
        "En sona tek satır karar: `KARAR: ONAY` ya da `KARAR: RED`.\n\n"
        f"=== GÖREV ===\n{istem_ozeti}\n\n"
    )
    # İlk tur (bu iş için kayıtlı inceleme yok) her zaman tam diff; sonraki turlar yalnız son tur farkı
    son = None if (a.tam or tur_sayisi(a.gorev) == 0) else son_tur_diff(a.gorev)
    if son is not None:
        metin += "=== SON TUR DIFF (önceki incelemeden bu yana değişen kısım; önceki bulgular düzeltildi mi diye bak) ===\n" + son[:SINIR] + "\n"
    else:
        metin += f"=== DIFF ===\n{diff_metni()}\n"
    yol = os.path.join(KOK, ".playwright-mcp", "inceleme_istem.md")
    os.makedirs(os.path.dirname(yol), exist_ok=True)
    open(yol, "w", encoding="utf-8").write(metin)
    r = subprocess.run([sys.executable, "-I", WEB_SOR, a.site, "-f", yol, "--proje", KOK, "--sure", "300"],
                       capture_output=True, text=True, encoding="utf-8", errors="replace")
    sys.stderr.write(r.stderr)
    print(r.stdout.strip())
    _goz_al(a.gorev)
    print(f"TUR={tur_sayisi(a.gorev) + 1}/{TUR_SINIRI}  KAPSAM={'son tur' if son is not None else 'tam'}")
    print(f"AGAC={oz}  karakter={len(metin)}  -> browser_run_code_unsafe filename=.playwright-mcp/istek.js")


def kaydet(a):
    cevap = open(a.cevap, encoding="utf-8").read().strip()
    if len(cevap) < 20:
        sys.exit("HATA: cevap çok kısa, web modeli cevap vermemiş olabilir")
    oz = agac_ozeti()
    hedef = os.path.join(KOK, a.gorev, f"inceleme-{oz}.md")
    open(hedef, "w", encoding="utf-8").write(
        f"WEB_INCELEME: {a.site}\nAGAC: {oz}\nTARIH: {datetime.datetime.now():%Y-%m-%d %H:%M}\n\n{cevap}\n")
    karar = "RED" if "KARAR: RED" in cevap else ("ONAY" if "KARAR: ONAY" in cevap else "BELİRSİZ")
    ciddi = "[CİDDİ]" in cevap or "[CIDDI]" in cevap.upper()
    engel = "VAR" if ciddi or karar == "BELİRSİZ" else "YOK"
    with open(hedef, "a", encoding="utf-8") as f:
        f.write(f"\nENGEL: {engel}\n")
    # ORTA/KÜÇÜK bulgular açık iş olarak birikir (DURUM.md'ye Claude taşır)
    diger = [s.strip() for s in cevap.replace("- [", "\n- [").splitlines() if s.strip().startswith(("- [ORTA]", "- [KÜÇÜK]", "[ORTA]", "[KÜÇÜK]"))]
    if diger:
        with open(os.path.join(KOK, a.gorev, "acik-isler.md"), "a", encoding="utf-8") as f:
            f.write(f"\n## {datetime.datetime.now():%Y-%m-%d %H:%M} inceleme {oz}\n" + "\n".join(diger) + "\n")
    tur = tur_sayisi(a.gorev)
    print(f"{hedef}\nKARAR={karar}  ENGEL={engel}  TUR={tur}/{TUR_SINIRI}  açık-iş={len(diger)}")
    if engel == "YOK" and diger:
        print("-> CİDDİ yok: commit serbest. ORTA/KÜÇÜK bulgular acik-isler.md'de; DURUM.md panosuna taşı.")
    if engel == "VAR" and tur >= TUR_SINIRI:
        print("-> TUR SINIRI doldu: döngüyü sürdürme, kullanıcıya sor (KULLANICI_KARARI).")


if __name__ == "__main__":
    p = argparse.ArgumentParser()
    alt = p.add_subparsers(dest="komut", required=True)
    h = alt.add_parser("hazirla"); h.add_argument("--gorev", required=True); h.add_argument("--site", default="gemini", choices=["gemini", "chatgpt", "aistudio"]); h.add_argument("--istem", required=True); h.add_argument("--tam", action="store_true", help="son tur yerine tüm diff"); h.add_argument("--zorla", action="store_true", help="aynı ağacı yeniden incele")
    k = alt.add_parser("kaydet"); k.add_argument("--gorev", required=True); k.add_argument("--site", required=True); k.add_argument("--cevap", required=True)
    a = p.parse_args()
    hazirla(a) if a.komut == "hazirla" else kaydet(a)
