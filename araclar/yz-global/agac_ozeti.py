"""Yapilandirilmis inceleme kapsamindaki degisikliklerin kararli ozeti."""
import hashlib
import os
import subprocess
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from ayar import ayarlar, repo_koku

KOK = str(repo_koku())
AYAR = ayarlar(KOK)


def _git(*a):
    sonuc = subprocess.run(["git", "-c", "core.quotepath=false", *a], cwd=KOK, capture_output=True)
    if sonuc.returncode != 0:
        hata = sonuc.stderr.decode("utf-8", "replace").strip()
        raise RuntimeError(hata or "git komutu basarisiz")
    return sonuc.stdout


def ozet(index=False):
    kapsam = AYAR.get("inceleme_yollari") or []
    ayirac = ("--", *kapsam) if kapsam else ()
    if index:
        yollar = _git("diff", "--cached", "--name-only", "-z", "HEAD", *ayirac).decode("utf-8", "surrogateescape").split("\0")
    else:
        yollar = _git("diff", "--name-only", "-z", "HEAD", *ayirac).decode("utf-8", "surrogateescape").split("\0")
        yollar += _git("ls-files", "--others", "--exclude-standard", "-z", *ayirac).decode("utf-8", "surrogateescape").split("\0")
    yollar = sorted({y.strip() for y in yollar if y.strip()})
    if not yollar:
        raise RuntimeError("ozetlenecek degisiklik yok")
    h = hashlib.sha1()
    for yol in yollar:
        if index:
            sonuc = subprocess.run(["git", "show", f":{yol}"], cwd=KOK, capture_output=True)
            veri = sonuc.stdout if sonuc.returncode == 0 else b"<silindi>"
        else:
            tam = os.path.join(KOK, yol)
            veri = open(tam, "rb").read() if os.path.exists(tam) else b"<silindi>"
        h.update(yol.encode() + b"\0" + veri.replace(b"\r", b"") + b"\0")
    return h.hexdigest()[:12]


if __name__ == "__main__":
    try:
        print(ozet("--index" in sys.argv))
    except (OSError, RuntimeError) as hata:
        print(f"HATA: {hata}", file=sys.stderr)
        raise SystemExit(1)
