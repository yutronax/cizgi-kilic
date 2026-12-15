Proje: Çizgi Kılıç (Godot 4.8, GDScript).
WEB_TARAMA: artifacts/yaratik-dovus/tarama-harita.md

F2.26 gösterge, ChatGPT RED. Şekil ölçüleri DOĞRU, değiştirme. Düzelt:
1. [CİDDİ] main.gd ~784: yan bantlar ön (z 0..+3, x ±2) ve arka (z -3..0, x ±1) dikdörtgenleriyle örtüşüyor → saydam yüzey çift çiziliyor. Yan bantları yalnız örtüşmeyen parçalardan kur (ör. ön dikdörtgenin dışında kalan kısım: z -0.5..0, x 1..2 ve -2..-1; ön zaten x ±2'yi kapsıyorsa yan bandın z 0..0.5 kısmı çizilmez). Toplam alan = birleşim, hiçbir nokta iki kez kaplanmaz. gorus_bolgesinde() mantığı değişmez.
2. [ORTA] tests/calistir.gd ~389: kaldırılan "gösterge arena dışına taşmaz" davranışını ve regresyon testini geri getir; blok geometrisine arena sınırı kırpmasını uygula (eski koni kırpmasının yaptığı gibi).
3. Test: üçgenlerin XZ alanları toplamı birleşim alanına eşit (örtüşme yok): ön 12 + arka 6 m² + yanlar örtüşmeyen kısım; arena kenarında kırpma çalışır.
Gevşetme yok. CRLF koru. Variant'a `:=` yok. Silme yok (kaldırılan test geri gelsin). Rapor en çok 3 satır.
