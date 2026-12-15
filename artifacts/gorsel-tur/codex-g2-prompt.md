Proje: Çizgi Kılıç (Godot 4.8, GDScript). Önce `DURUM.md` oku. Şartname: `artifacts/gorsel-tur/atdd.md` (AC-1..AC-7).
WEB_TARAMA: artifacts/gorsel-tur/tarama-g2-celshader.md

GÖREV G2 — görsel tur (kullanıcı seçimi: kademeli cel gölge + siyah dış çizgi + soluk palet).
Referans kaynaklar (diskte, git dışı; OKU ve UYARLA, sıfırdan yazma):
- `artifacts/gorsel-tur/referans/repolar/godot4-cel-shader/demo/shaders/cel-shader-base.gdshader` (+ include ettiği dosyalar) — MIT, Rafael de Lima Bordoni.
- `artifacts/gorsel-tur/referans/repolar/godot-toon-outline/post_process_outline.gdshader` — MIT, Hannah Crawford.

YAP (web taramasındaki yerlere göre):
1. `godot/shaders/` altına gereken shader dosyalarını kopyala/uyarla (include zinciri dahil, Godot 4.8'de derlenecek şekilde). Her dosyanın başına `// Uyarlandı: <repo>/<yol> (MIT, <telif>)`. `godot/shaders/LICENSES.md` ile iki MIT metnini koy.
2. Yeni `_cel_malzeme(renk: Color) -> ShaderMaterial` (main.gd). `_duz_malzeme` DEĞİŞMEZ (VFX/UI unshaded kalır — AC-3).
3. Cel uygula: `_boya` (oyuncu Govde/OmuzTop/UstKol), `_asset_ornekle` (glb alt ağacındaki tüm MeshInstance3D: orijinal albedo/yüzey rengini al, soluklaştır, cel'e ver), zemin ve direklerin İLK malzemesi (yerini grep ile bul).
4. `_direk_saydamligi`: ShaderMaterial'ı silmesin; alfa uniform'u ile saydamlaştırsın. Depth/çizgi için: hedef alfa ~1 iken opak; saydamken alpha (çizgi kaybı kabul) ya da ALPHA_HASH — hangisini seçtiğini rapora yaz.
5. Dış çizgi: kamera oluşturulduktan sonra (main.gd ~222) QuadMesh MeshInstance3D (flip_faces, extra_cull_margin büyük, cast_shadow off) + outline shader; çizgi rengi koyu mürekkep (#1a1612 civarı), kalınlık parametresi sabit olarak main.gd'de.
6. Soluk palet: RENKLER'i doygunluğu ~%35 azaltılmış ama ayırt edilebilir tonlara çek (eski değerleri yorumda bırak); WorldEnvironment ambient ve güneş rengini cel bantlarına uygun dengele.
7. `--duz-gorsel` komut satırı bayrağı: verilirse eski görünüm (cel ve çizgi kapalı) — karşılaştırma ve sorun anında geri dönüş için.

TESTLER (`godot/tests/calistir.gd`, `_g2_testleri` + `vaka_sayilari["g2"]`): `_cel_malzeme` ShaderMaterial ve doğru shader; oyuncu parçaları ve fallback dışı glb mesh'leri cel; `_duz_malzeme` hâlâ StandardMaterial3D unshaded (VFX korunuyor); direk saydamlaştırma ShaderMaterial ile alfa düşürüyor ve malzemeyi silmiyor; kamerada outline quad var; `--duz-gorsel` ile cel/çizgi yok. Mevcut testleri silme/gevşetme; görsel değişiklik yüzünden kırılan beklenti olursa `# G2:` yorumuyla güncelle.

KURALLAR: Değiştirebileceğin: `godot/main.gd`, `godot/shaders/*` (yeni), `godot/tests/calistir.gd`, `DURUM.md`. Silme yok; `main.gd` ≥ 2086; satır sonlarını değiştirme; `var x := <tipsiz değer>` KULLANMA; yeni fonksiyona `# Uyarlandı: <kaynak>` ya da `# Uyarlandı: YOK — glue: <neden>`. Godot'yu ÇALIŞTIRMA. Commit YAPMA. DURUM.md: G2 satırı "🟡 Codex yazdı, Claude doğrulayacak"; Günlük'e Codex.
Kısa rapor: kopyalanan/uyarlanan dosyalar, değişen fonksiyonlar, direk saydamlık seçimi, palet eski→yeni, eklenen testler.
