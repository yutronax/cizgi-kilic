import importlib.util
import base64
import http.client
import json
import os
import tempfile
import threading
import unittest
from unittest.mock import patch
from pathlib import Path
from urllib.error import HTTPError
from urllib.request import Request, urlopen


YOL = Path(__file__).resolve().parents[1] / "sunucu.py"
ANAHTAR_KLASORU = tempfile.mkdtemp()
os.environ["HOME"] = ANAHTAR_KLASORU
os.environ["USERPROFILE"] = ANAHTAR_KLASORU
SPEC = importlib.util.spec_from_file_location("yz_kopru_sunucu", YOL)
SUNUCU = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(SUNUCU)


class SunucuTesti(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.http = SUNUCU.ThreadingHTTPServer(("127.0.0.1", 0), SUNUCU.Istek)
        cls.adres = f"http://127.0.0.1:{cls.http.server_port}"
        cls.is_parcasi = threading.Thread(target=cls.http.serve_forever, daemon=True)
        cls.is_parcasi.start()

    @classmethod
    def tearDownClass(cls):
        cls.http.shutdown()
        cls.http.server_close()

    def setUp(self):
        SUNUCU.SIRALAR.clear()
        for ad in ("TESLIM_EDILEN", "TESLIM_SURELERI", "TAMAMLANAN"):
            if hasattr(SUNUCU, ad):
                getattr(SUNUCU, ad).clear()
        self.gecici = tempfile.TemporaryDirectory()
        self.addCleanup(self.gecici.cleanup)
        self.kok = Path(self.gecici.name)
        self.artifacts = self.kok / "artifacts"
        self.artifacts.mkdir()
        kok_patch = patch.object(SUNUCU, "KOK", self.kok)
        kok_patch.start()
        self.addCleanup(kok_patch.stop)

    def istek(self, yol, veri=None, anahtar=None):
        govde = None if veri is None else json.dumps(veri).encode()
        req = Request(self.adres + yol, data=govde, headers={"X-Kopru": SUNUCU.ANAHTAR if anahtar is None else anahtar, "Content-Type": "application/json"})
        with urlopen(req) as cevap:
            return cevap.status, cevap.read()

    def test_yetkisiz_istek_reddedilir(self):
        with self.assertRaises(HTTPError) as hata:
            self.istek("/durum", anahtar="yanlis")
        self.assertEqual(hata.exception.code, 401)

    def test_bos_anahtar_ve_header_reddedilir(self):
        for headers in ({}, {"X-Kopru": ""}):
            with self.subTest(headers=headers), patch.object(SUNUCU, "ANAHTAR", ""):
                with self.assertRaises(HTTPError) as hata:
                    urlopen(Request(self.adres + "/durum", headers=headers))
                self.assertEqual(hata.exception.code, 401)

    def teslim_et(self, veri):
        soru = {k: veri[k] for k in ("id", "site", "cikti")}
        soru["metin"] = "soru"
        self.assertEqual(self.istek("/soru", soru)[0], 202)
        kod, govde = self.istek(f"/sira?site={veri['site']}")
        self.assertEqual(kod, 200)
        self.assertEqual(json.loads(govde)["id"], veri["id"])

    def test_soru_kuyruga_girer_ve_bir_kez_alinir(self):
        soru = {"site": "chatgpt", "metin": "Merhaba", "id": "abc"}
        self.assertEqual(self.istek("/soru", soru)[0], 202)
        kod, govde = self.istek("/sira?site=chatgpt")
        self.assertEqual(kod, 200)
        self.assertEqual(json.loads(govde), soru)
        self.assertEqual(self.istek("/sira?site=chatgpt")[0], 204)

    def test_ekli_soru_kuyrukta_korunur(self):
        soru = {"site": "gemini", "metin": "incele", "id": "ek1", "ekler": [{"ad": "diff.txt", "mime": "text/plain", "icerik": "YWJj"}]}
        self.assertEqual(self.istek("/soru", soru)[0], 202)
        _, govde = self.istek("/sira?site=gemini")
        self.assertEqual(json.loads(govde)["ekler"], soru["ekler"])

    def test_site_kuyruklari_ayridir(self):
        self.istek("/soru", {"site": "gemini", "metin": "x", "id": "g"})
        self.assertEqual(self.istek("/sira?site=chatgpt")[0], 204)
        self.assertEqual(self.istek("/sira?site=gemini")[0], 200)

    def test_bekleyen_site_basina_kuyruk_uzunlugunu_verir(self):
        self.istek("/soru", {"site": "deepseek", "metin": "x", "id": "d1"})
        self.istek("/soru", {"site": "deepseek", "metin": "y", "id": "d2"})
        kod, govde = self.istek("/bekleyen")
        self.assertEqual(kod, 200)
        self.assertEqual(json.loads(govde), {"deepseek": 2})

    def test_cevap_verilen_yola_yazilir(self):
        with tempfile.TemporaryDirectory(dir=self.artifacts) as gecici:
            hedef = Path(gecici) / "cevap.md"
            veri = {"id": "a", "site": "chatgpt", "metin": "sonuç", "url": "https://chatgpt.com/c/1", "durum": "tamam", "cikti": str(hedef)}
            self.teslim_et(veri)
            self.assertEqual(self.istek("/cevap", veri)[0], 200)
            self.assertEqual(hedef.read_text(encoding="utf-8"), "sonuç\n")

    def test_iki_repo_ayni_sunucuda_kendi_artifacts_dizinine_yazar(self):
        for sira in (1, 2):
            repo = self.kok / f"repo{sira}"
            (repo / ".git").mkdir(parents=True)
            (repo / "artifacts").mkdir()
            hedef = repo / "artifacts" / "cevap.md"
            soru = {"id": f"repo-{sira}", "site": "chatgpt", "metin": "soru", "kok": str(repo), "cikti": str(hedef)}
            self.assertEqual(self.istek("/soru", soru)[0], 202)
            self.assertEqual(self.istek("/sira?site=chatgpt")[0], 200)
            cevap = {"id": soru["id"], "site": "chatgpt", "metin": f"cevap{sira}", "url": "https://chatgpt.com", "durum": "tamam", "kok": str(self.kok), "cikti": str(self.kok / "sahte.md")}
            self.assertEqual(self.istek("/cevap", cevap)[0], 200)
            self.assertEqual(hedef.read_text(encoding="utf-8"), f"cevap{sira}\n")
            self.assertFalse((self.kok / "sahte.md").exists())

    def test_gecersiz_repo_koku_reddedilir(self):
        hedef = self.artifacts / "x.md"
        for kok in ("goreli", str(self.kok / "yok"), str(self.kok)):
            with self.subTest(kok=kok):
                self.reddedilir("/soru", {"id": "kok-bad", "site": "gemini", "metin": "x", "kok": kok, "cikti": str(hedef)}, "OUTPUT_PATH_REJECTED")

    def test_hata_durumu_ayri_hata_dosyasina_yazilir(self):
        with tempfile.TemporaryDirectory(dir=self.artifacts) as gecici:
            hedef = Path(gecici) / "cevap.md"
            veri = {"id": "h1", "site": "chatgpt", "metin": "oturum gerekli", "url": "https://chatgpt.com", "durum": "hata", "cikti": str(hedef)}
            self.teslim_et(veri)
            self.assertEqual(self.istek("/cevap", veri)[0], 200)
            self.assertFalse(hedef.exists())
            self.assertIn("oturum gerekli", (hedef.parent / "h1.hata.txt").read_text(encoding="utf-8"))

    def test_hata_metni_tamam_durumunda_da_hata_dosyasina_yazilir(self):
        with tempfile.TemporaryDirectory(dir=self.artifacts) as gecici:
            hedef = Path(gecici) / "cevap.md"
            veri = {"id": "h2", "site": "chatgpt", "metin": "HATA: bot kontrolu", "url": "https://chatgpt.com", "durum": "tamam", "cikti": str(hedef)}
            self.teslim_et(veri)
            self.assertEqual(self.istek("/cevap", veri)[0], 200)
            self.assertFalse(hedef.exists())
            self.assertIn("HATA: bot kontrolu", (hedef.parent / "h2.hata.txt").read_text(encoding="utf-8"))

    def test_ek_desteklenmedi_cevabi_hata_yazilir(self):
        with tempfile.TemporaryDirectory(dir=self.artifacts) as gecici:
            hedef = Path(gecici) / "cevap.md"
            veri = {"id": "e1", "site": "deepseek", "metin": "sonuç", "url": "https://chat.deepseek.com", "durum": "ek-desteklenmedi", "cikti": str(hedef)}
            self.teslim_et(veri)
            self.assertEqual(self.istek("/cevap", veri)[0], 200)
            self.assertFalse(hedef.exists())
            self.assertTrue((hedef.parent / "e1.hata.txt").is_file())

    def test_yedi_site_fifo_ve_izolasyon(self):
        siteler = ("chatgpt", "gemini", "aistudio", "deepseek", "perplexity", "grok", "manus")
        for site in siteler:
            for i in range(2):
                self.assertEqual(self.istek("/soru", {"site": site, "metin": str(i), "id": f"{site}-{i}"})[0], 202)
        for site in siteler:
            for i in range(2):
                kod, govde = self.istek(f"/sira?site={site}")
                self.assertEqual(kod, 200)
                self.assertEqual(json.loads(govde)["id"], f"{site}-{i}")
            self.assertEqual(self.istek(f"/sira?site={site}")[0], 204)

    def reddedilir(self, yol, veri, kod):
        with self.assertRaises(HTTPError) as hata:
            self.istek(yol, veri)
        self.assertEqual(hata.exception.code, 400)
        self.assertEqual(json.loads(hata.exception.read())["kod"], kod)

    def test_desteklenmeyen_site_kuyruga_girmez(self):
        for site in ("evil", "../gemini", "gemini.evil"):
            with self.subTest(site=site):
                self.reddedilir("/soru", {"site": site, "metin": "x", "id": "bad"}, "SITE_UNSUPPORTED")
        self.assertFalse(any(SUNUCU.SIRALAR.values()))

    def test_cikti_yolu_artifact_disina_yazamaz(self):
        for hedef in (self.kok / "dis.md", self.artifacts / ".." / "dis.md"):
            with self.subTest(hedef=hedef):
                self.reddedilir("/soru", {"id": "bad", "site": "gemini", "metin": "x", "cikti": str(hedef)}, "OUTPUT_PATH_REJECTED")
                self.assertFalse((self.kok / "dis.md").exists())

    def test_gecersiz_ekler_kuyruga_girmez(self):
        for ad, mime, icerik in (("../x.txt", "text/plain", "YWJj"), ("a\\b.txt", "text/plain", "YWJj"), ("a\x00.txt", "text/plain", "YWJj"), ("x" * 1024, "text/plain", "YWJj"), ("x.exe", "application/x-msdownload", "YWJj"), ("x.txt", "text/plain", "!!!!")):
            with self.subTest(ad=ad[:20], mime=mime):
                self.reddedilir("/soru", {"site": "gemini", "metin": "x", "id": "bad", "ekler": [{"ad": ad, "mime": mime, "icerik": icerik}]}, "ATTACHMENT_REJECTED")
        self.assertFalse(any(SUNUCU.SIRALAR.values()))

    def test_bos_basarili_cevap_olusturulmaz(self):
        hedef = self.artifacts / "bos.md"
        veri = {"id": "bos", "site": "gemini", "url": "https://gemini.google.com/app", "metin": "  ", "durum": "tamam", "cikti": str(hedef)}
        self.teslim_et(veri)
        self.assertEqual(self.istek("/cevap", veri)[0], 200)
        self.assertFalse(hedef.exists())
        self.assertIn("NO_OPERATION", (hedef.parent / "bos.hata.txt").read_text(encoding="utf-8"))

    def test_kismi_cevap_tani_ve_metin_korunur(self):
        hedef = self.artifacts / "kismi.md"
        veri = {"id": "kismi", "site": "gemini", "url": "https://gemini.google.com/app", "metin": "eldeki cevap", "durum": "kismi", "kod": "RESPONSE_INCOMPLETE", "sure_ms": 120000, "neden": "zaman asimi", "cikti": str(hedef)}
        self.teslim_et(veri)
        self.assertEqual(self.istek("/cevap", veri)[0], 200)
        self.assertFalse(hedef.exists())
        sonuc = (hedef.parent / "kismi.hata.txt").read_text(encoding="utf-8")
        for alan in ("RESPONSE_INCOMPLETE", "eldeki cevap", "gemini", "kismi", "120000"):
            self.assertIn(alan, sonuc)

    def test_cevap_yalniz_teslim_edilen_isle_eslesir(self):
        hedef = self.artifacts / "bagli.md"
        veri = {"id": "bagli", "site": "gemini", "url": "https://gemini.google.com/app", "metin": "cevap", "durum": "tamam", "cikti": str(hedef)}
        soru = {"id": veri["id"], "site": veri["site"], "cikti": veri["cikti"], "metin": "soru"}
        self.assertEqual(self.istek("/soru", soru)[0], 202)
        with self.assertRaises(HTTPError) as hata:
            self.istek("/cevap", veri)
        self.assertEqual(hata.exception.code, 409)
        self.assertEqual(json.loads(hata.exception.read())["kod"], "JOB_NOT_DELIVERED")
        self.assertEqual(self.istek("/sira?site=gemini")[0], 200)
        baska_hedef = self.artifacts / "baska.md"
        for degisiklik, kod in (({"id": "stale"}, "JOB_NOT_DELIVERED"), ({"site": "chatgpt", "url": "https://chatgpt.com/"}, "JOB_MISMATCH")):
            with self.subTest(degisiklik=degisiklik), self.assertRaises(HTTPError) as hata:
                self.istek("/cevap", {**veri, **degisiklik})
            self.assertEqual(hata.exception.code, 409)
            self.assertEqual(json.loads(hata.exception.read())["kod"], kod)
        self.assertFalse(hedef.exists())
        self.assertFalse(baska_hedef.exists())
        self.assertEqual(self.istek("/cevap", {**veri, "cikti": str(baska_hedef)})[0], 200)
        self.assertEqual(hedef.read_text(encoding="utf-8"), "cevap\n")
        self.assertFalse(baska_hedef.exists())

    def test_terminal_cevap_yeniden_yazilmaz(self):
        hedef = self.artifacts / "terminal.md"
        veri = {"id": "terminal", "site": "gemini", "url": "https://gemini.google.com/app", "metin": "cevap", "durum": "tamam", "cikti": str(hedef)}
        self.teslim_et(veri)
        self.assertEqual(self.istek("/cevap", veri)[0], 200)
        once = hedef.stat().st_mtime_ns
        self.assertEqual(self.istek("/cevap", veri)[0], 200)
        self.assertEqual(hedef.stat().st_mtime_ns, once)
        with self.assertRaises(HTTPError) as hata:
            self.istek("/cevap", {**veri, "metin": "sahte"})
        self.assertEqual(hata.exception.code, 409)
        self.assertEqual(hedef.read_text(encoding="utf-8"), "cevap\n")

    def test_teslim_zaman_asimi_terminal_ve_gec_cevap_reddi(self):
        hedef = self.artifacts / "sure.md"
        veri = {"id": "sure", "site": "gemini", "url": "https://gemini.google.com/app", "metin": "gec cevap", "durum": "tamam", "cikti": str(hedef)}
        def durum():
            return json.loads(self.istek("/is-durum?id=sure")[1])["durum"]
        self.assertEqual(durum(), "yok")
        self.teslim_et(veri)
        self.assertEqual(durum(), "teslim")
        SUNUCU.TESLIM_SURELERI["sure"] -= SUNUCU.TESLIM_ZAMAN_ASIMI + 1
        self.assertEqual(durum(), "bitti")
        hata_yolu = hedef.parent / "sure.hata.txt"
        hata = json.loads(hata_yolu.read_text(encoding="utf-8"))
        self.assertEqual(hata["kod"], "NO_OPERATION")
        self.assertEqual(hata["id"], "sure")
        self.assertEqual(hata["site"], "gemini")
        self.assertGreaterEqual(hata["sure_ms"], SUNUCU.TESLIM_ZAMAN_ASIMI * 1000)
        self.assertNotIn("sure", SUNUCU.TESLIM_EDILEN)
        self.assertNotIn("sure", SUNUCU.TESLIM_SURELERI)
        self.assertEqual(self.istek("/sira?site=gemini")[0], 204)
        with self.assertRaises(HTTPError) as gec:
            self.istek("/cevap", veri)
        self.assertEqual(gec.exception.code, 409)
        self.assertFalse(hedef.exists())
        self.assertEqual(json.loads(hata_yolu.read_text(encoding="utf-8")), hata)

    def test_bekleyen_baslik_ve_kosullu_kuyruk_alimi(self):
        for kimlik in ("ilk", "ikinci"):
            self.assertEqual(self.istek("/soru", {"site": "gemini", "metin": "soru", "id": kimlik})[0], 202)
        def bekleyen():
            req = Request(self.adres + "/bekleyen", headers={"X-Kopru": SUNUCU.ANAHTAR})
            with urlopen(req) as cevap:
                return json.loads(cevap.read()), json.loads(cevap.headers["X-Kopru-Ilkler"])
        self.assertEqual(bekleyen(), ({"gemini": 2}, {"gemini": "ilk"}))
        self.assertEqual(self.istek("/sira?site=gemini&id=ikinci")[0], 204)
        self.assertEqual(bekleyen(), ({"gemini": 2}, {"gemini": "ilk"}))
        kod, govde = self.istek("/sira?site=gemini&id=ilk")
        self.assertEqual(kod, 200)
        self.assertEqual(json.loads(govde)["id"], "ilk")
        self.assertEqual(bekleyen(), ({"gemini": 1}, {"gemini": "ikinci"}))
        self.assertEqual(self.istek("/sira?site=gemini&id=ilk")[0], 204)
        self.assertEqual(bekleyen(), ({"gemini": 1}, {"gemini": "ikinci"}))

    def test_tamamlanan_kayitlar_sinirli_tutulur(self):
        hedef = self.artifacts / "saklama.md"
        # Saklama sınırını tetikleyen önceden tamamlanmış kayıtlar.
        for i in range(1000):
            SUNUCU.TAMAMLANAN[f"eski-{i}"] = ("gemini", self.kok, hedef, hedef, b"parmakizi")
        veri = {"id": "yeni", "site": "gemini", "url": "https://gemini.google.com/app", "metin": "cevap", "durum": "tamam", "cikti": str(hedef)}
        self.teslim_et(veri)
        self.assertEqual(self.istek("/cevap", veri)[0], 200)
        self.assertEqual(len(SUNUCU.TAMAMLANAN), 1000)
        self.assertEqual(json.loads(self.istek("/is-durum?id=eski-0")[1])["durum"], "yok")
        self.assertEqual(json.loads(self.istek("/is-durum?id=eski-999")[1])["durum"], "bitti")
        self.assertEqual(json.loads(self.istek("/is-durum?id=yeni")[1])["durum"], "bitti")
        self.assertEqual(self.istek("/cevap", veri)[0], 200)

    def test_content_length_sinirlari_govdeyi_beklemeden_reddedilir(self):
        for uzunluk, beklenen in (("-1", 400), ("abc", 400), (str(8 * 1024 * 1024 + 1), 413)):
            with self.subTest(uzunluk=uzunluk):
                conn = http.client.HTTPConnection("127.0.0.1", self.http.server_port, timeout=3)
                try:
                    conn.putrequest("POST", "/soru")
                    conn.putheader("X-Kopru", SUNUCU.ANAHTAR)
                    conn.putheader("Content-Length", uzunluk)
                    conn.endheaders()
                    self.assertEqual(conn.getresponse().status, beklenen)
                finally:
                    conn.close()
        self.assertFalse(any(SUNUCU.SIRALAR.values()))

    def test_toplam_ek_boyutu_bes_mib_asamaz(self):
        # Tek tek geçerli iki ek, gövde sınırının altında fakat toplam 5 MiB'nin üstünde.
        icerik = base64.b64encode(b"x" * (5 * 1024 * 1024 // 2 + 1)).decode("ascii")
        ekler = [{"ad": ad, "mime": "text/plain", "icerik": icerik} for ad in ("a.txt", "b.txt")]
        with self.assertRaises(HTTPError) as hata:
            self.istek("/soru", {"id": "buyuk-toplam", "site": "gemini", "metin": "soru", "ekler": ekler})
        self.assertEqual(hata.exception.code, 400)
        self.assertEqual(json.loads(hata.exception.read())["kod"], "ATTACHMENT_REJECTED")
        self.assertFalse(any(SUNUCU.SIRALAR.values()))

    def test_gecersiz_soru_reddedilir(self):
        with self.assertRaises(HTTPError) as hata:
            self.istek("/soru", {"site": "chatgpt"})
        self.assertEqual(hata.exception.code, 400)


if __name__ == "__main__":
    unittest.main()
