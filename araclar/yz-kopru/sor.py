import argparse
import base64
import json
import mimetypes
import os
import subprocess
import sys
import time
import uuid
from pathlib import Path
from urllib.error import HTTPError, URLError
from urllib.request import Request, urlopen


KOK = Path(__file__).resolve().parents[2]
ANAHTAR_YOLU = Path.home() / ".yz-kopru-anahtar"
ADRES = "http://127.0.0.1:8766"
EK_BOYUT_SINIRI = 5 * 1024 * 1024


def proje_koku():
    sonuc = subprocess.run(["git", "rev-parse", "--show-toplevel"], cwd=Path.cwd(),
                           capture_output=True, text=True, encoding="utf-8", errors="replace")
    return Path(sonuc.stdout.strip()).resolve() if sonuc.returncode == 0 else KOK


def ekleri_oku(yollar):
    ekler = []
    for ham_yol in yollar:
        yol = Path(ham_yol)
        boyut = yol.stat().st_size
        if boyut > EK_BOYUT_SINIRI:
            raise ValueError(f"ek 5 MB sinirini asiyor: {yol}")
        mime = mimetypes.guess_type(yol.name)[0] or "application/octet-stream"
        ekler.append({"ad": yol.name, "mime": mime, "icerik": base64.b64encode(yol.read_bytes()).decode("ascii")})
    return ekler


def dosya_imzasi(yol):
    try:
        bilgi = yol.stat()
        return bilgi.st_mtime_ns, bilgi.st_size, bilgi.st_ino
    except FileNotFoundError:
        return None


def istek(yol, anahtar, veri=None):
    govde = None if veri is None else json.dumps(veri, ensure_ascii=False).encode("utf-8")
    req = Request(ADRES + yol, data=govde, headers={"X-Kopru": anahtar, "Content-Type": "application/json"})
    with urlopen(req, timeout=3) as cevap:
        return cevap.status, cevap.read()


def http_hatasi(hata):
    try:
        veri = json.loads(hata.read().decode("utf-8", "replace"))
        return ": ".join(str(veri[k]) for k in ("kod", "hata") if veri.get(k)) or str(hata)
    except (ValueError, UnicodeDecodeError, json.JSONDecodeError):
        return str(hata)


def sunucu_hazirla():
    anahtar = ANAHTAR_YOLU.read_text(encoding="utf-8").strip() if ANAHTAR_YOLU.exists() else ""
    if anahtar:
        try:
            istek("/durum", anahtar)
            return anahtar
        except (HTTPError, URLError, TimeoutError):
            pass
    bayraklar = getattr(subprocess, "CREATE_NO_WINDOW", 0) | getattr(subprocess, "DETACHED_PROCESS", 0)
    subprocess.Popen([sys.executable, str(Path(__file__).with_name("sunucu.py"))], stdin=subprocess.DEVNULL,
                     stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, creationflags=bayraklar,
                     start_new_session=os.name != "nt")
    for _ in range(50):
        time.sleep(0.1)
        if not ANAHTAR_YOLU.exists():
            continue
        anahtar = ANAHTAR_YOLU.read_text(encoding="utf-8").strip()
        try:
            istek("/durum", anahtar)
            return anahtar
        except (HTTPError, URLError, TimeoutError):
            continue
    raise RuntimeError("yerel sunucu baslatilamadi")


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("site", choices=("chatgpt", "gemini", "aistudio", "deepseek", "perplexity", "grok", "manus"))
    grup = parser.add_mutually_exclusive_group(required=True)
    grup.add_argument("-m", "--metin")
    grup.add_argument("-f", "--dosya")
    parser.add_argument("--ek", action="append", default=[])
    parser.add_argument("-o", "--cikti")
    parser.add_argument("--sure", type=int, default=600)
    args = parser.parse_args()
    kok = proje_koku()
    metin = args.metin if args.metin is not None else Path(args.dosya).read_text(encoding="utf-8")
    soru_id = uuid.uuid4().hex
    hedef = Path(args.cikti) if args.cikti else kok / "artifacts" / "web-cevap" / f"{soru_id}.md"
    if not hedef.is_absolute():
        hedef = Path.cwd() / hedef
    hedef = hedef.resolve()
    hata_hedefi = hedef.parent / f"{soru_id}.hata.txt"
    try:
        ilk_imza = dosya_imzasi(hedef)
        ekler = ekleri_oku(args.ek)
        anahtar = sunucu_hazirla()
        istek("/soru", anahtar, {"site": args.site, "metin": metin, "id": soru_id, "cikti": str(hedef), "kok": str(kok), "ekler": ekler})
    except HTTPError as hata:
        print(f"HATA: {http_hatasi(hata)}", file=sys.stderr)
        return 2
    except (OSError, ValueError, RuntimeError, URLError, TimeoutError) as hata:
        print(f"HATA: {hata}", file=sys.stderr)
        return 2
    son = time.monotonic() + args.sure
    while time.monotonic() < son:
        if hata_hedefi.is_file():
            mesaj = hata_hedefi.read_text(encoding="utf-8").strip()
            if mesaj.startswith("HATA:"):
                mesaj = mesaj[5:].strip()
            print(f"HATA: {mesaj}", file=sys.stderr)
            return 2
        if hedef.is_file() and dosya_imzasi(hedef) != ilk_imza:
            print(f"CEVAP={hedef}")
            return 0
        time.sleep(0.25)
    print(f"HATA: {args.sure} saniye icinde cevap gelmedi", file=sys.stderr)
    return 3


if __name__ == "__main__":
    raise SystemExit(main())
