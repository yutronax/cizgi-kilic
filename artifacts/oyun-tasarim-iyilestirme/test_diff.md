# Test Diff — oyun-tasarim-iyilestirme

## Eklenen test dosyası

- `godot/tests/calistir.gd`: Godot 4.8 için GUT gerektirmeyen `SceneTree` tabanlı headless RED koşucusu. Her vaka `PASS <ad>` veya `FAIL <ad>: <neden>` yazar; en az bir hata varsa `quit(1)`, aksi durumda `quit(0)` çağırır.

Koşucu uygulama betiklerini çalışma anında yükler. Eksik betik veya API, tüm koşucuyu parse aşamasında durdurmak yerine ilgili yükleme/API vakasını `FAIL` yapar.

## Test → Acceptance Criteria eşlemesi

| Test/vaka kümesi | Kapsanan AC | Doğrudan doğrulanan davranış |
|---|---|---|
| `sekizgen_sekiz_kenar`, `sekizgen_merkez_kenar_mesafesi` | AC-1, AC-2, AC-3 | Düzenli sekizgenin sekiz kenarı ve merkezden kenar mesafesi |
| `merkez_kamera_hedefi` | AC-1 | `CENTER`, 10 m, 45°, 58° tam hedefi |
| `histerezis_5_0_giris`, `histerezis_5_0_5_75_hold`, `histerezis_5_75_cikis` | AC-4, AC-6 | 5,0 m giriş; 5,0–5,75 m aralığında modu koruma; 5,75 m üstünde çıkış ve tam loglar |
| `tek_kenar_2_5_hedefi` | AC-2 | 2,5 m'de `TOP_DOWN`, 16 m, 85°, 68° |
| `kose_iki_komsu_kenar`, `kose_top_down_hedefi` | AC-3 | İki komşu kenarın birlikte değerlendirilmesi ve köşe tepe hedefi |
| `dash_hedef_ayni_kare_gecis_baslangici`, `cubic_ease_out_0_1_ornegi`, `cubic_ease_out_monoton`, `giris_0_4_son_nokta` | AC-2, AC-5 | Ani eşik geçişinde hedefin hemen değişmesi; örneklenen kameranın 0,4 sn cubic ease-out ile ilerlemesi |
| `donus_0_6_son_nokta` | AC-6 | Güvenli bölgeye 0,6 sn dönüşün uç noktası |
| `hedef_yok_son_gecerliyi_koru` | AC-22 | `NO_TARGET_KEEP_LAST_VALID`, son geçerli kamera ve tam `CAMERA_TARGET_UNAVAILABLE` logu |
| `kesim_menzil_artibir_ic_dis`, `kesim_iki_gecerli_kabul`, `kesim_ikiden_az_ret` | AC-8 | `MENZIL + 1.0` sınırı, sınır içi/dışı filtreleme, `<2` geçerli noktada tam ret sonucu ve log |
| `fx_limit_parcacik`, `fx_limit_trail_oyuncu_basina`, `fx_limit_parilti`, `fx_limit_olum_parcasi` | AC-11, AC-12, AC-17, AC-21, AC-25 | 256 parçacık, oyuncu başına 24 trail, 8 parıltı, toplam 6 ölüm parçası sınırları |
| `fx_accept`, `fx_recycle_oldest`, `fx_drop_dusuk_oncelik`, `fx_once_dusuk_oncelik_sonra_eski` | AC-21, AC-25 | `ACCEPT`, `RECYCLE_OLDEST`, `DROP`; düşük öncelik ve yaşa göre deterministik geri dönüşüm |
| `fx_olum_iki_parca_atomik` | AC-17, AC-21 | Ölüm parçalarının atomik çift olarak bütçelenmesi |
| `sarsinti_clamp_birlestirme` | AC-11, AC-21 | Sarsıntıların üst sınırda birleştirilmesi |
| `asset_basarili_orijinali_koru`, `asset_tek_hata_fallback`, `asset_fallback_log_dedup` | AC-18 | Başarılı asseti koruma; tek hata fallback'i; asset başına tek log |
| `asset_kismi_basari_sayac` | AC-19 | `PARTIAL_SUCCESS`, tam sayaç/log ve yalnız başarısız indekslerin fallback alması |
| `feature_flag_varsayilan_acik`, `feature_flag_bagimsiz_kapatma` | AC-26 | Bayrakların varsayılan açık ve birbirinden bağımsız kapatılabilir olması |
| `visual_rpc_non_authority_ret` | AC-9 | `REJECTED_NON_AUTHORITY`, tam ret logu ve skor/can/düşman/görsel durumda sıfır değişiklik |
| `visual_rpc_authority_reliable_call_local_*` | AC-9, AC-10, AC-13, AC-24 | Ölüm/isabet/kombo RPC'lerinin Godot metadata'sında `authority + reliable + call_local` olması |

## Beklenen RED nedenleri

- `res://kamera_mantigi.gd` henüz yok: kamera/geometri/histerezis/easing/hedef-yok vakaları yükleme aşamasında RED.
- `res://efekt_butcesi.gd` henüz yok: limit, bütçe kararı, atomik ölüm parçası ve sarsıntı vakaları RED.
- `res://varlik_secimi.gd` henüz yok: fallback, log dedup ve kısmi başarı vakaları RED.
- `res://main.gd` mevcut, fakat planlanan `_kesim_dogrula`, `_ozellik_bayraklari`, `_gorsel_rpc_dogrula` test yüzeyleri ve yeni görsel RPC'lerin tamamı henüz uygulanmadı: ilgili entegrasyon vakaları RED.

