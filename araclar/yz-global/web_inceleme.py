"""Ayarlı git farkını kayıpsız parçalara ayırıp web modeline inceletir."""
import argparse, datetime, hashlib, json, os, re, shutil, subprocess, sys, uuid
from dataclasses import dataclass
from pathlib import Path

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from ayar import arac_koku, ayarlar, repo_koku
sys.stdout.reconfigure(encoding="utf-8", errors="replace"); sys.stderr.reconfigure(encoding="utf-8", errors="replace")
KOK = str(repo_koku()); YZ_ARACLAR = str(arac_koku()); AYAR = ayarlar(KOK)
CALISTIRICI = os.path.join(YZ_ARACLAR, "web_inceleme_calistir.js")
KOPRU_SOR = os.path.join(YZ_ARACLAR, "yz-kopru", "sor.py")
SINIR = 12000; TUR_SINIRI = 3
METIN_UZANTILARI = (".gd", ".gdshader", ".gdshaderinc", ".md", ".txt", ".py", ".js", ".json", ".sh", ".ps1", ".tscn", ".tres", ".cfg", ".yml", ".yaml", ".toml")

@dataclass(frozen=True)
class DiffPaketi:
    metin: str
    dosyalar: list[str]
    ikililer: list[str]
    yalniz_satir_sonu: list[str]

def git_bytes(*a, kontrol=True):
    sonuc = subprocess.run(["git", "-c", "core.quotepath=false", *a], cwd=KOK, capture_output=True)
    if kontrol and sonuc.returncode != 0:
        raise RuntimeError(sonuc.stderr.decode("utf-8", "replace").strip() or "git komutu başarısız")
    return sonuc.stdout

def git(*a): return git_bytes(*a).decode("utf-8", "replace")

def inceleme_yollari():
    yollar = AYAR.get("inceleme_yollari") or []; durum = AYAR.get("durum_dosyasi")
    return [*yollar, *([durum] if durum else [])]

def _z_yollar(veri): return [y.decode("utf-8", "surrogateescape") for y in veri.split(b"\0") if y]

def degisen_yollar():
    kapsam = inceleme_yollari(); ayirac = ("--", *kapsam) if kapsam else ()
    yollar = _z_yollar(git_bytes("diff", "HEAD", "--name-only", "-z", *ayirac))
    yollar += _z_yollar(git_bytes("ls-files", "--others", "--exclude-standard", "-z", *ayirac))
    return sorted(set(yollar))

def _metin_mi(veri, yol): return b"\0" not in veri[:8192]

def diff_paketi():
    kapsam = inceleme_yollari(); ayirac = ("--", *kapsam) if kapsam else ()
    normal = set(_z_yollar(git_bytes("diff", "HEAD", "--name-only", "-z", *ayirac)))
    cr_yoksay = set(_z_yollar(git_bytes("diff", "HEAD", "--ignore-cr-at-eol", "--name-only", "-z", *ayirac)))
    yalniz_satir_sonu = sorted(normal - cr_yoksay)
    metin = git("diff", "HEAD", "--ignore-cr-at-eol", "--no-ext-diff", *ayirac); ikililer = []
    for yol in sorted(cr_yoksay):
        tam = os.path.join(KOK, yol)
        if os.path.isfile(tam):
            try: veri = Path(tam).read_bytes()
            except OSError: continue
            if not _metin_mi(veri, yol): ikililer.append(f"{yol} ({len(veri)} bayt)")
    izlenmeyen = _z_yollar(git_bytes("ls-files", "--others", "--exclude-standard", "-z", *ayirac))
    for yol in izlenmeyen:
        tam = os.path.join(KOK, yol)
        try: veri = Path(tam).read_bytes()
        except OSError: continue
        if _metin_mi(veri, yol):
            metin += f"\ndiff --git a/{yol} b/{yol}\nnew file mode 100644\n--- /dev/null\n+++ b/{yol}\n"
            metin += "".join(f"+{satir}\n" for satir in veri.decode("utf-8", "replace").splitlines())
        else:
            kayit = f"{yol} ({len(veri)} bayt)"
            if kayit not in ikililer: ikililer.append(kayit)
            metin += f"\ndiff --git a/{yol} b/{yol}\nBINARY FILE: {kayit}\n"
    if ikililer: metin += "\nBINARY FILE SUMMARY:\n" + "\n".join(ikililer) + "\n"
    return DiffPaketi(metin, degisen_yollar(), ikililer, yalniz_satir_sonu)

