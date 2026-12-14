Düzeltme tamamlandı. Yalnızca [godot/tests/calistir.gd](C:/Users/kuyus/OneDrive/Belgeler/Masaüstü/fortnite/godot/tests/calistir.gd) değişti.

- `_kamera_guncelle` için `null` dönüş artık hata sayılmıyor; test gerçek `Camera3D` projeksiyonunu okuyor.
- 1280×720 ve 1920×1080’de oyuncunun ekranın orta %60’ında ve kameranın önünde olduğu doğrulanıyor.
- Yatay kamera mesafesi ≤ 0,6 m kontrolü korunuyor.
- Her `main_vaka_N` alt süreci artık yalnızca seçilen vakayı çalıştırıyor.
- Parent hata çıktısı artık `FAIL main_vaka_N: <gerçek test>: <neden>` biçiminde.
- 27 vaka ve köşe testlerinin 20–23 indeksleri korundu.
- Üretim kodu/API sözleşmesi değiştirilmedi.

Godot’u hem headless hem pencereli çalıştırmayı denedim; Windows süreç başlamadan `Erişim engellendi` verdi. Bu nedenle gerçek PASS/FAIL sonucu doğrulanamadı. Statik kontrol tamamlandı.