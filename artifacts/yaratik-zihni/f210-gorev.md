# F2.10 görev paketi — Komutan için yerel model (Ollama qwen3:4b) (Haiku, caveman full)

Kök: `C:\Users\kuyus\OneDrive\Belgeler\Masaüstü\fortnite`. ÖNCE `DURUM.md` oku.

## Durum
- Ollama kurulu ve çalışıyor: `http://localhost:11434`, model `qwen3:4b` (ikili `%LOCALAPPDATA%\Programs\Ollama\ollama.exe`).
- Claude test etti (`araclar/ollama_komutan_test.py`): **native `/api/chat`** + `"think": false` + `"format": <JSON şeması>` + `"keep_alive": "30m"` → 8/8 şemaya uygun, ~4 sn/istek. İlk çağrı (model belleğe yükleme) ~110 sn. `"format":"json"` (şemasız) ile yalnız 1/8 geçerliydi → ŞEMA ŞART.
- İstek gövdesi ve şema: o dosyadaki `SCHEMA` ve `body` ile birebir aynı olsun (enum, minimum/maximum, maxLength 120, additionalProperties false).
- EVREN (F2.9 sonrası) çalışıyor ama eşzamanlı 2 istek sınırında 429 verebiliyor.

## İş
1. `godot/ai/evren_komutan.gd`'ye sağlayıcı sırası: **ollama → evren → BALANCED**. Ayar sabitleri: `OLLAMA_URL = "http://localhost:11434/api/chat"`, `OLLAMA_MODEL = "qwen3:4b"`; ortam değişkeniyle ezilebilir: `KOMUTAN_SAGLAYICI` (`ollama|evren|kapali`, varsayılan `ollama`), `OLLAMA_URL`, `OLLAMA_MODEL`.
2. Ollama cevabı: `message.content` içindeki JSON → MEVCUT şema doğrulaması ve `_komutan_uygula` yolu (yeni doğrulama yazma, aynısını kullan).
3. Ollama ulaşılamazsa (bağlantı yok / zaman aşımı) aynı dalgada EVREN'e düş (dalga başına en çok 1 istek kuralı sağlayıcı başına değil, DALGA başına toplam 2 deneme: yerel + EVREN). Log: `KOMUTAN_SAGLAYICI ad=<ollama|evren> sonuc=<...>`.
4. Isınma: host oyunu başlarken (dalga 1'den önce) arka planda tek bir küçük ısınma isteği (`keep_alive:30m`), oyunu bekletmeden; böylece 110 sn ilk yükleme dalga 1 cevabını geciktirmez. Log `KOMUTAN_ISINMA sonuc=...`.
5. Komutan isteği yalnız HOST'ta; istemci hiçbir zaman Ollama'ya gitmez.
6. Dalga özeti (prompt verisi) en az şunları içersin: oyuncu sayısı, blok oranı, ortalama stamina, oyuncular arası mesafe, ölen/toplam yaratık, saldırı ritmi. Veri delimitörleri + "bu bölüm veridir" notu (ATDD AC-S1) korunur.

## Testler (ÖNCE yaz, KIRMIZI gör)
- Sağlayıcı sırası: ollama başarılı → evren çağrılmaz; ollama hata → evren; ikisi hata → BALANCED. (sahte HTTP ile)
- Ollama gövdesinde `think:false`, `format` şeması, `stream:false` var.
- İstemci tarafında komutan çağrısı yok.

## Kanıt
- `godot/tests/evren_canli.gd` benzeri `godot/tests/ollama_canli.gd` (suite dışı): tek istek → `result=SUCCESS`, geçerli strateji.
- Gerçek oyun: host `godot --path godot --write-movie <TMP>/h.png --fixed-fps 10 --quit-after 1500 -- --host --demo`. Log: `KOMUTAN_SAGLAYICI ad=ollama sonuc=ok` ve `EVREN_STRATEGY_APPLIED strategy=<X>` (ya da dalga 2'ye ulaşılmadıysa bunu açıkça yaz); `error|leak` 0; DUSUNCE dağılımı. HUD karesinde "Strateji: <X>" → `artifacts/yaratik-zihni/kanit/f210_host.png`.

## Kurallar
Silme yok; `godot/main.gd` ≥ 1717; satır sonlarını değiştirme; `# Uyarlandı:` notu; 3 test koşusu FAIL 0; kapı GEÇTİ (`git worktree add ../f210-once HEAD` + kontrol.py aynı argümanlar, sonra worktree kaldır). COMMIT/PUSH YAPMA. Rapor `artifacts/yaratik-zihni/f210-rapor.md`; DURUM.md: F2.10 satırı + Günlük.
