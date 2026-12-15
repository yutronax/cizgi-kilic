Proje: Çizgi Kılıç. G2 — ChatGPT web incelemesi RED (ikinci), geçerli bulgular. Görsel sonuç (cel + silüet çizgi) DOĞRU; davranışını bozma.
WEB_TARAMA: artifacts/gorsel-tur/tarama-g2-celshader.md

DÜZELT:
1. `--duz-gorsel` TAM eski görünüm olsun: `_boya` düz modda eski kodu kullansın (StandardMaterial3D, albedo_color=renk, IŞIKLI — unshaded DEĞİL; eski satırlar: `var m := StandardMaterial3D.new(); m.albedo_color = renk; c.material_override = m`). Eski palet ayrı sabitte (`RENKLER_ESKI`) dursun, `--duz-gorsel`'de o kullanılsın (bir yardımcı `_oyuncu_renkleri()`); güneş/ortam zaten bayrağa bağlı.
2. Çok yüzeyli GLB: `_asset_cel_uygula` her yüzey için o yüzeyin malzemesinden renk/doku alıp `set_surface_override_material(i, cel)` kullansın (material_override varsa onu tek malzeme olarak koru). Zemin/Direk özel renkleri aynı kalsın.
3. Vertex color: kaynak malzeme `vertex_color_use_as_albedo` ise ya da mesh vertex rengi taşıyorsa cel shader'da vertex rengini albedo ile çarpan bir `use_vertex_color` uniform'u (varsayılan false) aç.
4. Testler: zemin/direk testi GERÇEK `res://assets/arena.glb` üzerinden `_asset_ornekle` ile; düz görünüm testi `_boya` sonrası StandardMaterial3D `shading_mode != UNSHADED` ve albedo == RENKLER_ESKI[i] doğrulasın; çok yüzeyli mesh testi (iki yüzeyli ArrayMesh, farklı renkler → iki ayrı cel yüzey malzemesi, renkleri korunmuş).
Kurallar: yalnız `godot/main.gd`, `godot/shaders/**`, `godot/tests/calistir.gd`. CRLF KORU (main.gd, calistir.gd). Silme yok; `var x := <tipsiz>` yok; Godot çalıştırma; commit yok. Kısa rapor.
