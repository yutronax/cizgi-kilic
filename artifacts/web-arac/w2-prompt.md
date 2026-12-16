WEB_TARAMA: artifacts/yaratik-dovus/tarama-harita.md

# W2: `web_sor.py` tek komutta uçtan uca

Dosya: `~/.claude/skills/ai-araclari/web_sor.py` (+ gerekirse aynı klasördeki yardımcılar). Bugün `.playwright-mcp/istek.js` üretip Claude'un MCP ile koşturmasını bekliyor.

İstenen: `python -I ~/.claude/skills/ai-araclari/web_sor.py <site> -m "<soru>" [-o <cikti.md>]` tarayıcıyı kendisi sürsün:
- `fortnite/araclar/web_inceleme_calistir.js` ile AYNI yol: `npx -y @playwright/mcp@0.0.86 --extension --browser msedge` alt süreci, stdio JSON-RPC, `browser_run_code_unsafe`; `PLAYWRIGHT_MCP_EXTENSION_TOKEN` ortamdan geçirilir (değeri yazdırma/loglama). Ortak kodu tekrar yazma: o betiği genel bir modüle taşıyıp ikisi de kullansın ya da web_sor onu çağırsın (web_inceleme `calistir` çalışmaya devam etmeli).
- Cevap `-o` verilirse dosyaya, yoksa `artifacts/web-cevap/<tarih>-<site>.md`'ye (çalışma klasörüne göre) yazılsın; stdout'a yalnız `CEVAP=<yol>`.
- Site başına tek sekme; `--sohbet <ad>` verilirse aynı sohbet URL'si saklanıp yeniden kullanılsın.
- Tüm siteler: chatgpt, gemini, aistudio, deepseek, perplexity, manus, grok, evren (evren API ise değişmesin).
- Eski "istek.js üret" davranışı yalnız `--istek-dosyasi` bayrağıyla kalsın.
- Edge'i kapatma/küçültme. Başka Edge süreçlerine dokunma. Gizli bilgi yazma.

Dene: chatgpt, gemini, deepseek'e `-m "2+2 kaç? yalnız sayı"`; her biri `CEVAP=` satırı versin, dosyada 4 olsun. Ayrıca `python -I araclar/web_inceleme.py calistir --gorev artifacts/web-arac-test --site deepseek --zorla --istem artifacts/video-kontrol/codex-f230-prompt.md` hâlâ 3 satır versin. En çok 4 deneme. Commit yok. Rapor kısa Türkçe: değişen dosyalar + deneme çıktıları. DURUM.md günlüğe 1 satır.
