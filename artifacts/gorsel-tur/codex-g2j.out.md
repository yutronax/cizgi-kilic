G2 RED test zayıflıkları giderildi.

- Görsel bayrakları saf `_gorsel_bayraklari_oku()` fonksiyonuna alındı; `--duz-gorsel` ve `--cizgisiz` gerçek argüman dizileriyle sınanıyor.
- Düz görünümde GLB yaratık, zemin ve direklerin cel olmadığı doğrulanıyor.
- Outline shader yolu, `extra_cull_margin >= 1000` ve gölge kapalı durumu sınanıyor.
- Direğin engel kalkınca aynı `ShaderMaterial` ile alfa `1.0` değerine dönmesi için regresyon vakası eklendi.
- G2 vaka sayısı 10 → 11 güncellendi.
- [DURUM.md](C:/Users/kuyus/OneDrive/Belgeler/Masaüstü/fortnite/DURUM.md) panosu ve günlüğü güncellendi.
- [main.gd](C:/Users/kuyus/OneDrive/Belgeler/Masaüstü/fortnite/godot/main.gd) ve [calistir.gd](C:/Users/kuyus/OneDrive/Belgeler/Masaüstü/fortnite/godot/tests/calistir.gd) CRLF kaldı; çıplak LF yok.

Godot çalıştırılmadı, testler gevşetilmedi, commit atılmadı.