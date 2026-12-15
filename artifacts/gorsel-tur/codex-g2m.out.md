Kök neden test yaşam döngüsüydü: cel yüzey malzemeleri atanmış `arena.glb`, sahne ağacına eklenmeden doğrudan `free()` ediliyordu. Dummy renderer teardown sırasında null ana malzemeyi sorguluyordu.

Düzeltme:

- Arena `root` altına eklendi.
- Doğrulama sonrası `remove_child()` çağrıldı.
- Ardından `free()` edildi.
- Test beklentileri değiştirilmedi.
- `main.gd` içinde instance shader parametresi veya null override ataması bulunmadı; değişiklik gerekmedi.
- CRLF korundu, `DURUM.md` güncellendi.
- Godot çalıştırılmadı, commit yapılmadı.