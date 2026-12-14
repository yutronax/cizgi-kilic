---
task_slug: oyun-tasarim-iyilestirme
jira_id: yok
threat_model: not-applicable
priority: critical
coverage_target: 85
performance_target: "1080p host+1 istemci normal savaşta >=60 FPS; efekt patlamasında anlık minimum >=50 FPS"
memory_target: "<512 MB süreç başına; efekt havuzları belirtilen üst sınırları aşmaz"
test_strategy:
  unit: 10
  integration: 30
  e2e: 60
affected_modules:
  - godot/main.gd
  - blender/varliklar.py
  - godot/project.godot
  - godot/assets/arena.glb
  - godot/assets/oyuncu.glb
  - godot/assets/katana.glb
  - godot/assets/dusman_kup.glb
  - godot/assets/dusman_piramit.glb
  - godot/main.tscn
  - godot altında eklenecek görsel kaynaklar ve test yardımcıları
---

> Taslak: Codex (atdd-taslak), denetim: Claude. Araştırma: Gemini (gemini.md) + Manus (manus.md). Notion mirror: atlandı (Jira/Notion bağlantısı yok).


# ATDD - oyun-tasarim-iyilestirme

## Jira Kaynağı

Jira bağlantısı bu oturumda yetkilendirilmemiştir. `jira-sync` bu nedenle atlandı; Jira issue'su oluşturulmadı ve `jira_id: yok` olarak kaydedildi.

