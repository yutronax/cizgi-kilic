WEB_TARAMA: artifacts/yaratik-dovus/tarama-harita.md

# W1c: `calistir` kullanıcının kendi Edge oturumuna bağlansın

Sorun: `araclar/web_inceleme_calistir.js` Edge'i `launchPersistentContext` ile yeni profilde açıyor → ChatGPT'de Cloudflare doğrulaması takılıyor. Bot kontrolünü atlatmaya ÇALIŞMA (stealth, webdriver gizleme vb. YASAK).

Çözüm: daha önce çalışan yolun aynısını betikten kullan. Claude bugüne kadar şu MCP sunucusunu kullanıyordu ve Cloudflare takılmıyordu:
`npx -y @playwright/mcp@0.0.86 --extension --browser msedge`
(kullanıcının gerçek Edge'ine "Playwright MCP Bridge" eklentisiyle bağlanır).

Yap:
1. `web_inceleme_calistir.js` bu MCP sunucusunu alt süreç olarak başlatıp stdio üzerinden MCP istemcisi olsun (`@modelcontextprotocol/sdk` varsa onu, yoksa basit JSON-RPC). `browser_run_code_unsafe` aracını, `hazirla`'nın ürettiği `.playwright-mcp/istek.js` içeriğiyle (veya `filename` parametresiyle) çağırsın; dönen cevap metnini al.
2. Gerisi aynı: ham cevabı dosyaya yaz, ENGEL/KARAR ayrıştır, kaydet, 3 satır çıktı. Sohbet URL'si kaydı/yeniden kullanımı (aynı sekme, aynı sohbet) korunur.
3. `launchPersistentContext` yolunu kaldır (ya da `--yeni-profil` bayrağına taşı, varsayılan değil).
4. Edge'i kapatma/küçültme/öne alma. Kullanıcının diğer sekmelerine dokunma.
5. Bağlantı kurulamazsa (eklenti bağlı değil) açık hata: "Edge'de Playwright MCP Bridge eklentisi bağlı değil".
6. Dene: `timeout 700 python -I araclar/web_inceleme.py calistir --gorev artifacts/video-kontrol --site chatgpt --istem artifacts/video-kontrol/codex-f230-prompt.md` iki kez; ikinci tur aynı sohbet URL'sini kullanmalı. En çok 4 deneme.

Kurallar: Yalnız araclar/web_inceleme.py ve araclar/web_inceleme_calistir.js. Commit yok. Şifre girme. Başka Edge süreçlerini kapatma. Rapor kısa Türkçe: değişen dosyalar + her denemenin 3 satırlık çıktısı (ham model cevabı yok). DURUM.md günlüğüne 1 satır.
