# Test Diff — dovus-sistemi (RED)

## Özet

- Değiştirilen test dosyası: `godot/tests/calistir.gd`
- Eski toplam: 143 vaka / PASS (ATDD girdisi).
- Silinen: 82 kaldırılmış-sistem vakası.
- Eklenen: 47 yeni dövüş vakası.
- Yeni toplam: 108 vaka (`kamera:15`, `fx:10`, `varlik:4`, `main:24`, `cikis:1`, `dovus:47`, `yeni_kamera:7`).
- Korunan kapsam: kamera, efekt, varlık seçimi, çıkış/sızıntı ve fare-yaw/dünya-hareketi testleri.
- Çalıştırma: yapılmadı. `test-copilot` RED kuralı gereği bu adım yalnız testleri yazar; eksik uygulama nedeniyle başarısızlık beklenir.

## Silinen Testler

| Grup | Silinen vaka | Neden |
|---|---:|---|
| `hareket` | 47 | `hareket_kaydi.gd`, çizgi/slot/kayıt, hareket RPC, eski cooldown ve X kombo kaldırılıyor |
| `dojo` | 17 | Dojo çizim kutusu, slotlar, kayıt, UI ve zorunlu dojo kaldırılıyor |
| `dojo_sahne` | 1 | Dojo açılış sahnesi artık ürün davranışı değil |
| `yon` | 9 | Eski hareket-yolu yön/doğrulama grubuna bağlıydı; bağımsız fare-yaw/kamera kapsamı ayrı korundu |
| `main` X-kombo | 3 | Özel X kombo/patlama/FX tamamen kaldırılıyor |
| Kaldırılan sisteme bağlı `yeni_kamera` | 5 | Dojo/hareket bağlantısı taşıyan kameramsı vakalar; bağımsız 7 kamera/fare-yaw vakası korundu |

Silinen adlar; hareket doğrulama/JSON/onarım/yön/cooldown/kombo/sürüm, dojo kayıt/slot/yerleşim/sahne, hareket RPC/ack/aktif-yol/isabet/savur/HUD, canlı çizim rollback bayrağı ve X-kombo kesişim/görsel dallarını kapsar.

## Yeni Test → AC Eşlemesi

### Davranış Sözleşmesi — 20 ayrı vaka

| Test | AC |
|---|---|
| `sozlesme_01_normal_isabet` | AC-1, AC-13 |
| `sozlesme_02_normal_bos` | AC-19 |
| `sozlesme_03_hiper_isabet` | AC-2, AC-13 |
| `sozlesme_04_hiper_bos` | AC-2, AC-19 |
| `sozlesme_05_blok_basla` | AC-8, AC-17, AC-18 |
| `sozlesme_06_blok_bitir` | AC-8, AC-17, AC-18 |
| `sozlesme_07_blok_darbe` | AC-8 |
| `sozlesme_08_blok_kirilir` | AC-9 |
| `sozlesme_09_koni_disi` | AC-10 |
| `sozlesme_10_gecersiz` | AC-12, AC-S3, AC-S6 |
| `sozlesme_11_stamina` | AC-6, AC-S2 |
| `sozlesme_12_blokta` | AC-11 |
| `sozlesme_13_siklik` | AC-S1 |
| `sozlesme_14_durum` | AC-S4 |
| `sozlesme_15_mesafe` | AC-S5 |
| `sozlesme_16_sequence` | AC-S6 |
| `sozlesme_17_atomik` | AC-20 |
| `sozlesme_18_sonucsuz` | AC-21 |
| `sozlesme_19_bagimsiz` | AC-14 |
| `sozlesme_20_yayin` | AC-18 |

### Sayısal sınırlar ve güvenlik

| Test(ler) | AC |
|---|---|
| `tik_250_ic`, `tik_250_dis` | AC-1, AC-2, AC-3 |
| `stamina_50`, `stamina_51` | AC-6, AC-S2 |
| `clamp_0`, `clamp_100`, `regen_075` | AC-4, AC-5, AC-7 |
| `normal_055`, `normal_055_ic`, `hiper_035`, `hiper_035_ic` | AC-1, AC-2, AC-S1 |
| `blok_120_ic`, `blok_120_dis` | AC-8, AC-10 |
| `normal_100_ic`, `normal_100_dis` | AC-1, AC-13 |
| `hiper_4m`, `hiper_4m_ustu` | AC-2, AC-S5 |
| `yaw_nan`, `yaw_inf`, `yaw_eksi_inf`, `yaw_90_ustu` | AC-S3 |
| `kabul_replay`, `ret_replay`, `azalan_sequence` | AC-S6 |
| `eski_api_yok` | AC-15 |
| `user_dosya_erisim_yok` | AC-16 |
| `uyarlama_glue_yorumlari` | AC-22 |

