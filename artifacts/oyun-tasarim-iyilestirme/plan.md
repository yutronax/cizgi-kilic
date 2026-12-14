# Plan — oyun-tasarim-iyilestirme
_Reference: atdd.md_

Frontend-pipeline: tetiklendi (`Görsel/UI kriteri` dolu). Proje web frontend'i değil, Godot masaüstü oyunu; çalışan uygulama denetimi kullanıcı kısıtı gereği yapılmadı. Görsel durumlar implementasyon sonrası `--write-movie` kayıtlarıyla doğrulanacak; bu plan aşamasında görsel olarak doğrulanmadı.

## Uygulama Sırası

1. Saf, sahneden bağımsız yardımcıları ve headless test koşucusunu ekle; önce kırmızı testleri yaz, sonra yardımcıları geçir.
2. `main.gd` entegrasyonunu küçük dilimler hâlinde yap: güvenli asset yükleme → yerel kamera → efekt bütçesi/yerel sunum → authority olayları ve ağ hata durumları → HUD/özellik bayrakları → deterministik demo.
3. Headless testleri ve host/istemci entegrasyon kontrollerini geçir; mevcut kesim menzil doğrulaması ve authority sınırını her dilimde koru.
4. `blender/varliklar.py` ile görsel varlıkları en son değiştir; önce versiyonlu/geçici çıktı, doğrulama sonrası kontrollü GLB değişimi.
5. Son doğrulamada host ve istemci için ayrı `--write-movie` + `--demo-kose` koşuları, log eşleştirmesi, FPS/bellek ölçümü ve görsel kare incelemesi yap.

## Değişecek Dosyalar