def diff_metni(): return diff_paketi().metin

def _kesim_noktalari(metin):
    noktalar = {0, len(metin)}
    for eslesme in re.finditer(r"(?m)^(?:diff --git |@@ )", metin): noktalar.add(eslesme.start())
    return sorted(noktalar)

def parcala_diff(metin, sinir=SINIR):
    if sinir < 256: raise ValueError("parça sınırı en az 256 olmalı")
    if not metin: return [""]
    noktalar = _kesim_noktalari(metin); parcalar = []; konum = 0
    while konum < len(metin):
        aday = [n for n in noktalar if konum < n <= konum + sinir]
        bitis = max(aday) if aday else min(konum + sinir, len(metin))
        if bitis < len(metin) and bitis == konum + sinir:
            satir = metin.rfind("\n", konum + 1, bitis + 1)
            if satir > konum: bitis = satir + 1
        parcalar.append(metin[konum:bitis]); konum = bitis
    if "".join(parcalar) != metin: raise RuntimeError("diff parçalama kayıpsız değil")
    return parcalar

def agac_ozeti():
    from agac_ozeti import ozet
    sonuc = ozet(index=False)
    if not sonuc or sonuc == "da39a3ee5e6b": raise RuntimeError("geçersiz ağaç özeti")
    return sonuc

def _goz_dizini(gorev): return os.path.join(KOK, ".git", "inceleme-goz", os.path.basename(gorev.rstrip("/\\")))

def _goz_al(gorev):
    hedef = _goz_dizini(gorev); shutil.rmtree(hedef, ignore_errors=True)
    for yol in degisen_yollar():
        kaynak = os.path.join(KOK, yol)
        if os.path.isfile(kaynak):
            kopya = os.path.join(hedef, yol); os.makedirs(os.path.dirname(kopya), exist_ok=True); shutil.copyfile(kaynak, kopya)

def son_tur_diff(gorev):
    goz = _goz_dizini(gorev)
    if not os.path.isdir(goz): return None
    yollar = set(degisen_yollar())
    for kok, _, dosyalar in os.walk(goz):
        for dosya in dosyalar: yollar.add(os.path.relpath(os.path.join(kok, dosya), goz).replace(os.sep, "/"))
    cikti = []
    for yol in sorted(yollar):
        eski, yeni = os.path.join(goz, yol), os.path.join(KOK, yol)
        sonuc = subprocess.run(["git", "-c", "core.quotepath=false", "diff", "--no-index", "--ignore-cr-at-eol", "--", eski if os.path.exists(eski) else os.devnull, yeni if os.path.exists(yeni) else os.devnull], cwd=KOK, capture_output=True, text=True, encoding="utf-8", errors="replace")
        if sonuc.stdout.strip(): cikti.append(f"### {yol}\n{sonuc.stdout}")
    return "\n".join(cikti) if cikti else "(önceki incelemeden beri değişiklik yok)"

_TUR_DOSYASI = re.compile(r"inceleme-[0-9a-f]{12}\.md")

def tur_sayisi(gorev):
    """ONAY/RED ile biten inceleme turlarını sayar; izlenen (staged/commitli) ve izlenmeyen dosyalar dahil."""
    sayi = 0
    for yol in _z_yollar(git_bytes("ls-files", "--cached", "--others", "--exclude-standard", "-z", "--", gorev)):
        if not _TUR_DOSYASI.fullmatch(os.path.basename(yol)): continue
        try: metin = Path(os.path.join(KOK, yol)).read_text(encoding="utf-8", errors="replace")
        except OSError: continue
        kararlar = _satirlar(metin, "KARAR", ("ONAY", "RED", "EKSIK"))
        if kararlar and kararlar[-1] in ("ONAY", "RED"): sayi += 1
    return sayi

def _istem_ozeti(yol):
    return Path(yol).read_text(encoding="utf-8", errors="replace")[:2500] if yol and os.path.exists(yol) else ""

