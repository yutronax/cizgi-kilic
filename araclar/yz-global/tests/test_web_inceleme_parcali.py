import importlib.util
import json
import os
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path
from types import SimpleNamespace
from unittest.mock import Mock, patch

KOK = Path(__file__).resolve().parents[1]
SPEC = importlib.util.spec_from_file_location("web_inceleme_parcali", KOK / "web_inceleme.py")
MOD = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(MOD)


class ParcaliIncelemeTesti(unittest.TestCase):
    def test_kayipsiz_birlesme(self):
        metin = "diff --git a/a b/a\n@@ -1 +1 @@\n-" + "x\n" * 900 + "+b\n"
        parcalar = MOD.parcala_diff(metin, 300)
        self.assertEqual(metin, "".join(parcalar))
        self.assertGreater(len(parcalar), 2)

    def test_uzun_tek_hunk_satirdan_bolunur(self):
        metin = "@@ -1 +1 @@\n" + "satir\n" * 300
        parcalar = MOD.parcala_diff(metin, 256)
        self.assertEqual(metin, "".join(parcalar))
        self.assertTrue(all(len(p) <= 256 for p in parcalar))

    def test_hunk_siniri_tercih_edilir(self):
        metin = "diff --git a/a b/a\n@@ -1 +1 @@\n" + "-a\n+b\n" * 40 + "@@ -99 +99 @@\n-c\n+d\n"
        parcalar = MOD.parcala_diff(metin, 280)
        self.assertTrue(parcalar[1].startswith("@@"))

    def test_crlf_kayipsizdir(self):
        metin = "diff --git a/a b/a\r\n@@ -1 +1 @@\r\n-a\r\n+b\r\n"
        self.assertEqual(metin, "".join(MOD.parcala_diff(metin, 256)))

    def test_turkce_dosya_adi_istemde_duzdur(self):
        istem = MOD._parca_istemi("g", "d", 1, 2, ["godot/çığlık.gd"])
        self.assertIn("godot/çığlık.gd", istem)
        self.assertNotIn('"godot/', istem)

    def test_ikili_ozet(self):
        self.assertFalse(MOD._metin_mi(b"abc\0def", "resim.png"))
        self.assertTrue(MOD._metin_mi(b"print('x')", "kod.py"))

    def test_bir_parca_red_tumunu_red_yapar(self):
        cevaplar = ["ENGEL: YOK\nKARAR: ONAY", "[CİDDİ] hata\nENGEL: VAR\nKARAR: RED"]
        self.assertEqual("RED", MOD.birlestir_kararlar(cevaplar))

    def test_eksik_cevap_fail_closed(self):
        self.assertEqual("EKSIK", MOD.birlestir_kararlar(["güzel görünüyor"]))
        self.assertEqual("EKSIK", MOD.birlestir_kararlar(["BELİRSİZ\nENGEL: YOK\nKARAR: ONAY"]))

    def test_inceleme_parca_tamlik_satiri(self):
        metin = MOD._inceleme_metni("chatgpt", "abc", ["ENGEL: YOK\nKARAR: ONAY"] * 3, "ONAY")
        self.assertIn("PARCA: 3/3", metin)

    def test_onbellek_anahtari_agaca_baglidir(self):
        bir = MOD._cache_dizini("artifacts/g", "agac1", "chatgpt")
        iki = MOD._cache_dizini("artifacts/g", "agac2", "chatgpt")
        self.assertNotEqual(bir, iki)

    def test_onbellekten_surdurme(self):
        with tempfile.TemporaryDirectory() as gecici:
            args = SimpleNamespace(gorev="artifacts/g", site="chatgpt", istem="", tam=True, sinir=256, kuru=False, playwright=False)
            paket = MOD.DiffPaketi("x" * 300, ["a.py"], [], [])
            cache = Path(gecici) / "cache"; cache.mkdir()
            parcalar = MOD.parcala_diff(paket.metin, 256)
            istem = MOD._parca_istemi(MOD._istem_ozeti(""), parcalar[0], 1, len(parcalar), paket.dosyalar)
            (cache / MOD._parca_cache_adi(1, len(parcalar), istem)).write_text(json.dumps({"cevap": "ENGEL: YOK\nKARAR: ONAY"}), encoding="utf-8")
            cagrilar = []
            def gonder(*_):
                cagrilar.append(1); return "ENGEL: YOK\nKARAR: ONAY", ""
            with patch.object(MOD, "KOK", gecici), patch.object(MOD, "agac_ozeti", return_value="agac"), patch.object(MOD, "diff_paketi", return_value=paket), patch.object(MOD, "tur_sayisi", return_value=0), patch.object(MOD, "_cache_dizini", return_value=str(cache)), patch.object(MOD, "_goz_al"):
                self.assertEqual(0, MOD.calistir(args, gonder))
            self.assertEqual(1, len(cagrilar))

    def test_agac_degisiminde_kaydetmez(self):
        with tempfile.TemporaryDirectory() as gecici:
            args = SimpleNamespace(gorev="artifacts/g", site="chatgpt", istem="", tam=True, sinir=256, kuru=False, playwright=False)
            paket = MOD.DiffPaketi("kisa", ["a.py"], [], [])
            with patch.object(MOD, "KOK", gecici), patch.object(MOD, "agac_ozeti", side_effect=["once", "sonra"]), patch.object(MOD, "diff_paketi", return_value=paket), patch.object(MOD, "tur_sayisi", return_value=0):
                sonuc = MOD.calistir(args, lambda *_: ("ENGEL: YOK\nKARAR: ONAY", ""))
            self.assertEqual(2, sonuc)
            self.assertFalse(any(Path(gecici).rglob("inceleme-*.md")))

    def test_kanca_parca_denetimi_var(self):
        metin = (KOK / "hooks" / "pre-commit").read_text(encoding="utf-8")
        self.assertIn("PARCA=$(sed", metin)
        self.assertIn('"$SOL" = "$SAG"', metin)

    def test_belirsiz_yalniz_satir_basinda_eksik_sayilir(self):
        self.assertEqual("EKSIK", MOD.cevap_karari("BELİRSİZ: test bağlamı yok\nENGEL: YOK\nKARAR: ONAY"))
        self.assertEqual("EKSIK", MOD.cevap_karari("**BELİRSİZ:** bağlam yok\nENGEL: YOK\nKARAR: ONAY"))
        self.assertEqual("ONAY", MOD.cevap_karari("Bulgu yok. BELİRSİZ kalan bağlam yok.\nENGEL: YOK\nKARAR: ONAY"))
        self.assertEqual("ONAY", MOD.cevap_karari("- [ORTA] a.py:1 — BELİRSİZ kalan koşul — kontrol et\nENGEL: YOK\nKARAR: ONAY"))

    def test_parca_cache_adi_istemi_icerir(self):
        self.assertNotEqual(MOD._parca_cache_adi(1, 2, "eski istem"), MOD._parca_cache_adi(1, 2, "yeni istem"))
        self.assertEqual(MOD._parca_cache_adi(1, 2, "ayni"), MOD._parca_cache_adi(1, 2, "ayni"))


