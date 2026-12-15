Proje: Çizgi Kılıç. G2 son düzeltme (görsel artık doğru; yalnız hata).
WEB_TARAMA: artifacts/gorsel-tur/tarama-g2-celshader.md

Claude test koşusu: PASS 243 / FAIL 1 (`g2_vaka_6: secilen vaka calistirilmadi`) ve:
```
SCRIPT ERROR: Invalid call. Nonexistent function 'surface_get_format' in base 'BoxMesh'.
   at: _asset_cel_uygula (res://main.gd:466)  [çağıran: _asset_cel_uygula main.gd:487]
SCRIPT ERROR: Cannot call method 'get_shader_parameter' on a null value.
   at: _g2_testleri (res://tests/calistir.gd:1673)
```
1) `surface_get_format` yalnız ArrayMesh'te var; PrimitiveMesh (BoxMesh/PrismMesh/SphereMesh) için çağırma (`mesh is ArrayMesh` kontrolü) — vertex_color tespiti PrimitiveMesh'te atlanır. Bu, fallback yaratıklarda (BoxMesh) cel uygulamasını yarıda kesiyor olabilir; kesmesin.
2) Teşhis için eklenen `CEL_MALZEME` logu kalabilir ama yalnız `OS.is_debug_build()` ya da `--gorsel-log` bayrağıyla yazsın (normal oyunda spam olmasın).
3) calistir.gd:1673: null malzeme — 1. madde düzelince düzelebilir; yine de test null'da açık mesajla FAIL versin (çökmesin), beklentiyi gevşetme.
Yalnız `godot/main.gd`, `godot/tests/calistir.gd`. Silme yok; satır sonları aynı; `var x := <tipsiz>` yok; Godot çalıştırma; commit yok. Kısa rapor.
