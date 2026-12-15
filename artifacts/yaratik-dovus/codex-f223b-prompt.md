Proje: Çizgi Kılıç (Godot 4.8, GDScript).
WEB_TARAMA: artifacts/yaratik-dovus/tarama-harita.md

F2.23 2. tur. Senin değişikliğinden sonra:
FAIL dalga_vaka_2: DALGA_ANAHTAR_YOKSA_OYUN_DEVAM: beklenen=[true, true] gercek=[false, true] (PASS 298 / FAIL 1)
Önce kök nedeni bul (kodu oku, akışı izle): bu vaka neyi ölçüyor (ilk değer neyi doğruluyor) ve F2.23 (darbe anında silmenin kaldırılması / bekleme) bunu nasıl değiştirdi? Vaka yaratıkların temasla yok olmasına dayanıyorsa vakanın AMACINI (anahtar yokken oyun/dalga akışı devam eder) koruyarak yeni davranışa uygun kur (ör. yaratığı can 0 ile öldür). Oyun hatasıysa (dalga hiç bitemiyor gibi) main.gd'de en küçük düzeltme. Gevşetme yok.
Rapor ilk satır "KÖK NEDEN: test|oyun — <tek cümle>", en çok 3 madde. CRLF koru. Commit yapma.