def _args(**ek):
    taban = dict(gorev="artifacts/g", site="chatgpt", istem="", tam=True, zorla=False, sinir=256, kuru=False, playwright=False)
    taban.update(ek)
    return SimpleNamespace(**taban)


class CalistirTesti(unittest.TestCase):
    def setUp(self):
        self.gecici = tempfile.TemporaryDirectory()
        self.addCleanup(self.gecici.cleanup)
        self.kok = Path(self.gecici.name)
        self.paket = self._yama("diff_paketi", return_value=MOD.DiffPaketi("kisa", ["a.py"], [], []))
        self._yama("KOK", new=str(self.kok))
        self._yama("agac_ozeti", return_value="agac")
        self.goz = self._yama("_goz_al")
        self.tur = self._yama("tur_sayisi", return_value=0)

    def _yama(self, ad, **ayar):
        yama = patch.object(MOD, ad, **ayar); degisken = yama.start(); self.addCleanup(yama.stop); return degisken

    def _cache(self):
        return Path(MOD._cache_dizini("artifacts/g", "agac", "chatgpt"))

    def test_belirsiz_onbellege_girmez_ve_eksik_yazilir(self):
        gonder = Mock(side_effect=RuntimeError("zaman aşımı"))
        self.assertEqual(2, MOD.calistir(_args(), gonder))
        self.assertEqual(2, gonder.call_count)
        self.assertEqual([], list(self._cache().glob("parca-*.json")))
        metin = (self.kok / "artifacts" / "g" / "inceleme-eksik-agac.md").read_text(encoding="utf-8")
        self.assertIn("PARCA: 0/1", metin); self.assertIn("KARAR: EKSIK", metin); self.assertIn("ENGEL: VAR", metin)
        self.assertFalse(self.goz.called)

    def test_eksik_onbellek_yoksayilir(self):
        istem = MOD._parca_istemi(MOD._istem_ozeti(""), "kisa", 1, 1, ["a.py"])
        self._cache().mkdir(parents=True, exist_ok=True)
        (self._cache() / MOD._parca_cache_adi(1, 1, istem)).write_text(json.dumps({"cevap": "BELİRSİZ: eski"}), encoding="utf-8")
        gonder = Mock(return_value=("ENGEL: YOK\nKARAR: ONAY", ""))
        self.assertEqual(0, MOD.calistir(_args(), gonder))
        self.assertEqual(1, gonder.call_count)

    def test_istem_degisince_onbellek_kullanilmaz(self):
        eski = MOD._parca_istemi("", "kisa", 1, 1, ["a.py"])
        self._cache().mkdir(parents=True, exist_ok=True)
        (self._cache() / MOD._parca_cache_adi(1, 1, eski)).write_text(json.dumps({"cevap": "ENGEL: YOK\nKARAR: ONAY"}), encoding="utf-8")
        istem_dosyasi = self.kok / "gorev.md"; istem_dosyasi.write_text("yeni görev özeti", encoding="utf-8")
        gonder = Mock(return_value=("ENGEL: YOK\nKARAR: ONAY", ""))
        self.assertEqual(0, MOD.calistir(_args(istem=str(istem_dosyasi)), gonder))
        self.assertEqual(1, gonder.call_count)

    def test_red_dosyasi_yazilir(self):
        gonder = Mock(return_value=("[CİDDİ] a.py:1 — hata — düzelt\nENGEL: VAR\nKARAR: RED", ""))
        self.assertEqual(2, MOD.calistir(_args(), gonder))
        metin = (self.kok / "artifacts" / "g" / "inceleme-agac.md").read_text(encoding="utf-8")
        self.assertIn("KARAR: RED", metin); self.assertIn("ENGEL: VAR", metin)
        self.assertFalse(self.goz.called)

    def test_eksik_dosyasi_tamamlanan_sayiyi_yazar(self):
        self.paket.return_value = MOD.DiffPaketi("x" * 300, ["a.py"], [], [])
        gonder = Mock(side_effect=[("ENGEL: YOK\nKARAR: ONAY", ""), ("güzel görünüyor", "")])
        self.assertEqual(2, MOD.calistir(_args(), gonder))
        metin = (self.kok / "artifacts" / "g" / "inceleme-eksik-agac.md").read_text(encoding="utf-8")
        self.assertIn("PARCA: 1/2", metin); self.assertIn("KARAR: EKSIK", metin); self.assertIn("ENGEL: VAR", metin)

    def test_goz_al_yalniz_onayda(self):
        self.assertEqual(2, MOD.calistir(_args(), Mock(return_value=("ENGEL: VAR\nKARAR: RED", ""))))
        self.assertFalse(self.goz.called)
        for dosya in self._cache().glob("*.json"): dosya.unlink()
        self.assertEqual(0, MOD.calistir(_args(), Mock(return_value=("ENGEL: YOK\nKARAR: ONAY", ""))))
        self.assertEqual(1, self.goz.call_count)

    def test_onay_eksik_dosyasini_siler(self):
        klasor = self.kok / "artifacts" / "g"; klasor.mkdir(parents=True)
        (klasor / "inceleme-eksik-agac.md").write_text("eski eksik", encoding="utf-8")
        self.assertEqual(0, MOD.calistir(_args(), Mock(return_value=("ENGEL: YOK\nKARAR: ONAY", ""))))
        self.assertFalse((klasor / "inceleme-eksik-agac.md").exists())
        self.assertTrue((klasor / "inceleme-agac.md").exists())

    def test_tur_sinirinda_durur_zorla_gecer(self):
        self.tur.return_value = MOD.TUR_SINIRI
        gonder = Mock(return_value=("ENGEL: YOK\nKARAR: ONAY", ""))
        with self.assertRaises(SystemExit):
            MOD.calistir(_args(), gonder)
        self.assertFalse(gonder.called)
        self.assertEqual(0, MOD.calistir(_args(zorla=True), gonder))
        self.assertEqual(1, gonder.call_count)

