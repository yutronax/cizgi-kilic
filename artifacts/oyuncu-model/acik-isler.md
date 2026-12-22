
## 2026-12-17 18:48 inceleme ca7c8da24262
[ORTA] godot/dovus.gd:98 — Yorum, yeni alanları isteğe bağlı olarak tanımlıyor ancak üretici her zaman yedi alan gönderiyor — Üretici ve tüketici sözleşmelerini ayrı ayrı belgele.

## 2026-12-17 18:49 inceleme ca7c8da24262
[ORTA] DURUM.md:16 — O3.1 tamamlandı olarak işaretlenmiş ancak regresyon testleri çalıştırılmamış — Testler başarıyla tamamlanana kadar doğrulama bekliyor olarak işaretle.

## 2026-12-18 15:40 inceleme 60de37fa268f
[ORTA] godot/harita/cati_soldur.gd:1 — O9 ile ilgisiz çatı soldurma ve harita değişiklikleri inceleme paketine dahil edilmiş — Ayrı değişiklik paketine taşı.

## 2026-12-18 16:17 inceleme feb2fb5c9807
[ORTA] artifacts/oyuncu-model/o11-hips.md:satır yok — Zorunlu ilk/son kare yaw ölçümleri ve sıfır blend teşhis sonuçları pakette bulunmuyor — Ölçüm raporunu ekle.

## 2026-12-18 20:56 inceleme 1de04d153913
[ORTA] godot/dovus.gd:130, godot/main.gd:91 — Hiper saldırı bekleme süresi 0,9 saniye olarak değiştirilmiş; O12'de belirtilen 1,2 saniyelik bekleme kuralıyla uyumu belirsiz — Normal ve hiper saldırıların ortak bekleme mekanizmasına tabi olduğunu doğrula.

## 2026-12-18 21:00 inceleme 1de04d153913
[ORTA] godot/harita/cati_soldur.gd:59 — _exit_tree() içerisinde _meshler elemanlarının geçerliliği kontrol edilmeden mesh özelliğine erişiliyor — is_instance_valid(mesh_dugumu) kontrolü ekle.

## 2026-12-18 22:20 inceleme b2e410ff483a
[ORTA] godot/harita/cati_soldur.gd:45–65 — _exit_tree() mevcut yüzey materyali override'larını koşulsuz olarak siliyor. Sahne ağaçtan çıkarılıp yeniden kullanıldığında özgün materyaller kaybolabilir — Özgün materyalleri sakla ve çıkışta geri yükle.

## 2026-12-18 22:21 inceleme 19e3f3386ac3
[ORTA] godot/harita/cati_soldur.gd:50 — Çatı materyallerinde saydamlık başlangıçta koşulsuz etkinleştiriliyor. Oyuncu dışarıdayken bile saydam çizim hattının kullanılması derinlik sıralaması ve gölgelendirme sorunlarına neden olabilir — Özgün saydamlık modunu sakla ve geçiş tamamlandığında geri yükle.
