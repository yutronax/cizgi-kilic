WEB_TARAMA: chatgpt
TARIH: 2026-12-15 14:29

Muhtemel kök neden Godot #85817 (mesh kaynağı düğümden uzun yaşarken free sırasında geçersiz Material RID). Düzeltme: main.gd _asset_cel_uygula ~464 sonrası, yüzey işlemlerinden önce `mesh_dugumu.mesh = mesh_dugumu.mesh.duplicate() as Mesh` (null kontrolü). 501 set_surface_override_material korunur, 468 ve _cel_malzeme değişmez. Regresyon testi: PackedScene değişkende tutulurken örnek ekle/çıkar/free, motor hatası olmamalı.
