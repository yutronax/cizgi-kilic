Proje: Çizgi Kılıç (Godot 4.8, GDScript).
WEB_TARAMA: artifacts/yaratik-hareket/tarama-f2191.md

F2.19.1 web inceleme RED (artifacts/yaratik-hareket/inceleme-652243f80141.md). Yalnız f219 vaka 21'i düzelt:
1. Görünmez oyuncu algı MENZİLİ İÇİNDE olsun; görünmezliği oyunun algı kodunun "visible" sonucunu gerçekten false yapan koşulla (görüş açısı/engel/algı fonksiyonunun kullandığı alan — hangisiyse) sağla. Uzağa koymak yetmez.
2. Yaratık beklenen orta noktadan farklı konumda başlasın; adımdan sonra (a) planın takimi_ayir olduğunu, (b) görünür çiftin orta noktasına doğru hareket ettiğini, (c) görünmez oyuncu dahil edilseydi gideceği noktaya gitmediğini doğrula.
3. DURUM.md'de F2.19.1 için eklenen günlük satırlarını TEK satırda birleştir.
Rapor en çok 3 madde. CRLF koru. Commit yapma. Godot çalıştırma.
