WEB_TARAMA: artifacts/yaratik-dovus/tarama-harita.md
REFERANS: YOK - inceleme bulgularının düzeltmesi, yeni özellik yok
ANALIZ: artifacts/oyuncu-model/aistudio-toplu-plan2.md (AI Studio planı — buna göre uygula; bulgu kaynağı inceleme-cevap-6.txt)

# Toplu inceleme düzeltmesi (O4–O12 + H0 + yz-kopru, sahnede/stage'de)
1. AI Studio planını (ANALIZ satırı) uygula; ÖNCELİK SIRASI ile. Tüm [CİDDİ]'leri düzelt; [ORTA] ucuzsa düzelt değilse DURUM.md'de "TOPLU.1" açık işine yaz; yanlış alarmsa dosya:satır + tek satır gerekçe.
2. Testler: `godot --headless --path godot --import`, `godot --headless --path godot -s res://tests/calistir.gd` 0 FAIL; `python -m unittest discover -s araclar/yz-kopru/tests` OK.
3. Tüm değişiklikleri `git add` (godot, DURUM.md, AGENTS.md, araclar/, blender/oyuncu_birlestir.py, artifacts/*/ *.md; __pycache__ ve büyük ham varlıklar hariç). `python -I araclar/web_inceleme.py calistir --gorev artifacts/oyuncu-model --site chatgpt --tam --istem artifacts/oyuncu-model/codex-toplu-prompt.md` — RED ise CİDDİ'leri düzelt, en çok 2 tur.
4. ONAY gelirse commit + push (Türkçe mesaj, O4–O12/H0/yz-kopru özeti, sonunda `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`). `--no-verify` YASAK. RED kalırsa commit etme.
5. Ardından O13'ü yap: artifacts/oyuncu-model/codex-o13-prompt.md (ayrı commit değil; yalnız yaz+test, rapora ekle).
Rapor yalnız: `TEST:`, `INCELEME: ONAY|RED (tur n)`, `COMMIT: <hash>|YOK (neden)`, `O13: SURE / VURUS_ANI / TEST`.
