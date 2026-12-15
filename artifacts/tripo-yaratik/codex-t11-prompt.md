Proje: Çizgi Kılıç (Godot 4.8, GDScript).
WEB_TARAMA: artifacts/yaratik-dovus/tarama-harita.md

Görev T1.1 (yaratik_samuray.glb ile çalışan yaratık görseli, T1'de eklendi):
1. Tip rengi dokuyu tamamen boyuyor (oyunda yaratıklar düz kırmızı siluet). Dokuyu (Tripo albedo) koru; tip rengi yalnız hafif ton olsun (dokuya ~%20–25 karışım ya da yalnız kenar/vurgu). Cel bantları, can_parlaklik/can_doygunluk ve mürekkep çizgisi aynen çalışsın. Soluk palet korunur.
2. yuru/idle titremesi (AI Studio ORTA): _yaratik_animasyon_guncelle hareketsizliği ancak YARATIK_DURMA_ESIK_SN (0.15 sn) boyunca hız ~0 kalınca idle'a geçsin; testi buna göre güncelle (gevşetme yok: durma eşiği geçince idle, eşik içinde yuru).
3. _asset_cel_uygula sonrası malzeme hem surface override hem material_override'da ayrı kopya; tek yerde tut.
4. Test (t1 suite'e ekle): tip tonu uygulanınca malzemenin albedo dokusu hâlâ bağlı ve ton karışım oranı ≤0.25; ölüm animasyonu durum() ölüm dalından tetiklenir.
CRLF koru. Variant'a `:=` yok. Godot çalıştırma, commit yapma. DURUM.md T1.1 + Günlük tek satır. Rapor en çok 4 satır.
