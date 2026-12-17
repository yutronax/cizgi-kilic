import contextlib
import base64
import importlib.util
import io
import sys
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch


YOL = Path(__file__).resolve().parents[1] / "sor.py"
SPEC = importlib.util.spec_from_file_location("yz_kopru_sor", YOL)
SOR = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(SOR)


class SorTesti(unittest.TestCase):
    def test_ek_dosyasi_base64_mime_ve_ad_ile_kuyruga_gider(self):
        with tempfile.TemporaryDirectory() as gecici:
            ek = Path(gecici) / "paket.txt"
            ek.write_bytes(b"uzun diff")
            self.assertEqual(SOR.ekleri_oku([ek]), [{
                "ad": "paket.txt", "mime": "text/plain", "icerik": base64.b64encode(b"uzun diff").decode("ascii")
            }])

    def test_bes_mb_uzeri_ek_reddedilir(self):
        with tempfile.TemporaryDirectory() as gecici:
            ek = Path(gecici) / "buyuk.bin"
            ek.write_bytes(b"x" * (SOR.EK_BOYUT_SINIRI + 1))
            with self.assertRaisesRegex(ValueError, "5 MB"):
                SOR.ekleri_oku([ek])

    def test_hata_dosyasi_stderr_ve_kod_2_uretir(self):
        with tempfile.TemporaryDirectory() as gecici:
            hedef = Path(gecici) / "cevap.md"
            (hedef.parent / "sabit.hata.txt").write_text("HATA: oturum gerekli\n", encoding="utf-8")
            stderr = io.StringIO()
            stdout = io.StringIO()
            kimlik = type("Kimlik", (), {"hex": "sabit"})()
            with patch.object(SOR.uuid, "uuid4", return_value=kimlik), \
                 patch.object(SOR, "sunucu_hazirla", return_value="anahtar"), \
                 patch.object(SOR, "istek"), \
                 patch.object(sys, "argv", ["sor.py", "chatgpt", "-m", "soru", "-o", str(hedef)]), \
                 contextlib.redirect_stderr(stderr), contextlib.redirect_stdout(stdout):
                kod = SOR.main()
            self.assertEqual(kod, 2)
            self.assertEqual(stderr.getvalue(), "HATA: oturum gerekli\n")
            self.assertEqual(stdout.getvalue(), "")
            self.assertFalse(hedef.exists())

    def test_zaman_asimi_dolu_metin_cevap_sayilir_kod_0(self):
        with tempfile.TemporaryDirectory() as gecici:
            hedef = Path(gecici) / "cevap.md"
            (hedef.parent / "sabit.hata.txt").write_text("[ORTA] x — y\nENGEL: YOK\nKARAR: ONAY\n", encoding="utf-8")
            stderr = io.StringIO()
            stdout = io.StringIO()
            kimlik = type("Kimlik", (), {"hex": "sabit"})()
            with patch.object(SOR.uuid, "uuid4", return_value=kimlik), \
                 patch.object(SOR, "sunucu_hazirla", return_value="anahtar"), \
                 patch.object(SOR, "istek"), \
                 patch.object(sys, "argv", ["sor.py", "chatgpt", "-m", "soru", "-o", str(hedef)]), \
                 contextlib.redirect_stderr(stderr), contextlib.redirect_stdout(stdout):
                kod = SOR.main()
            self.assertEqual(kod, 0)
            self.assertIn("ENGEL: YOK", hedef.read_text(encoding="utf-8"))
            self.assertIn("UYARI", stderr.getvalue())
            self.assertEqual(stdout.getvalue().strip(), f"CEVAP={hedef}")


if __name__ == "__main__":
    unittest.main()
