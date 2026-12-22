WEB_TARAMA: artifacts/yaratik-dovus/tarama-harita.md

# H0: Harita altyapısı (kullanıcı haritayı editörde elle kuracak)
1. **Terrain3D**: `godot/addons/terrain_3d/` yoksa kurulum adımlarını `artifacts/harita/KURULUM.md`'ye yaz (resmi kaynak: github.com/TokisanGames/Terrain3D releases, Godot 4.x uyumlu sürüm). Ağ erişimin yoksa indirmeyi deneme; Claude indirecek.
2. **Ev şablonu** `godot/sahneler/ev_sablon.tscn`: kök `Ev` (Node3D) altında `Govde` (duvar+zemin, StaticBody3D çarpışma), `Cati` (çatı+üst kat görselleri), `Ic` (Area3D, iç alan kutusu). Basit kutu/görsel yer tutucularla; kullanıcı kendi modelini Govde/Cati altına koyacak.
3. **Çatı kaybolması** `godot/harita/cati_soldur.gd` (Ev köküne bağlı): yerel oyuncu `Ic` alanına girince `Cati` altındaki tüm MeshInstance3D'ler 0,3 sn'de saydamlaşır (alpha → 0, sonra görünmez), çıkınca geri gelir. Yalnız yerel oyuncunun ekranında (ağ senkronu yok). Cel/mürekkep malzemesiyle uyumlu (transparency ayarı).
4. **Test sahnesi** `godot/sahneler/harita_deneme.tscn`: Terrain3D yoksa düz zemin + 2 ev şablonu; oyuncu ve yaratık doğma noktaları. Mevcut arena çalışmaya devam etsin (ana sahneyi değiştirme; deneme sahnesi ayrı).
5. Testler (godot/tests/calistir.gd): ev şablonu yüklenir; oyuncu `Ic`'e girince 0,3 sn sonra Cati alpha≈0; çıkınca ≈1.
6. `artifacts/harita/KULLANIM.md`: kullanıcının editörde ev ekleme ve arazi boyama adımları (kısa, maddeli, Türkçe).
Godot'u koşamıyorsan raporla. Kısa rapor.
