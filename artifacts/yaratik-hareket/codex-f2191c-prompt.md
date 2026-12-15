Proje: Çizgi Kılıç (Godot 4.8, GDScript).
WEB_TARAMA: artifacts/yaratik-hareket/tarama-f2191.md

F2.19.1 teşhis + düzeltme. Test çıktısı:
FAIL f219_vaka_21: F219_MAIN_GORUNMEZ_OYUNCU_TAKIMI_AYIR_ETKILEMEZ: beklenen=true gercek=false (PASS 282 / FAIL 1)
1. Kök nedeni bul: oyun hatası mı (main.gd görünür diğer oyuncu filtresi ~1626, yaratik_zihni_adim) yoksa test kurulumu mu (vaka 21, godot/tests/calistir.gd ~2457 — agy yazdı). Godot'u çalıştırma; kodu oku ve akışı izle.
2. Test hatasıysa yalnız vaka 21'i düzelt (beklentiyi gevşetme; görünmez oyuncunun orta noktayı etkilemediğini gerçekten doğrulasın). Oyun hatasıysa main.gd'de en küçük düzeltme.
3. Rapor: ilk satır "KÖK NEDEN: test|oyun — <tek cümle>", sonra en çok 3 madde.
CRLF koru. Silme yok. Commit yapma. DURUM.md Günlük'e bir satır.
