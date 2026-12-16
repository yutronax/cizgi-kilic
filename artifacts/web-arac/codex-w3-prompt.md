WEB_TARAMA: artifacts/yaratik-dovus/tarama-harita.md

# W3: Web YZ köprü uzantısı (Playwright'ın yerine)

Amaç: Edge uzantısı, kullanıcının kendi Edge oturumunda web modellerine soru yazsın ve cevap bitince metni YERELE otomatik aktarsın. Playwright/MCP/bağlantı onayı yok.

Klasör: `araclar/yz-kopru/` (repo içinde, gizli bilgi yok).

## Parçalar
1. **Yerel sunucu** `araclar/yz-kopru/sunucu.py` (yalnız Python standart kütüphanesi, `127.0.0.1:8765`, yalnız localhost):
   - `POST /soru` {site, metin, id} → kuyruğa ekler (CLI kullanır).
   - `GET /sira?site=<s>` → uzantı bekleyen soruyu alır (yoksa 204).
   - `POST /cevap` {id, site, metin, url, durum} → `artifacts/web-cevap/<id>.md` (veya CLI'nin verdiği yol) yazar.
   - Basit paylaşılan sır: sunucu ilk açılışta `~/.yz-kopru-anahtar` dosyasına rastgele anahtar yazar; uzantı ayarlar sayfasında bir kez girilir; her istekte `X-Kopru` başlığı. Anahtar repoya girmez.
2. **CLI** `araclar/yz-kopru/sor.py <site> -m "<metin>" | -f <dosya> [-o <cikti>] [--sure 600]`: sunucu kapalıysa arka planda başlatır, soruyu kuyruğa koyar, cevap dosyası gelene kadar bekler, stdout'a yalnız `CEVAP=<yol>`; zaman aşımında hata + çıkış ≠0.
3. **Edge uzantısı** `araclar/yz-kopru/uzanti/` (Manifest V3, paketlenmemiş yüklenecek):
   - content script'ler: chatgpt.com, gemini.google.com, aistudio.google.com, chat.deepseek.com (site başına ayrı uyarlayıcı dosya; seçicileri `~/.claude/skills/ai-araclari/web_sor.js` içindeki site tanımlarından al).
   - Her 2 sn `/sira` yoklar. Soru gelince: AYNI SEKMEDE YENİ SOHBET açar (site "yeni sohbet" düğmesi/URL'si), metni editöre gerçek giriş olaylarıyla yazar (insertText/input event), gönderir.
   - Bitişi algılar: durdur düğmesi kayboldu + son asistan mesajı metni 3 sn sabit (öneri balonu gibi site işaretleri yalnız hızlandırıcı). Yeni mesaj, gönderimden SONRA eklenen son asistan düğümü olarak MutationObserver ile izlenir (eski mesaj sayımına güvenme — uzun sohbette DOM eski mesajları düşürüyor).
   - Sonucu `/cevap`'a yollar. Yeni sekme/pencere AÇMAZ; sekmeyi öne almaz/küçültmez. Aynı site için birden çok sekme açıksa yalnız ilk sekme (uzantı içinde kilit) iş alır.
   - Ayarlar sayfası: anahtar alanı + bağlantı durumu.
4. **Bağla**: `araclar/web_inceleme.py calistir` ve `~/.claude/skills/ai-araclari/web_sor.py` gönder/oku kısmını `sor.py` üzerinden yapsın (Playwright yolu `--playwright` bayrağına düşsün, varsayılan değil). ENGEL/KARAR ayrıştırma, kayıt, 3 satır çıktı aynı kalır.
5. `araclar/yz-kopru/KURULUM.md`: Edge'de edge://extensions → Geliştirici modu → Paketlenmemiş yükle → klasör; anahtar girme; test komutu.

## Kurallar
- Bot kontrolü atlatma kodu YOK. Şifre/çerez okuma YOK. Yalnız sohbet sayfasının metni.
- Uzantı izinleri en dar: yalnız bu 4 site + `http://127.0.0.1:8765/*`.
- Kısa rapor: dosya listesi + kullanıcının yapacağı kurulum adımları. Uçtan uca testi Claude kurulumdan sonra yapacak.
