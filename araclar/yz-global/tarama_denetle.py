"""Bir görev isteminin geçerli bir web taramasına bağlı olduğunu denetler. Çıkış 0 = geçerli, 1 = değil.
Kural: istem içinde `WEB_TARAMA: artifacts/.../tarama-*.md` satırı olmalı; dosya var olmalı ve ilk satırı `WEB_TARAMA: <site>` olmalı."""
import os, re, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from ayar import repo_koku
KOK = str(repo_koku())
def gecerli(istem_yolu):
    if not os.path.exists(istem_yolu):
        return False, f"istem yok: {istem_yolu}"
    m = re.search(r"^WEB_TARAMA:\s*(artifacts/\S+/tarama-\S+\.md)\s*$", open(istem_yolu, encoding="utf-8").read(), re.M)
    if not m:
        return False, "istemde `WEB_TARAMA: artifacts/<gorev>/tarama-<ad>.md` satırı yok (önce araclar/web_tarama.py)"
    t = os.path.join(KOK, m.group(1))
    if not os.path.exists(t) or not open(t, encoding="utf-8").readline().startswith("WEB_TARAMA: "):
        return False, f"tarama dosyası yok/geçersiz: {m.group(1)}"
    return True, m.group(1)
if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8", errors="replace")
    ok, msg = gecerli(sys.argv[1]); print(("TARAMA OK: " if ok else "TARAMA YOK: ") + msg); sys.exit(0 if ok else 1)
