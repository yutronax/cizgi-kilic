WEB_TARAMA: gemini
TARIH: 2026-12-15 13:21

- godot/main.gd:222 — sahne kurulumu — `kamera = Camera3D.new()` sonrasına EMBYRDEV/godot-toon-outline post-process MeshInstance3D (QuadMesh, flip_faces=true, extra_cull_margin=16384) kamera çocuğu olarak — risk: yarı saydam (alpha) meshler depth yazmaz, dış çizgi almaz.
- godot/main.gd:364 — _duz_malzeme() — DİKKAT: GorusKonisi (568), kılıç izi trail (1760), parçacık fx (1961) de bunu kullanıyor; bu VFX/UI unshaded kalmalı. Karakter/arena için AYRI bir cel malzeme fonksiyonu gerekir, _duz_malzeme davranışı korunmalı.
- godot/main.gd:554-559 — _boya — Govde/OmuzTop/UstKol için StandardMaterial3D yerine cel ShaderMaterial (soluk palet).
- godot/main.gd:293 — _asset_ornekle — glb instantiate sonrası alt ağaçtaki TÜM MeshInstance3D'lere özyinelemeli cel material_override (orijinal albedo rengi korunup soluklaştırılarak); fallback mesh (349) _duz_malzeme kullanıyor.
- godot/main.gd:215-221 — WorldEnvironment ambient_light_color/tonemap soluk palete; cel bantları DirectionalLight3D (gunes) ve ambient'e duyarlı, kontrast patlamasın.
- godot/main.gd:918-936 — _direk_saydamligi — `is StandardMaterial3D` ShaderMaterial'da false döner, else dalı cel malzemeyi siler. Koru: ShaderMaterial ise set_shader_parameter ile alfa; depth için alfa yalnız hedef_alfa < 0.99 iken (ya da ALPHA_HASH/dither) — aksi halde çizgi kaybolur.
- Zemin/direk ilk malzeme atama satırları (belirsiz, kesitte yok) — başlangıçta cel malzeme verilmeli.
- godot/tests/calistir.gd:468 — test viewport kamerası; pixel diff testleri varsa outline quad etkileyebilir (belirsiz).
