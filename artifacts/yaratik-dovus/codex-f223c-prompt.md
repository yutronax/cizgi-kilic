Proje: Çizgi Kılıç (Godot 4.8, GDScript).
WEB_TARAMA: artifacts/yaratik-dovus/tarama-harita.md

F2.23 web inceleme RED. Düzelt:
1. [CİDDİ] main.gd ~1244: yaratık ve hedef yatayda çakışınca (geri_yon.length_squared() ~0) geri sekme uygulanmıyor. Sıfıra yakın yönde deterministik alternatif yatay yön seç (ör. yaratığın baktığı yönün tersi, o da yoksa did'e bağlı sabit açı) ve 0,6 m sek. Vaka ekle: çakışık konumda sekme 0,6 m.
2. [ORTA] _sunucu_adim üzerinden bütünleşik vaka ekle: darbe → geri sekme → bekleme → yeniden yaklaşma → ikinci darbe; takim_can iki kez düşer. Mevcut vakayı koru.
Gevşetme yok. CRLF koru. Commit yapma. Rapor en çok 3 satır.