| Alan | Dosya | Yeni/değişen fonksiyonlar veya bölümler | Karşıladığı AC | Risk |
|---|---|---|---|---|
| frontend | `godot/main.gd` | Sabitler ve durum: merkez/kenar kamera değerleri, 5.0/5.75 histerezisi, 0.4/0.6 sn geçişler, özellik bayrakları, yerel hit-stop/sarsıntı, efekt havuzları, event kimlikleri, demo fazı. Dosya başındaki doğrudan `load(...)` çağrılarını kaldır; güvenli yükleme sonucu sakla. | AC-1–7, AC-10–26 | yüksek |
| frontend | `godot/main.gd::_ready` | CLI özellik bayraklarını ve `--demo-kose`yi çöz; güvenli asset yükleme/fallback özeti üret; arena, sıcak ana ışık, soğuk ortam ve alacakaranlık arka planı kur; kamerayı merkez hedefinde başlat; ağ kopma sinyallerini bağla. | AC-1, AC-14, AC-18–20, AC-23, AC-26 | yüksek |
| frontend | `godot/main.gd::_process` | Yerel oyuncudan saf kamera girdisini üret; mod/hedefi aynı karede güncelle, transform/FOV'u süre tabanlı cubic ease-out ile yumuşat; hedef yoksa son geçerli transformu koru. Yerel hareket, kamera, HUD ve ağ simülasyonunu ayrı zaman yollarında tut; demo fazlarını ve FPS telemetrisini güncelle. | AC-1–7, AC-11, AC-16, AC-22–26 | yüksek |
| frontend | `godot/main.gd::_unhandled_input`, `_cizgiyi_goster`, `savur` | Mevcut görüş konisi/menzil kurallarını koru; çizim, savuruş ve isabet izlerini ayrı kalınlık/parlaklık/renk katmanlarıyla üret; trail segmentlerini oyuncu başına bütçele. | AC-8, AC-12, AC-21, AC-26 | orta |
| frontend | `godot/main.gd::_gorus_uygula` | Oyun kuralındaki 120° görüş konisini korurken yüksek kamerada gizli düşmanın sunumunu seçilen siluet/opacity kuralıyla ayır; oyun mantığını kameraya bağlama. | AC-3, AC-14, AC-15 | orta |
| frontend | `godot/main.gd::_arayuz`, `_kur`, `_katil`, `_oyuncu_sil` ve yeni ağ durum yardımcıları | Ortak can, atılma, kısa düşük-can uyarısı, kombo fırsatı ve açık ağ hata/kopma durumlarını göster; `NETWORK_*` loglarını yaz; kopuş sonrası istemci girdisini otoriter sonuç gibi uygulama. | AC-16, AC-20, AC-26 | orta |
| frontend | `godot/main.gd::_oyuncu_ekle`, `_boya`, yeni sunum kurucuları | Her asseti bağımsız güvenli sonuçla oluştur; oyuncu takım rengi, şapka bandı/omuz şalı ve ayak yön halkasını ekle; eksik eklem/modelde primitive fallback kullan. | AC-15, AC-18, AC-19 | yüksek |
| frontend | `godot/main.gd::_sunucu_adim`, `kesim_iste`, `_kesisim` | Host otoritesini ve `MENZIL + 1.0` filtresini değiştirme; `<2` geçerli noktada görsel olay dahil erken dön. Ölüm/kombo sonucuna güvenilir `event_id`, düşman kimliği, dünya noktası ve kesim açısı ekle; X komboyu bir kez üret. | AC-8–10, AC-13, AC-17, AC-24 | yüksek |
| frontend | `godot/main.gd::durum`, `savur`, `kombo_goster` ve yeni authority RPC görsel olayları | Kalıcı durum senkronunu kozmetik olaylardan ayır; ölüm/isabet/kombo RPC'lerini `authority`, `reliable`, `call_local` yap; istemciler yalnız yerel trail/parıltı/parçacık/sarsıntı üretir. Authority dışı girişte durum değiştirmeden sabit ret logu üret. | AC-7, AC-9–13, AC-17, AC-21, AC-24 | yüksek |
| frontend | `godot/main.gd` yeni `_asset_yukle`, `_fallback_olustur`, `_gorsel_olay_uygula`, `_olum_gorseli`, `_hit_stop_baslat`, `_sarsinti_ekle`, `_demo_kose_adim` benzeri ince entegrasyon fonksiyonları | Saf yardımcıların sonucunu node/mesh/tween/RPC işlemlerine çevir; fallback logunu asset başına bir kez, FX drop logunu olay başına yaz; kozmetik parçaları yaklaşık 1 sn sonra havuza döndür; deterministik center→edge→corner→return akışını sürdür. | AC-10–13, AC-17–19, AC-21–23, AC-26 | yüksek |
| frontend | `blender/varliklar.py::mat`, `ekle`, `disa_aktar` | Materyale emissive/metallic/roughness gibi isteğe bağlı parametreler ekle; dışa aktarımı geçici/versiyonlu hedefe yöneltebil ve mevcut dosyayı doğrulama öncesi ezme. Blender 5.3 API'siyle uyumlu kal. | AC-14, AC-15, AC-18, AC-19 | orta |
| frontend | `blender/varliklar.py` oyuncu üretim bloğu | Takım boyamasını bozmayacak şapka bandı/omuz şalı ve yön okunurluğu için adlandırılmış düğümler ekle; mevcut `Omuz_*`, `Dirsek_*`, `El_*`, `Kalca_*` adlarını koru. | AC-15, AC-18 | orta |
| frontend | `blender/varliklar.py` düşman üretim blokları | Kırmızı yavaş düşmana taş maske/çatlak/ağır uyarı yüzeyleri; sarı hızlı düşmana sivri siluet/turuncu yüzey/toz izi bağlama noktaları ekle. Tip sırasını (`0` küp, `1` piramit) değiştirme. | AC-15 | orta |
| frontend | `blender/varliklar.py` arena üretim bloğu | Zemin merkez/çevre/direk tabanı katmanlarını ve iç kenar halkasını ayrı, adlandırılmış mesh/material olarak üret; sekizgen yarıçapı ve Godot kenar hesabıyla tek sabit sözleşmesi kullan. | AC-2, AC-3, AC-14 | orta |
| frontend | `godot/project.godot` | `config/features` sürümünü gerçek ortamla uyumlu Godot 4.8'e getir; 1280×720 ve ana sahneyi koru; yalnız gerekliyse renderer/movie ayarı ekle, test yolu için autoload veya eklenti ekleme. | AC-14, AC-23–25 | düşük |
| frontend | `godot/assets/oyuncu.glb` | Blender oyuncu çıktısının kontrollü yenilenmesi. | AC-15, AC-18, AC-19 | orta |
| frontend | `godot/assets/katana.glb` | Parlak savuruş sunumuna uygun katana materyali/bağlantı çıktısının kontrollü yenilenmesi; eksen/orijin sözleşmesini koru. | AC-12, AC-18, AC-19 | orta |
| frontend | `godot/assets/dusman_kup.glb` | Kırmızı yavaş düşman görsel ayrımının kontrollü yenilenmesi. | AC-15, AC-17–19 | orta |
| frontend | `godot/assets/dusman_piramit.glb` | Sarı hızlı düşman görsel ayrımının kontrollü yenilenmesi. | AC-15, AC-17–19 | orta |
| frontend | `godot/assets/arena.glb` | Katmanlı arena ve iç kenar halkası çıktısının kontrollü yenilenmesi. | AC-3, AC-14, AC-18, AC-19 | orta |

