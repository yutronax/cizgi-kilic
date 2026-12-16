Proje: Çizgi Kılıç (Godot 4.8, GDScript).
WEB_TARAMA: artifacts/yaratik-dovus/tarama-harita.md

F2.27 görüş ızgarası (main.gd; dünyaya sabit 9×9 m, 1 m küçük kareler, 3 m büyük bloklar). Oyunda 3 m büyük blok sınırları 1 m karelerden ayırt edilmiyor: canlı karede tüm kareler arası boşluk eşit görünüyor.
Yap: gösterge mesh'inde küçük kare aralığı ince kalsın (GORUS_KUCUK_ARALIK_M = 0.05), büyük blok sınırlarında (her 3 karede bir) belirgin daha geniş aralık olsun (GORUS_BUYUK_ARALIK_M = 0.15). Kareler hâlâ tamamen arena içinde kalmalı (dört köşe ölçütü), alan kuralı (gorus_bolgesinde) değişmez.
Test (f227'ye ekle): büyük blok sınırındaki boşluk küçük kare boşluğundan büyük; kare sayısı arena ortasında 81; hiçbir köşe arena dışında değil.
CRLF koru. Variant'a `:=` yok. Godot çalıştırma. Rapor en çok 2 satır.
