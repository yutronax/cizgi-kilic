# Plan — dovus-sistemi
_Reference: `atdd.md`_

Frontend-pipeline: tetiklendi (`Görsel/UI kriteri` dolu). Godot sahnesi tarayıcı/Playwright ile açılamadığı için mevcut HUD bu adımda görsel olarak doğrulanmadı; doğrulama, uygulama sonrasındaki Godot ekran görüntüsü/kaydı + `vision-test` kapısına bırakıldı. Ayrı web mock/servis sözleşmesi yoktur; HUD doğrudan host-yetkili dövüş durumunu gösterir.

## Kapsam Kararları

- X kombo tamamen kaldırılacak. AC-14 yalnız iki hiper saldırının bağımsız çözümlendiğini kanıtlayacak; özel kesişim/patlama kodu yaşamayacak.
- Yaw için hostun son yetkili yönünden izin verilen fark `PI / 2` (90°) olarak sabitlenecek. NaN/±INF ayrıca reddedilecek.
- AC-18 için hostta yerel oyuncu durum deposu + `oyuncu_dovus_durumu_degisti(yuk)` sinyali + authority RPC yayını birlikte kullanılacak. Faz 2 kodu sinyali/durumu okuyabilecek; peer'lar aynı RPC yükünü alacak.
- Bir saldırı yay içindeki birden fazla hedefe vurabilir; `(peer_id, sequence, hedef_id)` aynı saldırıda tek isabet anahtarıdır.
- Blok kırılması için yeni animasyon/ses varlığı eklenmeyecek; zorunlu 1,0 sn kilit, HUD `BLOK` kapanışı ve mevcut efekt altyapısıyla geri bildirim yeterlidir.
- Hiper hareketi çarpışmada kalan mesafeyi iptal eder; duvar boyunca kayma eklenmez. Host yatay hareketi her durumda 4 m/0,35 sn ile sınırlar.
- Mevcut düşman deposu HP taşımıyor. `sunucu_dusman` kayıtlarına can eklenip 25/40 hasar hostta uygulanacak; can sıfırda mevcut ölüm/skor yayını kullanılacak.

## Silinecekler

| Dosya / alan | Silinecek kapsam | AC | Alan |
|---|---|---|---|
| `godot/hareket_kaydi.gd` | Dosyanın tamamı: çizgi örnekleme/doğrulama, üç slot, kayıt JSON'u, eski cooldown ve X-kombo yardımcıları | AC-15, AC-16 | backend |
| `godot/dojo_kutusu.gd` | Dosyanın tamamı: dojo çizim kutusu, canlı çizim, slot önizleme ve düğmeler | AC-15 | frontend |
| `godot/main.gd` | `HAREKET`/`DOJO_KUTU` preload'ları; dojo/slot/kayıt değişkenleri; `user://hareketler_v1.json` okuma-yazma; 1/2/3 ve Tab-dojo girdileri; hareket yol/RPC/ack kodu; canlı çizim ve rollback bayrağı; X-kombo sabitleri, durumu, patlama/FX dalı; eski HUD ipuçları | AC-14, AC-15, AC-16 | mixed |
| `godot/tests/calistir.gd` | `_hareket_testleri`, `_hareket_yeni_testleri`, `_dojo_kutu_testleri`, `_dojo_yerlesim_testleri`, `_dojo_sahne_testi` ve yalnız bu grupların yardımcı/sabit/çağrıları; X-kombo, 1/2/3, hareket RPC, çizim, dojo, kayıt ve canlı çizim rollback vakaları | AC-14, AC-15, AC-16 | backend |

Kamera, efekt, varlık, bellek/sızıntı, fare-yaw ve kaldırılan sisteme bağlı olmayan tüm mevcut testler korunacak.

## Files to Modify

