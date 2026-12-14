# F2.9 rapor — EVREN HTTP isteği (Haiku)

## Teşhis
- Kök ağ/TLS/URL değil. Godot düz istek canlı: `evren_canli.gd` → `result=SUCCESS(0) code=200 sure=8.4s` (anahtar yazılmadı).
- Oyun içi `EVREN_HTTP_ERROR code=0` aslında `request_completed` sonucu **`result=TIMEOUT`** (Godot 4.8 enum: TIMEOUT=13). Önceki log `BILINMIYOR` çıktı çünkü enum 4.8'de değişmiş: `BODY_DECOMPRESS_FAILED=8` eklenmiş, `TIMEOUT=13`.
- Movie/fixed-fps host koşusunda `result=TIMEOUT sure=14.0s` — `HTTPRequest.timeout=60` ayarına rağmen 14 sn gerçek süreyle düştü. Motor sayacı kare süresine bağlı görünüyor (doğrulanmadı; kanıt: aynı istek headless'ta sorunsuz).
- Ayrıca API eşzamanlılık sınırı: `429` "hesabınız bu modelde en fazla 2 eşzamanlı istek" (`result=SUCCESS`, HTTP 429, planner fallback). Bu, kısa süreli yoğunlukta görüldü; ağ hatası değil.

## Düzeltme
1. `godot/ai/evren_komutan.gd`:
   - `ebeveyn_ayarla`: `_http.timeout = 0.0` (motor zaman aşımı kapalı). Süre denetimi gerçek saniyede `zaman_asimi_denetle`/`sure_kontrol` ile `TOPLAM_SURE=60` sn (iptal yolu değişmedi).
   - `SONUC_ADLARI` eklendi (Godot 4.8 HTTPRequest.Result sırası, `KOD_n` yedekli).
   - `_on_yanit`: result adı + `sure=` loglanıyor: `EVREN_HTTP_ERROR code=0 result=<ad> sure=<n>s fallback=planner wave=<n>`.
   - `yanit_isle(dalga, http_kod, govde, sonuc_adi := "")`: yeni opsiyonel parametre; boşsa log eski biçimde (AC_15 testi için aynı çıktı).
2. `godot/tests/evren_canli.gd` (yeni, teşhis betiği, test suite'e eklenmedi): gerçek anahtarla tek istek; result adı, code, sure, gövde ilk 200 karakter. Anahtar yazılmaz.

## Kanıt
- `evren_canli.gd` (düzeltmeden sonra): `result=SUCCESS(0) code=200 sure=8.4s`.
- Gerçek oyun (host, movie, 1200 kare, düzeltme öncesi): `EVREN_HTTP_ERROR code=0 result=TIMEOUT sure=14.0s wave=1`.
- Gerçek oyun (host, movie, 1200 kare, düzeltme sonrası): cevap gelmedi; koşu 37 sn'de bitti. Kanıt yok.
- Gerçek oyun (host, movie, 3000 kare, düzeltme sonrası): `EVREN_HTTP_ERROR code=429 result=SUCCESS sure=5.5s wave=1` (eşzamanlılık sınırı). Dalga 2 cevabı da yok.
- `EVREN_STRATEGY_APPLIED`: 0 satır (üç koşuda da). HUD "Strateji" karesi ALINMADI (uygulanan strateji yok).
- DUSUNCE dağılımı (3000 kare koşusu): `yaklas` 6, diğer kod yok.
- `error|leak` satırları: yalnız beklenen `EVREN_HTTP_ERROR` satırı (ağ). Leak yok.

## Testler ve kapı
- `calistir.gd` 3 koşu: PASS 171 / FAIL 0 (×3).
- Kapı: `referans-kod/kontrol.py` → KAPI GEÇTİ, silinen fonksiyon 0/186. Uyarı: değişen 3 fonksiyonun tamamı glue (referans kullanılmadı; beklenen, ağ/glue düzeltmesi).
- `godot/main.gd`: 1717 satır (değişmedi).
- Worktree (`f29-once`) kaldırıldı.
- Commit/push YOK.

## Yapılamayanlar / açık
- `EVREN_STRATEGY_APPLIED` ve HUD strateji karesi kanıtlanamadı: API 429 (eşzamanlı 2 sınırı) ve cevap latency'si movie koşusunda sınırda. Çözüm adayı: koşuyu `--quit-after` ile uzatmak (3000 kare de 429 verdi) veya API kotası boşken tekrar; ya da demo'da dalga süresini kısaltan `--dalga-hizli` bayrağı (henüz eklenmedi, kullanıcı kararı gerek).
- Motor HTTPRequest zaman aşımının neden kare süresine bağlı olduğu kesin değil; sadece gözlem.
- "Dalga 1" logunun iki kez görünmesi (`DALGA_BASLADI wave=1` iki kez) incelenmedi.
- F2.6 (istemci yaratık sayısı) ve F2.8 (düşünce yazıları) bu göreve dahil değil.