`godot/main.tscn` için değişiklik planlanmıyor: mevcut sahne yalnız `main.gd` bağlayan kök ve yeni öğeler çalışma zamanında kurulabilir. Statik resource bağlama zorunluluğu keşfedilirse plan kapsamına alınmadan önce gerekçe doğrulanmalı.

## Yeni Dosyalar

| Alan | Dosya | Amaç | Karşıladığı AC |
|---|---|---|---|
| frontend | `godot/kamera_mantigi.gd` | `RefCounted`/statik saf fonksiyonlar: düzenli sekizgenin sekiz kenarına signed mesafeler, en yakın iki komşu kenar, köşe tespiti, `CENTER/EDGE/TOP_DOWN` histerezisi, normalize yakınlık, kamera hedefi ve cubic ease-out örneklemesi. Node, zaman, input veya global sahne erişimi yok. | AC-1–6, AC-22 |
| frontend | `godot/efekt_butcesi.gd` | Statik/saf bütçe kararı: tip başına limit, aktif kayıt/öncelik/yaş girdisinden `ACCEPT`, `RECYCLE_OLDEST` veya `DROP`; oyuncu başına trail anahtarı; sarsıntı genliği clamp/birleştirme. Node havuzunun kendisi `main.gd`de kalır. | AC-11, AC-12, AC-17, AC-21, AC-25 |
| frontend | `godot/varlik_secimi.gd` | Statik/saf seçim ve log-dedup kararı: yükleme sonucu + asset türünden seçilecek packed resource/primitive tanımı; partial-success sayacı. Gerçek `ResourceLoader` ve node üretimi `main.gd`de kalır. | AC-18, AC-19 |
| frontend | `godot/tests/calistir.gd` | GUT olmadan `SceneTree` tabanlı tek koşucu. Kamera geometrisi/histerezis/hedef/easing, FX limit/geri dönüşüm, fallback/partial-success ve kesim menzil filtresi için tablo güdümlü kontroller; her hata stderr'e yazılır, toplam hata varsa `quit(1)`, yoksa `quit(0)`. Komut: `godot --headless --path godot -s res://tests/calistir.gd`. | AC-1–6, AC-8, AC-18, AC-19, AC-21, AC-22 |

Test koşucusunu tek dosyada tutmak bilinçli sadeleştirmedir; vaka sayısı okunamaz hâle gelirse AC kümelerine göre ayrı test betiklerine bölünür. GUT veya başka bağımlılık eklenmez.

## Test Edilebilirlik Tasarımı

### Saf unit sınırı

- `kamera_mantigi.gd` tüm geometrik hesapları değer alıp değer döndüren statik fonksiyonlarda tutar. Girdi: `Vector2(x,z)`, arena yarıçapı/apotemi, önceki mod, eşikler, geçiş ilerlemesi. Çıktı: kenar mesafeleri, mod, hedef yükseklik/pitch/FOV ve easing katsayısı.
- Köşe testi yalnız minimum mesafeyi değil, komşu iki kenarın `<=2.5 m` olmasını doğrular; böylece AC-3 yanlışlıkla tek-kenar hesabına indirgenmez.
- `efekt_butcesi.gd` node oluşturmaz/silmez. Deterministik kayıt listesi üzerinden hangi efektin kabul/düşürülüp geri dönüştürüleceğini seçer. `main.gd` yalnız kararı uygular ve havuz düğümlerini resetler.
- `varlik_secimi.gd` dosya sistemi veya `load()` çağırmaz. Başarı/başarısızlık girdisinden fallback tanımı, tek-sefer log anahtarı ve özet sayaç üretir. Bu ayrım eksik GLB'yi testte fiziksel olarak silme ihtiyacını azaltır; ayrıca ayrı bir entegrasyon vakası gerçek eksik yol ile çalıştırılır.
- Kesim noktası menzil filtresi ya küçük saf fonksiyona çıkarılır ya da test koşucusunun doğrudan çağırabileceği statik yardımcı olarak tutulur; `kesim_iste` aynı sonucu kullanır. Böylece AC-8'in `<2` erken dönüşü yalnız metin aramasıyla değil gerçek değerlerle test edilir.

