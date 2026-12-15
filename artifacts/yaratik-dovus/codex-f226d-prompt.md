Proje: Çizgi Kılıç (Godot 4.8, GDScript).
WEB_TARAMA: artifacts/yaratik-dovus/tarama-harita.md

F2.26 gösterge, inceleme düzeltmesi. Şekil DOĞRU (kullanıcı onaylı şema: yan bantlar oyuncu hizasında tek sıra, Z -0.5..+0.5); şekle dokunma.
1. tests/calistir.gd ~3033 F226_GOSTERGE_BLOK_SINIRLARI: oluşturulan oyuncu düğümünü test sonunda free() et (sızıntı yok).
2. Aynı testte yan bantların Z kapsamını (-0.5..+0.5) ve yanal kapsamını (±2 m) da doğrula.
Gevşetme yok. CRLF koru. Variant'a `:=` yok. Rapor 2 satır.
