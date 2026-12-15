Proje: Çizgi Kılıç (Godot 4.8, GDScript).
WEB_TARAMA: artifacts/yaratik-hareket/tarama-f2191.md

F2.19.1 3. tur. Senin düzeltmenden sonra Claude Godot'u koştu, HÂLÂ:
FAIL f219_vaka_21: F219_MAIN_GORUNMEZ_OYUNCU_TAKIMI_AYIR_ETKILEMEZ: beklenen=true gercek=false
Tahmin yetmez: vakadaki iddiayı ölç. Vaka 21'e geçici print ekleyerek değil, akışı satır satır izle: yaratik_zihni_adim → algı/visible hesabı → diger_konumlar → hareket_hesapla. Görünmez oyuncunun algı dışında olduğunu sağlayan koşulu (menzil, görüş açısı, hedef seçimi, plan içeriği takimi_ayir mi, dt/adım, karşılaştırılan konum) tek tek kontrol et; iddianın hangi değeri karşılaştırdığını ve neden false olduğunu bul.
Yalnız vaka 21'i düzelt (beklenti gevşetilmez: görünmez oyuncu orta noktayı etkilememeli). Oyun hatası çıkarsa main.gd'de en küçük düzeltme.
Rapor: ilk satır "KÖK NEDEN: test|oyun — <tek cümle>", en çok 3 madde. CRLF koru. Commit yapma.
