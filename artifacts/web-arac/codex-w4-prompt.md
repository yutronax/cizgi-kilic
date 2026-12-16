WEB_TARAMA: artifacts/yaratik-dovus/tarama-harita.md

# W4 + F2.28.1 (Codex uçtan uca: yaz, test et, incele, raporla)
1. `~/.claude/skills/ai-araclari/web_sor.py` gönder/oku kısmı `araclar/yz-kopru/sor.py` köprüsünü kullansın (Playwright yolu yalnız `--playwright`). Dosya proje dışında: yazamıyorsan rapora "YAZILAMADI: <neden>" yaz.
2. F2.28.1: `artifacts/yaratik-dovus/acik-isler.md` ve DURUM.md'deki F2.28.1 ORTA bulgularını düzelt; testleri gevşetme.
3. Testleri koş: `godot --headless --path godot -s res://tests/calistir.gd` ve `python -m pytest araclar/yz-kopru/tests -q`. Koşamazsan nedenini yaz.
4. Web incelemesi: `python -I araclar/web_inceleme.py calistir --gorev artifacts/yaratik-dovus --site chatgpt --istem artifacts/web-arac/codex-w4-prompt.md` (değişiklikleri önce `git add`). RED ise CİDDİ'leri düzelt, en çok 3 tur.
5. ONAY ise commit + push (mesaj Türkçe, sonunda `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`). `--no-verify` YASAK.
Rapor (yalnız bu satırlar): `YAZILDI: ...`, `TEST: PASS n / FAIL m`, `INCELEME: ONAY|RED (tur n)`, `COMMIT: <hash>|YOK (neden)`.
