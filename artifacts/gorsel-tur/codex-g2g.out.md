G2 dış çizgi eşik düzeltmesi tamamlandı.

- Yöntem: Normal tabanlı kenar üretimi tamamen kapatıldı; yalnız lineer derinlik süreksizliği kullanılıyor.
- Derinlik eşiği: `0.03`, mesafeyle `max(1.0, yakın_derinlik × 0.1)` oranında büyüyor.
- Normal eşiği: `1.0` — uniform korunuyor fakat çizgi üretimine katılmıyor.
- Kalınlık: `1.25 px`.
- Renk: `#1a1612`.
- Uniform değerleri `CIZGI_DERINLIK_ESIGI`, `CIZGI_NORMAL_ESIGI`, `CIZGI_KALINLIK` sabitlerine bağlandı.
- Statik kontroller geçti; mevcut testler değiştirilmedi.
- `DURUM.md` görev panosu ve günlük güncellendi.
- Godot çalıştırılmadı, commit yapılmadı.

Dosyalar: [shader](C:/Users/kuyus/OneDrive/Belgeler/Masaüstü/fortnite/godot/shaders/post_process_outline.gdshader:6), [main.gd](C:/Users/kuyus/OneDrive/Belgeler/Masaüstü/fortnite/godot/main.gd:60), [DURUM.md](C:/Users/kuyus/OneDrive/Belgeler/Masaüstü/fortnite/DURUM.md).