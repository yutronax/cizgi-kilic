Proje: Çizgi Kılıç (Godot 4.8, GDScript, host-otoriteli). Önce DURUM.md oku.
WEB_TARAMA: artifacts/yaratik-dovus/tarama-harita.md

Görev F2.26: Oyuncu görüş alanı şekli (kullanıcı kararı 2026-12-15). F2.24'te yaratık kararları için oyuncu başına hesaplanan `gorus_icinde` şu an koni (GORUS_ACI 120°, GORUS_MESAFE 10 m). Bunu blok ızgarası şekliyle DEĞİŞTİR. 1 blok = 1 m. Oyuncunun yerel ekseninde (ileri = bakış yönü, rotation.y'den; sağ = ileriye dik), oyuncu konumu orijin:
- ÖN: genişlik 4 blok (yanal -2..+2 m), derinlik 3 blok (ileri 0..+3 m).
- ARKA: genişlik 2 blok (yanal -1..+1 m), derinlik 3 blok (geri 0..-3 m).
- YANLAR: her iki yanda 2'şer blok (yanal ±(0..2) m), oyuncunun hizasında (ileri-geri 1 blok bant: -0.5..+0.5 m).
Bir yaratık bu dikdörtgenlerden birinin içindeyse gorus_icinde=true. Sabitler adlandırılsın (GORUS_ON_GENISLIK=4, GORUS_ON_DERINLIK=3, GORUS_ARKA_GENISLIK=2, GORUS_ARKA_DERINLIK=3, GORUS_YAN_BLOK=2, GORUS_BLOK_M=1.0). Saf fonksiyon: `gorus_bolgesinde(oyuncu_pos: Vector3, oyuncu_yaw: float, nokta: Vector3) -> bool` (yalnız XZ). gorus_aci (derece) hesabı kalsın (log/düşünce için). Ekrandaki görünürlük (_gorus_uygula, GORUS_ACI/GORUS_MESAFE) DEĞİŞMEZ; yalnız AI'ın kullandığı gorus_icinde.
Testler (yeni suite "f226"): (a) önde (yanal 1.9, ileri 2.9) içinde; (b) önde ileri 3.1 dışında; (c) önde yanal 2.1 dışında; (d) arkada (yanal 0.9, geri 2.9) içinde; (e) arkada yanal 1.1 dışında; (f) sağ yan 1.9 m içinde, 2.1 dışında; sol aynı; (g) oyuncu 90° dönünce bölgeler döner; (h) F2.24 vakaları yeni şekle göre güncel (beklenti gevşetilmeden: senaryolardaki konumları yeni şekle göre ayarla). Mevcut testleri silme.
Kurallar: CRLF koru. Silme yok (koni sabitleri _gorus_uygula için kalır). Variant'a `:=` yok. Yeni fonksiyona "# Uyarlandı: YOK — glue: ..." notu. Godot çalıştırma, commit yapma. DURUM.md'ye F2.26 satırı 🟡 + Günlük tek satır. Rapor en çok 5 satır.
