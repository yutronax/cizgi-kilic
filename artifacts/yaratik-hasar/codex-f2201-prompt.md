Proje: Çizgi Kılıç (Godot 4.8, GDScript). Önce DURUM.md oku.
WEB_TARAMA: artifacts/yaratik-hasar/tarama-f220.md

Görev F2.20.1: yalnız f220 test suite'ini sertleştir (oyun koduna dokunma). Kaynak: artifacts/yaratik-hasar/acik-isler.md.
1. Planner açık vakada: yaratık 1,2 m'ye ulaşıp durduğunda, son _sunucu_adim(0.51) çağrısından ÖNCE takım canının hâlâ başlangıç değerinde olduğunu ve saldırı telegrafının başladığını doğrula; sonra hasarı doğrula.
2. İstemci vakası: saldırıyı host olarak kuyrukla, istemciye geç, telegraf süresini aşan _sunucu_adim çağır → takım canı değişmez (zaten varsa yalnız eksik iddiayı ekle).
Mevcut vakaları silme/gevşetme; vaka_sayilari güncelle. CRLF koru. Godot çalıştırma, commit yapma. DURUM.md Günlük'e bir satır.
