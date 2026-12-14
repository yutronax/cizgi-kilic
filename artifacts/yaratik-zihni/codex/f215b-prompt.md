Proje: Çizgi Kılıç. Önceki F2.15/F2.16 turunun testleri Godot'da PARSE HATASI veriyor, suite hiç yüklenmiyor. Godot çıktısı:
```
SCRIPT ERROR: Parse Error: Cannot infer the type of "yakin" variable because the value doesn't have a set type.
   at: GDScript::reload (res://tests/calistir.gd:1461)
SCRIPT ERROR: Parse Error: Cannot infer the type of "uzak" variable because the value doesn't have a set type.
   at: GDScript::reload (res://tests/calistir.gd:1462)
SCRIPT ERROR: Parse Error: Cannot infer the type of "sonuc" variable because the value doesn't have a set type.
   at: GDScript::reload (res://tests/calistir.gd:1468)
```
YAP: yalnız godot/tests/calistir.gd içinde bu satırlardaki tip çıkarım hatalarını düzelt (ör. 'var x := ...' yerine açık tip 'var x: Dictionary = ...' ya da 'var x = ...'). Aynı dosyada senin bu turda eklediğin diğer satırlarda da aynı kalıp (tipsiz değerden := ile çıkarım) varsa onları da düzelt. Başka hiçbir şey değiştirme, silme yok, satır sonlarını değiştirme, Godot çalıştırma, commit yapma. Kısa rapor: düzelttiğin satır numaraları.