class TurSayisiTesti(unittest.TestCase):
    def test_tur_sayisi_eksik_saymaz_izleneni_sayar(self):
        gecici = tempfile.TemporaryDirectory(); self.addCleanup(gecici.cleanup)
        kok = Path(gecici.name)
        subprocess.run(["git", "init", "-q", str(kok)], check=True)
        klasor = kok / "artifacts" / "g"; klasor.mkdir(parents=True)
        (klasor / "inceleme-0123456789ab.md").write_text("x\nKARAR: ONAY\nENGEL: YOK\n", encoding="utf-8")
        (klasor / "inceleme-bbbbbbbbbbbb.md").write_text("x\nKARAR: RED\nENGEL: VAR\n", encoding="utf-8")
        (klasor / "inceleme-eksik-cccccccccccc.md").write_text("x\nKARAR: EKSIK\nENGEL: VAR\n", encoding="utf-8")
        (klasor / "inceleme-istem.md").write_text("x\nKARAR: ONAY\nENGEL: YOK\n", encoding="utf-8")
        subprocess.run(["git", "-C", str(kok), "add", "artifacts/g/inceleme-bbbbbbbbbbbb.md"], check=True)
        with patch.object(MOD, "KOK", str(kok)):
            self.assertEqual(2, MOD.tur_sayisi("artifacts/g"))


