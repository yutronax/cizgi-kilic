Proje: Çizgi Kılıç. G2 görsel düzeltme turu. Testler 240/0 geçiyor; sorun GÖRSEL (Claude gerçek oyun karesi karşılaştırdı).
WEB_TARAMA: artifacts/gorsel-tur/tarama-g2-celshader.md

Kareler: eski `artifacts/gorsel-tur/kanit/g2_duz.png` (--duz-gorsel), yeni `artifacts/gorsel-tur/kanit/g2_yeni.png`.
Dış çizgi doğru çalışıyor (yaratık/oyuncu/arena kenarı/direk). DÜZELTİLECEKLER:
1. ÇOK KARANLIK: zemin lacivert-siyaha, direkler neredeyse siyaha döndü. Hedef "soluk/pastel, kağıt-mürekkep havası", kasvetli değil. Zemin ve direk renkleri eski görünümdeki (g2_duz.png: zemin gri-mor ~#5f5566, direk ~#6e6266) ton/parlaklığa yakın olsun; cel en koyu bant ~%55 parlaklıktan aşağı inmesin (shader'da gölge tabanı/ambient katkısı), WorldEnvironment ambient enerjisini ve güneş enerjisini buna göre ayarla.
2. RENK KAYBI: hızlı yaratık (turuncu prizma, tip 1) yeni karede SİYAH. `_asset_cel_uygula` glb yüzey malzemesinden albedo'yu alamıyor olabilir (material_override yoksa `get_active_material(surface)` / `mesh.surface_get_material`, StandardMaterial3D.albedo_color; doku varsa albedo_texture'ı da shader'a geçir). Hiçbir renk bulunamazsa siyah değil, tipe göre bilinen renk (kırmızı/turuncu) kullan.
3. YAZI OKUNMUYOR: düşünce Label3D'si ("Yaklaş ×4") üstüne dış çizgi biniyor. Outline quad'ın render önceliğini düşür / Label3D'leri outline'dan sonra çiz (Label3D render_priority yüksek, outline quad render_priority düşük; ya da outline shader'ı transparent nesneleri ve no_depth_test etiketleri etkilemesin). HUD 2D, etkilenmiyor.
4. Oyuncu başı (küre) gölgesi fazla koyu — madde 1'deki gölge tabanı bunu da çözmeli.
TEST: ekle/güncelle — tip 1 yaratığın cel malzemesindeki renk siyah değil (turuncuya yakın); zemin/direk cel taban rengi parlaklığı ≥ 0.35; Label3D render_priority > outline quad render_priority. Mevcut testleri gevşetme.
Yalnız `godot/shaders/**`, `godot/main.gd`, `godot/tests/calistir.gd`. Silme yok; satır sonları aynı; `var x := <tipsiz>` yok (açık tip); Godot çalıştırma; commit yok. Kısa rapor: her madde için ne değişti.
