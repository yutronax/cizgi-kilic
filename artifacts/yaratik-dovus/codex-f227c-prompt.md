Proje: Çizgi Kılıç (Godot 4.8, GDScript).
WEB_TARAMA: artifacts/yaratik-dovus/tarama-harita.md

F2.27 3. tur.
1. FAIL main_vaka_0: gorus_gostergesi_arena_disina_tasmaz: beklenen=true gercek=false (hâlâ). Kök nedeni bul: test neyi ölçüyor (gösterge mesh'inin dünya köşeleri mi, eski koni kırpma fonksiyonu mu, yarıçap mı) ve dört köşe ölçütüne rağmen neden false? Gösterge gerçekten taşıyorsa düzelt (kare dört köşesi arena içinde olmalı, kareler arası boşluk/çizgi kalınlığı dahil hiçbir köşe dışarıda olmamalı); test eski geometriye bakıyorsa yeni ızgaranın tüm köşelerinin arena içinde olduğunu ölçecek şekilde güncelle (gevşetme yok). Rapor: "KÖK NEDEN: <tek cümle>".
2. Oyunda büyük blok (3 m) sınırları küçük karelerden ayırt edilmiyor (canlı kare: yalnız eşit 1 m kareler görünüyor). 3 m sınırlarında belirgin ayrım ekle: ör. büyük blok aralarında daha geniş boşluk (0.12 m) ya da daha koyu/kalın çizgi; küçük kare aralığı ince (0.05 m) kalsın. Test: büyük blok sınırındaki boşluk küçük kare boşluğundan büyük.
CRLF koru. Variant'a `:=` yok. Rapor en çok 3 satır.
