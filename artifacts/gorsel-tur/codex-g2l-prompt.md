Proje: Çizgi Kılıç (Godot 4.8). Önce DURUM.md oku.
WEB_TARAMA: artifacts/gorsel-tur/tarama-g2-celshader.md

Görev: G2 testi g2 vaka 7 motor hatası veriyor (test kendisi geçiyor ama motor hatası test başarısız sayılıyor).
Komut: godot --headless --quit-after 300 --path godot -s res://tests/calistir.gd -- --test-suite=g2 --test-case=7
Çıktı: `ERROR: Parameter "material" is null.` ve `1 ObjectDB instance was leaked at exit`.
Muhtemel neden: yüzey sayısı/override okunurken null malzeme bir Godot API'sine (ör. set_surface_override_material, duplicate, get_shader_parameter) veriliyor; ya da test sonunda oluşturulan düğüm/malzeme serbest bırakılmıyor.
Yap: null malzemeyi kodda güvenle atla (veri yoksa cel malzemeyi renkten kur), testte oluşturulan düğümleri queue_free/free et. Test beklentisini GEVŞETME.
Kurallar: yalnız godot/main.gd ve godot/tests/calistir.gd; silme yok; CRLF koru; `:=` ile tipsiz ifade yok; Godot çalıştırma yok; commit yok. Sonunda neyi değiştirdiğini kısa yaz.
