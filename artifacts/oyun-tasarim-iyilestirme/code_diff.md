# Code Diff — düzeltme turu 2

## Değiştirilen dosya

- `godot/tests/calistir.gd`

## Uygulanan düzeltmeler

- `main.gd` test örneği RPC çağrılarından önce test modunda `SceneTree` köküne ekleniyor; gerçek authority reddi ve log beklentileri korunuyor.
- Görsel RPC dönüşü `durum` ve `log` anahtarlarıyla açık sözleşme kontrolünden geçiriliyor.
- 56 assertion vakası ayrı Godot child süreçlerinde çalıştırılıyor. Parent; nonzero çıkış, eksik özet, child FAIL, `SCRIPT ERROR`, `Parse Error` veya `ERROR:` çıktısını FAIL sayıyor ve kalan vakalara devam ediyor.
- Parent sonunda tek `PASS n / FAIL m` özeti basıyor ve hata varsa `quit(1)` çağırıyor.
- Testte oluşturulan main/node ağacı test sonunda `free()` ile temizleniyor.

## Yerel hit-stop, 3D trauma sarsıntısı ve kapanış temizliği

- `saltmire-juice::hitstop` içindeki global `Engine.time_scale` dondurması, yalnız yerel oyuncunun görsel animasyon delta'sını sayaç süresince `0` yapan yerel uyarlamaya çevrildi. Normal `0.05 sn`, kombo `0.10 sn`; kamera, HUD ve ağ işlemeye devam eder.
- `saltmire-juice` trauma birikimi/clamp ve karesel azalma modeli ile `godot-whumpkit-lite` gürültü örneklemesi uyarlandı. Kaynaktaki 2D ekran offset/roll, yerel `Camera3D` basis konum offseti ve pitch/yaw/roll dönüşüne çevrildi; kamera sarsıntısı RPC ile çoğaltılmaz.
- Kapanışta ENet peer bırakılıyor; tweenler durduruluyor, `ImmediateMesh` yüzeyleri ve aktif/havuz trail-FX runtime referansları temizleniyor. Trail/FX `MeshInstance3D` düğümlerinin tamamı `main` child'ı olduğundan `_exit_tree` içinde ayrıca `free()` edilmiyor; parent sahiplik ağacı bunları tek kez yok ediyor.

## Doğrulama

- Statik vaka sayımı: kamera 15, efekt 10, varlık 4, main 27; toplam 56.
- Godot executable bulundu ancak bu sandbox içinde çalıştırma `Erişim engellendi` ile reddedildi. Dinamik koşum kullanıcı ortamında yapılmalı.

## Sahne çıkışında 3B düğüm sızıntısı

Bu tur `godot/main.gd` içinde beş fallback şablonunun sahne ağacı dışında bıraktığı 13 `Node3D` ve 5 `MeshInstance3D` düğümünün sahipliğini düzeltiyor. Başlangıçtaki kapsül, iki kutu, prizma ve silindir şablonları aynı `_paketle` yolunu kullanır.

| Kaynak | Uygulama | Test karşılığı |
|---|---|---|
| `PackedScene.pack()` ile oluşturulan fallback şablonları | `_paketle` paketleme biter bitmez kaynak kökü `free()` ile siler. Paketlenen mesh ve materyaller `PackedScene` tarafından tutulur. | `main_cikisinda_kalan_3b_dugum_yok`, gerçek ana sahne kapandıktan sonra sahne ağacı dışındaki düğüm sayılarını başlangıç ölçümüyle karşılaştırır. |
| Geçici GLB doğrulama ve örnekleme düğümleri | `_sahne_gecerli` geçici doğrulama örneğini siler. `_asset_ornekle` `Node3D` kökünü çağırana devreder ve uyumsuz kökü fallback oluşturmadan önce siler. | Aynı test normal başlangıç ve kapanışı çalıştırır. Uyumsuz GLB kökü ayrıca tetiklenmez. |
| `saltmire-juice/addons/saltmire_juice/juice.gd` ve `damage_number.gd` (MIT) | Efekt havuzu `main` altındaki düğümleri gizleyerek yeniden kullanır. Ölüm parçası tween'i hedef düğüme bağlanır. Geri dönüşüm ve kapanışta kayıtlı tween'ler durdurulur. | Aynı test dolu havuzlar ve iki hareketli ölüm parçası varken sahneyi kapatır. |
| Godot sahne yaşam döngüsü | Pencere kapatma isteği, `_exit_tree` ve `NOTIFICATION_PREDELETE` aynı temizliği çağırır. Yordam bir kez çalışır, yerel ENet eşini kapatır ve `ImmediateMesh` yüzeyleriyle çizgi düğümünün mesh ve materyal bağlantılarını bırakır. Alt düğümler ana sahnenin sahipliğinde kalır. | Aynı test sahneyi `queue_free()` ile siler. Pencere bildirimi ve sahne ağacına hiç eklenmemiş ana sahnenin silinmesi ayrı tetiklenmez. |

Godot'un materyal shader önbelleğiyle ilgili bildirimi, düğüm sayımları düzeldikten sonra kalabilecek bir motor uyarısı için olası kaynaktır. [Godot #125235](https://github.com/godotengine/godot/issues/125235)

Bu turda test çalıştırılmadı.
