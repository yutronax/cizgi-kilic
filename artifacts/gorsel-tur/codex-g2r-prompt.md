Proje: Çizgi Kılıç (Godot 4.8). Önce DURUM.md oku.
WEB_TARAMA: artifacts/gorsel-tur/tarama-g2-nullmat.md

g2 vaka 6 hâlâ FAIL: test `govde.material_override` olarak ShaderMaterial bekliyor (kaynak bir material_override StandardMaterial3D olan PrismMesh). Kök neden: önceki turda (g2o) `_asset_cel_uygula` içinde material_override kaynağı temizlenip yalnız yüzey override'a geçildi. Ölçüm gösterdi ki o değişiklik null-material hatasını çözmemişti (asıl çözüm ArrayMesh kopyası). 
Yap: Kaynak material_override ise eski davranışa dön: cel malzemeyi `mesh_dugumu.material_override = cel` olarak ata (renk/dokuyu override'dan oku). Kaynak yüzey malzemesi ise set_surface_override_material yolu ve ArrayMesh kopyası aynen kalsın. Test değiştirme.
Kurallar: yalnız godot/main.gd; silme yok; CRLF koru; tipsiz `:=` yok; Godot çalıştırma yok; commit yok. Kısa rapor.
