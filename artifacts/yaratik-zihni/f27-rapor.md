# F2.7 rapor — komutan cevabı yaratık davranışına bağlandı

## Kırmızı → yeşil
- Kırmızı (uygulama öncesi): `--test-suite=f27` → 3 FAIL + SCRIPT ERROR `komutan_carp` yok (F27_GECERLI_CEVAP, F27_GECERSIZ_JSON_SON_GECERLI_KORUNUR, F27_GEC_CEVAP; AYNI/FARKLI hedef testleri de eksik API ile düştü).
- Yeşil: `--test-suite=f27` → PASS 13 / FAIL 0, çıkış 0.
- Not: F27_SEMA_DISI_AGIRLIK_HIC_UYGULANMAZ kırmızı aşamada da geçti; mevcut ret davranışını zaten koruyordu.

## Değişen dosya:fonksiyon
- `godot/ai/utility_hedef_secici.gd:komutan_carp` (yeni): kişilik × komutan ağırlığı, anahtar bazlı çarpım.
- `godot/ai/yaratik_ajan.gd:karar_ver`: `komut_agirliklari` girdisi `komutan_carp` ile uygulanır.
- `godot/main.gd`: yeni değişkenler `komutan_agirliklari`, `komutan_bekleyen`, `komutan_loglari`; `_komutan_adim` artık cevabı tamponlar; `_komutan_uygula` (yeni) atomik uygular + `EVREN_STRATEGY_APPLIED strategy=<enum> wave=<n> uygulandi_dalga=<n>` yazar; `_dalga_basladi` başında uygular; `yaratik_zihni_adim` ağırlıkları geçirir; `durum` 8. parametre `strateji` (istemci HUD); `durum.rpc` strateji gönderir; `hud_bilgi_satiri` "Strateji: <enum>" ekler.
- `godot/tests/calistir.gd`: `f27` suite (7 vaka, 13 sayım), `_f27_testleri`, `_f27_agirlik`, `_f27_iceriyor`.
- main.gd CRLF korundu; 1717 satır (≥1699). Silme yok.

## Kural davranışı
- Geçerli cevap: sonraki dalga başında uygulanır (zamanında ya da geç).
- Şema dışı / geçersiz JSON / ağırlık 2,5: hiçbiri uygulanmaz, son geçerli ya da BALANCED kalır.
- Geç cevap: bir sonraki dalga başında uygulanır.

## Testler
- `--test-suite=f27`: PASS 13 / FAIL 0.
- Tam suite 3 koşu: 171 PASS / 0 FAIL (×3). Kırmızı öncesi 164; +7 f27 vaka.

## Kapı
- `kontrol.py` (worktree ../f27-once HEAD): KAPI GEÇTİ; değişen 9 fonksiyon, glue %89 (uyarı), silinen 0.
- Worktree kaldırıldı.

## Gerçek koşu (host, 900 kare, --fixed-fps 10, EVREN_LLM_API_KEY dosyadan env'e alındı, değeri loga yazılmadı)
- Koşu: 1 (tek koşu; kısa süre, 90 sn oyun).
- Log `error` satırı: 1 (EVREN hata satırı; gerçek oyun hatası yok). `leak`: 0.
- EVREN: `KOMUTAN_CAGRI wave=1` → `EVREN_HTTP_ERROR code=0 fallback=planner wave=1`. code=0 ağ/transport hatası; cevap gelmedi. Fallback BALANCED ile oyun sürdü. `EVREN_STRATEGY_APPLIED` yok.
- DUSUNCE dağılımı: 6 × yaklas (tek dalga, çeşitlilik yok; EVREN ağırlığı gelmediği için beklenen).
- Kare: `artifacts/yaratik-zihni/kanit/f27_host.png` — HUD "Strateji: BALANCED" görüldü.

## Yapılamayanlar
- Gerçek EVREN cevabı alınamadı (code=0). Ağırlık etkisinin gerçek oyunda kanıtı yok; yalnız birim testle doğrulandı.
- Çoklu dalga koşusu yapılmadı (demo'da yaratıklar ölmediği için dalga 2 gelmedi).
- Düşünce çeşitliliği (≥2 kod) gerçek koşuda gözlenmedi; yalnız birim düzeyinde (yaklas vs tuket) kanıt var.
- `EVREN_STRATEGY_APPLIED` parse anında evren_komutan `_kayit_et` ile de bir kez loglanıyor (mevcut davranış); uygulama logu ayrıca main'de yazılır. Log sayımında iki satır görülebilir.
- Commit/push yapılmadı.