def _sunucu_cikti_yolu():
    import ast
    kaynak = (KOK / "yz-kopru" / "sunucu.py").read_text(encoding="utf-8")
    dugum = next(d for d in ast.parse(kaynak).body if isinstance(d, ast.FunctionDef) and d.name == "cikti_yolu")
    ad = {"re": __import__("re"), "Path": Path, "KOK": Path("/")}
    exec(compile(ast.Module(body=[dugum], type_ignores=[]), "sunucu.py", "exec"), ad)
    return ad["cikti_yolu"]


class GonderTesti(unittest.TestCase):
    def setUp(self):
        self.gecici = tempfile.TemporaryDirectory(); self.addCleanup(self.gecici.cleanup)
        self.kok = Path(self.gecici.name); (self.kok / ".git").mkdir()
        p = patch.object(MOD, "KOK", str(self.kok)); p.start(); self.addCleanup(p.stop)
        self.istem = self.kok / "istem.md"; self.istem.write_text("istem", encoding="utf-8")

    def test_cevap_yolu_sunucuca_kabul_edilir(self):
        cikti_yolu = _sunucu_cikti_yolu()
        goruldu = {}
        def kosu(komut, **_):
            hedef = komut[komut.index("-o") + 1]; goruldu["yol"] = hedef
            Path(hedef).write_text("ENGEL: YOK\nKARAR: ONAY", encoding="utf-8")
            return SimpleNamespace(returncode=0, stdout="", stderr="")
        with patch.object(MOD.subprocess, "run", side_effect=kosu):
            cevap, _ = MOD._gonder(_args(), str(self.istem))
        self.assertIn("KARAR: ONAY", cevap)
        self.assertIsNotNone(cikti_yolu({"id": "test-id", "cikti": goruldu["yol"], "kok": str(self.kok)}))
        self.assertFalse(Path(goruldu["yol"]).exists())

    def test_yapilandirma_hatasinda_denemeden_durur(self):
        sayac = {"n": 0}
        def kosu(komut, **_):
            sayac["n"] += 1
            return SimpleNamespace(returncode=1, stdout="", stderr="OUTPUT_PATH_REJECTED: gecersiz cikti yolu")
        with patch.object(MOD.subprocess, "run", side_effect=kosu), patch.object(MOD, "agac_ozeti", return_value="agac"), patch.object(MOD, "diff_paketi", return_value=MOD.DiffPaketi("kisa", ["a.py"], [], [])), patch.object(MOD, "tur_sayisi", return_value=0), patch.object(MOD, "_goz_al"):
            with self.assertRaises(SystemExit):
                MOD.calistir(_args(tam=True, istem=str(self.istem)), None)
        self.assertEqual(1, sayac["n"])