## Critical Kapsam Kontrolü

- AC-1, AC-2, AC-4, AC-6, AC-8, AC-9, AC-12, AC-13, AC-15, AC-18 ve AC-20 doğrudan vaka alır.
- AC-S1..AC-S6'nın her biri doğrudan normal ve/veya sınır vakalarıyla tetiklenir.
- AC-20 kısmi başarı rollback'i ve AC-21 sonuçsuz işlem ayrı testlerdir.
- Dönüş sözlükleri, `reason` ve loglar tam eşitlikle doğrulanır; gevşek substring/OR doğrulaması kullanılmaz.

## Beklenen RED Nedeni

1. `res://dovus.gd` henüz yoktur; `dovus` suite'i her seçili vakada açık `eksik dosya: res://dovus.gd` FAIL üretir.
2. `main.gd` henüz yeni dövüş API'lerini ve eski API kaldırımlarını içermediğinden AC-15/16/22 statik sözleşme vakaları da GREEN olamaz.
3. Bu başarısızlıklar uygulama eksikliğini temsil eder; mevcut kamera/efekt/varlık/sızıntı/fare-yaw testlerinin bozulması beklenen RED değildir.


## GREEN düzeltme notu (Claude koşusu)

- Silinen canlı çizim kesim testleri kaldırıldı: `kesim_menzil_artibir_ic_dis`, `kesim_iki_gecerli_kabul`, `kesim_ikiden_az_ret`, `kesim_nokta_ust_siniri`, `kesim_rate_limit_yan_etkisiz`. ATDD'de kesim/çizgi yolu yok. `main.gd` içindeki `_kesim_dogrula` ve `_kesim_hiz_dogrula` silindi. `main` suite 24 -> 19.
- `dovus` suite: `_dovus_testleri` döngüsünde çift `_vaka_sec()` çağrısı (`_esit` içinde) düzeltildi; `_esit_dogrula` kullanılıyor.
- `cikis` suite: `main.tscn` örneğinde `test_modu = true` ile ENet host açılışı atlandı (ENet hata satırı script_error sayılıyordu). Sızıntı ölçümü etkilenmez.
- `yeni_kamera` suite: çift `_vaka_sec()` kaldırıldı.
- Float: `siklik_gecerli` sınırına 1e-6 tolerans (10.0 - 9.65 ikili kesirde 0.35 altına düşüyordu). Vector3 karşılaştırması `is_equal_approx` ile.
- Sonuç: `PASS 103 / FAIL 0`, çıkış kodu 0.
- Host stamina regresyonu: `host_stamina_10_kare_hatasiz` (main suite, vaka 19). Önce FAIL: `dovus_durumu_al` yayın yükü `son_harcama` olmadan oyuncu sözlüğünü ezdi, 10 karede SCRIPT ERROR. Düzeltme: `DOVUS.durum_olustur` tek başlatıcı, `dovus_durumu_al` üzerine merge, `_oyuncu_ekle(1)`. PASS 104 / FAIL 0.

## Yaw kırpma, kuyruk kapasitesi (2), 20 Hz yaw
- `dovus` suite: `yaw_90_ustu` (reddedilir) kaldırıldı; yaw artık yalnız NaN/inf ile reddedilir, aşan dönüş `MAX_DONUS_HIZI`(20 rad/sn)·süre+0,2 rad ile kırpılır (`SALDIRI_YAW_KIRPILDI`). BLOK_OK ve ISTEK_OK artık `yaw`, `kirpildi` alanı döner.
- `dovus_v2`: `yaw_180_0_1sn_kabul_kirpilir` (0,1 sn'de 180° → kabul, yaw ≈2,2 rad'a kırpılır), `yaw_nan_reddedilir`.
- Kuyruk kapasitesi 5 → 2. Gerekçe: kapasite 5 iken tıklama bırakıldıktan sonra 2+ sn fazladan saldırı oluyordu. Sınır: 0,3 sn aralıklı 5 tık testi artık 5 saldırı + 0 "henüz değil" bekler (son saldırı son tıktan ≈1,1 sn sonra). Sapma: istenen "ilk 3 kabul, fazlası reddedilir" davranışı yalnız patlama tıklarında (≥3 bekleyen) geçerli; 0,3 sn aralıkta bekleme süresi kuyruğu boşalttığı için reddetme olmaz. Patlama testi (`kuyruk_dolunca_henuz_degil_isareti`, 14 tık) kapasite sınırını doğrular.
- `konum` RPC: host yaw'ı en fazla 20 Hz (0,05 sn) kabul eder; saldırı yaw sınırı bu değere göre hesaplanır.