| File | Why | Risk | Alan |
|---|---|---|---|
| `godot/main.gd` | Girdi → host doğrulama → atomik çözümleme → sonuç/durum yayını akışını kurmak; stamina/blok/HUD/hasar ve hiper hareketini bağlamak; eski sistemi kaldırmak | high | mixed |
| `godot/main.tscn` | Gerekirse stamina çubuğu, sayısal değer, `BLOK` ve 0,8 sn hiper-ret metni için sahne düğümleri; kodla kurulan mevcut CanvasLayer tercih edilirse değişiklik gerekmeyebilir | medium | frontend |
| `godot/project.godot` | Sol/sağ fare, Shift ve Space eşlemelerini doğrulamak; mevcut fiziksel girdi yeterliyse yeni action eklememek | low | mixed |
| `godot/tests/calistir.gd` | Kaldırılan testleri silmek; her davranış sözleşmesi satırını ve özellikle Critical + AC-S1..S6 dallarını doğrudan tetikleyen RED testleri eklemek | high | backend |
| `godot/LISANSLAR.md` | Gerçekten uyarlanan MIT kaynağına mevcut atfı doğrulamak/güncellemek | low | backend |

## New Files

| File | Purpose | Alan |
|---|---|---|
| `godot/dovus.gd` | Sahnesiz `RefCounted` saf/static kurallar: stamina güncelle/harca; çift tık ayrımı; normal/hiper yay-isabet hesabı; blok açısı/kırılma; host istek doğrulama; sonuç sözlüğü/log üretimi | backend |
| `artifacts/dovus-sistemi/test_diff.md` | Test → AC izlenebilirliği, silinen test grupları ve beklenen RED nedenleri | backend |

`godot/dovus.gd` bu RED adımında oluşturulmayacak; `code-copilot` aşamasında yazılacak.

## Önerilen `godot/dovus.gd` API'si

| Saf/static fonksiyon | Sözleşme | Referans uyarlaması |
|---|---|---|
| `stamina_guncelle(stamina, son_harcama, simdi, dt, kosuyor)` | 0..100 clamp; koşuda 15/sn tüketim; 0,75 sn gecikmeden sonra 20/sn yenilenme | `scripts/PlayerTemplate.gd::_physics_process` içindeki sprint/yürüme durum ayrımı uyarlanır; sayısal stamina/regen proje glue'sudur |
| `stamina_harca(stamina, maliyet)` | Negatife düşmeden atomik `{basarili, stamina}` | `scripts/PlayerTemplate.gd::roll` ve `bigattack` eylem kapıları/dash davranışı uyarlanır; maliyet doğrulaması glue |
| `tik_ayir(ilk_tik, ikinci_tik, stamina, uygun)` | 250 ms içinde ve host stamina `>50` ise hiper; pencere dışı iki ayrı normal; aynı girişten iki hasar yok | `scripts/PlayerTemplate.gd::attack1`, `attack2`, `bigattack` saldırı geçişleri/pencere fikri uyarlanır |
| `yayda_hedefler(konum, ileri, hedefler, menzil, toplam_aci)` | Yatay düzlemde normal 2,2 m/100° ve hiper isabet kümesi; hedef başına tek isabet | `scripts/PlayerTemplate.gd::attack1`/`bigattack` saldırı türü ayrımı uyarlanır; geometrik yay hesabı glue |
| `blok_darbesi(blok_aktif, stamina, oyuncu_ileri, darbe_yonu, tam_hasar)` | 120° içinde 20 stamina ile tam kesme; `<20` blok kırılması + 1 sn kilit; koni dışında tam hasar/maliyetsiz | Referans repoda blok fonksiyonu yok; `# Uyarlandı: YOK — glue` zorunlu |
| `host_istek_dogrula(istek, peer_id, host_durum, simdi)` | Yalnız `tip/yaw/sequence`; tip, sonlu ve ≤90° yaw, monoton sequence, durum geçişi, sıklık, host stamina ve hiper 4 m/0,35 sn sınırı | `scripts/PlayerTemplate.gd::roll`, `attack1`, `bigattack`, `_physics_process` eylem/durum kapıları uyarlanır; RPC güvenliği glue |
| `hiper_hedef_konum(baslangic, ileri, fizik_siniri)` | Yatay en çok 4 m; en çok 0,35 sn; istemci konumu yok sayılır; çarpışmada kalan mesafe iptal | `scripts/PlayerTemplate.gd::bigattack` (`horizontal_velocity = direction * dash_power`) ve `roll` dash davranışı uyarlanır |
| `oyuncu_durum_yuku(peer_id, durum)` | AC-18'deki beş alanı tam üretir; ret son saldırı alanlarını değiştirmez | Glue; referansta ağ/yayın yok |
| `sonuc_red(reason, ek)` / `sonuc_ok(tip, ...)` | Davranış sözleşmesindeki tam sözlük ve logları üretir; sessiz başarı yok | Glue |

