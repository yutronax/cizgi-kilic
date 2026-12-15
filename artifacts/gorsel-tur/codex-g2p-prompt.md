Proje: Çizgi Kılıç (Godot 4.8). Önce DURUM.md oku.
WEB_TARAMA: artifacts/gorsel-tur/tarama-g2-nullmat.md

Görev (tarama dosyasındaki öneri): main.gd `_asset_cel_uygula` içinde MeshInstance3D alındıktan hemen sonra, yüzey işlemlerinden ÖNCE mesh'i örneğe özel yap: `if mesh_dugumu.mesh != null: mesh_dugumu.mesh = mesh_dugumu.mesh.duplicate() as Mesh`. Notu: `# Uyarlandı: YOK — glue: Godot #85817 geçici çözümü, paylaşılan mesh RID ömrü`.
Ayrıca calistir.gd G2 testlerine regresyon vakası ekle: PackedScene değişkende tutulurken `_asset_ornekle` örneği ağaca ekle/çıkar/free; vaka sayısını (`vaka_sayilari["g2"]`) güncelle. Motor hatası olursa koşucu zaten FAIL sayar.
Kurallar: silme yok; CRLF koru; tipsiz `:=` yok; Godot çalıştırma yok; commit yok. Kısa rapor.
