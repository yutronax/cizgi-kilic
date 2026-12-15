"""godot/ değişikliklerinin tek özeti — web_inceleme.py ve pre-commit kancası AYNI değeri hesaplar.

Özet = sha1( sıralı her değişen/yeni godot dosyası için: yol + \\0 + içerik(\\r atılmış) ). İzlenmeyen yeni dosyalar dahil.
  python -I araclar/agac_ozeti.py           -> çalışma ağacı (inceleme anı)
  python -I araclar/agac_ozeti.py --index   -> staged içerik (kanca)
Çalışma ağacı ile staged içerik aynıysa iki değer eşittir.
"""
import hashlib, os, subprocess, sys

KOK = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def _git(*a, metin=True):
    r = subprocess.run(["git", *a], cwd=KOK, capture_output=True)
    return r.stdout.decode("utf-8", "replace") if metin else (r.returncode, r.stdout)


def ozet(index=False):
    if index:
        yollar = _git("diff", "--cached", "--name-only", "HEAD", "--", "godot").split("\n")
    else:
        yollar = _git("diff", "--name-only", "HEAD", "--", "godot").split("\n") + \
                 _git("ls-files", "--others", "--exclude-standard", "--", "godot").split("\n")
    h = hashlib.sha1()
    for yol in sorted({y.strip() for y in yollar if y.strip()}):
        if index:
            kod, veri = _git("show", f":{yol}", metin=False)
            veri = veri if kod == 0 else b"<silindi>"
        else:
            p = os.path.join(KOK, yol)
            veri = open(p, "rb").read() if os.path.exists(p) else b"<silindi>"
        h.update(yol.encode() + b"\0" + veri.replace(b"\r", b"") + b"\0")
    return h.hexdigest()[:12]


if __name__ == "__main__":
    print(ozet("--index" in sys.argv))
