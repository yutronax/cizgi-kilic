Proje: Çizgi Kılıç (Godot 4.8). Önce DURUM.md oku.
WEB_TARAMA: artifacts/gorsel-tur/tarama-g2-celshader.md

g2 vaka 7 motor hatası sürüyor: `Parameter "material" is null` at material_get_instance_shader_parameters, arena free edilirken.
KANIT: Sade arena.glb (cel uygulanmadan) add_child/remove_child/free -> HATA YOK. Yani hata main.gd'deki cel uygulamasından (_asset_cel_uygula / _cel_malzeme / yüzey override) geliyor.
Olası neden: bir GeometryInstance3D'de geçersiz/boş RID'li malzeme kalıyor: ör. surface override dizisine null yazılması, mesh yüzey sayısından fazla index'e yazma, next_pass'e null, ya da ShaderMaterial shader'ı atanmadan (shader null) override edilmesi, ya da malzemenin free edilen bir kopyası.
Yap: main.gd cel uygulamasında her override'ın shader'ı yüklü, yüzey index'i < get_surface_override_material_count() ve null olmayan malzeme olduğundan emin ol; shader null ise cel uygulama, mevcut malzemeyi bırak. Test beklentisini GEVŞETME.
Kurallar: yalnız godot/main.gd ve godot/tests/calistir.gd; silme yok; CRLF koru; tipsiz `:=` yok; Godot çalıştırma yok; commit yok. Kısa rapor.