AC-22 gereği her uyarlanmış fonksiyonun üstünde gerçek `scripts/PlayerTemplate.gd` yolu ve fonksiyon adı; özgün güvenlik/ağ/geometri glue'sunda `Uyarlandı: YOK` notu bulunacak. Referansta blok veya stamina sistemi bulunmadığından planda sahte kaynak gösterilmeyecek.

## `main.gd` Değişiklikleri

1. `DOVUS := preload("res://dovus.gd")`; hostta peer başına stamina, blok, kilit, son saldırı, son harcama, son sequence ve sıklık zamanlarını tutan sınırlı sözlükler.
2. `_unhandled_input`: tek/çift sol tık hazırlığı, sağ tık blok başla/bitir, Shift koşu ve Space atılma. 1/2/3, Tab-dojo ve canlı çizim dalları yok.
3. Tek `@rpc("any_peer", "reliable") dovus_iste(tip, yaw, sequence)`; gönderen yalnız `multiplayer.get_remote_sender_id()` ile alınır. İstemci stamina/hasar/konum/hedef gönderemez.
4. Host işleyicisi saf doğrulamayı çağırır; geçici durumun snapshot'ını alır; hareket, stamina, hasar, hedef HP ve saldırı zamanını tek işlemde uygular; ara hata halinde tümünü geri yükler.
5. Düşman kayıtlarına can eklenir; yay içindeki hedefler bir saldırıda bir kez 25/40 hasar alır; sıfır can mevcut ölüm/skor/FX yolunu kullanır.
6. Authority sonuç RPC'si bütün peer'lara aynı `SALDIRI_OK`/`SALDIRI_RED` veya blok sonucunu yollar. Reddedilen eylem son saldırı türü/zamanını değiştirmez.
7. `oyuncu_dovus_durumu_degisti` sinyali + yerel okunabilir durum deposu + authority RPC AC-18 yükünü paylaşır.
8. Mevcut HUD CanvasLayer'ına stamina barı/sayı, `BLOK`, kırmızı titreşim ve 0,8 sn tam uyarı metni eklenir. Kamera/FX/varlık yolları korunur.
9. `user://hareketler_v1.json` sabiti ve tüm FileAccess çağrıları silinir; dosya ne okunur, ne yazılır, ne silinir.

## Güvenlik Kontrol Yolları

| Kontrol | Aynı girdiye ulaşan yollar | Uygulama noktası |
|---|---|---|
| Peer kimliği / izinli yük | normal, hiper, blok başla, blok bitir; hostun yerel çağrısı ve uzak RPC | RPC sınırında peer kimliği çıkarılır; saf doğrulayıcı yalnız izinli anahtarları kabul eder |
| Sıklık | normal 0,55 sn; hiper 0,35 sn; kabul ve önceki ret sonrası tekrar | Host durumundaki zamanlar üzerinden, herhangi hareket/hasardan önce |
| Host stamina | hiper, koşu, Space, başarılı blok; yetersiz ve yeterli dallar | Tek host deposunda; istemci alanları yok sayılmaz, yükte bulunursa istek reddedilir |
| Yaw | dört eylem türü; NaN, ±INF, >90° fark | Host doğrulamasında, durum geçişi ve isabetten önce |
| Durum makinesi | yinelenen blok başla/bitir; blok/kilit sırasında saldırı | Host blok/kilit durumundan doğrulanır; istemci iddiası kullanılmaz |
| Hiper mesafesi | normal kabul, hiper kabul, istemci konum sıçraması, fizik çarpışması | Host başlangıç konumundan hesaplanır; 4 m/0,35 sn clamp, istemci konumu yükte yasak |
| Sequence replay | kabul edilmiş, reddedilmiş, eşit veya azalan sequence | Her sonuçta son görülen sequence güncellenir; eylem uygulanmadan önce monotonluk kontrolü |
| Atomiklik | hareket başladıktan sonra hedef/hasar/yayın hatası; sonuçsuz işlem | Snapshot → uygula → açık OK/RED; hata halinde tüm yetkili alanlar restore edilir |

## AC → Uygulama/Test Eşlemesi

