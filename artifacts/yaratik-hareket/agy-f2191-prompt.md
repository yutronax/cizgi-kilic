Proje: Çizgi Kılıç (Godot 4.8, GDScript). Önce DURUM.md oku.
WEB_TARAMA: artifacts/yaratik-hareket/tarama-f2191.md

Görev F2.19.1: yaratık hareket (f219) testlerini tamamla. Tarama dosyasını oku. Yalnız godot/tests/calistir.gd'ye f219 suite'ine vaka ekle; oyun koduna dokunma (test gerçek hata gösterirse en küçük düzeltmeyi yap, rapora yaz).
Eklenecek vakalar (mevcut yardımcılar: _ai_nesne, _cagir, _esit_dogrula, _f219_yakin):
1. ritmi_boz: uzakta yaklaşır, 1.2 m içinde durur.
2. tuket_hamle: 1.2 m içinde durur.
3. Boş plan: konum değişmez.
4. takimi_ayir: 2+ diğer oyuncu (farklı y değerleriyle) → en yakınla hedefin orta noktasına gider.
5. mesafe_koru büyük adımda (hiz 10, dt 1) 6.0 m'yi aşmaz.
6. Karma plan (yaklas+mesafe_koru, takimi_ayir+mesafe_koru) 7 m'de yerinde durur.
7. Görünmeyen oyuncu: main.gd akışında visible=false oyuncu takimi_ayir orta noktasını etkilemez (mevcut main sahne test kurulumunu kullan).
Mevcut vakaları silme/gevşetme; vaka_sayilari güncelle. calistir.gd CRLF — satır sonlarını koru. Godot çalıştırma, commit yapma. DURUM.md Günlük'e bir satır (ajan adı: agy).