def _parca_istemi(ozet, parca, sira, toplam, dosyalar):
    return ("Sen kıdemli bir kod inceleyicisisin. Yalnız gerçek mantık, güvenlik, görev çelişkisi, parse/tip ve test gevşetme sorunlarını yaz.\n"
        "Biçim: `- [CİDDİ|ORTA|KÜÇÜK] dosya:satır — sorun — öneri`. CİDDİ varsa ENGEL: VAR ve KARAR: RED; yoksa ENGEL: YOK ve KARAR: ONAY.\n"
        "Başka parçada olan eksik bağlamı CİDDİ sayma; gerekli bağlam yoksa satır başında `BELİRSİZ: <neden>` yaz. Bulgu açıklamasında BELİRSİZ kelimesini satır başına koyma.\n\n"
        f"=== GÖREV ===\n{ozet}\n\nPARÇA {sira}/{toplam}\nTÜM DEĞİŞEN DOSYALAR:\n" + "\n".join(f"- {y}" for y in dosyalar) + f"\n\n=== DIFF PARÇASI ===\n{parca}")

def _normalize(cevap):
    cevap = re.sub(r"\s*(\[(?:CİDDİ|CIDDI|ORTA|KÜÇÜK|KUCUK)\])", r"\n\1", cevap)
    return re.sub(r"\s*((?:ENGEL|KARAR)\s*:)", r"\n\1", cevap)

def _satirlar(metin, etiket, degerler):
    desen = re.compile(rf"^\W*{etiket}\s*:\s*({'|'.join(degerler)})\b", re.IGNORECASE); sonuc = []
    for satir in metin.splitlines():
        eslesme = desen.match(re.sub(r"[*_`]", "", satir).strip())
        if eslesme: sonuc.append(eslesme.group(1).upper())
    return sonuc

_BELIRSIZ_SATIRI = re.compile(r"\W*BEL[İI]RS[İI]Z\b")

def cevap_karari(cevap):
    norm = _normalize(cevap); karar = _satirlar(norm, "KARAR", ("ONAY", "RED")); engel = _satirlar(norm, "ENGEL", ("VAR", "YOK"))
    belirsiz = any(_BELIRSIZ_SATIRI.match(re.sub(r"[*_`]", "", s).strip().upper()) for s in norm.splitlines())
    if belirsiz or not karar or not engel: return "EKSIK"
    if karar[-1] == "RED" or engel[-1] == "VAR" or "[CİDDİ]" in norm or "[CIDDI]" in norm.upper(): return "RED"
    return "ONAY" if karar[-1] == "ONAY" and engel[-1] == "YOK" else "EKSIK"

def birlestir_kararlar(cevaplar):
    kararlar = [cevap_karari(c) for c in cevaplar]
    if "RED" in kararlar: return "RED"
    if "EKSIK" in kararlar or not kararlar: return "EKSIK"
    return "ONAY"

def _cache_dizini(gorev, oz, site):
    ad = hashlib.sha1(gorev.encode("utf-8")).hexdigest()[:12]
    return os.path.join(KOK, ".git", "inceleme-cache", ad, oz, site)

CONFIG_KODLARI = ("OUTPUT_PATH_REJECTED", "SITE_UNSUPPORTED", "INVALID_REQUEST")

class YapilandirmaHatasi(RuntimeError):
    """Yeniden denemenin anlamı olmayan köprü hatası."""

def _gonder(a, istem_yolu, onceki_sohbet=""):
    if a.playwright:
        sonuc = subprocess.run(["node", CALISTIRICI, a.site, istem_yolu, "600", onceki_sohbet], cwd=KOK, capture_output=True, text=True, encoding="utf-8", errors="replace", timeout=610)
        if sonuc.returncode != 0: raise RuntimeError(sonuc.stderr.strip() or "web incelemesi çalıştırılamadı")
        veri = json.loads(sonuc.stdout); cevap = str(veri.get("cevap", "")).strip()
        if not cevap: raise RuntimeError(str(veri.get("hata", "RESPONSE_NOT_STARTED")))
        return cevap, str(veri.get("url", "") or "")
    dizin = os.path.join(KOK, "artifacts", "web-cevap"); os.makedirs(dizin, exist_ok=True)
    cevap_yolu = os.path.join(dizin, f"inceleme-parca-{uuid.uuid4().hex}.md")
    if os.path.exists(cevap_yolu): os.unlink(cevap_yolu)
    try:
        sonuc = subprocess.run([sys.executable, "-I", KOPRU_SOR, a.site, "-f", istem_yolu, "-o", cevap_yolu, "--sure", "600"], cwd=KOK, capture_output=True, text=True, encoding="utf-8", errors="replace", timeout=610)
        if sonuc.returncode != 0 or not os.path.isfile(cevap_yolu):
            mesaj = sonuc.stderr.strip() or "YZ Köprü cevap vermedi"
            if any(kod in mesaj for kod in CONFIG_KODLARI): raise YapilandirmaHatasi(mesaj)
            raise RuntimeError(mesaj)
        return Path(cevap_yolu).read_text(encoding="utf-8", errors="replace").strip(), ""
    finally:
        if os.path.exists(cevap_yolu): os.unlink(cevap_yolu)