### Headless unit/integration koşusu

`godot --headless --path godot -s res://tests/calistir.gd`

Asgari vakalar:

- merkezde `45° / 10 m / 58°`, 5.0 m giriş, 5.0–5.75 m hold, 5.75 m çıkış;
- 2.5 m tek kenar ve iki komşu kenar/köşe hedefleri; dash gibi tek kare konum sıçramasında hedefin hemen, örneklenmiş kameranın yumuşak değişmesi;
- 0.4 sn giriş ve 0.6 sn dönüş uç noktaları ile cubic ease-out monotonluğu;
- hedef yokken `keep_last_valid` kararı;
- 256 parçacık, oyuncu başına 24 trail, 8 parıltı, 6 ölüm parçası sınırları; eski/düşük öncelikli geri dönüşüm ve sarsıntı clamp;
- her asset türü için başarı, tek hata, kısmi başarı ve log dedup;
- `MENZIL + 1.0` içinde/dışında noktalar ve `<2` geçerli nokta sonucu.

Sahne/ağ entegrasyonunda ana sahne veya dar bir test sahnesi headless açılarak şunlar gerçek davranışla tetiklenir: authority dışı görsel RPC reddi; geçersiz kesimde skor/can/düşman/görsel olay değişmemesi; host olayının aynı `event_id`, düşman kimliği, kesim açısı ve kombo noktasıyla uygulanması; asset partial-success; host/join/disconnect durumları; özellik bayraklarının temel savaşı etkilememesi.

### E2E ve görsel doğrulama

- Kamera demosu: `godot --path godot --write-movie <host-cikti> -- --host --demo --demo-kose`.
- Ağ tutarlılığı: host `--host --demo --demo-kose`, istemci `--join 127.0.0.1 --demo`; ayrı film ve log dosyaları.
- Kayıtlarda `DEMO_KOSE phase=center|edge|corner|return`; kamera modu giriş/çıkışları; aynı ölüm kimliği/kesim açısı/kombo noktası; sıfır script hatası aranır.
- 1280×720 ve 1080p karelerde AC-14–17 görsel ayrımı incelenir. Film kareleri merkez, kenar, köşe, dönüş, normal isabet, X kombo, ölüm ve yoğun FX anlarından alınır.
- 1080p host+istemci koşusunda normal FPS `>=60`, patlama minimumu `>=50`, toparlanma `<=1 sn`, süreç belleği `<512 MB` ve aktif efekt sayaçları limitlerde ölçülür. Hedef donanım netleşmeden sonuç yalnız ölçülen makineye ait raporlanır.

## Bağımlılıklar ve Korunacak Sözleşmeler

- Godot 4.8, Blender 5.3, Windows; harici test/FX bağımlılığı yok.
- `main.tscn` → `main.gd` bağlantısı ve 1280×720 varsayılan viewport korunur.
- Blender düğüm adları `Omuz_R/L`, `Dirsek_R/L`, `El_R/L`, `Kalca_R/L`; katana ekseni/orijini; düşman tip indeksi korunur.
- `konum` oyuncu hareket replikasyonu olarak kalır; kamera, hit-stop ve sarsıntı bu RPC'ye eklenmez.
- `durum` geçici snapshot için `authority/unreliable`; kalıcı ölüm/kombo/isabet olayları kimlikli `authority/reliable/call_local` yolunda olur.
- `kesim_iste` tek trust boundary'dir: gönderen kimliği hostta çözülür, noktalar `MENZIL + 1.0` ile filtrelenir, `<2` ise bütün durum ve görsel yollarından önce dönülür.
- Feature flag'ler başlangıçta CLI kullanıcı argümanlarıyla yönetilir; varsayılan açık, `--no-camera-fx`, `--no-lighting-fx`, `--no-particles`, `--no-death-split`, `--no-hud-fx` gibi bağımsız kapatma bayrakları. Yeni ayarlar ekranı eklenmez.
- Fallback primitive'leri çalışma zamanında Godot meshleri olarak üretilir; ayrı fallback scene dosyaları eklenmez.

