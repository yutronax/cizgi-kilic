Düzeltme tamamlandı: [godot/main.gd:462](C:\Users\kuyus\OneDrive\Belgeler\Masaüstü\fortnite\godot\main.gd:462).

- Sorunlu yazım eski `main.gd:502` satırındaki `mesh_dugumu.material_override = cel` idi.
- Genel override yalnız kaynak renk/doku okumak için tutuluyor, ardından örnek düğümde temizleniyor.
- Cel malzemeler artık yalnız `set_surface_override_material()` ile örnek yüzeylerine atanıyor.
- Paylaşılan Mesh/Material üzerinde `surface_set_material`, özellik değişikliği veya shader değişikliği yok.
- CRLF korundu.
- Test ve `DURUM.md`, “yalnız `godot/main.gd`” kapsamı nedeniyle değiştirilmedi.
- Godot çalıştırılmadı, commit yapılmadı.