G2 görsel düzeltme turu tamamlandı.

- Karanlık görünüm: cel gölge tabanı `%38 → %55`; ambient ve güneş enerjisi artırıldı. Zemin `#5f5566`, direkler `#6e6266` tonuna getirildi.
- Renk kaybı: aktif GLB yüzey malzemesinden albedo ve doku aktarılıyor. Eksik/siyah renkte tip 1 turuncu, tip 0 kırmızıya düşüyor.
- Yazı okunurluğu: outline önceliği `-1`, Label3D önceliği `1` yapıldı.
- Oyuncu başı: yükseltilen gölge tabanı koyu küre gölgesini de hafifletiyor.
- Üç yeni regresyon testi eklendi; G2 toplamı 9 vaka.
- Statik kontroller temiz: trailing whitespace ve çatışma işareti yok, `main.gd` 2174 satır.
- `DURUM.md` görev panosu ve günlük güncellendi.

Talimat gereği Godot/testler çalıştırılmadı ve commit yapılmadı. Claude’un tam suite ve gerçek oyun karesiyle doğrulaması gerekiyor.