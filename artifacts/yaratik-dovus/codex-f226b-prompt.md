Proje: Çizgi Kılıç (Godot 4.8, GDScript).
WEB_TARAMA: artifacts/yaratik-dovus/tarama-harita.md

F2.26 2. tur (kullanıcı kararı 2026-12-15: "ekrandakini de aynı yap"). Ekrandaki yerel görünürlük (_gorus_uygula, şu an GORUS_ACI 120° / GORUS_MESAFE 10 m koni) de 1. turda eklediğin `gorus_bolgesinde(oyuncu_pos, oyuncu_yaw, nokta)` blok şeklini kullansın (ön 4×3, arka 2×3, yanlar 2'şer blok, 1 blok = 1 m). Tek kaynak: aynı fonksiyon/sabitler, koni hesabı _gorus_uygula'da kalmasın. Yerel oyuncunun kendi konumu ve yaw'ı kullanılır; kendi karakteri ve takım arkadaşları her zaman görünür kalır (yalnız yaratıklar filtrelenir — mevcut davranış neyse onu koru, sadece şekli değiştir). GORUS_ACI/GORUS_MESAFE başka yerde kullanılmıyorsa sabitleri silme, "kullanılmıyor (F2.26)" notu düş.
Testler (f226'ya ekle): (a) _gorus_uygula önde 2.9 m'deki yaratığı görünür, 3.1 m'dekini gizli yapar; (b) arkada yanal 0.9 görünür, 1.1 gizli; (c) yan 1.9 görünür; (d) oyuncu/takım arkadaşı her zaman görünür. Mevcut görüş testlerini yeni şekle göre güncelle (gevşetme yok).
CRLF koru. Variant'a `:=` yok. Godot çalıştırma, commit yapma. Rapor en çok 4 satır.

Ayrıca 1. turdan kalan: FAIL f224_vaka_0: F224_ARKADAKI_YARATIK_GORUS_DISI: beklenen=[true, false] gercek=[false, false]. İlk değer "öndeki yaratık görüş içinde" olmalı; vakadaki öndeki yaratık konumu yeni şeklin (ön 3 m derinlik, ±2 m yanal) dışında kalıyor olabilir — konumu şeklin içine al, beklentiyi gevşetme.
