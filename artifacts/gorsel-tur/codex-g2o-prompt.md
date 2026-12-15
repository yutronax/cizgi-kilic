Proje: Çizgi Kılıç (Godot 4.8). Önce DURUM.md oku.
WEB_TARAMA: artifacts/gorsel-tur/tarama-g2-celshader.md

g2 vaka 7 motor hatası (`Parameter "material" is null` at material_get_instance_shader_parameters) için KESİN yeniden üretim (Claude ölçtü):
- `var s: PackedScene = load("res://assets/arena.glb"); var a = m._asset_ornekle(s, "Arena"); root.add_child(a); root.remove_child(a); a.free()` -> HATA (free anında).
- Aynısı ama load() satır içi (PackedScene değişkende tutulmuyor) -> hata yok.
- Sade `s.instantiate()` + free (cel yok) -> hata yok.
Sonuç: main.gd `_asset_ornekle` / `_asset_cel_uygula` paylaşılan kaynakları (PackedScene içindeki Mesh veya onun yüzey Material'ı) yerinde değiştiriyor ya da serbest bırakıyor (ör. mesh.surface_set_material, kaynak malzemenin shader'ını/RID'ini değiştirme, free/unreference). Kaynak sahne hayattayken örnek free edilince geçersiz malzeme sorgulanıyor.
Yap: Cel uygulaması yalnız örnek düzeyinde olsun: MeshInstance3D.set_surface_override_material ile; paylaşılan Mesh/Material'a ASLA yazma (gerekirse önce duplicate()). Test beklentisi/testi değiştirme gerekmez.
Kurallar: yalnız godot/main.gd (gerekirse calistir.gd); silme yok; CRLF koru; tipsiz `:=` yok; Godot çalıştırma yok; commit yok. Hangi satırda paylaşılan kaynağa yazıldığını raporla.
