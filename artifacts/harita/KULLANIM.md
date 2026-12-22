# Harita kullanımı

- `res://sahneler/harita_deneme.tscn` sahnesini editörde açın.
- Ev eklemek için `res://sahneler/ev_sablon.tscn` dosyasını sahneye sürükleyin.
- Kendi duvar ve zemin modellerinizi evin `Govde` düğümü altına, çatı ve üst kat modellerini `Cati` altına yerleştirin.
- `Ic/CollisionShape3D` kutusunu evin iç hacmine göre ölçekleyin.
- Terrain3D kuruluysa düz `Zemin` yer tutucusunu kaldırıp bir `Terrain3D` düğümü ekleyin.
- Terrain3D araç çubuğunda arazi katmanını seçin; yükselti için **Sculpt**, doku için **Paint** fırçasını kullanın.
- Oyuncu ve yaratık başlangıçlarını `OyuncuDogmaNoktalari` ve `YaratikDogmaNoktalari` altındaki işaretçilerden taşıyın.