## Güvenlik ve Otorite Kontrol Yolları

- Yerel host kesimi: `_unhandled_input` → doğrudan `kesim_iste` → aynı menzil filtresi → `<2` erken dönüş → host hasar/ölüm/kombo hesabı → authority görsel RPC. Host için doğrulama atlanmaz.
- Uzak istemci kesimi: `_unhandled_input` → `kesim_iste.rpc_id(1, ...)` → host `get_remote_sender_id()` → oyuncu sahipliği → her nokta için `MENZIL + 1.0` → `<2` erken dönüş → host sonucu. Ret dalında `savur`, ölüm, isabet veya kombo olayı çıkmaz.
- Normal öldürme ve X kombo: düşman silme/skor yalnız `kesim_iste` host dalında; istemci yalnız hostun kimlikli authority olayını yerel kozmetiğe dönüştürür.
- Görsel olayların bütün girişleri (`savur`, isabet, ölüm, kombo): `@rpc("authority", "reliable", "call_local")`; event uygulama öncesi authority/gönderen doğrulaması ve tekrar `event_id` dedup. Ret dalı yalnız `VISUAL_RPC_REJECT ...` logu üretir, sahne/durum değiştirmez.
- `durum` snapshot'ında görünmeyen düşmanı temizleme kalıcı ölüm görselinin yerine kullanılmaz; ölüm görseli güvenilir kimlikli olaydan, otoriter gerçek durum ise host snapshot'ından gelir.
- Bağlantı kopması: yeni istemci girdisi kesilir, son snapshot host sonucu gibi yeniden uygulanmaz; yerel kamera son geçerli hâliyle kalabilir.

## Migration Required?

Hayır. Veritabanı, şema veya kalıcı veri yok. Godot proje sürüm etiketi 4.8 ortamına uyarlanacak; bu veri migration'ı değildir.

## Riskler

- Mevcut hareket sınırı daire (`limit_length(11.0)`), kamera mesafesi görsel sekizgene göre olacak. Bu görev dövüş/fizik kuralını yeniden yazmamalı; demo noktaları erişilebilir daire içinde seçilmeli, uyumsuzluk E2E filminde görünürse ayrı kapsam kararı istenmeli.
- `main.gd` çok sorumluluk taşıyor. Saf hesaplar ayrıştırılmalı; fakat sahne/RPC/HUD kodunu yeni yöneticilere bölerek kapsam şişirilmemeli.
- Dosya başındaki `load()` başarısız assette fallbackten önce hata verebilir; tüm asset çözümü `_ready` içindeki güvenli yola taşınmadan görsel entegrasyona başlanmamalı.
- Godot `@rpc("authority")` normalde yetkisiz çağrıyı fonksiyon gövdesine ulaştırmadan reddedebilir; zorunlu `VISUAL_RPC_REJECT` logunun üretilebildiği gerçek Godot davranışı entegrasyon testinde doğrulanmalı. Gerekirse dış `any_peer` istek RPC'si yalnız doğrulayıp authority yayın RPC'sine aktarır; istemci görsel durumu doğrudan değiştiremez.
- `Engine.time_scale` kullanılmamalı. Hit-stop yalnız ilgili yerel görsel animasyon katmanının ilerlemesini duraklatmalı; ağ, kamera ve HUD işlemeye devam etmeli.
- Ölüm parçası limiti toplam 6 ise aynı anda en fazla üç iki-parçalı ölüm gösterilebilir; bütçe kararı iki parçayı atomik kabul etmeli, tek yarım efekt bırakmamalı.
- `ImmediateMesh` çizgi kalınlığı platform/renderer davranışına bağlıdır. Kalın trail gerekirse sınırlı segment meshleri kullanılmalı ve oyuncu başına 24 segment bütçesine girmeli.
- Blender 5.3 çıktıları Godot import cache'i ve düğüm adlarını değiştirebilir. Geçici GLB importu ve düğüm sözleşmesi doğrulanmadan mevcut assetler değiştirilmemeli.
- Görsel katmanlar saldırı izi ve düşman niyetini örtebilir. FX bütçesi yalnız performans değil okunabilirlik önceliği de taşımalı: gameplay-critical > hit/kombo > trail > ambient.
- `--write-movie` gerçek zamanlı FPS kanıtı değildir; görsel determinism için kullanılır. Performans ayrıca normal çalıştırmada ölçülmeli.
- Git yok. Değişiklik öncesi yalnız hedef dosyalar `yedek/oncesi-tasarim/` altında göreli yapıyla korunmalı; toplu silme/geri yazma yapılmamalı.

