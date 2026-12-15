Proje: Çizgi Kılıç (Godot 4.8, GDScript). Önce DURUM.md oku.
WEB_TARAMA: artifacts/oyuncu-senkron/tarama-a2-senkron.md

Görev A2.1: yalnız a2 test suite'ini sertleştir (oyun koduna dokunma; test gerçek hata gösterirse en küçük düzeltmeyi yap, rapora yaz). Kaynak: artifacts/oyuncu-senkron/acik-isler.md.
1. Host otoritesi vakasına uzak oyuncu (id 2) ekle: host gelen durum paketiyle hem kendi hem id 2 oyuncusunun konumunu değiştirmez.
2. İlk 5 a2 vakası eski _oyuncu_durum_uygula yolu yerine yeni hedef kaydı + karelik yumuşatma (uygula) yoluna bağlansın; beklentiler gevşetilmesin.
Mevcut vakaları silme; vaka_sayilari güncelle. CRLF koru. Godot çalıştırma, commit yapma. DURUM.md Günlük'e bir satır.
