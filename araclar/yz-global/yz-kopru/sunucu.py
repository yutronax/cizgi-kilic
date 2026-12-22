import argparse
import base64
import binascii
import hashlib
import re
import json
import os
import secrets
import sys
import threading
import time
from collections import defaultdict, deque
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.parse import parse_qs, urlparse


KOK = Path(__file__).resolve().parents[2]
ANAHTAR_YOLU = Path.home() / ".yz-kopru-anahtar"
SIRALAR = defaultdict(deque)
TESLIM_EDILEN = {}
TAMAMLANAN = {}
TESLIM_SURELERI = {}
KILIT = threading.Lock()
EK_BOYUT_SINIRI = 5 * 1024 * 1024
ISTEK_BOYUT_SINIRI = 8 * 1024 * 1024
KUYRUK_SINIRI = 100
TESLIM_ZAMAN_ASIMI = 240
SITELER = frozenset(("chatgpt", "gemini", "aistudio", "deepseek", "perplexity", "grok", "manus"))
EK_SITELERI = frozenset(("chatgpt", "gemini", "aistudio"))
EK_MIME = frozenset(("text/plain", "text/markdown", "text/csv", "application/json", "application/pdf", "image/png", "image/jpeg", "image/webp", "application/octet-stream"))


def ek_gecerli(ek):
    if not isinstance(ek, dict) or not all(isinstance(ek.get(k), str) and ek[k] for k in ("ad", "mime", "icerik")):
        return False
    if len(ek["ad"]) > 255 or any(c in ek["ad"] for c in ("/", "\\", "\x00", ":")) or ek["mime"] not in EK_MIME:
        return False
    if len(ek["icerik"]) > ((EK_BOYUT_SINIRI + 2) // 3) * 4:
        return False
    try:
        return len(base64.b64decode(ek["icerik"], validate=True)) <= EK_BOYUT_SINIRI
    except (ValueError, binascii.Error):
        return False


def cikti_yolu(veri):
    if not re.fullmatch(r"[A-Za-z0-9_-]{1,128}", veri["id"]):
        return None
    try:
        ham_kok = veri.get("kok")
        kok = Path(ham_kok) if ham_kok else KOK
        if ham_kok and (not kok.is_absolute() or not kok.exists() or not (kok / ".git").exists()):
            return None
        kok = kok.resolve()
        hedef = Path(veri.get("cikti") or kok / "artifacts" / "web-cevap" / f"{veri['id']}.md")
        if ".." in hedef.parts:
            return None
        if not hedef.is_absolute():
            hedef = kok / hedef
        hedef = hedef.resolve()
        return (kok, hedef) if hedef.is_relative_to((kok / "artifacts").resolve()) else None
    except (OSError, ValueError, TypeError):
        return None


def zaman_asimlarini_bitir():
    """Teslimi belirsiz işleri yeniden göndermeden terminalleştirir."""
    with KILIT:
        simdi = time.monotonic()
        for kimlik, bag in list(TESLIM_EDILEN.items()):
            baslangic = TESLIM_SURELERI.get(kimlik, simdi)
            if simdi - baslangic < TESLIM_ZAMAN_ASIMI:
                continue
            site, kok, asil_hedef = bag
            hedef = asil_hedef.parent / f"{kimlik}.hata.txt"
            yazildi = False
            try:
                if hedef.resolve().is_relative_to((kok / "artifacts").resolve()):
                    hedef.parent.mkdir(parents=True, exist_ok=True)
                    hedef.write_text(json.dumps({"kod": "NO_OPERATION", "site": site, "id": kimlik, "sure_ms": int((simdi - baslangic) * 1000), "neden": "teslim edilen is tamamlanmadi", "metin": ""}, ensure_ascii=False) + "\n", encoding="utf-8")
                    yazildi = True
            except OSError:
                pass
            if not yazildi:
                print(f"YZKopru: terminal hata dosyasi yazilamadi; is={kimlik}", file=sys.stderr)
            del TESLIM_EDILEN[kimlik]
            TESLIM_SURELERI.pop(kimlik, None)
            TAMAMLANAN[kimlik] = (*bag, hedef, None)
        while len(TAMAMLANAN) > 1000:
            del TAMAMLANAN[next(iter(TAMAMLANAN))]


def zaman_asimi_dongusu():
    while True:
        time.sleep(5)
        zaman_asimlarini_bitir()


def anahtar_al():
    if ANAHTAR_YOLU.exists():
        anahtar = ANAHTAR_YOLU.read_text(encoding="utf-8").strip()
        if anahtar:
            return anahtar
    anahtar = secrets.token_urlsafe(32)
    ANAHTAR_YOLU.write_text(anahtar + "\n", encoding="utf-8")
    try:
        os.chmod(ANAHTAR_YOLU, 0o600)
    except OSError:
        pass
    return anahtar


ANAHTAR = anahtar_al()


class Istek(BaseHTTPRequestHandler):
    server_version = "YZKopru/1"

    def log_message(self, bicim, *args):
        return

    def _yanit(self, kod, veri=None, ek_basliklar=None):
        govde = b"" if veri is None else json.dumps(veri, ensure_ascii=False).encode("utf-8")
        self.send_response(kod)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Content-Length", str(len(govde)))
        self.send_header("Access-Control-Allow-Origin", "*")
        self.send_header("Access-Control-Allow-Headers", "Content-Type, X-Kopru")
        for ad, deger in (ek_basliklar or {}).items():
            self.send_header(ad, deger)
        self.end_headers()
        if govde:
            self.wfile.write(govde)

    def _yetkili(self):
        if ANAHTAR and secrets.compare_digest(self.headers.get("X-Kopru", ""), ANAHTAR):
            return True
        self._yanit(401, {"hata": "anahtar gecersiz"})
        return False

    def _json(self):
        try:
            uzunluk = int(self.headers.get("Content-Length", "0"))
            if not 0 < uzunluk <= ISTEK_BOYUT_SINIRI:
                return None
            return json.loads(self.rfile.read(uzunluk).decode("utf-8"))
        except (ValueError, UnicodeDecodeError, json.JSONDecodeError):
            return None

    def do_OPTIONS(self):
        self._yanit(204)

    def do_GET(self):
        if not self._yetkili():
            return
        ayrik = urlparse(self.path)
        zaman_asimlarini_bitir()
        if ayrik.path == "/is-durum":
            kimlik = parse_qs(ayrik.query).get("id", [""])[0]
            with KILIT:
                durum = "teslim" if kimlik in TESLIM_EDILEN else "bitti" if kimlik in TAMAMLANAN else "yok"
            self._yanit(200, {"durum": durum})
            return
        if ayrik.path == "/durum":
            self._yanit(200, {"durum": "hazir"})
            return
        if ayrik.path == "/bekleyen":
            with KILIT:
                bekleyen = {site: len(sira) for site, sira in SIRALAR.items()}
                ilkler = {site: sira[0]["id"] for site, sira in SIRALAR.items() if sira}
            self._yanit(200, bekleyen, {"X-Kopru-Ilkler": json.dumps(ilkler), "Access-Control-Expose-Headers": "X-Kopru-Ilkler"})
            return
        if ayrik.path != "/sira":
            self._yanit(404, {"hata": "bulunamadi"})
            return
        site = parse_qs(ayrik.query).get("site", [""])[0]
        if site not in SITELER:
            self._yanit(400, {"hata": "desteklenmeyen site", "kod": "SITE_UNSUPPORTED"})
            return
        with KILIT:
            beklenen_id = parse_qs(ayrik.query).get("id", [None])[0]
            if beklenen_id is not None and (not SIRALAR[site] or SIRALAR[site][0]["id"] != beklenen_id):
                self._yanit(204)
                return
            soru = SIRALAR[site].popleft() if SIRALAR[site] else None
            if soru:
                kok, hedef = cikti_yolu(soru)
                TESLIM_EDILEN[soru["id"]] = (site, kok, hedef)
                TESLIM_SURELERI[soru["id"]] = time.monotonic()
        self._yanit(200, soru) if soru else self._yanit(204)

    def do_POST(self):
        if not self._yetkili():
            return
        try:
            uzunluk = int(self.headers.get("Content-Length", "0"))
        except ValueError:
            uzunluk = 0
        if uzunluk > ISTEK_BOYUT_SINIRI:
            self._yanit(413, {"hata": "istek cok buyuk", "kod": "REQUEST_TOO_LARGE"})
            return
        veri = self._json()
        if not isinstance(veri, dict):
            self._yanit(400, {"hata": "gecersiz json"})
            return
        if self.path == "/soru":
            if not all(isinstance(veri.get(k), str) and veri[k] for k in ("site", "metin", "id")):
                self._yanit(400, {"hata": "site, metin ve id zorunlu", "kod": "INVALID_REQUEST"})
                return
            if veri["site"] not in SITELER:
                self._yanit(400, {"hata": "desteklenmeyen site", "kod": "SITE_UNSUPPORTED"})
                return
            if cikti_yolu(veri) is None:
                self._yanit(400, {"hata": "gecersiz cikti yolu", "kod": "OUTPUT_PATH_REJECTED"})
                return
            ekler = veri.get("ekler", [])
            if not isinstance(ekler, list) or any(not ek_gecerli(ek) for ek in ekler):
                self._yanit(400, {"hata": "gecersiz ek", "kod": "ATTACHMENT_REJECTED"})
                return
            if sum(len(base64.b64decode(ek["icerik"], validate=True)) for ek in ekler) > EK_BOYUT_SINIRI:
                self._yanit(400, {"hata": "gecersiz ek", "kod": "ATTACHMENT_REJECTED"})
                return
            if ekler and veri["site"] not in EK_SITELERI:
                self._yanit(400, {"hata": "ek desteklenmiyor", "kod": "ATTACHMENT_UNSUPPORTED"})
                return
            with KILIT:
                kimlik = veri["id"]
                if kimlik in TESLIM_EDILEN or kimlik in TAMAMLANAN or any(queued["id"] == kimlik for sira in SIRALAR.values() for queued in sira):
                    self._yanit(409, {"hata": "tekrar is kimligi", "kod": "JOB_MISMATCH"})
                    return
                _, hedef = cikti_yolu(veri)
                if any(yol == hedef for _, _, yol in TESLIM_EDILEN.values()) or any(cikti_yolu(queued)[1] == hedef for sira in SIRALAR.values() for queued in sira):
                    self._yanit(409, {"hata": "cikti yolu baska ise ait", "kod": "JOB_MISMATCH"})
                    return
                if len(SIRALAR[veri["site"]]) + sum(site == veri["site"] for site, _, _ in TESLIM_EDILEN.values()) >= KUYRUK_SINIRI:
                    self._yanit(429, {"hata": "kuyruk dolu", "kod": "QUEUE_FULL"})
                    return
                SIRALAR[veri["site"]].append(veri)
            self._yanit(202, {"durum": "sirada"})
            return
        if self.path == "/cevap":
            zaman_asimlarini_bitir()
            if not all(isinstance(veri.get(k), str) for k in ("id", "site", "metin", "url", "durum")):
                self._yanit(400, {"hata": "eksik cevap"})
                return
            if veri["site"] not in SITELER:
                self._yanit(400, {"hata": "desteklenmeyen site", "kod": "SITE_UNSUPPORTED"})
                return
            parmakizi = hashlib.sha256(json.dumps({k: v for k, v in veri.items() if k not in ("cikti", "kok")}, sort_keys=True, ensure_ascii=False).encode("utf-8")).digest()
            with KILIT:
                bagli = TESLIM_EDILEN.get(veri["id"])
                onceki = TAMAMLANAN.get(veri["id"])
            if onceki:
                if onceki[0] != veri["site"] or onceki[4] != parmakizi:
                    self._yanit(409, {"hata": "is uyusmazligi", "kod": "JOB_MISMATCH"})
                    return
                self._yanit(200, {"durum": "yazildi", "yol": str(onceki[3])})
                return
            if bagli is None:
                self._yanit(409, {"hata": "teslim edilmemis is", "kod": "JOB_NOT_DELIVERED"})
                return
            site, kok, asil_hedef = bagli
            hedef = asil_hedef
            metin = veri["metin"].strip()
            if veri["durum"] != "tamam" or metin.startswith("HATA:") or not metin:
                hedef = hedef.parent / f"{veri['id']}.hata.txt"
                if not hedef.resolve().is_relative_to((kok / "artifacts").resolve()):
                    self._yanit(400, {"hata": "gecersiz cikti yolu", "kod": "OUTPUT_PATH_REJECTED"})
                    return
                kod = veri.get("kod") or ("NO_OPERATION" if not metin else None)
                if kod:
                    metin = json.dumps({"kod": kod, "site": veri["site"], "id": veri["id"], "sure_ms": veri.get("sure_ms", 0), "neden": veri.get("neden", ""), "metin": metin}, ensure_ascii=False)
            with KILIT:
                kimlik = veri["id"]
                bag = (veri["site"], kok, asil_hedef)
                if TESLIM_EDILEN[kimlik] != bag:
                    self._yanit(409, {"hata": "is uyusmazligi", "kod": "JOB_MISMATCH"})
                    return
                hedef.parent.mkdir(parents=True, exist_ok=True)
                hedef.write_text(metin + "\n", encoding="utf-8")
                del TESLIM_EDILEN[kimlik]
                TESLIM_SURELERI.pop(kimlik, None)
                TAMAMLANAN[kimlik] = (*bag, hedef, parmakizi)
                if len(TAMAMLANAN) > 1000:
                    del TAMAMLANAN[next(iter(TAMAMLANAN))]
            self._yanit(200, {"durum": "yazildi", "yol": str(hedef.resolve())})
            return
        self._yanit(404, {"hata": "bulunamadi"})


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--port", type=int, default=8766)
    args = parser.parse_args()
    threading.Thread(target=zaman_asimi_dongusu, daemon=True).start()
    ThreadingHTTPServer(("127.0.0.1", args.port), Istek).serve_forever()


if __name__ == "__main__":
    main()