## Frontend/UI Tasarım Notları

- Discover/Audit: çalışan Godot uygulaması açılmadı; mevcut UI statik koddan `Label + VBoxContainer + Button + LineEdit` olarak görüldü. Render, focus, taşma ve renk kontrastı doğrulanmadı.
- Tasarım yönü: sıcak ana ışık + soğuk ortam + `#20253B` alacakaranlık; gameplay izleri arena motifinden daha parlak; takım rengi ve düşman tipi yalnız renge değil siluet/aksesuar/hareket ipucuna da dayanır.
- Web `frontend_contract.md`/mock servis uygun değil; UI veri kaynağı mevcut yerel/ENet oyun durumudur. Doğrulanacak durum sözleşmesi ATDD'deki kamera, ağ hatası, partial asset, boş hedef ve FX drop satırlarıdır.
- Verify aşamasında web viewport yerine 1280×720 ve 1920×1080 Godot film kareleri; center/edge/corner/return ile normal hit/combo/death/FX patlaması akışları kullanılır.
- Rendered UI/görsel değişiklik olduğu için sonraki verify adımında görsel doğrulama N/A değildir.

## ECC Danışman Notları

- Koşul vardı: yeni saf yardımcı modül sınırları.
- `ecc-architect` salt-okunur danışman çağrısı thread-store/model-context hatası nedeniyle başlatılamadı. Ayrı dosya veya danışman çıktısı üretilmedi; plan gerçek kod keşfi ve ATDD sözleşmesine göre hazırlandı.

## Open Questions

1. Hedef performans donanımının CPU, GPU ve RAM özellikleri nedir? Netleşmezse AC-25 yalnız mevcut Windows makinesinde ölçülüp donanım bilgisiyle raporlanacak.
2. Windows'ta kullanılacak Godot 4.8 executable/komut adı ve `--write-movie` codec, çıktı biçimi, FPS ve süre parametreleri nedir?
3. Tam tepe görünümünde direkler için saydam shader mı, görünürlük katmanı mı tercih edilmeli? Saf kamera kapsamı ikisinden bağımsız; görsel implementasyon kararı gerekir.
4. 85° kamerada 120° görüş konisi dışındaki düşmanlar tamamen gizli mi kalmalı, düşük opaklıklı siluet/gölge olarak mı sunulmalı?
5. Son görsel onayı kullanıcı mı verecek, başka ürün sahibi mi?

Çözülen ATDD unknown'ları: özellik bayrakları CLI argümanları; fallbackler çalışma zamanında primitive mesh; kamera sarsıntısı ayrı feature flag; test komutu kullanıcı tarafından `godot --headless --path godot -s res://tests/calistir.gd` olarak sabitlendi.

## Açık Soruların Cevapları (Claude, orkestratör — mevcut oturum bilgisinden)
1. Hedef donanım: geliştirici makinesi, NVIDIA RTX 4060 Laptop, Vulkan Forward+; test çözünürlüğü 1280x720 (project.godot varsayılanı). 60 FPS hedefi bu makine için.
2. Godot: `C:\Users\kuyus\AppData\Local\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.8-stable_win64_console.exe` (console sürümü). E2E komutu: host `--path godot --write-movie <dizin>/host.png --fixed-fps 30 --quit-after 600 -- --host --demo --demo-kose`, istemci aynısı `-- --join 127.0.0.1 --demo`. Headless test: `--headless --path godot -s res://tests/calistir.gd`.
3. Direk saydamlaştırma: kameradan oyuncuya ışın/segment ile kesişen direğin malzemesini alfa 0.25'e indir (material_override, TRANSPARENCY_ALPHA), kesişme bitince 0.2 sn'de geri getir.
4. Görüş konisi dışındaki düşmanlar: mevcut oyun kuralı korunur — görünmez kalırlar (kullanıcı bunu açıkça istedi). Kamera tepeye çıksa da görünürlük kuralı değişmez.
5. Görsel onay: kullanıcı (proje sahibi); otomatik kontrol = Claude'un kare görüntüsü incelemesi.