def _inceleme_metni(site, oz, cevaplar, karar):
    engel = "YOK" if karar == "ONAY" else "VAR"
    tamamlanan = sum(1 for c in cevaplar if cevap_karari(c) != "EKSIK")
    govde = "\n\n".join(f"## PARÇA {i}/{len(cevaplar)}\n{c}" for i, c in enumerate(cevaplar, 1))
    return f"WEB_INCELEME: {site}\nAGAC: {oz}\nTARIH: {datetime.datetime.now():%Y-%m-%d %H:%M}\nPARCA: {tamamlanan}/{len(cevaplar)}\n\n{govde}\n\nKARAR: {karar}\nENGEL: {engel}\n"

def _parca_cache_adi(sira, toplam, istem):
    return f"parca-{sira}-of-{toplam}-{hashlib.sha1(istem.encode('utf-8')).hexdigest()[:16]}.json"

def _onayla(gorev, oz, site, cevaplar):
    """ONAY dosyasını yazar, aynı ağacın eksik kaydını siler ve son tur gözünü alır."""
    klasor = os.path.join(KOK, gorev); os.makedirs(klasor, exist_ok=True)
    hedef = os.path.join(klasor, f"inceleme-{oz}.md"); Path(hedef).write_text(_inceleme_metni(site, oz, cevaplar, "ONAY"), encoding="utf-8")
    eksik = os.path.join(klasor, f"inceleme-eksik-{oz}.md")
    if os.path.isfile(eksik): os.remove(eksik)
    _goz_al(gorev); return hedef

def hazirla(a):
    paket = diff_paketi(); son = None if (a.tam or tur_sayisi(a.gorev) == 0) else son_tur_diff(a.gorev); metin = son if son is not None else paket.metin
    if len(metin) > a.sinir: raise SystemExit(f"HATA: diff {len(metin)} karakter; tek istek sınırı {a.sinir}. `calistir` komutunu kullanın.")
    oz = agac_ozeti(); istem = _parca_istemi(_istem_ozeti(a.istem), metin, 1, 1, paket.dosyalar)
    yol = os.path.join(KOK, ".playwright-mcp", "inceleme_istem.md"); os.makedirs(os.path.dirname(yol), exist_ok=True); Path(yol).write_text(istem, encoding="utf-8")
    print(f"AGAC={oz} karakter={len(istem)}")

def kaydet(a):
    cevap = Path(a.cevap).read_text(encoding="utf-8", errors="replace").strip(); karar = cevap_karari(cevap)
    if karar != "ONAY": raise SystemExit(f"HATA: cevap kaydedilemez: {karar}")
    oz = agac_ozeti(); print(_onayla(a.gorev, oz, a.site, [cevap]))

