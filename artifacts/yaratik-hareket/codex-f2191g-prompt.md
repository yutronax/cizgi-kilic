Proje: Çizgi Kılıç (Godot 4.8, GDScript).
WEB_TARAMA: artifacts/yaratik-hareket/tarama-f2191.md

F2.19.1 web inceleme 2. tur RED (son tur hakkı). Yalnız f219 vaka 21:
0. Önce oyunun algı kodunda "visible" değerini false yapan TÜM koşulları listele (rapora yaz). Menzil dışılık DIŞINDA bir koşul (görüş açısı, engel, gizlilik vb.) varsa görünmez oyuncuyu gerçek 3B algı menzili İÇİNDE tutup o koşulla görünmez yap. Yalnız menzil koşulu varsa raporun ilk satırına "ALGI YALNIZ MENZİL" yaz ve oyuncuyu açıkça 3B menzil dışında, iddiayı buna göre adlandır.
1. Planı yeniden karar_ver() çağırarak değil, gerçek adımda uygulanan plandan (adımın sakladığı/logladığı değer) doğrula.
2. Konumu kesin doğrula: başlangıç, hız ve delta ile beklenen konumu hesapla, _f219_yakin ile karşılaştır; görünmez oyuncu dahil olsaydı beklenecek konumdan farklı olduğunu da doğrula.
Mantığı gevşetme. `:=` yerine tipi çıkarılamayan yerlerde açık tip. CRLF koru. Rapor en çok 4 satır. Commit yapma.
