Proje: Çizgi Kılıç (Godot 4.8, GDScript, host-otoriteli). Önce DURUM.md oku.
WEB_TARAMA: artifacts/yaratik-dovus/tarama-harita.md

Görev F2.22: Yaratık görünümü + can görünürlüğü (kullanıcı: "canının azaldığı/yenilendiği anlaşılmıyor; karakter tasarımıma benzesin"). Tarama B bölümünü oku.
Yap:
1. Yaratık görseli oyuncu modeli (oyuncu.glb, _oyuncu_ekle/_boya yolu) ile oluşturulsun; tip başına farklı renk ve hafif ölçek farkı (kup tipi daha iri, piramit tipi daha ince). Aynı cel + mürekkep stili. GLB yoksa mevcut fallback korunur. Oyuncu eklem/animasyon koduna bağımlılık kırılmasın (yaratık için ayrı örnek, oyuncu kontrol kodu çalışmaz).
2. Can senkronu: durum() paketine yaratık can oranı (0..1) eklensin (host otoriteli; istemci yalnız gösterir). Eski çağrılar/testler güncellensin.
3. Can → görünüm: cel malzemeye parlaklık/doygunluk parametresi (örnek başına). Can oranı düştükçe parlaklık ve doygunluk azalır (can 1 → tam renk, can 0.2 → belirgin soluk/koyu). Yumuşak geçiş (~0.2 sn).
4. Yenilenme: yaratık geri çekilirken (hayatta_kal/mesafe_koru planı) host canı yavaşça yeniler (YARATIK_YENILENME_HIZI = DUSMAN_CAN'ın %8'i/sn, en çok DUSMAN_CAN). Yenilenirken kontrast/parlaklık kısa bir parıltıyla artar (görsel ipucu), sonra yeni can oranına oturur.
5. Testler (yeni suite "f222"): (a) durum paketi can oranı taşır; (b) istemci can oranını malzeme parametresine uygular; (c) can düşünce parlaklık düşer, yükselince artar; (d) yenilenme yalnız geri çekilmede ve yalnız host'ta, DUSMAN_CAN'ı aşmaz; (e) yaratık düğümü oyuncu modelinden oluşur (GLB varsa), oyuncu kontrol kodu yaratığa bağlanmaz. Mevcut testleri silme/gevşetme.
Kurallar: CRLF koru (main.gd, calistir.gd). Silme yok. `:=` tipi çıkarılamayana yok. Yeni fonksiyona "# Uyarlandı: YOK — glue: ..." notu. Godot çalıştırma, commit yapma. DURUM.md F2.22 🟡 + Günlük bir satır. Rapor en çok 5 satır.
