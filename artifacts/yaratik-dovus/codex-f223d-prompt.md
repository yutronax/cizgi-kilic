Proje: Çizgi Kılıç (Godot 4.8, GDScript).
WEB_TARAMA: artifacts/yaratik-dovus/tarama-harita.md

FAIL f223_vaka_7: F223_SUNUCU_ADIM_IKI_DARBE_DONGUSU: beklenen=[9, true, true, true, 8] gercek=[9, true, true, false, 9]
Gerçek _sunucu_adim döngüsünde ikinci darbe olmuyor. Kök nedeni bul (kodu oku, akışı izle): 4. değer neyi ölçüyor; geri sekme sonrası yaratık neden yeniden menzile girip ikinci telegrafı başlatmıyor (planner/hareket, bekleme sayacı sıfırlanması, saldırı durumu temizliği, menzil hesabı, vaka adım sayısı/dt yetersiz mi)?
Oyun hatasıysa main.gd'de en küçük düzeltme (oyunda yaratık bir kez vurup bir daha vuramazsa bu GERÇEK HATA). Test kurulumu hatasıysa yalnız vakayı düzelt; beklentiyi gevşetme (iki darbe, takim_can 8).
Rapor ilk satır "KÖK NEDEN: test|oyun — <tek cümle>", en çok 3 madde. CRLF koru. Commit yapma.
