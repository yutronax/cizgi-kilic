Proje: Çizgi Kılıç (Godot 4.8). Önce DURUM.md oku.
WEB_TARAMA: artifacts/gorsel-tur/tarama-g2-nullmat.md

Son değişiklik (mesh duplicate) g2 vaka 6'yı bozdu: `FAIL g2_vaka_6: G2_AC8_HIZLI_YARATIK_TURUNCU_CEL: fallback PrismMesh icin cel malzeme atanmadi`. Komut: godot --headless --quit-after 300 --path godot -s res://tests/calistir.gd -- --test-suite=g2 --test-case=6
Yap: Mesh kopyalamayı yalnız ArrayMesh (GLB'den gelen) için yap; PrimitiveMesh (PrismMesh/BoxMesh/CapsuleMesh) eski yolda kalsın. Ya da vaka 6'nın baktığı atama yolunu (material_override veya yüzey override) kopyalanan mesh sonrası da koru. Test beklentisini GEVŞETME.
Kurallar: silme yok; CRLF koru; tipsiz `:=` yok; Godot çalıştırma yok; commit yok. Kısa rapor.
