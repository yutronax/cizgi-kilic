Proje: Çizgi Kılıç. G2 düzeltme turu.
WEB_TARAMA: artifacts/gorsel-tur/tarama-g2-celshader.md

Claude test koşusu: PASS 187 / FAIL 53. Kök neden tek (51 kez):
```
SHADER ERROR: Unknown identifier in expression: 'INV_PROJECTION_MATRIX'.
 12 | float linear_depth(vec2 uv) {
 13 |  float depth = texture(DEPTH_TEXTURE, uv).r;
E14->  vec4 view = INV_PROJECTION_MATRIX * vec4(uv * 2.0 - 1.0, depth, 1.0);
 GDScript backtrace: [0] _outline_ekle (res://main.gd:426)
```
Godot 4'te `INV_PROJECTION_MATRIX` (ve `DEPTH_TEXTURE` gibi built-in'ler) yardımcı fonksiyonlarda değil yalnız `fragment()`/`vertex()` içinde erişilir. Düzelt: matrisi parametre olarak geçir (`float linear_depth(vec2 uv, mat4 inv_proj)`, çağrıda `INV_PROJECTION_MATRIX`), gerekirse depth/normal texture'ları `uniform sampler2D ... : hint_depth_texture` / `hint_normal_roughness_texture` ile tanımla. Godot 4.8 shader dili kurallarına uy; diğer shader dosyalarında (`godot/shaders/**`) aynı kalıp varsa onları da düzelt.
Ayrıca 2 kez: `ERROR: Condition "!is_inside_tree()" is true. Returning: Transform3D()` — muhtemelen `_outline_ekle` ya da `_asset_cel_uygula` ağaca eklenmeden `global_transform`/`global_position` okuyor; ağaca eklendikten sonra yap ya da yerel transform kullan.
Ayrıca: `FAIL g2_vaka_5: G2_AC7_DUZ_GORSEL_CEL_VE_OUTLINE_KAPALI: beklenen=[true, <null>] gercek=[true, <Object#null>]` — testte serbest bırakılmış nesne null ile karşılaştırılıyor; `is_instance_valid` ile kontrol et (beklentiyi gevşetme: "outline yok" anlamı korunsun).
Yalnız `godot/shaders/**`, `godot/main.gd`, `godot/tests/calistir.gd`. Silme yok; satır sonları aynı; `var x := <tipsiz>` yok; Godot çalıştırma; commit yok. Kısa rapor.
