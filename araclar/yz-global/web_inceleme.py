"""Codex (ya da başka yazıcı) diff'ini bir WEB modeline incelettirir — Claude tek başına onaylamasın.

Kullanım (tek komut):
  python -I araclar/web_inceleme.py calistir --gorev artifacts/<gorev> --site <site> --istem <istem.md>

Geriye dönük kullanım (iki adım):
  1) python -I araclar/web_inceleme.py hazirla --gorev artifacts/<gorev> [--site gemini|chatgpt] [--istem <codex-istem.md>]
     -> .playwright-mcp/istek.js üretir (web_sor.py ile). Claude: browser_run_code_unsafe filename=.playwright-mcp/istek.js
  2) python -I araclar/web_inceleme.py kaydet --gorev artifacts/<gorev> --site <site> --cevap <cevap.txt>
     -> artifacts/<gorev>/inceleme-<agac-ozeti>.md yazar (pre-commit kancası bunu arar).

Diff, git'e eklenmiş (staged) + eklenmemiş godot/ değişiklikleridir. Uzunsa (>12000 karakter) dosya başına kırpılır.
"""
import argparse, hashlib, json, os, re, subprocess, sys, datetime
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from ayar import arac_koku, ayarlar, repo_koku
sys.stdout.reconfigure(encoding="utf-8", errors="replace"); sys.stderr.reconfigure(encoding="utf-8", errors="replace")

KOK = str(repo_koku())
YZ_ARACLAR = str(arac_koku())
AYAR = ayarlar(KOK)
WEB_SOR = os.path.join(os.path.expanduser("~"), ".claude", "skills", "ai-araclari", "web_sor.py")
SINIR = 30000
CALISTIRICI = os.path.join(YZ_ARACLAR, "web_inceleme_calistir.js")
KOPRU_SOR = os.path.join(YZ_ARACLAR, "yz-kopru", "sor.py")


def git(*a):
    return subprocess.run(["git", *a], cwd=KOK, capture_output=True, text=True, encoding="utf-8", errors="replace").stdout


def inceleme_yollari():
    yollar = AYAR.get("inceleme_yollari") or []
    durum = AYAR.get("durum_dosyasi")
    return [*yollar, *([durum] if durum else [])]


def diff_metni():
    kapsam = inceleme_yollari()
    d = git("diff", "HEAD", "--", *kapsam) if kapsam else git("diff", "HEAD")
    # Yeni (izlenmeyen) godot dosyaları da gönderilsin (2026-12-15: shader dosyaları görünmüyordu -> yanlış CİDDİ bulgu)
    yeni_komut = ("ls-files", "--others", "--exclude-standard", "--", *kapsam) if kapsam else ("ls-files", "--others", "--exclude-standard")
    for yol in git(*yeni_komut).split():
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
    kapsam = inceleme_yollari()
    yollar = git("diff", "--name-only", "HEAD", "--", *kapsam).split() + git("ls-files", "--others", "--exclude-standard", "--", *kapsam).split()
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
    kapsam = inceleme_yollari()
    yollar = set(git("diff", "--name-only", "HEAD", "--", *kapsam).split() + git("ls-files", "--others", "--exclude-standard", "--", *kapsam).split())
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
        "En sona iki ayrı satır yaz: CİDDİ bulgu varsa `ENGEL: VAR` ve `KARAR: RED`; yoksa `ENGEL: YOK` ve `KARAR: ONAY`.\n\n"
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
    if getattr(a, "playwright", True):
        r = subprocess.run([sys.executable, "-I", WEB_SOR, a.site, "-f", yol, "--proje", KOK, "--sure", "300", "--istek-dosyasi"],
                           capture_output=True, text=True, encoding="utf-8", errors="replace")
        sys.stderr.write(r.stderr)
        print(r.stdout.strip())
    _goz_al(a.gorev)
    print(f"TUR={tur_sayisi(a.gorev) + 1}/{TUR_SINIRI}  KAPSAM={'son tur' if son is not None else 'tam'}")
    arac = "browser_run_code_unsafe filename=.playwright-mcp/istek.js" if getattr(a, "playwright", True) else "YZ Köprü"
    print(f"AGAC={oz}  karakter={len(metin)}  -> {arac}")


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


def _normalize(cevap):
    """Tarayıcı metni çoğu zaman satır sonlarını kaybeder ("...öneri.[ORTA] ...", "...yeniden hesapla.ENGEL: VAR"); satır başına al."""
    cevap = re.sub(r"\s*(\[(?:CİDDİ|CIDDI|ORTA|KÜÇÜK|KUCUK)\])", r"\n\1", cevap)
    return re.sub(r"\s*((?:ENGEL|KARAR)\s*:)", r"\n\1", cevap)


