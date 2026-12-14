Kök neden: `Vector3` bileşenindeki kayan nokta yuvarlaması, sınırdaki mesafeyi izinden çok az büyük gösteriyordu.

[main.gd:604](C:\Users\kuyus\OneDrive\Belgeler\Masaüstü\fortnite\godot\main.gd:604) karşılaştırmasına `1e-4` tolerans eklendi:

```gdscript
var kabul: bool = mesafe <= izin + 0.0001
```

Test senaryosu değiştirilmedi. Satır sonları CRLF kaldı. Godot çalıştırılmadı, commit yapılmadı.