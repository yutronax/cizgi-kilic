"""Gemini'ye Google Search grounding ile GitHub referansı arattırır; kaynak linklerini de yazar."""
import sys, os, json, urllib.request
sys.path.insert(0, sys.argv[1])
from gemini_anahtar import hepsi
D = os.path.dirname(os.path.abspath(__file__))
metin = open(os.path.join(D, "sizinti.prompt.md"), encoding="utf-8").read()
govde = {"contents": [{"parts": [{"text": metin}]}], "tools": [{"google_search": {}}]}
for k in hepsi():
    for m in ["gemini-pro-latest", "gemini-3.5-flash", "gemini-flash-latest"]:
        try:
            r = urllib.request.Request(
                f"https://generativelanguage.googleapis.com/v1beta/models/{m}:generateContent",
                data=json.dumps(govde).encode(),
                headers={"x-goog-api-key": k, "Content-Type": "application/json"}, method="POST")
            g = json.load(urllib.request.urlopen(r, timeout=900))
            c = g["candidates"][0]
            t = "".join(p.get("text", "") for p in c["content"]["parts"])
            kaynak = [ch.get("web", {}) for ch in c.get("groundingMetadata", {}).get("groundingChunks", [])]
            satirlar = "\n".join(f"- {w.get('title', '')}: {w.get('uri', '')}" for w in kaynak)
            open(os.path.join(D, "sizinti-referans.md"), "w", encoding="utf-8").write(
                f"# Gemini ({m}, Google Search) — GitHub referansları\n\n{t}\n\n## Arama kaynakları\n{satirlar}\n")
            print("OK", m, len(kaynak), "kaynak")
            sys.exit(0)
        except Exception as e:
            print(m, getattr(e, "code", type(e).__name__), file=sys.stderr)
sys.exit(1)
