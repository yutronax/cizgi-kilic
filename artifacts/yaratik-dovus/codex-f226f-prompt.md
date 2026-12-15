Proje: Çizgi Kılıç (Godot 4.8, GDScript).
WEB_TARAMA: artifacts/yaratik-dovus/tarama-harita.md

F2.26 gösterge son düzeltme. Test:
FAIL f226_vaka_12: child exit=0 script_error=true sonuc={ "pass": 1, "fail": 0 }
Alt koşuda hata çıktısı: ERROR: Condition "!is_inside_tree()" is true. Returning: Transform3D()  (birkaç kez)
Kök neden büyük olasılıkla: vaka 12 (arena kenarı kırpma) ağaca eklenmemiş bir Node3D'nin global_transform/global_position'ını okuyor, ya da gösterge kırpması ağaç dışı düğümde global dönüşüm kullanıyor. Kodu oku, kök nedeni bul: test kurulumuysa düğümü ağaca ekle (sonra çıkar + free); oyun kodundaysa ağaç dışında yerel transform kullan / is_inside_tree koruması. Gevşetme yok. CRLF koru. Variant'a `:=` yok. Rapor: "KÖK NEDEN: <tek cümle>" + en çok 2 satır.
