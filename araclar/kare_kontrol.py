"""Oyun ekran karelerini EVREN görsel modeline (qwen3-vl-30b) kontrol ettirir — Claude PNG okumasın (kullanıcı kararı 2026-12-15).

Kullanım:
  python -I araclar/kare_kontrol.py --soru "Düşünce yazısı okunuyor mu? İki oyuncu görünüyor mu?" kare1.png [kare2.png ...]
Çıktı: kısa Türkçe cevap; son satır `KARAR: TAMAM` ya da `KARAR: SORUN` (+ neden). Claude yalnız bu satırları okur.
Not (ai-araclari SKILL): görsel model tek kare tanımada iyi; fark/absdiff görüntüsü verme, alt-piksel titremeyi göremez.
"""
import argparse, base64, json, os, sys, urllib.request

sys.stdout.reconfigure(encoding="utf-8", errors="replace")
sys.path.insert(0, os.path.join(os.path.expanduser("~"), ".claude", "skills", "ai-araclari"))
from evren_ask import BASE, api_key  # anahtar ortamdan/dosyadan; ekrana/loga yazılmaz

a = argparse.ArgumentParser()
a.add_argument("--soru", required=True)
a.add_argument("--model", default="qwen3-vl-30b")
a.add_argument("kareler", nargs="+")
x = a.parse_args()

icerik = [{"type": "text", "text": (
    "Bunlar bir Godot 3D co-op samuray arena oyununun ekran kareleri (sırayla). Yalnız gördüğüne dayan, uydurma. "
    "Kısa Türkçe cevap ver (en çok 6 madde). Son satır tam olarak `KARAR: TAMAM` ya da `KARAR: SORUN - <neden>` olsun.\n\nSORU: " + x.soru)}]
for yol in x.kareler:
    veri = base64.b64encode(open(yol, "rb").read()).decode()
    icerik.append({"type": "image_url", "image_url": {"url": "data:image/png;base64," + veri}})

istek = urllib.request.Request(BASE + "/v1/chat/completions", method="POST",
    data=json.dumps({"model": x.model, "messages": [{"role": "user", "content": icerik}]}).encode(),
    headers={"Authorization": "Bearer " + api_key(), "Content-Type": "application/json"})
try:
    with urllib.request.urlopen(istek, timeout=180) as r:
        cevap = json.load(r)["choices"][0]["message"]["content"].strip()
except Exception as e:
    sys.exit(f"EVREN görsel hata: {type(e).__name__}: {str(e)[:200]}")
print(cevap)
