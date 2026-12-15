WEB_INCELEME: chatgpt
AGAC: e77a8b95f501
TARIH: 2026-12-15 20:16

[CİDDİ] ai/utility_hedef_secici.gd:29 — Soğumada hayatta_kal_tetikli false ama hayatta_kal skor yarışından çıkmıyor; yaklas yerine başka hedef seçilebilir — soğumada hayatta_kal seçimini kesin engelle, koşul sürüyorsa yaklas zorunlu.
[ORTA] ai/yaratik_ajan.gd:67 — Koşul kalkınca başlangıç zamanı sıfırlanmıyor; gereksiz soğuma başlayabilir — koşul kesilince aktif geri çekilme durumunu temizle.
[ORTA] ai/yaratik_ajan.gd:69 — Soğuma bitişi aşımın fark edildiği andan hesaplanıyor — başlangıç + 4 + 6 sn üzerinden hesapla.
[ORTA] tests/calistir.gd:2550 — İlk süre testi başlangıçta hayatta_kal seçildiğini doğrulamıyor.
[ORTA] tests/calistir.gd:2584 — Strateji testi BALANCED ağırlıklarının uygulandığını doğrulamıyor; skorları karşılaştır.
ENGEL: VAR
KARAR: RED

ENGEL: VAR
