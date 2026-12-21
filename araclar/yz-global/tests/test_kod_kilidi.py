import json
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path


HOOK = Path(__file__).resolve().parents[1] / "hooks" / "claude_kod_kilidi.py"


class KodKilidiTesti(unittest.TestCase):
    def calistir(self, kok, tool_name="Read", tool_input=None, **ek):
        girdi = {"cwd": str(kok), "tool_name": tool_name, "tool_input": tool_input or {}}
        girdi.update(ek)
        return subprocess.run([sys.executable, str(HOOK)], input=json.dumps(girdi), text=True, capture_output=True, encoding="utf-8", errors="replace")

    def repo(self, ayar=None):
        gecici = tempfile.TemporaryDirectory()
        kok = Path(gecici.name)
        subprocess.run(["git", "init", "-q", str(kok)], check=True)
        if ayar is not None:
            (kok / ".yz-araclar.json").write_text(json.dumps(ayar), encoding="utf-8")
        return gecici, kok

    def test_configli_kilit(self):
        gecici, kok = self.repo({"kod_kilidi": {"yollar": ["src"], "uzantilar": [".py"]}})
        with gecici:
            self.assertIn('"permissionDecision": "deny"', self.calistir(kok, tool_input={"file_path": "src/a.py"}).stdout)

    def test_configsiz_varsayilan(self):
        gecici, kok = self.repo()
        with gecici:
            self.assertIn('"permissionDecision": "deny"', self.calistir(kok, tool_input={"file_path": "lib/a.ts"}).stdout)

    def test_kilit_false(self):
        gecici, kok = self.repo({"kod_kilidi": False})
        with gecici:
            self.assertEqual("", self.calistir(kok, tool_input={"file_path": "a.py"}).stdout)

    def test_alt_ajan_serbest(self):
        gecici, kok = self.repo()
        with gecici:
            self.assertEqual("", self.calistir(kok, tool_input={"file_path": "a.py"}, agent_id="alt").stdout)

    def test_markdown_serbest(self):
        gecici, kok = self.repo()
        with gecici:
            self.assertEqual("", self.calistir(kok, tool_input={"file_path": "src/not.md"}).stdout)

    def test_utf8_yol_windows_cp1254_hatasi_yok(self):
        gecici = tempfile.TemporaryDirectory()
        with gecici:
            kok = Path(gecici.name) / "Masaüstü" / "fortnite"
            kok.mkdir(parents=True)
            subprocess.run(["git", "init", "-q", str(kok)], check=True)
            (kok / ".yz-araclar.json").write_text(json.dumps({"kod_kilidi": {"yollar": ["godot"]}}), encoding="utf-8")
            girdi = {"cwd": str(kok), "tool_name": "Read", "tool_input": {"file_path": str(kok / "godot" / "main.gd")}}
            ham = json.dumps(girdi, ensure_ascii=False).encode("utf-8")
            sonuc = subprocess.run([sys.executable, "-I", str(HOOK)], input=ham, capture_output=True)
            self.assertIn(b'"permissionDecision": "deny"', sonuc.stdout)

    def test_bash_cat_reddi(self):
        gecici, kok = self.repo({"kod_kilidi": {"yollar": ["src"], "uzantilar": [".py"]}})
        with gecici:
            self.assertIn('"permissionDecision": "deny"', self.calistir(kok, "Bash", {"command": "cat src/a.py"}).stdout)


if __name__ == "__main__":
    unittest.main()