def calistir(a, gonder=None):
    if not getattr(a, "zorla", False) and tur_sayisi(a.gorev) >= TUR_SINIRI:
        raise SystemExit(f"HATA: bu görevde {TUR_SINIRI} inceleme turu doldu; yine de devam için --zorla kullanın.")
    baslangic = agac_ozeti(); paket = diff_paketi(); son = None if (a.tam or tur_sayisi(a.gorev) == 0) else son_tur_diff(a.gorev); metin = son if son is not None else paket.metin
    parcalar = parcala_diff(metin, a.sinir)
    print(f"PARCA={len(parcalar)} BOYLAR={','.join(str(len(p)) for p in parcalar)} SATIR={len(metin.splitlines())}"); print("DOSYALAR=" + ", ".join(paket.dosyalar)); print("YALNIZ_SATIR_SONU=" + (", ".join(paket.yalniz_satir_sonu) or "yok")); print("IKILI=" + (", ".join(paket.ikililer) or "yok"))
    if a.kuru: return 0
    gonder = gonder or _gonder; cache = _cache_dizini(a.gorev, baslangic, a.site); os.makedirs(cache, exist_ok=True); cevaplar = []
    for i, parca in enumerate(parcalar, 1):
        istem = _parca_istemi(_istem_ozeti(a.istem), parca, i, len(parcalar), paket.dosyalar)
        cache_yolu = os.path.join(cache, _parca_cache_adi(i, len(parcalar), istem))
        if os.path.isfile(cache_yolu):
            onceki = json.loads(Path(cache_yolu).read_text(encoding="utf-8")).get("cevap", "")
            if cevap_karari(onceki) != "EKSIK": cevaplar.append(onceki); continue
        istem_yolu = os.path.join(KOK, ".playwright-mcp", f"inceleme_parca_{i}.md"); os.makedirs(os.path.dirname(istem_yolu), exist_ok=True); Path(istem_yolu).write_text(istem, encoding="utf-8")
        son_hata = None
        for _ in range(2):
            try:
                cevap, url = gonder(a, istem_yolu, "")
                if not cevap.strip(): raise RuntimeError("boş cevap")
                break
            except YapilandirmaHatasi as hata:
                raise SystemExit(f"HATA: köprü yapılandırma hatası, parçalar denenmedi: {hata}")
            except (RuntimeError, subprocess.TimeoutExpired, json.JSONDecodeError) as hata: son_hata = hata
        else: cevap, url = f"BELİRSİZ: {' '.join(str(son_hata).split())}", ""
        if cevap_karari(cevap) != "EKSIK":
            Path(cache_yolu).write_text(json.dumps({"agac": baslangic, "parca": i, "toplam": len(parcalar), "site": a.site, "ozet": cevap_karari(cevap), "cevap": cevap, "url": url}, ensure_ascii=False, indent=2), encoding="utf-8")
        cevaplar.append(cevap)
    if agac_ozeti() != baslangic: print("EKSIK: inceleme sırasında ağaç değişti", file=sys.stderr); return 2
    karar = birlestir_kararlar(cevaplar)
    if karar == "ONAY":
        hedef = _onayla(a.gorev, baslangic, a.site, cevaplar); print(f"KARAR=ONAY DOSYA={hedef}"); return 0
    onek = "inceleme-eksik-" if karar == "EKSIK" else "inceleme-"
    hedef = os.path.join(KOK, a.gorev, f"{onek}{baslangic}.md"); os.makedirs(os.path.dirname(hedef), exist_ok=True)
    Path(hedef).write_text(_inceleme_metni(a.site, baslangic, cevaplar, karar), encoding="utf-8")
    print(f"KARAR={karar} DOSYA={hedef}", file=sys.stderr); return 2

def parser_olustur():
    p = argparse.ArgumentParser(); alt = p.add_subparsers(dest="komut", required=True); siteler = ["gemini", "chatgpt", "aistudio", "deepseek"]
    for ad in ("hazirla", "calistir"):
        x = alt.add_parser(ad); x.add_argument("--gorev", required=True); x.add_argument("--site", required=True, choices=siteler); x.add_argument("--istem", required=True); x.add_argument("--tam", action="store_true"); x.add_argument("--zorla", action="store_true"); x.add_argument("--playwright", action="store_true"); x.add_argument("--sinir", type=int, default=SINIR, help="varsayılan 12000 karakter: ChatGPT ek dosya eşiğinin altında güvenli pay")
    alt.choices["calistir"].add_argument("--kuru", action="store_true")
    k = alt.add_parser("kaydet"); k.add_argument("--gorev", required=True); k.add_argument("--site", required=True); k.add_argument("--cevap", required=True)
    return p

if __name__ == "__main__":
    a = parser_olustur().parse_args(); sonuc = {"hazirla": hazirla, "kaydet": kaydet, "calistir": calistir}[a.komut](a); raise SystemExit(sonuc or 0)
