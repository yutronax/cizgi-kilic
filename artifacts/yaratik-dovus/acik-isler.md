
## 2026-12-15 21:10 inceleme 12f37d82480e
[ORTA] tests/calistir.gd:2575 — İkinci saldırı testi konumu elle değiştirip fonksiyonu doğrudan çağırıyor; _sunucu_adim üzerinden bütünleşik vaka ekle.

## 2026-12-15 21:38 inceleme 2f6e4b21e70e
[ORTA] DURUM.md:84 — Üç günlük satırı; tek satırda birleştir.

## 2026-12-15 21:43 inceleme d27d8b38c180
[KÜÇÜK] DURUM.md — tek satır birleştirme diff'te görünmüyor.

## 2026-12-15 22:05 inceleme 981ff2fb0b0e
[KÜÇÜK] DURUM.md:84 — F2.24 günlük satırlarını tek satırda birleştir.

## 2026-12-15 22:18 inceleme 4cf73baccc11
[ORTA] tests/calistir.gd:2910 — F224_IKI_OYUNCU_SECILEN_HEDEF_GORUS: sırtı dönük oyuncu 2 zaten daha yakın; eski _en_yakin_oyuncu hatasını ayırt etmiyor — seçilen UZAK hedefin sırtı dönük olduğu vaka ekle.
[KÜÇÜK] DURUM.md — F2.24 günlük satırları birleştirmesi diff'te yok.

## 2026-12-15 22:35 inceleme 588a19850646
[KÜÇÜK] tests/calistir.gd:2970 — F225_KENDISI_YARALIYSA_KORU_SECILMEZ yalnız goal != "koru" kontrol ediyor; geri çekilmeyi (goal == "hayatta_kal") da doğrula.

## 2026-12-15 23:36 inceleme 52928a08e9ed
[ORTA] tests/calistir.gd:3033 — F226_GOSTERGE_BLOK_SINIRLARI'nda oyuncu.free() yok (Node3D sızıntısı); yan bant Z kapsamı (±0.5) doğrulanmıyor.

## 2026-12-15 23:44 inceleme 8e48fd227f34
[ORTA] tests/calistir.gd:389 — Arena dışına taşmama davranışı ve regresyon testi kaldırılmış — blok geometrisine arena sınırı kırpmasını uyarla, regresyon kontrolünü koru.

## 2026-12-16 00:11 inceleme e31c98060d75
[ORTA] main.gd:809 — İçeride kontrolü toleranslı, kesişim hesabı toleranssız; interpolasyon oranı [0,1] dışına çıkabilir — iki hesapta aynı sınır.

## 2026-12-16 03:43 inceleme de7b40828546
[ORTA] main.gd:859 — Yeni fonksiyonlarda (_gorus_buyuk_hucresi, _gorus_kucuk_hucre_arenada, _gorus_gosterge_kare_sayisi) "# Uyarlandı: YOK — glue" notu eksik.
[KÜÇÜK] main.gd:805 — Her kare ayrı surface_begin/end → 81 çizim çağrısı; tek yüzeyde topla.
[KÜÇÜK] tests/calistir.gd:3132 — Aynı hücrede yüzeylerin yeniden kurulmadığı doğrulanmıyor.

## 2026-12-16 22:40 inceleme e029b9175d3c
[ORTA] godot/main.gd:1775 — Yaratık sayısı geçerli aday açı sayısını aştığında aynı slot birden fazla yaratığa atanıyor — Dinamik aday çözünürlüğü veya farklı yarıçaplı kuşatma halkaları kullan.
[ORTA] godot/main.gd:1813 — Her yaratığın hareket adımında bütün yaratıkların hedef grupları ve 72 aday açı yeniden hesaplanıyor — Slot dağıtımını host güncellemesi başına bir kez hesapla.
