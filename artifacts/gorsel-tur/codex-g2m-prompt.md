Proje: Çizgi Kılıç (Godot 4.8). Önce DURUM.md oku.
WEB_TARAMA: artifacts/gorsel-tur/tarama-g2-celshader.md

Görev: g2 vaka 7 hâlâ motor hatası veriyor. Kesin yer: godot/tests/calistir.gd satır ~1712 `arena.free()`.
Hata: `ERROR: Parameter "material" is null. at: material_get_instance_shader_parameters (servers/rendering/dummy/storage/material_storage.cpp:264)` backtrace [0] _g2_testleri calistir.gd:1712.
Yani arena.glb örneği free edilirken bir GeometryInstance3D'nin instance shader parametreleri null malzemeyle sorgulanıyor (headless dummy renderer). Muhtemelen main.gd'deki cel uygulama bir MeshInstance3D'ye instance uniform / set_instance_shader_parameter ya da null material_override bırakıyor, veya test arena'yı sahne ağacına eklemeden free ediyor.
Yap: Kök nedeni bul. Tercih: instance shader parametresi kullanılmıyorsa set etme; null override bırakma; test arena'yı ağaca ekleyip queue_free + bir kare bekle ya da önce remove_child. Test beklentisini GEVŞETME, testi silme.
Kurallar: yalnız godot/main.gd ve godot/tests/calistir.gd; silme yok; CRLF koru; tipsiz `:=` yok; Godot çalıştırma yok; commit yok. Kısa rapor yaz.