def _satirlar(metin, etiket, degerler):
    """ENGEL/KARAR satırlarını markdown süsüyle (**, `, _) ve madde işaretiyle birlikte de tanır."""
    desen = re.compile(rf"^\W*{etiket}\s*:\s*({'|'.join(degerler)})\b", re.IGNORECASE)
    sonuc = []
    for satir in metin.splitlines():
        eslesme = desen.match(re.sub(r"[*_`]", "", satir).strip())
        if eslesme:
            sonuc.append(eslesme.group(1).upper())
    return sonuc


def _ham_kaydet(a, cevap):
    klasor = os.path.join(KOK, a.gorev)
    os.makedirs(klasor, exist_ok=True)
    sayilar = [int(m.group(1)) for ad in os.listdir(klasor) if (m := re.fullmatch(r"inceleme-ham-(\d+)\.txt", ad))]
    yol = os.path.join(klasor, f"inceleme-ham-{max(sayilar, default=0) + 1}.txt")
    with open(yol, "w", encoding="utf-8") as f:
        f.write(cevap + "\n")
    return yol


def calistir(a):
    class Sessiz:
        def write(self, _):
            return 0
        def flush(self):
            pass

    asil_stdout = sys.stdout
    try:
        sys.stdout = Sessiz()
        hazirla(a)
    finally:
        sys.stdout = asil_stdout
    istem_yolu = os.path.join(KOK, ".playwright-mcp", "inceleme_istem.md")
    sohbet_dosyasi = os.path.join(KOK, a.gorev, f".web-sohbet-{a.site}.txt")
    onceki_sohbet = ""
    if os.path.exists(sohbet_dosyasi):
        onceki_sohbet = open(sohbet_dosyasi, encoding="utf-8").read().strip()
    if a.playwright:
        try:
            r = subprocess.run(
                ["node", CALISTIRICI, a.site, istem_yolu, "600", onceki_sohbet],
                cwd=KOK, capture_output=True, text=True, encoding="utf-8", errors="replace", timeout=610,
            )
        except subprocess.TimeoutExpired:
            sys.exit("HATA: web incelemesi 10 dakika içinde tamamlanmadı")
        if r.returncode != 0:
            sys.exit((r.stderr.strip() or "HATA: web incelemesi çalıştırılamadı") + f"\nÇIKIŞ_KODU={r.returncode}")
        try:
            sonuc = json.loads(r.stdout)
        except json.JSONDecodeError:
            sys.exit("HATA: tarayıcı çalıştırıcısı geçerli JSON döndürmedi")
    else:
        gecici_cevap = os.path.join(KOK, a.gorev, ".kopru-cevap.txt")
        istem_metni = open(istem_yolu, encoding="utf-8").read()
        kopru_komutu = [sys.executable, "-I", KOPRU_SOR, a.site]
        if len(istem_metni) > 15000:
            paket_yolu = os.path.join(KOK, ".playwright-mcp", "inceleme_paket.txt")
            open(paket_yolu, "w", encoding="utf-8").write(istem_metni)
            kisa_istem = (
                "Ekteki kod inceleme paketini incele. Bulguları istenen biçimde yaz. "
                "En sonda ayrı satırlarda ENGEL: VAR|YOK ve KARAR: RED|ONAY bulunmalı."
            )
            kopru_komutu += ["-m", kisa_istem, "--ek", paket_yolu]
        else:
            kopru_komutu += ["-f", istem_yolu]
        kopru_komutu += ["-o", gecici_cevap, "--sure", "600"]
        try:
            r = subprocess.run(
                kopru_komutu,
                cwd=KOK, capture_output=True, text=True, encoding="utf-8", errors="replace", timeout=610,
            )
        except subprocess.TimeoutExpired:
            sys.exit("HATA: web incelemesi 10 dakika içinde tamamlanmadı")
        if r.returncode != 0:
            # Uzantı durumu 'tamam' değilse (ör. zaman-asimi) sor.py metni stderr'e HATA: olarak basar.
            # Metinde ENGEL + KARAR satırları varsa bu bir gerçek cevaptır: normal kayıt yoluna sok.
            ham = re.sub(r"^\s*HATA:\s*", "", r.stderr.strip(), count=1)
            norm = _normalize(ham)
            if not (_satirlar(norm, "ENGEL", ("VAR", "YOK")) and _satirlar(norm, "KARAR", ("ONAY", "RED"))):
                sys.exit((r.stderr.strip() or "HATA: YZ Köprü çalıştırılamadı") + f"\nÇIKIŞ_KODU={r.returncode}")
            cevap_metni = ham
        else:
            if not os.path.isfile(gecici_cevap):
                sys.exit("HATA: YZ Köprü cevap dosyası üretmedi")
            cevap_metni = open(gecici_cevap, encoding="utf-8").read()
            os.unlink(gecici_cevap)
        sonuc = {"cevap": cevap_metni, "url": ""}
    sohbet_url = str(sonuc.get("url", "") or "").split("#")[0]
    if sohbet_url and not re.fullmatch(r"https?://[^/]+/?", sohbet_url):
        os.makedirs(os.path.join(KOK, a.gorev), exist_ok=True)
        open(sohbet_dosyasi, "w", encoding="utf-8").write(sohbet_url + "\n")
    cevap = str(sonuc.get("cevap", "")).strip()
    if not cevap:
        iz = f" | iz={sonuc['iz']}" if sonuc.get("iz") else ""
        sekme = f" | sekme={sonuc['sekme']}" if sonuc.get("sekme") else ""
        tani = f" | tani={sonuc['tani']} onceki={sonuc.get('oncekiSayi')}" if sonuc.get("tani") else ""
        sys.exit("HATA: web modeli cevap vermedi: " + str(sonuc.get("hata", "bilinmeyen hata")) + iz + sekme + tani)
    cevap = _normalize(cevap)
    os.makedirs(os.path.join(KOK, a.gorev), exist_ok=True)
    kararlar = _satirlar(cevap, "KARAR", ("ONAY", "RED"))
    engeller = _satirlar(cevap, "ENGEL", ("VAR", "YOK"))
    if not kararlar or not engeller:
        ham = _ham_kaydet(a, cevap)
        sys.exit("HATA: cevap zorunlu ENGEL: VAR|YOK ve KARAR: ONAY|RED satırlarını içermiyor; ham cevap: " + ham)
    # Kaydetme aşaması düz "KARAR: X" aramasını kullanır; markdown'a bakmadan kanonik satırları sona ekle
    cevap = cevap + f"\n\nENGEL: {engeller[-1]}\nKARAR: {kararlar[-1]}"
    sayilar = []
    for ad in os.listdir(os.path.join(KOK, a.gorev)):
        eslesme = re.fullmatch(r"inceleme-cevap-(\d+)\.txt", ad)
        if eslesme:
            sayilar.append(int(eslesme.group(1)))
    cevap_yolu = os.path.join(KOK, a.gorev, f"inceleme-cevap-{max(sayilar, default=0) + 1}.txt")
    with open(cevap_yolu, "w", encoding="utf-8") as f:
        f.write(cevap + "\n")
    a.cevap = cevap_yolu
    try:
        sys.stdout = Sessiz()
        kaydet(a)
    finally:
        sys.stdout = asil_stdout
    print(f"CEVAP={cevap_yolu}")
    print(f"ENGEL: {engeller[-1]}")
    print(f"KARAR: {kararlar[-1]}")


