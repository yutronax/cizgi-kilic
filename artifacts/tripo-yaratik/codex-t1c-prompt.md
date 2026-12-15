Proje: Çizgi Kılıç (Godot 4.8, GDScript).
WEB_TARAMA: artifacts/yaratik-dovus/tarama-harita.md

T1 testleri:
FAIL t1_vaka_2: beklenen=["yuru", "idle"] gercek=["yuru", &"idle"]
FAIL t1_vaka_3: beklenen=["saldir", "darbe", "olum"] gercek=["saldir", "darbe", &"olum"]
Bazı değerler StringName (&"...") dönüyor. Testte karşılaştırmadan önce String(...) ile çevir (beklenti aynı kalır). Oyun kodunda tutarsızlık varsa (bir yol String, diğeri StringName döndürüyorsa) tek tipe çek. CRLF koru. Rapor 1 satır.
