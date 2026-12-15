Proje: Çizgi Kılıç (Godot 4.8, GDScript). Önce DURUM.md oku.
WEB_TARAMA: artifacts/yaratik-hasar/tarama-f220.md

Görev F2.20 2. tur: web inceleme RED verdi (artifacts/yaratik-hasar/inceleme-21bed7f0f981.md). Yalnız f220 test suite'ini düzelt; oyun mantığı doğruysa main.gd'ye dokunma (test gerçek hata gösterirse en küçük düzeltmeyi yap ve rapora yaz).
1. [CİDDİ] Planner açık (creature_planner_enabled = true) yolda: yaratık gerçek hareketle 1.2 m'de durur, telegraf sonunda takim_can düşer — vaka ekle.
2. [ORTA] Telegrafı _yaratik_saldiri_adim yerine _sunucu_adim çağrılarıyla ilerlet (en az bir vakada).
3. [ORTA] İstemci vakası: saldırıyı host olarak kuyrukla, sonra istemciye geç, telegraf süresini aşan adım çağır → hasar yok.
Mevcut vakaları silme/gevşetme; vaka_sayilari güncelle. CRLF koru. Godot çalıştırma, commit yapma. DURUM.md Günlük'e bir satır.