if __name__ == "__main__":
    p = argparse.ArgumentParser()
    alt = p.add_subparsers(dest="komut", required=True)
    siteler = ["gemini", "chatgpt", "aistudio", "deepseek"]
    h = alt.add_parser("hazirla"); h.add_argument("--gorev", required=True); h.add_argument("--site", default="gemini", choices=siteler); h.add_argument("--istem", required=True); h.add_argument("--tam", action="store_true", help="son tur yerine tüm diff"); h.add_argument("--zorla", action="store_true", help="aynı ağacı yeniden incele")
    k = alt.add_parser("kaydet"); k.add_argument("--gorev", required=True); k.add_argument("--site", required=True); k.add_argument("--cevap", required=True)
    c = alt.add_parser("calistir"); c.add_argument("--gorev", required=True); c.add_argument("--site", required=True, choices=siteler); c.add_argument("--istem", required=True); c.add_argument("--tam", action="store_true", help="son tur yerine tüm diff"); c.add_argument("--zorla", action="store_true", help="aynı ağacı yeniden incele"); c.add_argument("--playwright", action="store_true", help="YZ Köprü yerine eski Playwright yolunu kullan")
    a = p.parse_args()
    {"hazirla": hazirla, "kaydet": kaydet, "calistir": calistir}[a.komut](a)
