import json
import os
import subprocess
import sys
from pathlib import Path


def repo_koku(cwd=None):
    sonuc = subprocess.run(
        ["git", "rev-parse", "--show-toplevel"], cwd=cwd, capture_output=True,
        text=True, encoding="utf-8", errors="replace"
    )
    if sonuc.returncode != 0:
        raise RuntimeError("çalışılan dizin bir git reposu değil")
    return Path(sonuc.stdout.strip()).resolve()


def arac_koku():
    return Path(os.environ.get("YZ_ARACLAR", Path.home() / ".yz-araclar")).expanduser().resolve()


def ayarlar(kok=None):
    kok = Path(kok or repo_koku())
    sonuc = {
        "artifacts_dizini": "artifacts",
        "durum_dosyasi": "DURUM.md",
        "ek_pre_commit": "",
        "inceleme_yollari": [],
    }
    yol = kok / ".yz-araclar.json"
    if yol.is_file():
        veri = json.loads(yol.read_text(encoding="utf-8"))
        if not isinstance(veri, dict):
            raise ValueError(".yz-araclar.json bir JSON nesnesi olmalı")
        sonuc.update(veri)
    return sonuc


if __name__ == "__main__":
    cfg = ayarlar()
    if len(sys.argv) == 3 and sys.argv[1] == "--get":
        deger = cfg.get(sys.argv[2], "")
        print(json.dumps(deger, ensure_ascii=False) if isinstance(deger, (list, dict)) else deger)
    else:
        print(json.dumps(cfg, ensure_ascii=False))
