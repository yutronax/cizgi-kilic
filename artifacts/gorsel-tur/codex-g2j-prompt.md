Proje: Çizgi Kılıç. G2 — ChatGPT web incelemesi RED (`artifacts/gorsel-tur/inceleme-*.md`), test zayıflıkları.
WEB_TARAMA: artifacts/gorsel-tur/tarama-g2-celshader.md

Yalnız `godot/tests/calistir.gd` (gerekirse bayrak ayrıştırmayı test edilebilir yapmak için `godot/main.gd`'de küçük bir saf fonksiyon):
1. [ORTA] `--duz-gorsel` gerçek argüman yolundan sınanmıyor (test `m.duz_gorsel = true` atıyor). Bayrak ayrıştırmayı bir fonksiyona al (ör. `_gorsel_bayraklari_oku(args: PackedStringArray)`) ve testi bu fonksiyon üzerinden yap; `--duz-gorsel` ve `--cizgisiz` için. Ayrıca düz görünümde GLB yaratık, zemin ve direk malzemelerinin cel OLMADIĞINI doğrula.
2. [ORTA] Outline testi: quad malzemesinin shader'ı `res://shaders/post_process_outline.gdshader`, `extra_cull_margin` büyük (≥ 1000), `cast_shadow == SHADOW_CASTING_SETTING_OFF` doğrulansın.
3. [ORTA] Direk saydamlığı: engel kalkınca (oyuncu direğin arkasında değilken birkaç adım) alfa yeniden 1.0'a dönüyor ve aynı ShaderMaterial korunuyor — regresyon vakası ekle.
`vaka_sayilari["g2"]` güncelle. Mevcut testleri gevşetme. Satır sonları: `godot/main.gd` ve `calistir.gd` CRLF — KORU. Silme yok; `var x := <tipsiz>` yok; Godot çalıştırma; commit yok. Kısa rapor.
