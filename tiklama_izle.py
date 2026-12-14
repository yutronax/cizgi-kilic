"""Sol tik izleyici: her sol tiklamada tiklamalar.txt dosyasina 😊 ekler.

Sadece senin kendi tiklamalarini dinler; oyuna hicbir sey gondermez,
oyunun ekranina veya bellegine bakmaz.

Kullanim:
    python tiklama_izle.py            -> sadece Fortnite penceresi onundeyken sayar
    python tiklama_izle.py --hepsi    -> her pencerede sayar
Durdurmak icin: Ctrl+C
"""
import ctypes
import sys
import time
from datetime import datetime
from pathlib import Path

sys.stdout.reconfigure(encoding="utf-8", errors="replace")
user32 = ctypes.windll.user32
VK_LBUTTON = 0x01
DOSYA = Path(__file__).with_name("tiklamalar.txt")
HEPSI = "--hepsi" in sys.argv


def on_pencere_basligi() -> str:
    hwnd = user32.GetForegroundWindow()
    uzunluk = user32.GetWindowTextLengthW(hwnd)
    buf = ctypes.create_unicode_buffer(uzunluk + 1)
    user32.GetWindowTextW(hwnd, buf, uzunluk + 1)
    return buf.value


def fortnite_onde() -> bool:
    return "fortnite" in on_pencere_basligi().lower()


def main() -> None:
    sayac = 0
    basili = False
    mod = "tum pencereler" if HEPSI else "sadece Fortnite"
    print(f"Izleme basladi ({mod}). Dosya: {DOSYA}")
    print("Durdurmak icin Ctrl+C")

    with DOSYA.open("a", encoding="utf-8") as f:
        f.write(f"\n--- Oturum {datetime.now():%Y-%m-%d %H:%M:%S} ---\n")
        f.flush()
        try:
            while True:
                simdi_basili = bool(user32.GetAsyncKeyState(VK_LBUTTON) & 0x8000)
                # Sadece basma anini say (basili tutmak tek tiklama sayilir)
                if simdi_basili and not basili and (HEPSI or fortnite_onde()):
                    sayac += 1
                    zaman = datetime.now().strftime("%H:%M:%S.%f")[:-3]
                    f.write(f"😊 {zaman}  #{sayac}\n")
                    f.flush()
                    print(f"\r😊 Tiklama sayisi: {sayac}", end="", flush=True)
                basili = simdi_basili
                time.sleep(0.005)  # ~200 kontrol/sn
        except KeyboardInterrupt:
            f.write(f"--- Toplam: {sayac} tiklama ---\n")
            print(f"\nBitti. Toplam {sayac} tiklama -> {DOSYA}")


if __name__ == "__main__":
    main()
