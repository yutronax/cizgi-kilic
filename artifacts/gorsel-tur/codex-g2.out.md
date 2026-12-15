G2 uygulandı. Godot çalıştırılmadı, commit yapılmadı.

- Shaderlar: `cel-shader-base.gdshader`, include zinciri ve `post_process_outline.gdshader` kaynak/lisans başlıklarıyla uyarlandı. İki MIT metni [LICENSES.md](C:/Users/kuyus/OneDrive/Belgeler/Masaüstü/fortnite/godot/shaders/LICENSES.md) içine eklendi.
- [main.gd](C:/Users/kuyus/OneDrive/Belgeler/Masaüstü/fortnite/godot/main.gd): `_cel_malzeme`, `_asset_cel_uygula`, `_soluklastir`, `_outline_ekle` eklendi; `_boya`, `_asset_ornekle`, `_direk_saydamligi` ve ortam ışıkları güncellendi. `_duz_malzeme` değişmedi.
- Direk saydamlığı: shader materyali korunuyor; `alpha` uniform’u ve `ALPHA_HASH_SCALE` kullanılıyor. Saydamken çizgi kaybı kabul edildi.
- Palet eski→yeni:
  - `(0.3, 0.6, 1)` → `(0.43, 0.62, 0.82)`
  - `(1, 0.4, 0.3)` → `(0.82, 0.51, 0.45)`
  - `(0.4, 0.9, 0.4)` → `(0.54, 0.78, 0.54)`
  - `(0.9, 0.5, 1)` → `(0.76, 0.57, 0.80)`
- `--duz-gorsel`, cel ve outline’ı kapatarak eski görünümü etkinleştiriyor.
- [calistir.gd](C:/Users/kuyus/OneDrive/Belgeler/Masaüstü/fortnite/godot/tests/calistir.gd): 6 G2 regresyon vakası eklendi.
- `main.gd`: 2148 satır.
- [DURUM.md](C:/Users/kuyus/OneDrive/Belgeler/Masaüstü/fortnite/DURUM.md) görev panosu ve günlük güncellendi: “🟡 Codex yazdı, Claude doğrulayacak”.