Bu RED nedenleri uygulama sözleşmesini görünür kılar; testlerde skip/fixme/koşullu başarı yoktur.

## Çalıştırma komutu

Windows PowerShell, proje kökünden:

```powershell
& 'C:\Users\kuyus\AppData\Local\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.8-stable_win64_console.exe' --headless --path godot -s res://tests/calistir.gd
```

Bu adımda kullanıcı talimatı gereği komut çalıştırılmadı.

Not: Godot 4.8'de RPC metadata betik kaynağında bulunduğu için testteki `Node.get_rpc_config()` çağrısı, aynı metadata doğrulamasını koruyarak `get_script().get_rpc_config()` biçimine düzeltildi.

## Yalnız E2E/görsel/performance doğrulamasına bırakılan kriterler

- AC-3'ün oyuncu, yakın tehlikeler ve geçilebilir arena alanının gerçek kadrajda kalması.
- AC-5'in dash boyunca oyuncunun gerçek render kadrajından çıkmaması ve görünür kamera kesintisi olmaması.
- AC-7 ve AC-24'ün gerçek host+istemci olay kimliği, düşman kimliği, kesim açısı ve kombo noktası eşitliği; unit düzeyinde yalnız RPC güvenilirlik/otorite sözleşmesi kapsanır.
- AC-10'un iki süreçte aynı ölüm/isabet/kombo görsel sonucunun uygulanması ve opsiyonel FX başarısızlığında gerçek ağ tutarlılığı.
- AC-11–13'ün trail, hit-stop, parıltı, parçacık, sarsıntı ve kombo sunumunun gerçek görünümü/okunabilirliği.
- AC-14–17'nin arena paleti, ışık, siluet, HUD, düşük-can uyarısı, düşman ayrımı ve ölüm görselleri.
- AC-18–19'un gerçek GLB import/yükleme hatasında sahnenin oynanabilir kalması; saf seçim ve sayaç sözleşmesi headless testte kapsanır.
- AC-20'nin gerçek host oluşturma, join hatası ve bağlantı kopması akışları.
- AC-21 ve AC-25'in gerçek FPS, toparlanma süresi, bellek ve render yoğunluğu; saf havuz sınırları headless testte kapsanır.
- AC-23'ün deterministik demo görüntüsü ve gerçek `DEMO_KOSE` faz akışı.
- AC-26'nın kapalı katmanlarla önceki güvenli sunumun görsel olarak korunması; bayrak ayrıştırma/bağımsızlık headless testte kapsanır.

## Mekanik düzeltme turu (2026-12-12)

- Mevcut 42 vaka korunarak nokta üst sınırı, oyuncu başına kesim hız sınırı, gerçek `any_peer` görsel-ret girişi, sekizgen içinde kırpılan görüş konisi, atomik ölüm geri dönüşüm adedi ve `Camera3D.unproject_position` ile orta %60 köşe kadrajı kontrolleri eklendi.
- Test komutu yeniden denendi; Godot süreci başlamadan PowerShell `Erişim engellendi` verdi, bu nedenle dinamik PASS/exit-code kanıtı üretilemedi.

### Read-only denetim sonrası entegrasyon düzeltmesi

- Tautolojik kamera kurulumu kaldırıldı. Test artık `main.gd::_kamera_guncelle` üretim yolunu 1280×720 ve 1920×1080 `SubViewport` üzerinde çağırıyor; köşe oyuncusunun gerçek `Camera3D.unproject_position` sonucu orta %60 içinde ve kamera yatayda oyuncunun üstünde doğrulanıyor.
- `gorsel_rpc_iste` için yalnız metadata değil; ölüm, isabet ve kombo isteklerinin gerçek ortak giriş işleyicisi üzerinden yetkisiz reddi, tam logu ve skor/can/dedup/FX üzerinde sıfır yan etkisi doğrulanıyor.
- `_olum_parcala` gerçek üretim entegrasyonu beş aktif parça kapasitesinde çağrılıyor; sonucun iki veya sıfır olması, bu senaryoda iki parça üretmesi ve toplam limitin altıda kalması doğrulanıyor.

## Sahne çıkışında 3B düğüm sızıntısı regresyonu

| Test | Kapsam | Doğrulama |
|---|---|---|
| `main_cikisinda_kalan_3b_dugum_yok` (`cikis`, vaka `0`) | Çıkış sızıntısı, AC-17, AC-18, AC-21 | Gerçek `main.tscn` başlangıcı fallback şablonlarını hazırlar. Test isabet, kombo, iz ve ölüm efektlerini üretir, sürelerini doldurarak havuza alır ve ölüm parçalarını aktifken bırakır. Sahneyi `queue_free()` ile kapatıp iki işlem karesi bekledikten sonra ağaç dışındaki `Node3D` ve `MeshInstance3D` sayılarını başlangıç değerleriyle karşılaştırır. |

Mevcut 56 vaka korunarak ayrı bir süreçte çalıştırılan 57. vaka eklendi. Yetim düğüm sayımı için Godot debug derlemesi gerekir.

Beklenen RED nedeni `main.gd::_paketle` içinde `PackedScene.pack` sonrasında geçici fallback düğüm ağacının serbest bırakılmamasıdır. Başlangıçtaki beş fallback şablonu ağaç dışında 13 `Node3D` ve 5 `MeshInstance3D` bırakır. RED adımında test çalıştırılmadı.

