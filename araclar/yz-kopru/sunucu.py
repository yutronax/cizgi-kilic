import argparse
import json
import os
import secrets
import threading
from collections import defaultdict, deque
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.parse import parse_qs, urlparse


KOK = Path(__file__).resolve().parents[2]
ANAHTAR_YOLU = Path.home() / ".yz-kopru-anahtar"
SIRALAR = defaultdict(deque)
KILIT = threading.Lock()
EK_BOYUT_SINIRI = 5 * 1024 * 1024


def anahtar_al():
    if ANAHTAR_YOLU.exists():
        return ANAHTAR_YOLU.read_text(encoding="utf-8").strip()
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

    def _yanit(self, kod, veri=None):
        govde = b"" if veri is None else json.dumps(veri, ensure_ascii=False).encode("utf-8")
        self.send_response(kod)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Content-Length", str(len(govde)))
        self.send_header("Access-Control-Allow-Origin", "*")
        self.send_header("Access-Control-Allow-Headers", "Content-Type, X-Kopru")
        self.end_headers()
        if govde:
            self.wfile.write(govde)

    def _yetkili(self):
        if secrets.compare_digest(self.headers.get("X-Kopru", ""), ANAHTAR):
            return True
        self._yanit(401, {"hata": "anahtar gecersiz"})
        return False

    def _json(self):
        try:
            uzunluk = int(self.headers.get("Content-Length", "0"))
            return json.loads(self.rfile.read(uzunluk).decode("utf-8"))
        except (ValueError, UnicodeDecodeError, json.JSONDecodeError):
            return None

    def do_OPTIONS(self):
        self._yanit(204)

    def do_GET(self):
        if not self._yetkili():
            return
        ayrik = urlparse(self.path)
        if ayrik.path == "/durum":
            self._yanit(200, {"durum": "hazir"})
            return
        if ayrik.path != "/sira":
            self._yanit(404, {"hata": "bulunamadi"})
            return
        site = parse_qs(ayrik.query).get("site", [""])[0]
        with KILIT:
            soru = SIRALAR[site].popleft() if SIRALAR[site] else None
        self._yanit(200, soru) if soru else self._yanit(204)

    def do_POST(self):
        if not self._yetkili():
            return
        veri = self._json()
        if not isinstance(veri, dict):
            self._yanit(400, {"hata": "gecersiz json"})
            return
        if self.path == "/soru":
            if not all(isinstance(veri.get(k), str) and veri[k] for k in ("site", "metin", "id")):
                self._yanit(400, {"hata": "site, metin ve id zorunlu"})
                return
            ekler = veri.get("ekler", [])
            if not isinstance(ekler, list) or any(
                not isinstance(ek, dict)
                or not all(isinstance(ek.get(k), str) and ek[k] for k in ("ad", "mime", "icerik"))
                or len(ek["icerik"]) > ((EK_BOYUT_SINIRI + 2) // 3) * 4
                for ek in ekler
            ):
                self._yanit(400, {"hata": "gecersiz ek"})
                return
            with KILIT:
                SIRALAR[veri["site"]].append(veri)
            self._yanit(202, {"durum": "sirada"})
            return
        if self.path == "/cevap":
            if not all(isinstance(veri.get(k), str) for k in ("id", "site", "metin", "url", "durum")):
                self._yanit(400, {"hata": "eksik cevap"})
                return
            hedef = Path(veri.get("cikti") or KOK / "artifacts" / "web-cevap" / f"{veri['id']}.md")
            if not hedef.is_absolute():
                hedef = KOK / hedef
            hedef.parent.mkdir(parents=True, exist_ok=True)
            metin = veri["metin"].strip()
            if veri["durum"] not in ("tamam", "ek-desteklenmedi") or metin.startswith("HATA:"):
                hedef = hedef.parent / f"{veri['id']}.hata.txt"
            hedef.write_text(metin + "\n", encoding="utf-8")
            self._yanit(200, {"durum": "yazildi", "yol": str(hedef.resolve())})
            return
        self._yanit(404, {"hata": "bulunamadi"})


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--port", type=int, default=8766)
    args = parser.parse_args()
    ThreadingHTTPServer(("127.0.0.1", args.port), Istek).serve_forever()


if __name__ == "__main__":
    main()
