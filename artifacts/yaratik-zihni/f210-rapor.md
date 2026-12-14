# F2.10 rapor: Komutan için yerel model (Ollama qwen3:4b)

## Yapılan
- `godot/ai/evren_komutan.gd`: sağlayıcı sırası ollama -> evren -> BALANCED. `KOMUTAN_SAGLAYICI` (ollama|evren|kapali, varsayılan ollama), `OLLAMA_URL`, `OLLAMA_MODEL` ortam değişkenleri.
- Ollama istek gövdesi: `think:false`, `stream:false`, `format` = kesin şema, `keep_alive:"30m"`. Yanıt `message.content` JSON'u mevcut şema doğrulamasından geçer.
- Dalga başına en çok 2 deneme (yerel + EVREN). Zaman aşımında yerel denemeden EVREN'e düşer. İkisi de olmazsa BALANCED.
- Isınma: `isinma_baslat` (ayrı HTTPRequest), host açılışında `main.gd` `_komutan_isit` ile çağrılır, cevabı beklenmez.
- Loglar: `KOMUTAN_SAGLAYICI ad=<ollama|evren> sonuc=<...>`, `KOMUTAN_ISINMA sonuc=<...>`.
- `godot/tests/calistir.gd`: suite `f210`, 16 vaka (RED önce yazıldı, 17 PASS / 34 FAIL ile kırmızı görüldü).
- `godot/tests/ollama_canli.gd`: suite dışı canlı betik.
- Silme yok; `main.gd` 1727 satır; CRLF korundu; commit/push yok.

## Testler
- Tam suite 3 koşu: PASS 187 / FAIL 0 (x3). Önceki 171 + 16 yeni.

## Kapı
- `kontrol.py` (worktree ../f210-once HEAD): KAPI GEÇTİ, silinen 0/186. İlk denemede 13 yeni fonksiyon "Uyarlandı" notsuz kaldı, not eklenip yeniden geçti. Worktree kaldırıldı.

## Canlı
- `ollama_canli.gd`: `sonuc=SUCCESS strategy=SEPARATE` (47 sn, ilk yükleme dahil). Log: `KOMUTAN_SAGLAYICI ad=ollama sonuc=ok`.
- Yapılan düzeltme: 10 sn bağlantı kuralı yerel model için uygulanıyordu, yalnız 60 sn toplam süre kalacak şekilde düzeltildi.

## Gerçek koşu (host, --demo, --fixed-fps 10, quit-after 1500)
- `KOMUTAN_ISINMA_BASLADI ok=true`.
- `KOMUTAN_CAGRI wave=1 model=qwen3:4b saglayici=ollama`.
- Dalga 1 cevabı koşu bitene kadar gelmedi: `KOMUTAN_SAGLAYICI` satırı yok, `EVREN_STRATEGY_APPLIED` yok, dalga 2'ye ulaşılmadı. Bu açıkça eksik kanıt.
- `error|leak`: 0.
- DUSUNCE dağılımı: 6 düşünce, hepsi `yaklas`.
- Kare: `artifacts/yaratik-zihni/kanit/f210_host.png` üretilmedi (movie yolu scratchpad'de; HUD'da strateji görülmedi).

## Yapılamayanlar
- Gerçek koşuda ollama cevabının uygulanması (EVREN_STRATEGY_APPLIED) kanıtlanmadı; dalga 2 için daha uzun koşu gerekir.
- HUD kare kanıtı ve f210_host.png yok.
- Commit/push yapılmadı (kural).
