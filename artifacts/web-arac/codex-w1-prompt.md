WEB_TARAMA: artifacts/yaratik-dovus/tarama-harita.md

# W1: web incelemesini tek komutta uçtan uca yapan araç

Amaç: Claude web model cevabını okumasın/elle yazmasın, Playwright'ı kendisi çağırmasın.

Bugün: `python -I araclar/web_inceleme.py hazirla ...` yalnız `.playwright-mcp/istek.js` üretiyor; onu Claude MCP ile koşturuyor, cevabı elle `inceleme-cevap-*.txt`'ye yazıp `kaydet` çağırıyor.

İstenen: `python -I araclar/web_inceleme.py calistir --gorev artifacts/<g> --site <chatgpt|aistudio|gemini|deepseek> [--tam] [--zorla] --istem <prompt.md>`
1. hazirla ile aynı paketi üretir.
2. Tarayıcıyı KENDİSİ sürer: `~/.claude/skills/ai-araclari/web_sor.js` mantığını Node + playwright ile doğrudan çalıştırır (aynı ayrı Edge penceresi/profil; MCP değil). Bağlanma yolunu web_sor.py/web_sor.js ve mevcut Edge kurulumundan çıkar (CDP uç noktası, persistent profil vb.). Pencereyi küçültme/öne alma.
3. Cevabı doğrudan `artifacts/<g>/inceleme-cevap-<n>.txt` dosyasına yazar, sonra mevcut `kaydet` mantığını çağırır.
4. stdout'a yalnız 3 satır: `CEVAP=<dosya>`, `ENGEL: VAR|YOK`, `KARAR: ...`. Gönderilemezse/cevap gelmezse açık hata + çıkış kodu ≠0; 10 dk zaman aşımı.
5. Cevap `ENGEL:`/`KARAR:` satırı içermiyorsa hata ver (elle düzeltme yok).

Kurallar: `hazirla`/`kaydet` geriye dönük çalışmaya devam etsin. Gizli anahtar yazma. Pre-commit kancasının beklediği dosya biçimini değiştirme. Kısa rapor: değişen dosyalar + nasıl denendiği.
