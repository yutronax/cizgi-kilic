Proje: Çizgi Kılıç (Godot 4.8, GDScript).
WEB_TARAMA: artifacts/yaratik-hareket/tarama-f2191.md

F2.19.1 2. tur. Test çıktısı:
SCRIPT ERROR: Invalid call. Nonexistent function '_ai_ajan_adim' in base 'Node3D (main.gd)'.
FAIL f219_vaka_21: secilen vaka calistirilmadi
Düzelt: f219 vaka 21 (F219_MAIN_GORUNMEZ_OYUNCU_TAKIMI_AYIR_ETKILEMEZ) main.gd'de VAR OLAN fonksiyonu çağırsın. Önce main.gd'de görünür diğer oyuncuları toplayan gerçek fonksiyonu bul (tarama: main.gd ~1626, `bool(a["visible"]) and int(a["id"]) != hedef_id`). Uydurma isim kullanma. Uygun fonksiyon yoksa vakayı mevcut _sunucu_adim akışıyla kur. Yalnız calistir.gd; oyun koduna dokunma. CRLF koru. Godot çalıştırma, commit yapma.
