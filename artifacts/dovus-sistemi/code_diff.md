# Code Diff — dovus-sistemi (GREEN)

## Uygulama

- `godot/dovus.gd` oluşturuldu: stamina, tık ayrımı, yay/blok geometrisi, host istek doğrulama, hiper mesafe sınırı, sonuç sözlükleri, atomik geri alma ve AC-18 durum yükü.
- `godot/main.gd` güncellendi: dar dövüş RPC yükü, host doğrulama, stamina/blok HUD'u, durum yayını ve normal/hiper/blok demo döngüsü bağlandı.
- `godot/hareket_kaydi.gd` ve `godot/dojo_kutusu.gd` silindi; preload ve eski dojo/hareket/X-kombo/canlı çizim API izleri kaldırıldı.
- `godot/tests/calistir.gd` değiştirilmedi.

## Referans ve glue

- `godot/dovus.gd`: 5 referans uyarlaması, 12 proje glue fonksiyonu.
- `godot/main.gd`: 1 referans uyarlaması, 31 proje glue fonksiyonu.
- Toplam: 6 referanslı, 43 glue fonksiyonu.

## Doğrulama

- Silinen iki dosyanın bulunmadığı ve eski preload/API adlarının `main.gd` içinde kalmadığı statik olarak doğrulandı.
- `main.gd` ve `dovus.gd` içinde `:=` kullanımı bulunmadı.
- Godot 4.8 WinGet kurulumu bulundu; gerçek çalıştırılabilir dosya sandbox tarafından `Erişim engellendi` ile durduruldu. Bu ortamda headless PASS/FAIL sonucu üretilemedi; Claude'un testi çalıştırması gerekiyor.