class HookTesti(unittest.TestCase):
    def setUp(self):
        self.gecici = tempfile.TemporaryDirectory()
        self.addCleanup(self.gecici.cleanup)
        self.kok = Path(self.gecici.name)
        self.sayac = 0

    def _depo(self, inceleme_metni):
        self.sayac += 1
        repo = self.kok / f"repo{self.sayac}"; repo.mkdir()
        bos = self.kok / "bos-hook"; bos.mkdir(exist_ok=True)
        env = {**os.environ, "YZ_ARACLAR": str(KOK)}
        git = lambda *a: subprocess.run(["git", "-C", str(repo), *a], check=True, capture_output=True, text=True)
        git("init", "-q", "-b", "master"); git("config", "user.email", "test@example.com"); git("config", "user.name", "test")
        (repo / ".yz-araclar.json").write_text(json.dumps({"inceleme_yollari": ["src"], "durum_dosyasi": ""}), encoding="utf-8")
        (repo / "src").mkdir(); (repo / "src" / "a.py").write_text("print(1)\n", encoding="utf-8")
        git("add", "-A"); subprocess.run(["git", "-C", str(repo), "-c", f"core.hooksPath={bos.as_posix()}", "-c", "commit.gpgsign=false", "commit", "-q", "-m", "ilk"], check=True, capture_output=True)
        (repo / "src" / "a.py").write_text("print(2)\n", encoding="utf-8"); git("add", "src/a.py")
        oz = subprocess.run([sys.executable, "-I", str(KOK / "agac_ozeti.py"), "--index"], cwd=repo, capture_output=True, text=True, env=env, check=True).stdout.strip()
        klasor = repo / "artifacts" / "g"; klasor.mkdir(parents=True)
        (klasor / f"inceleme-{oz}.md").write_text(inceleme_metni.replace("AGAC_OZETI", oz), encoding="utf-8")
        git("add", "artifacts/g")
        return subprocess.run(["sh", (KOK / "hooks" / "pre-commit").as_posix()], cwd=repo, capture_output=True, text=True, encoding="utf-8", env=env).returncode

    def _baslik(self, parca="1/1"):
        return f"WEB_INCELEME: chatgpt\nAGAC: AGAC_OZETI\nPARCA: {parca}\n\n## PARÇA 1/1\n"

    def test_red_dosyasi_govdedeki_engel_yok_ile_gecmez(self):
        icerik = self._baslik() + "- [CİDDİ] a.py:1 — hata\nENGEL: YOK\nKARAR: ONAY\n\nKARAR: RED\nENGEL: VAR\n"
        self.assertNotEqual(0, self._depo(icerik))

    def test_son_karar_satirlari_okunur(self):
        icerik = self._baslik() + "KARAR: RED\nENGEL: VAR\n\nKARAR: ONAY\nENGEL: YOK\n"
        self.assertEqual(0, self._depo(icerik))

    def test_onay_dosyasi_gecer(self):
        self.assertEqual(0, self._depo(self._baslik() + "ENGEL: YOK\nKARAR: ONAY\n"))

    def test_eksik_dosya_reddedilir(self):
        icerik = self._baslik("1/2") + "BELİRSİZ: bağlam yok\nKARAR: EKSIK\nENGEL: VAR\n"
        self.assertNotEqual(0, self._depo(icerik))

    def test_kullanici_karari_gecer(self):
        self.assertEqual(0, self._depo(self._baslik() + "KARAR: RED\nENGEL: VAR\nKULLANICI_KARARI: onay\n"))


if __name__ == "__main__":
    unittest.main()
