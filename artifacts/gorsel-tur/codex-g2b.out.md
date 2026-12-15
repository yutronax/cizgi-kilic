G2 düzeltme turu tamamlandı.

- `INV_PROJECTION_MATRIX`, `linear_depth()` fonksiyonuna `mat4` parametresiyle geçirildi.
- Depth ve normal texture uniform’ları korundu.
- Ağaç dışındaki direklerde yerel `position` kullanılarak `is_inside_tree()` hatası giderildi.
- Düz görünüm testi `is_instance_valid()` ile “outline yok” davranışını doğruluyor.
- Diğer shader dosyalarında aynı hatalı kalıp bulunmadı.
- Satır sonları korundu.
- Godot çalıştırılmadı, commit yapılmadı.
- Kullanıcının dosya sınırı nedeniyle `DURUM.md` güncellenmedi.