WEB_TARAMA: aistudio
TARIH: 2026-12-15 18:22

Google AI Studio taraması (2026-12-15):
- Kök neden teyit: godot/ai/yaratik_ajan.gd:11 DURMA_MESAFESI := 1.2, yaklaşan yaratık 1.2 m'de durur. godot/main.gd:1184 _sunucu_adim yalnız d.pos.distance_to(hedef.position) < 0.7 iken _darbe_uygula çağırır → hiç vurmaz. saldiri_planini_kuyrukla (yaratik_ajan.gd:115) main.gd'de çağrılmıyor; telegraf (TELEGRAF_SURE 0.5 sn) sunucu döngüsüne bağlı değil.
- Değişmeli: DURMA_MESAFESI değil, main.gd hasar menzili (DURMA_MESAFESI + pay, ör. 1.3). DURMA_MESAFESI düşürülürse iç içe geçme + ajan testleri kırılır.
- Saldırı yalnız host'ta, _sunucu_adim içinde: menzile girince saldiri_planini_kuyrukla çağrılır, telegraf süresi sonunda _darbe_uygula. Telegrafsız yalnız eşik artırımı = 1.3 m'den anında hasar (kötü).
- Korunmalı: saldiri_planini_kuyrukla imzası/dönüş anahtarları (tests/calistir.gd:1005-1006), _darbe_uygula + Dovus.blok_darbesi akışı (calistir.gd:603-605), host otoritesi.
- Belirsiz: sunucu_dusman.erase(did) tek vuruşta yok olma davranışı korunsun mu; d sözlüğü alanları.
