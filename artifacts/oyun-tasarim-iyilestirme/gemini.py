import sys, os, json, urllib.request
sys.path.insert(0, sys.argv[1])
from gemini_anahtar import hepsi
D = os.path.dirname(os.path.abspath(__file__))
metin = open(os.path.join(D, "arastirma.prompt.md"), encoding="utf-8").read()
for k in hepsi():
    for m in ["gemini-pro-latest", "gemini-3.5-flash", "gemini-flash-latest"]:
        try:
            r = urllib.request.Request(
                f"https://generativelanguage.googleapis.com/v1beta/models/{m}:generateContent",
                data=json.dumps({"contents": [{"parts": [{"text": metin}]}]}).encode(),
                headers={"x-goog-api-key": k, "Content-Type": "application/json"}, method="POST")
            g = json.load(urllib.request.urlopen(r, timeout=600))
            t = "".join(p.get("text", "") for p in g["candidates"][0]["content"]["parts"])
            open(os.path.join(D, "gemini.md"), "w", encoding="utf-8").write(f"# Gemini ({m})\n\n{t}\n")
            print("OK", m)
            sys.exit(0)
        except Exception as e:
            print(m, getattr(e, "code", type(e).__name__), file=sys.stderr)
sys.exit(1)