| AC | Planlanan doğrudan test odağı |
|---|---|
| AC-1..3 | 250 ms sınırı, tek normal, zamanında hiper, pencere dışı yeni giriş; 2,2 m/100°, 25/40 hasar, 0,45/0,55/0,35 süreleri |
| AC-4..7 | dört stamina maliyeti, clamp, 0,75 sn gecikme/20 sn regen, `50` ve `51` hiper sınırı, koşu/Space yetersizliği |
| AC-8..11 | 120° sınırı, 20 stamina, 2 m/sn, 19/20 sınırında kırılma, arka darbe, blokta saldırı reddi |
| AC-12..13 | izinli yük alanları, RPC peer kimliği, istemci iddialarının reddi, host hesaplı/yayınlı sonuç eşitliği |
| AC-14..16 | iki hiperin bağımsız sonucu; eski dojo/hareket/X/1-2-3/bayrak API'lerinin yokluğu; eski user dosyasına sıfır erişim |
| AC-17..19 | HUD değerleri/`BLOK`/uyarı; tam AC-18 yükü; normal ve hiper `hit_count=0` açık başarı |
| AC-20..21 | kısmi hareket sonrası tam rollback; sonuçsuz işlemin tam `SALDIRI_RED` sonucu/logu |
| AC-S1..S6 | normal/hiper sıklığı; yalnız host stamina; NaN/±INF/>90° yaw; sahte blok geçişleri; 4 m/0,35 sn; kabul/ret sonrası replay ve azalan sequence |
| AC-22 | Her yeni/uyarlanmış fonksiyonun tam kaynak/glue yorumunun statik kontrolü |

Davranış Sözleşmesi'nin 20 satırının her biri ayrı vaka alacak; kısmi başarı ve sonuçsuz işlem tek bir genel hata testine birleştirilmeyecek.

## Dependencies

- Korunacak: `godot/kamera_mantigi.gd`, mevcut oyuncu/düşman sahneleri, görsel RPC dedup/FX kayıtları, ölüm/skor akışı, headless `godot/tests/calistir.gd` vaka düzeni.
- Silinecek bağımlılıklar: `hareket_kaydi.gd`, `dojo_kutusu.gd`, hareket JSON'u, çizgi geometrisi ve X-kombo görseli.
- MIT kaynak: yalnız `artifacts/samuray-yaratik/referans/repolar/Third-Person-Controller---Godot-Souls-like/scripts/PlayerTemplate.gd`; `attack1`, `attack2`, `bigattack`, `roll`, `_physics_process`.
- Frontend/UI: web route/component/mock yok. Godot HUD verisi authority durumundan beslenir; görsel doğrulama uygulama sonrası yapılır.

## Migration Required?

No. Kalıcı veri şeması yok. Eski `user://hareketler_v1.json` özellikle dönüştürülmeyecek, okunmayacak, yazılmayacak veya silinmeyecek.

## Risks

- İlk tık görseli ile 250 ms sonra host kararı ayrışabilir; sequence ile hazırlık/sonuç eşlenmeli.
- Normal ve hiper sıklık sayaçlarının farklı olması yarış yaratabilir; doğrulama tek host fonksiyonunda seri uygulanmalı.
- Snapshot eksik olursa hiper sırasında stamina/hareket/HP kısmi kalabilir; rollback testi tüm alanları karşılaştırmalı.
- Sequence yalnız kabulde güncellenirse reddedilmiş paket replay edilebilir; kabul ve ret birlikte kaydedilmeli.
- GDScript sözlükleri sınırsız büyüyebilir; peer ayrılışında temizlenmeli, yalnız son sequence/zaman tutulmalı.
- Referans Godot 3 `KinematicBody` API'si kullanır; Godot 4.8'e kod kopyalamak yerine yalnız davranış uyarlanmalı.
- `main.gd` monolitiktir; dojo kaldırırken kamera/FX/varlık/sızıntı testlerinin korunması zorunlu.
- Headless testler HUD animasyonunun görsel yeterliliğini kanıtlamaz; verify aşamasında ekran kaydı/kare gerekir.

## ECC Danışman Notları

Koşul yok. Yeni dosya ayrı bir saf kural modülüdür; dış entegrasyon, migration veya çoklu backend/frontend/devops mimarisi yoktur.

## Open Questions

Yok. `atdd.md` Unknowns maddeleri yukarıdaki “Kapsam Kararları” ile plan düzeyinde kapatıldı.

