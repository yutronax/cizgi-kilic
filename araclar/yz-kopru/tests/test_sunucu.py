import importlib.util
import json
import os
import tempfile
import threading
import unittest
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

    def istek(self, yol, veri=None, anahtar=None):
        govde = None if veri is None else json.dumps(veri).encode()
        req = Request(self.adres + yol, data=govde, headers={"X-Kopru": anahtar or SUNUCU.ANAHTAR, "Content-Type": "application/json"})
        with urlopen(req) as cevap:
            return cevap.status, cevap.read()

    def test_yetkisiz_istek_reddedilir(self):
        with self.assertRaises(HTTPError) as hata:
            self.istek("/durum", anahtar="yanlis")
        self.assertEqual(hata.exception.code, 401)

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

    def test_cevap_verilen_yola_yazilir(self):
        with tempfile.TemporaryDirectory() as gecici:
            hedef = Path(gecici) / "cevap.md"
            veri = {"id": "a", "site": "chatgpt", "metin": "sonuç", "url": "https://chatgpt.com/c/1", "durum": "tamam", "cikti": str(hedef)}
            self.assertEqual(self.istek("/cevap", veri)[0], 200)
            self.assertEqual(hedef.read_text(encoding="utf-8"), "sonuç\n")

    def test_hata_durumu_ayri_hata_dosyasina_yazilir(self):
        with tempfile.TemporaryDirectory() as gecici:
            hedef = Path(gecici) / "cevap.md"
            veri = {"id": "h1", "site": "chatgpt", "metin": "oturum gerekli", "url": "https://chatgpt.com", "durum": "hata", "cikti": str(hedef)}
            self.assertEqual(self.istek("/cevap", veri)[0], 200)
            self.assertFalse(hedef.exists())
            self.assertEqual((hedef.parent / "h1.hata.txt").read_text(encoding="utf-8"), "oturum gerekli\n")

    def test_hata_metni_tamam_durumunda_da_hata_dosyasina_yazilir(self):
        with tempfile.TemporaryDirectory() as gecici:
            hedef = Path(gecici) / "cevap.md"
            veri = {"id": "h2", "site": "chatgpt", "metin": "HATA: bot kontrolu", "url": "https://chatgpt.com", "durum": "tamam", "cikti": str(hedef)}
            self.assertEqual(self.istek("/cevap", veri)[0], 200)
            self.assertFalse(hedef.exists())
            self.assertEqual((hedef.parent / "h2.hata.txt").read_text(encoding="utf-8"), "HATA: bot kontrolu\n")

    def test_ek_desteklenmedi_cevabi_basarili_yazilir(self):
        with tempfile.TemporaryDirectory() as gecici:
            hedef = Path(gecici) / "cevap.md"
            veri = {"id": "e1", "site": "deepseek", "metin": "sonuç", "url": "https://chat.deepseek.com", "durum": "ek-desteklenmedi", "cikti": str(hedef)}
            self.assertEqual(self.istek("/cevap", veri)[0], 200)
            self.assertEqual(hedef.read_text(encoding="utf-8"), "sonuç\n")

    def test_gecersiz_soru_reddedilir(self):
        with self.assertRaises(HTTPError) as hata:
            self.istek("/soru", {"site": "chatgpt"})
        self.assertEqual(hata.exception.code, 400)


if __name__ == "__main__":
    unittest.main()
