Proje: Çizgi Kılıç (Godot 4.8, GDScript).
WEB_TARAMA: artifacts/yaratik-hareket/tarama-f2191.md

Son turundaki main.gd dönüşüne `applied_plan` eklemen eski testi kırdı:
FAIL yaratik_zihni_vaka_14: AC_1_21_25_gercek_host_sahnesi_ajan_hareketi_ve_kendi_oyuncusu: beklenen=[true, {authority, perceived_player_id, agent_moved}] gercek=[... "applied_plan": ["hedefe_don", "yaklas"]]
Düzelt: vaka 14'ün beklentisine gerçek `applied_plan` değerini ekle (gevşetme yok; tam eşitlik kalsın). main.gd'ye dokunma. CRLF koru. Rapor 1 satır.
