import importlib.util
import json
import os
import subprocess
import tempfile
import unittest
from pathlib import Path

MODUL_YOLU = Path(__file__).parents[1] / "ayar.py"
SPEC = importlib.util.spec_from_file_location("yz_ayar", MODUL_YOLU)
ayar = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(ayar)

class AyarTesti(unittest.TestCase):
    def setUp(self):
        self.gecici = tempfile.TemporaryDirectory()
        self.repo = Path(self.gecici.name) / "repo"
        self.repo.mkdir()
        subprocess.run(["git", "init", "-q", str(self.repo)], check=True)

    def tearDown(self):
        self.gecici.cleanup()

    def test_repo_koku_alt_dizinden_cozulur(self):
        alt = self.repo / "a" / "b"
        alt.mkdir(parents=True)
        self.assertEqual(ayar.repo_koku(alt), self.repo.resolve())

    def test_varsayilan_ayarlar(self):
        cfg = ayar.ayarlar(self.repo)
        self.assertEqual((cfg["artifacts_dizini"], cfg["durum_dosyasi"], cfg["ek_pre_commit"]), ("artifacts", "DURUM.md", ""))

    def test_repo_ayarlari_varsayilani_ezer(self):
        (self.repo / ".yz-araclar.json").write_text(json.dumps({"artifacts_dizini": "kanitlar", "durum_dosyasi": "HAL.md", "ek_pre_commit": "kontrol.sh"}), encoding="utf-8")
        cfg = ayar.ayarlar(self.repo)
        self.assertEqual((cfg["artifacts_dizini"], cfg["durum_dosyasi"], cfg["ek_pre_commit"]), ("kanitlar", "HAL.md", "kontrol.sh"))

    def test_yz_araclar_ortam_degiskeni(self):
        onceki = os.environ.get("YZ_ARACLAR")
        try:
            os.environ["YZ_ARACLAR"] = str(Path(self.gecici.name) / "ozel")
            self.assertEqual(ayar.arac_koku(), (Path(self.gecici.name) / "ozel").resolve())
        finally:
            if onceki is None:
                os.environ.pop("YZ_ARACLAR", None)
            else:
                os.environ["YZ_ARACLAR"] = onceki

if __name__ == "__main__":
    unittest.main()