User Story (Jira'dan birebir, varsa): Yok.

AC (Jira'dan birebir, varsa): Yok.

## Persona

1-4 kişilik co-op arena oyunlarını kısa oturumlarda oynayan, hızlı ve okunaklı aksiyon bekleyen PC oyuncuları. Mevcut prototip ENet üzerinden en fazla dört oyuncuyu desteklemekte ve fareyle çizilen bir rotayı kılıç savuruşuna dönüştürmektedir.

## Hedef (Neden)

Arena kenarlarında ve özellikle köşelerde oluşan görüş kaybını, kamerayı tam tepe görünümüne yaklaştırarak gidermek; mevcut çizgi-kılıç ve X kombo mekaniklerini değiştirmeden görsel okunaklılığı, vuruş hissini, karakter/düşman ayrımını ve co-op geri bildirimini güçlendirmek.

Koddan çıkarılan mevcut davranış:

- `godot/main.gd::_ready`, kamerayı `Vector3(0, 7.5, 7.5)` ofseti, `55°` FOV ve `-45°` pitch ile oluşturur.
- `godot/main.gd::_process`, yerel kamerayı yalnızca yerel oyuncuya doğru `KAMERA_YUMUSAKLIK = 6.0` katsayısıyla lerp eder; kenar veya köşe mesafesine göre kamera modu değiştirmez.
- Oyuncu konumu yarıçapı `11.0` olan daireyle sınırlandırılır; Blender arenası sekizgen ve yarıçapı `12` olduğundan hareket sınırı gerçek sekizgen kenar uzaklığıyla hesaplanmamaktadır.
- `_unhandled_input`, çizgi noktalarını yerel oyuncunun görüş konisi ve menziliyle sınırlar; `kesim_iste`, host üzerinde noktaları `MENZIL + 1.0` sınırıyla yeniden doğrular.
- `_sunucu_adim` düşman doğumunu, hareketini, ortak canı ve skoru host üzerinde yönetir.
- `kesim_iste` hasar, ölüm ve X kombo sonucunu host üzerinde belirler.
- `durum`, `savur` ve `kombo_goster` RPC'leri `authority` olarak tanımlıdır; istemciler görsel sonucu uygular.
- `kombo_goster` yalnızca genişleyen altın renkli bir torus üretir; efekt bütçesi/havuzu bulunmaz.
- `_gorus_uygula`, 120° görüş konisi veya 1,5 m yakınlık dışında kalan düşmanları tamamen gizler.
- `_cizgiyi_goster`, çizilen rotayı beyaz ve gölgesiz bir `LINE_STRIP` olarak gösterir.
- `blender/varliklar.py`, chibi oyuncu, katana, küp/piramit düşmanlar ve tek renkli sekizgen zemin ile sekiz gri direk üretir.
- `godot/project.godot`, Godot 4.4, 1280×720 pencere ve `res://main.tscn` başlangıç sahnesini tanımlar.

## User Story

As a hızlı ve okunaklı co-op aksiyon bekleyen PC oyuncusu  
I want arena kenarına veya köşesine yaklaştığımda kameranın yumuşak biçimde tam tepe görünümüne geçmesini ve saldırıların, düşmanların, ortak canın ve komboların belirgin görsel geri bildirim vermesini  
So that görüşümü kaybetmeden konumumu, tehlikeleri ve takım arkadaşlarımla yaptığım eylemlerin sonucunu anlayabileyim.

## Acceptance Criteria (Given-When-Then, önceliklendirilmiş)

1. **AC-1 [Critical]** Given yerel oyuncu arena merkezinde ve en yakın sekizgen kenarına 5 m veya daha uzaktayken, When kamera onu takip ederken, Then kamera hedefi 45° aşağı bakış, 10 m yükseklik ve 58° FOV merkez değerlerini kullanmalı; geçiş veya sarsıntı üretmemeli.

2. **AC-2 [Critical]** Given yerel oyuncunun en yakın arena kenarına mesafesi 5 m altına düştüğünde, When kenar modu tetiklendiğinde, Then kamera yaklaşık 0,4 saniyelik cubic ease-out geçişle kenar değerlerine ilerlemeli ve 2,5 m mesafede 16 m yükseklik, yaklaşık 85° aşağı bakış ve 68° FOV değerlerine ulaşmalıdır.

3. **AC-3 [Critical]** Given yerel oyuncu sekizgenin bir köşesinde iki komşu kenara da 2,5 m veya daha yakınken, When kamera hedefi hesaplandığında, Then iki kenara olan mesafe birlikte değerlendirilerek maksimum tepe görünümü öncelikli uygulanmalı; oyuncu, yakın tehlikeler ve geçilebilir arena alanı kadrajda kalmalıdır.

4. **AC-4 [Critical]** Given oyuncu kenar eşiği çevresinde hızla ileri-geri hareket ederken, When mesafe art arda 5 m çevresini geçtiğinde, Then kenar moduna giriş 5,0 m ve çıkış 5,75 m eşiğiyle yapılmalı; tek karelik mod değişimi, titreşim veya kamera zıplaması oluşmamalı ve `CAMERA_MODE edge_enter|edge_exit distance=<değer>` kaydı yazılmalıdır.

5. **AC-5 [Critical]** Given oyuncu atılma ile merkezden kenara veya köşeye fırlarken, When konumu tek geçiş içinde kamera eşiklerini aşarsa, Then kamera hedef modu aynı karede güncellenmeli fakat konum/açı/FOV yaklaşık 0,4 saniyelik yumuşatma ile ilerlemeli; kamera kesilmemeli ve oyuncu kadraj dışına çıkmamalıdır.

6. **AC-6 [High]** Given oyuncu kenar veya köşe modundan güvenli bölgeye dönerken, When en yakın kenar mesafesi 5,75 m üzerine çıktığında, Then kamera merkez değerlerine yaklaşık 0,6 saniyede yumuşak biçimde dönmelidir.

7. **AC-7 [High]** Given host ve en az bir istemci aynı oturumdayken, When oyuncular farklı konumlara hareket ettiğinde, Then her süreçte kamera yalnızca o sürecin yerel oyuncusunu takip etmeli; kamera ve ekran sarsıntısı RPC ile çoğaltılmamalı ve ağ simülasyonunu etkilememelidir.

8. **AC-8 [Critical]** Given istemci bir kesim rotası gönderdiğinde, When `kesim_iste` çağrısı hostta işlendiğinde, Then hasar, ölüm, kesilme sonucu ve kombo host tarafından belirlenmeli; istemciden gelen her nokta için mevcut `MENZIL + 1.0` doğrulaması korunmalı ve iki geçerli noktadan az kalan istek hiçbir hasar veya görsel olay üretmemelidir.

9. **AC-9 [Critical]** Given yeni ölüm, kesilme açısı, kombo veya isabet görsel olay RPC'leri eklenmişse, When bir istemci bunları doğrudan çağırmayı denediğinde, Then RPC `authority` dışındaki göndericiyi kabul etmemeli; skor, ortak can, düşman durumu veya diğer istemcilerin görsel durumu değişmemeli ve `VISUAL_RPC_REJECT event=<ad> sender=<peer_id> reason=non_authority` kaydı yazılmalıdır.

10. **AC-10 [High]** Given geçerli bir host kesimi düşmana isabet ettiğinde, When host ölüm sonucunu yayınladığında, Then tüm bağlı süreçler aynı düşman kimliğini aynı kesilme açısıyla ölü görmeli; istemciler trail, parıltı, parçacık ve sınırlı kamera sarsıntısını yerel üretmelidir.

11. **AC-11 [High]** Given normal bir düşman isabeti veya X kombo oluştuğunda, When görsel geri bildirim oynatıldığında, Then normal isabette 0,04-0,06 sn yerel hit-stop ve yaklaşık 0,08 sn hafif sarsıntı; komboda 0,08-0,12 sn yerel hit-stop ve yaklaşık 0,16 sn daha güçlü sarsıntı uygulanmalı; kamera, HUD ve ağ simülasyonu bütünüyle durdurulmamalıdır.

12. **AC-12 [High]** Given oyuncu saldırı çizgisini çizer, bırakır ve bir hedefe isabet ettirirse, When çizgi-kılıç geri bildirimi gösterildiğinde, Then çizim rotası ince ve yön belirten, savuruş izi daha kalın/parlak, isabet karesi kısa beyaz parıltılı ve kuyruk oyuncu rengine dönen katmanlı bir görsel olmalıdır.

13. **AC-13 [High]** Given iki farklı oyuncunun geçerli çizgileri 0,4 saniye içinde kesiştiğinde, When host `_kesisim` sonucunu doğruladığında, Then X kombo host tarafından bir kez oluşturulmalı; beyaz-altın X biçimli patlama bütün süreçlerde aynı dünya noktasında görünmeli ve skor/ölüm sonucu tutarlı olmalıdır.

14. **AC-14 [High]** Given arena ve aydınlatma yüklenirken, When yeni sanat yönü uygulanırsa, Then zemin merkez/çevre/direk tabanı katmanlarına ayrılmalı; iç kenar halkası görünmeli; ana ışık yaklaşık `#FFD39A`, ortam soğuk mavi-mor, arka plan yaklaşık `#20253B` alacakaranlık gradyanı olmalı ve saldırı izleri zemin motiflerinden daha parlak görünmelidir.

15. **AC-15 [High]** Given oyuncular ve mevcut iki düşman tipi aynı karede görünürken, When görüntü 1280×720 veya 1080p olarak incelendiğinde, Then oyuncular takım rengi, şapka bandı/omuz şalı ve ayak yön halkasıyla; yavaş kırmızı düşman taş maske/kırmızı çatlak/ağır uyarıyla; hızlı sarı düşman sivri siluet/turuncu yüzey/toz iziyle birbirinden ayırt edilmelidir.

16. **AC-16 [High]** Given ortak can, atılma ve kombo durumu değişirken, When HUD güncellenirse, Then ortak can ve atılma durumu okunaklı kalmalı; düşük can uyarısı kısa ve kontrollü olmalı; kalıcı kırmızı ekran filtresi kullanılmamalı ve kombo fırsatı ayrı, kısa bir göstergeyle belirtilmelidir.

17. **AC-17 [High]** Given bir düşman ölüm sonucu aldığında, When ölüm görseli oynatılırsa, Then düşman kesim açısına göre iki kozmetik parçaya ayrılıp zıt yönlere hareket etmeli ve yaklaşık 1 saniye sonra temizlenmeli; gerçek düşman durumu yalnızca host sonucundan silinmelidir.

18. **AC-18 [Critical]** Given `oyuncu.glb`, `katana.glb`, `arena.glb` veya düşman GLB'lerinden biri yüklenemediğinde, When sahne başlatıldığında veya varlık oluşturulduğunda, Then oyun çökmemeli; ilgili varlık için yerleşik primitive ya da bilinen güvenli model kullanılmalı ve yalnızca bir kez `ASSET_FALLBACK asset=<yol> fallback=<ad>` kaydı yazılmalıdır.

19. **AC-19 [High]** Given varlıkların yalnızca bir bölümü başarıyla yüklendiğinde, When sahne kurulumu tamamlandığında, Then başarılı varlıklar korunmalı, başarısız olanlar tek tek fallback ile değiştirilmeli; oyun oynanabilir kalmalı ve `ASSET_PARTIAL_SUCCESS loaded=<n> fallback=<n> failed=<n>` kaydı yazılmalıdır.

20. **AC-20 [High]** Given host oluşturulamıyor, istemci bağlanamıyor veya bağlantı çalışma sırasında kopuyorsa, When ağ durumu değiştiğinde, Then süreç çökmemeli; kullanıcıya açık durum gösterilmeli, yeni istemci girdisi host sonucu gibi uygulanmamalı ve sırasıyla `NETWORK_HOST_FAILED`, `NETWORK_JOIN_FAILED` veya `NETWORK_DISCONNECTED peer=<id>` kaydı yazılmalıdır.

21. **AC-21 [Critical]** Given yoğun kombo ve ölüm efektleri aynı anda tetiklendiğinde, When efekt sınırları aşılmak üzereyken, Then en fazla 256 aktif parçacık, oyuncu başına 24 trail segmenti, 8 isabet parıltısı ve 6 ölüm parçası aktif olmalı; en eski veya düşük öncelikli kozmetik efekt düşürülmeli, sarsıntı genliği üst sınırda birleştirilmeli ve `FX_BUDGET_DROP type=<tip> active=<n> limit=<n>` kaydı yazılmalıdır.

22. **AC-22 [Medium]** Given kamera için izlenecek yerel oyuncu veya geçerli odak noktası hesaplanamadığında, When kamera güncellemesi çalıştığında, Then son geçerli kamera dönüşümü korunmalı, başarı iddiası üretilmemeli ve `CAMERA_TARGET_UNAVAILABLE action=keep_last_valid` kaydı yazılmalıdır.

23. **AC-23 [High]** Given `--demo-kose` argümanıyla host başlatıldığında, When otomatik demo çalıştığında, Then host oyuncusu deterministik biçimde merkezden bir kenara ve ardından bir köşeye yürütülmeli/atılmalı; giriş, tam tepe ve çıkış kameraları `--write-movie` çıktısında görülebilmeli ve `DEMO_KOSE phase=center|edge|corner|return` kayıtları üretilmelidir.

24. **AC-24 [High]** Given host `--host --demo --demo-kose` ve istemci `--join 127.0.0.1 --demo` ile ayrı `--write-movie` kayıtları alırken, When senaryo tamamlandığında, Then her iki süreç sıfır Godot script hatasıyla bitmeli; host ve istemcide düşman ölüm kimlikleri, kesilme açıları ve kombo noktaları tutarlı olmalıdır.

25. **AC-25 [High]** Given hedef donanımda 1080p host ve bir istemci normal savaş yürütürken, When FPS ölçülürse, Then normal savaş en az 60 FPS olmalı; yoğun efekt patlaması anlık olarak 50 FPS altına düşmemeli ve efekt yoğunluğu azaldığında 1 saniye içinde 60 FPS hedefine dönmelidir.

26. **AC-26 [Medium]** Given yeni görsel katmanlardan biri sorunlu veya beğenilmemişken, When ilgili özellik bayrağı kapatıldığında, Then kamera, ışık/palet, parçacıklar, ölüm parçalama ve HUD birbirinden bağımsız devre dışı kalmalı; temel hareket, mevcut kesim, host otoritesi ve ağ akışı çalışmaya devam etmelidir.

## Threat Model

Tetikleyici yok — değerlendirilen tetikleyiciler: kimlik doğrulama/yetkilendirme, dosya yükleme, ödeme/finansal işlem, kişisel veri, yeni HTTP/API ucu, kullanıcı tarafından çalıştırılan kod ve ayrıcalıklı yönetim işlemi. Hiçbiri uymadı çünkü değişiklik kamera ve görsel sunum katmanıyla sınırlıdır.

Savunma koşulları AC-8 ve AC-9'da ayrıca sabitlenmiştir: yeni görsel olay RPC'leri yalnızca `authority` tarafından çağrılabilir olmalı ve istemciden gelen kesim noktalarının mevcut host taraflı menzil doğrulaması korunmalıdır.

## Davranış Sözleşmesi (hangi durumda ne döner)

| # | Durum | Dönen değer / durum kodu | Yan etki | Kullanıcı ne görür | AC |
|---|---|---|---|---|---|
| 1 | Happy path: merkezden kenara ve köşeye ilerleme | Kamera modu sırasıyla `CENTER`, `EDGE`, `TOP_DOWN`; hedefler `45°/10 m/58°`, ara değerler, `85°/16 m/68°` | Yalnızca yerel kamera dönüşümü ve FOV değişir | Kesintisiz biçimde tam tepe görünümüne yaklaşan kamera; log: `CAMERA_MODE mode=<CENTER\|EDGE\|TOP_DOWN> distance=<m>` | AC-1, AC-2, AC-3 |
| 2 | Asset yüklenemez | Sahne kurulumu devam eder; ilgili kaynak için primitive/güvenli model döner | Eksik varlık fallback ile değiştirilir | Oyun oynanabilir; log: `ASSET_FALLBACK asset=<yol> fallback=<ad>` | AC-18 |
| 3 | Bağlantı yok veya host oluşturulamaz | `_kur` başarısızsa ağ durumu `HOST_FAILED`; çevrimdışı başlangıçta menü kullanılabilir kalır | Host oyuncusu/otoriter simülasyon başlatılmaz | “Sunucu açılamadı”; log: `NETWORK_HOST_FAILED port=7777 code=<kod>` | AC-20 |
| 4 | İstemci bağlanamaz | Ağ durumu `JOIN_FAILED`; yerel süreç çalışmaya devam eder | Uzak oyuncu oluşturulmaz, menü yeniden erişilebilir olur | “Bağlanılamadı”; log: `NETWORK_JOIN_FAILED host=<ip> port=7777 code=<kod>` | AC-20 |
| 5 | Bağlantı çalışma sırasında kopar | Ağ durumu `DISCONNECTED`; son uzak durum yeni host sonucu gibi işlenmez | Yerel kamera korunur, ağ girdileri durdurulur, güvenli menü/yeniden bağlanma durumu açılır | Bağlantı kesildi bildirimi; log: `NETWORK_DISCONNECTED peer=<id>` | AC-20 |
| 6 | Efekt patlaması performans sınırına ulaşır | Yeni düşük öncelikli efekt için `DROPPED`, kritik görsel olay için mevcut en eski kozmetik efekt geri dönüştürülür | Havuz sınırları aşılmaz; sarsıntılar üst sınırda birleştirilir | Temel isabet ve kombo okunur, fazla kozmetik azalır; log: `FX_BUDGET_DROP type=<tip> active=<n> limit=<n>` | AC-21, AC-25 |
| 7 | Hızlı kenar gidip-gelme | 5,0 m giriş ve 5,75 m çıkış histerezisi; aradaki mesafede mevcut mod korunur | Kamera modu kareler arasında salınmaz | Titreşimsiz kamera; log: `CAMERA_HYSTERESIS hold=<mod> distance=<m>` | AC-4 |
| 8 | Atılma ile kenara/köşeye fırlama | Hedef mod aynı karede güncellenir; dönüşüm 0,4 sn yumuşatılır | Atılma ve ağ simülasyonu değişmez | Oyuncu kadrajda kalır; log: `CAMERA_DASH_TRANSITION from=<mod> to=<mod> duration=0.4` | AC-5 |
| 9 | İstemci-host görsel tutarlılığı | Host sonucu `event_id`, düşman kimliği, dünya noktası ve kesilme açısıyla yayınlanır; istemci aynı kimlikle uygular | Hasar/skor yalnızca hostta değişir; görseller yerel üretilir | Host ve istemcide aynı ölüm/kombo sonucu; log: `VISUAL_EVENT_APPLIED event=<id> source=authority` | AC-7, AC-9, AC-10, AC-13, AC-24 |
| 10 | Kısmi başarı: bir GLB yüklendi, diğeri yüklenmedi | Sahne sonucu `PARTIAL_SUCCESS`; yüklenenler korunur, eksikler fallback alır | Yalnız başarısız varlıklar değiştirilir | Karışık fakat oynanabilir sahne; log: `ASSET_PARTIAL_SUCCESS loaded=<n> fallback=<n> failed=<n>` | AC-19 |
| 11 | Hiçbir şey yapılamadı ama hata yok: kamera hedefi hesaplanamadı | `NO_TARGET_KEEP_LAST_VALID`; son geçerli kamera durumu korunur | Kamera güncellemesi o kare için atlanır | Donma/zıplama olmadan son kadraj; log: `CAMERA_TARGET_UNAVAILABLE action=keep_last_valid` | AC-22 |
| 12 | İstemci menzil dışı veya yetersiz kesim noktaları gönderir | `REJECTED_INVALID_CUT`; geçerli nokta sayısı `<2` ise işlem sonlanır | Hasar, skor, `savur` veya görsel olay oluşmaz | Saldırı sonucu görülmez; log: `CUT_REJECTED sender=<id> reason=range_or_point_count valid=<n>` | AC-8 |
| 13 | Authority olmayan süreç yeni görsel RPC çağırır | `REJECTED_NON_AUTHORITY` | Oyun ve görsel durum değişmez | Sahte efekt görülmez; log: `VISUAL_RPC_REJECT event=<ad> sender=<peer_id> reason=non_authority` | AC-9 |
| 14 | Bir istemcide kozmetik efekt üretimi başarısız, host sonucu geçerli | Olay sonucu `APPLIED_WITHOUT_OPTIONAL_FX` | Skor/ölüm korunur; yalnız ilgili istemcide opsiyonel efekt atlanır | Oynanış sonucu tutarlı, efekt eksik; log: `VISUAL_PARTIAL_SUCCESS event=<id> skipped_fx=<tip>` | AC-10, AC-24 |
| 15 | Özellik bayrağı kapalı | İlgili katman `DISABLED_BY_FLAG`; temel davranış çalışır | Yalnız seçilen kamera/görsel katman devre dışı | Önceki güvenli sunum; log: `FEATURE_DISABLED flag=<ad>` | AC-26 |

Kısmi başarı: Başarılı varlıklar veya doğrulanmış host sonuçları geri alınmaz; başarısız kozmetik bileşen fallback/atlama ile açıkça raporlanır. Sessiz tam başarı bildirilmez.

Hiçbir şey yapılamadı ama hata da yok: Kamera hedefi yoksa son geçerli dönüşüm korunur ve `CAMERA_TARGET_UNAVAILABLE action=keep_last_valid` kaydı zorunludur.

Boş sonuç ≠ hata ayrımı: Geçerli bir kesimin sıfır düşman öldürmesi `CUT_RESOLVED kills=0` olarak normal sonuçtur. Geçersiz/menzil dışı kesim `CUT_REJECTED ...` olarak ayrılır. Kamera hedefinin bulunmaması da normal `CENTER` sonucu sayılmaz.

Yetkisiz HTTP erişimi, zaman aşımı ve nullable backend alanları uygulanmaz; projede HTTP ucu, backend yanıt şeması veya ilgili dış servis bulunmadığından tablodan çıkarılmıştır. Ağ bağlantı hataları ve authority dışı RPC denemeleri ayrı satırlarda kapsanmıştır.

## Test Strategy

Unit: 10% — Saf sekizgen kenar/köşe mesafesi hesabı, kamera modu seçimi, 5,0/5,75 m histerezisi, interpolasyon hedefleri, efekt bütçesi ve kesim noktası menzil filtresi deterministik kontrollerle test edilir.

Integration: 30% — `kesim_iste → savur/durum/görsel olay` host otoritesi, authority olmayan RPC reddi, kısmi asset yükleme, bağlantı başarısızlığı/kopması, özellik bayrakları ve efekt havuzu sınırları test edilir. Her davranış sözleşmesi koşulu doğrudan tetiklenir; yalnız dosyada metin arama gibi vekil kanıt kabul edilmez.

E2E: 60% — Godot host ve istemci ayrı süreçlerde çalıştırılır:

- Host: `godot --path godot --write-movie <host-cikti> -- --host --demo --demo-kose`
- İstemci: `godot --path godot --write-movie <istemci-cikti> -- --join 127.0.0.1 --demo`

Merkez, kenar, köşe, dönüş, atılma, normal isabet, X kombo, düşman ölümü, yoğun efekt ve bağlantı kopması senaryoları video kareleri, FPS ölçümü ve loglarla doğrulanır.

## Benchmark / Başarı Ölçütü

Coverage Target: 85%

Performance Target:

- 1080p host + bir istemci normal savaşta en az 60 FPS.
- Yoğun efekt patlamasında anlık minimum 50 FPS.
- Efekt patlamasından sonra en geç 1 saniye içinde 60 FPS hedefine dönüş.
- En fazla 256 aktif parçacık.
- Oyuncu başına en fazla 24 trail segmenti.
- En fazla 8 eşzamanlı isabet parıltısı.
- En fazla 6 eşzamanlı ölüm parçası.
- Test koşusunda sıfır Godot script hatası ve sıfır ayrıştırılmamış hata.

Memory: Süreç başına 512 MB altında hedef kullanım; efekt havuzlarında sınırsız büyüme veya demo süresince sürekli artan düğüm sayısı olmamalıdır.

Görsel/UI kriteri:

- Merkez karesinde 45°/10 m/58° hedefi görsel olarak ayırt edilir.
- Kenar karesinde yükselme, daha dik açı ve genişleyen FOV görünür.
- Köşe karesinde kamera yaklaşık 85° ile tam tepe görünümüne ulaşır.
- Oyuncu bütün kamera modlarında görünür ve arena dışına taşmaz.
- Merkez/çevre/direk tabanı zemin katmanları ile iç kenar halkası seçilir.
- Sıcak ana ışık, soğuk ortam ışığı ve alacakaranlık arka plan birbirinden ayrılır.
- Oyuncular takım renkleri ve siluet detaylarıyla ayrılır.
- Kırmızı ve sarı düşmanlar şekil, renk ve saldırı ön uyarısıyla ayrılır.
- Çizim, savuruş ve isabet izi görsel olarak farklıdır.
- Normal isabet parıltısı ve X kombo patlaması ayrı okunur.
- Düşmanın kesim açısına göre iki parçalı ölüm efekti görünür.
- Ortak can, atılma ve kombo fırsatı HUD üzerinde okunur.
- Efektler oyuncuyu, düşman niyetini veya hareket alanını kapatmaz.
- Host ve istemci karelerinde aynı ölüm kimliği, kesilme açısı ve kombo noktası görülür.

Diğer ölçülebilir kriterler:

- `--demo-kose` aynı başlangıç koşullarında aynı merkez → kenar → köşe → dönüş sırasını üretir.
- Hızlı eşik gidip-gelme testinde 5,0-5,75 m bandında kamera modu değişmez.
- Authority olmayan görsel RPC denemesinde sıfır durum değişikliği olur.
- Geçersiz kesim isteğinde skor, can ve düşman sayısı değişmez.
- Her davranış sözleşmesi satırı beklenen sabit log metniyle operatör tarafından ayırt edilebilir.

## Kapsam Dışı

- Ses efektleri ve ses sistemi.
- Müzik.
- Yeni düşman türleri.
- Dalga ve ilerleme sistemi.
- Eşleştirme.
- Kalıcı ilerleme.
- Yeni ağ mimarisi.
- Fizik veya dövüş kurallarının baştan yazılması.
- Mobil kontrol desteği.
- Gemini'nin önerdiği çember kalkanı, element kombinasyonları, tether mekaniği ve yeni düşman türleri.
- Manus'un önerdiği takım arkadaşını ayağa kaldırma/kurtarma mekaniği.
- Yeni kimlik doğrulama, dosya yükleme, ödeme, kişisel veri işleme veya HTTP ucu.

## Etkilenen Dosyalar/Modüller (bilinen)

- `godot/main.gd`
  - `_ready`: asset fallback, ortam/ışık, kamera başlangıcı, özellik bayrakları ve `--demo-kose`.
  - `_process`: yerel kamera hedefi, kenar/köşe mesafesi, histerezis, atılma geçişi, FPS/telemetri.
  - `_unhandled_input`: mevcut çizgi-kılıç girdisi korunur.
  - `_gorus_uygula`: kamera yükselse de 120° görüş kuralıyla görsel sunumun ayrıştırılması.
  - `_cizgiyi_goster`: katmanlı trail.
  - `_sunucu_adim`: mevcut host otoritesi korunur.
  - `kesim_iste`: mevcut menzil doğrulaması, ölüm/kombo görsel olay verileri.
  - `durum`, `savur`, `kombo_goster`: authority görsel çoğaltımı ve tutarlılık.
  - Eklenecek saf yardımcılar: sekizgen kenar mesafesi, kamera modu, histerezis, efekt bütçesi ve fallback yükleme.
- `blender/varliklar.py`
  - `mat`, `ekle`, `disa_aktar`.
  - Oyuncu, iki mevcut düşman ve arena üretim blokları.
  - Asset yedekleme/alternatif çıktı düzeni.
- `godot/project.godot`
  - Mevcut Godot 4.4 ve 1280×720 yapılandırması korunur; gerekiyorsa rendering/environment ayarları eklenir.
- `godot/main.tscn`
  - Yeni kaynakların sahne bağlantıları gerekiyorsa.
- `godot/assets/*.glb`
  - Yeniden üretilen oyuncu, arena, katana ve mevcut iki düşman modeli.
- `godot/` altında eklenecek küçük shader, materyal, parçacık veya test yardımcı kaynakları.
- `assets_yedek/`
  - Değişiklikten önceki GLB ve ilgili betik/kaynak yedekleri.

## Proje Ortamı Kısıtı (arama/grep kapsamı)

Projenin bir git deposu olmadığı kullanıcı tarafından doğrulandı. Sonraki kod keşfi, test, doğrulama ve inceleme adımlarındaki bütün aramalar yalnızca `C:\Users\kuyus\OneDrive\Belgeler\Masaüstü\fortnite` proje klasörüyle sınırlandırılmalıdır. Üst dizinlerde sınırsız grep, tam-disk indeksleme veya git geçmişi araması yapılmamalıdır.

## Rollback Beklentisi

Proje git deposu olmadığı için rollback ayrı commitlere dayandırılmayacaktır.

- Dinamik kamera, yeni ışık/palet, trail/parçacıklar, ölüm parçalama ve HUD ayrı özellik bayraklarıyla açılıp kapatılabilir olmalıdır.
- Değiştirilecek GLB'ler ve kritik betik/kaynaklar uygulanmadan önce proje içindeki `assets_yedek/` altında göreli yolları korunarak yedeklenmelidir.
- Blender çıktıları mevcut dosyaların üzerine geri dönüşsüz biçimde yazılmamalı; önce geçici/versiyonlu çıktı doğrulanmalı, sonra kontrollü değiştirilmelidir.
- Bir katman başarısız olduğunda yalnız ilgili özellik bayrağı kapatılarak temel hareket, mevcut kesim, host otoritesi ve ağ akışı korunmalıdır.
- Yedekten geri dönüş işlemi hedef dosyaları açıkça listelemeli; proje kökü veya geniş dizin üzerinde toplu silme yapılmamalıdır.

## Risks

- Kamera hedefleri araştırma değerlerine geçirilirken mevcut `7,5/7,5` ofset ve `55°` FOV ile uyumsuzluk ani kadraj değişimi yaratabilir.
- Arena görsel olarak sekizgen olmasına rağmen oyuncu hareketi `limit_length(11.0)` ile dairesel sınırlıdır; kamera kenar hesabının görsel sekizgene bağlanması köşe davranışını hareket sınırıyla uyumsuz gösterebilir.
- `load(...)` çağrıları dosya başında doğrudan yapıldığı için gerçek asset fallback uygulanmadan önce yükleme düzeninin güvenli hâle getirilmesi gerekir.
- Global `Engine.time_scale` kullanımı ağ simülasyonunu veya bütün sahneyi durdurabilir; hit-stop yerel saldırgan/hedef sunumuyla sınırlandırılmalıdır.
- Parçacık, trail ve ölüm parçaları havuzlanmazsa düğüm sayısı ve bellek zamanla büyüyebilir.
- Düşman görünürlüğünü tamamen kapatan mevcut `_gorus_uygula`, yüksek kamerada oyuncuya “görsel olarak görülebilir ama oyun kuralı gereği algılanamaz” ayrımını anlatmakta yetersizdir.
- Yeni görsel RPC'ler yanlışlıkla `any_peer` yapılırsa istemci sahte ölüm/kombo efekti üretebilir.
- `durum` RPC'sinin `unreliable` olması kısa süreli görsel ayrışma oluşturabilir; kalıcı ölüm/kombo olayları güvenilir ve kimlikli olmalıdır.
- Blender çıktılarının doğrudan mevcut GLB'lerin üzerine yazılması geri dönüşü zorlaştırır.
- Yoğun görsel efektler arena sınırını, saldırı izini veya düşman niyetini örtebilir.

## Assumptions

- Coverage hedefi için %85, kullanıcı tarafından ayrıca verilmediğinden test kapsamı varsayımıdır.
- Süreç başına `<512 MB` bellek hedefi, hedef donanım belirtilmediğinden prototip için varsayımdır.
- Netleştirme cevabındaki merkez kamera `45°/10 m/58°` değerleri hedef merkez davranışı olarak kabul edilmiştir; gerçek kod şu anda `Vector3(0, 7.5, 7.5)`, `-45°` ve `55°` kullanmaktadır.
- “Tam üstünde” gereksinimi, araştırma ve netleştirme cevabındaki yaklaşık 85° aşağı bakış olarak kabul edilmiştir; matematiksel 90° zorunluluğu belirtilmemiştir.
- Kamera yalnızca yerel oyuncuyu izlemeye devam edecektir; Manus/Gemini'nin bütün oyuncuların ağırlık merkezini izleme önerisi netleştirme cevabındaki yerel kamera kararı nedeniyle uygulanmayacaktır.
- Kenar mesafesi, görsel arena ile uyumlu düzenli sekizgenin iç kenarlarına olan en kısa mesafe olarak hesaplanacaktır.
- Yeni shader/parçacık/materyal kaynaklarının `godot/` altında küçük ayrı dosyalar olması kabul edilebilir varsayılmıştır.
- Memory ve FPS ölçümlerinin yapılacağı kesin donanım belirtilmemiştir; aynı makinede, aynı Godot sürümü ve aynı çözünürlükle karşılaştırmalı ölçüm yapılacağı varsayılmıştır.
- Görsel olaylar için eklenecek `event_id` yapısı mevcut kodda yoktur; host-istemci tutarlılığını doğrulanabilir kılmak için önerilen sözleşmedir.
- Log metinleri mevcut kodda yoktur; operatör görünürlüğü için eklenecek sabit sözleşmelerdir.

## Unknowns

- Hedef test donanımının CPU, GPU ve RAM özellikleri.
- Godot çalıştırılabilir dosyasının kesin yolu ve CI/test ortamında kullanılacak komut adı.
- `--write-movie` için kullanılacak codec, çıktı biçimi, süre ve FPS parametreleri.
- Görsel özellik bayraklarının komut satırı, proje ayarı veya sabit yapılandırma üzerinden yönetileceği.
- Asset fallback primitive'lerinin ayrı sahneler mi yoksa çalışma zamanında üretilen meshler mi olacağı.
- Kamera sarsıntısının kullanıcı ayarından kapatılması için mevcut bir ayarlar ekranı bulunmadığından, bu kontrolün bu görevde yalnız özellik bayrağı mı olacağı.
- Tam tepe görünümünde direklerin saydamlaştırılması için shader mı, görünürlük katmanı mı kullanılacağı.
- 85° kamerada 120° görüş konisi dışındaki düşmanların gölge/siluet/düşük opaklık seçeneklerinden hangisinin seçileceği.
- Görsel onayı verecek kişinin kullanıcı mı yoksa belirlenmiş bir ürün sahibi mi olduğu.

## Sorular ve Cevaplar (ham kayıt)

1. Persona nedir? → “1-4 kişilik co-op arena oyunlarını kısa oturumlarda oynayan, hızlı ve okunaklı aksiyon bekleyen PC oyuncuları.” (Codex tarafından yanıtlandı)

2. Ana hedef nedir? → “Köşe ve arena kenarlarında görüş kaybını önlemek; vuruşları daha güçlü, oyunun görsel dilini daha canlı ve okunaklı hâle getirmek.” (Codex tarafından yanıtlandı)

3. Kapsam nedir? → “Öncelikle kamera iyileştirmesi; ardından hit-stop/sarsıntı/parıltı, kılıç izi, renk-ışık-gökyüzü, ikiye ayrılma ölümü, model/arena detayları, X kombo ve sade HUD olmak üzere 8 maddenin tamamı.” (Codex tarafından yanıtlandı)

4. Kamera happy path nasıl olmalıdır? → “Merkezde mevcut 45° takip, 10 m yükseklik ve 58° FOV korunur; kenara uzaklık 5 m altına düşünce 0,4 saniyelik ease-out geçiş başlar; 2,5 m ve altında kamera 16 m yüksekliğe, yaklaşık 85° açıya ve 68° FOV'a ulaşır; oyuncu güvenli bölgeye dönünce 0,6 saniyede eski ayarlara döner.” (Codex tarafından yanıtlandı)

5. Edge case’ler nasıl ele alınmalıdır? → “Tam köşede en yakın tek kenar yerine iki kenara olan en düşük uzaklık kullanılarak maksimum tepe görünümü uygulanır; tepe moduna giriş 5 m, çıkış 5,75 m eşiğiyle yapılır ve hedef değerler yumuşatılarak titreme engellenir; atılma sırasında geçiş hedefi anında güncellenir fakat kamera konumu yine 0,4 saniyelik yumuşatma kullanır; her istemcinin kamerası yalnızca kendi yerel oyuncusunu izler, host kamerası da host oyuncusunu takip eder.” (Codex tarafından yanıtlandı)

6. Davranış sözleşmesi nasıl olmalıdır? → “GLB yüklenemezse oyun çökmemeli; basit yerleşik primitive model veya mevcut güvenli model kullanılmalı ve tek, açıklayıcı hata kaydı yazılmalıdır. Multiplayer bağlantısı yoksa oyun tek oyunculu/host yerel modunda çalışmalıdır. Efekt yoğunluğunda parçacık havuzu kullanılmalı, en eski veya en düşük öncelikli efektler düşürülmeli; kamera sarsıntıları sınırsız toplanmamalı, üst sınırda birleştirilmelidir. Hasar, ölüm, kesilme açısı ve kombo sonucu host tarafından belirlenip olay olarak istemcilere gönderilmeli; istemciler trail, parıltı, parçacık ve sarsıntıyı yerel üretmelidir. Kamera ve hit-stop yalnızca yerel sunumu etkilemeli, ağ simülasyonunu durdurmamalıdır.” (Codex tarafından yanıtlandı)

7. Başarı ölçütü nedir? → “Hedef donanımda 1080p'de host ve bir istemciyle normal savaşta en az 60 FPS, yoğun efekt anında en düşük 50 FPS; test çalışmasında ayrıştırılmamış hata veya Godot script hatası sıfır; alınan karelerde merkez ve köşe kamerası arasındaki fark, oyuncunun görünür kalması, canlı ışık/gökyüzü, kılıç izi, isabet parıltısı, X kombo, iki parçalı ölüm ve HUD görsel olarak doğrulanmalıdır. Host ve istemcide ölüm sonucu ile kesilme açısı tutarlı görünmelidir.” (Codex tarafından yanıtlandı)

8. Kapsam dışında neler vardır? → “Ses sistemi, müzik, yeni düşman türleri, dalga/ilerleme sistemi, eşleştirme, kalıcı ilerleme, yeni ağ mimarisi, fizik veya dövüş kurallarının baştan yazılması ve mobil kontrol desteği.” (Codex tarafından yanıtlandı)

9. Etkilenen dosyalar hangileridir? → “Ana oyun ve ağ davranışı için `godot/main.gd`; model ve arena üretimi için `blender/varliklar.py`; yeniden üretilen modeller nedeniyle ilgili `godot/assets/*.glb` dosyaları. Shader, parçacık veya materyal tanımları `main.gd` içinde makul biçimde yönetilemiyorsa `godot/` altında küçük, ayrı kaynak dosyaları eklenebilir.” (Codex tarafından yanıtlandı)

10. Performans kısıtı nedir? → “Hedef 60 FPS; yoğun sahnede 50 FPS altına sürekli düşülmemeli. Aynı anda en fazla 256 aktif parçacık, 24 trail segmenti/oyuncu, 8 isabet parıltısı ve 6 ölüm parçası efekti bulunmalı; sınır aşılırsa kozmetik efektler öncelik sırasına göre düşürülmelidir.” (Codex tarafından yanıtlandı)

11. Rollback beklentisi nedir? → “Kamera, yeni ışık/palet, parçacıklar, ölüm parçalama ve HUD ayrı özellik bayraklarıyla açılıp kapatılabilmeli; üretilen GLB'ler önceki sürümlerin üzerine geri dönüşsüz biçimde karıştırılmamalıdır.” Proje git deposu olmadığı için cevaptaki ayrı commit önerisi uygulanmayacak; özellik bayrakları ve `assets_yedek/` yedeği kullanılacaktır. (Codex tarafından yanıtlandı)

12. Test stratejisi oranı nedir? → “%10 unit / %30 integration / %60 e2e. Saf kamera interpolasyonu, eşik/histerezis ve efekt sınırları küçük deterministik kontrollerle sınanmalı; host otoritesi ve olay çoğaltımı entegrasyon düzeyinde kontrol edilmeli; ağırlık mevcut host+istemci `--write-movie` akışına, kare incelemesine, FPS ölçümüne ve hata kayıtlarına verilmelidir.” (Codex tarafından yanıtlandı)