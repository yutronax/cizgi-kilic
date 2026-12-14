Görev B ve C uygulandı. Kamera mantığına ve testlere dokunulmadı.

Değişen dosyalar:

- [main.gd](<C:/Users/kuyus/OneDrive/Belgeler/Masaüstü/fortnite/godot/main.gd:700>)
- [LISANSLAR.md](<C:/Users/kuyus/OneDrive/Belgeler/Masaüstü/fortnite/godot/LISANSLAR.md>)
- [code_diff.md](<C:/Users/kuyus/OneDrive/Belgeler/Masaüstü/fortnite/artifacts/oyun-tasarim-iyilestirme/code_diff.md>)

Uyarlamalar:

- `saltmire-juice/juice.gd::hitstop` → `Engine.time_scale` yerine yalnız yerel oyuncu animasyonunu durduran sayaç: normal `0.05 sn`, kombo `0.10 sn`.
- `saltmire-juice/juice.gd::shake` → biriken/clamp edilen trauma ve karesel sönüm.
- `godot-whumpkit-lite/whumpkit_shake_3d.gd` → FastNoiseLite tabanlı yerel Camera3D konum ve dönüş sarsıntısı; uygulanan ofset sonraki karede geri alınıyor.
- İlgili fonksiyonlara zorunlu MIT kaynak yorumları, lisans dosyasına telif/lisans kayıtları eklendi.
- 2D→3D ve global→yerel hit-stop dönüşümleri `code_diff.md` içinde belgelendi.

Kapanışta ENet peer kapatılıyor, tweenler öldürülüyor, `ImmediateMesh` yüzeyleri ve çalışma zamanı referansları temizleniyor. Parent-owned FX/trail düğümlerinin `_exit_tree` içinde ikinci kez `free()` edilmesi engellendi.

Godot çalıştırması sandbox tarafından `Erişim engellendi` ile reddedildi. Bu nedenle 56 test ve host/istemci `--quit-after` sızıntı doğrulaması bu turda çalıştırılamadı; sonraki adım gerçek ortamda `verify` koşusu.