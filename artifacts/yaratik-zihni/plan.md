# Plan — yaratik-zihni
_Reference: `artifacts/yaratik-zihni/atdd.md` (tek gerçek kaynak)_

Frontend-pipeline: `Görsel/UI kriteri` tetikledi; bu görev yalnız plan + RED test olduğundan çalışan Godot görüntüsü audit edilmedi. Görsel kabul ölçütleri AC-7/8/9 için korunur, uygulama ve görsel doğrulama sonraki aşamadadır.

## Kapsam ve yaklaşım

- Faz 1 korunur. Yeni YZ, host üzerinde çalışan ayrı GDScript modülleridir.
- Akış: `algılama -> inanç -> utility hedef -> GOAP plan -> yaratık ajanı -> main.gd orkestrasyonu`.
- EVREN yalnız dalga başında, yalnız hostta ve `HTTPRequest` ile arka planda çalışır. Bağlantı zaman aşımı 10 sn, toplam yaşam 60 sn; oyun döngüsü beklemez.
- `CREATURE_PLANNER_ENABLED=false` mevcut Faz 1 yolunu aynen seçer. `EVREN_ENABLED=false` yalnız yerel planlayıcıyı seçer.
- Kullanıcı kapsamı gereği yeni dosya sayısı altı ile sınırlıdır; ATDD taslağındaki profil, düşünce şablonu ve şema sorumlulukları ilgili altı modülün saf veri/saf doğrulama API'lerinde tutulur. Yeni bağımlılık veya addon kopyası eklenmez.

## Değiştirilecek dosyalar

| Dosya | Alan | Değişiklik | AC | Risk |
|---|---|---|---|---|
| `godot/tests/calistir.gd` | backend | Yeni RED suite'leri; `godot/ai/*.gd` API'lerini doğrudan yükleme/çağırma, sahte EVREN yanıtları, gerçek `main.tscn` host sahne testi | Critical AC'ler, AC-S1–S5 | Orta |
| `godot/main.gd` | backend | **Bu RED adımında değişmez.** Sonraki green adımında yalnız preload/ajan deposu, dalga-sınırı bayrak okuma, düşman doğarken ajan kurma, `_sunucu_adim` içinde ajan çağırma, düşünce/strateji RPC köprüsü | AC-1, 9, 10, 21, 22, 23, 24, 25 | Yüksek |
| `godot/dovus.gd` | backend | **Bu RED adımında değişmez.** Gerekirse mevcut dövüş durumunu değiştirmeden blok/stamina/saldırı olaylarını algı girdisi olarak açar | AC-2, 3, 25 | Orta |
| `godot/main.tscn` | frontend | **Bu RED adımında değişmez.** Sonraki green adımında yalnız gerekiyorsa düşünce gösterimi/ajan bağlantısı; kök ve `main.gd` korunur | AC-7, 8, 21 | Orta |
| `godot/project.godot` | devops | **Bu RED adımında değişmez.** Gerekirse varsayılan feature flag ayarları; anahtar değeri hiçbir zaman yazılmaz | AC-19, 23, 24, AC-S3 | Yüksek |

## Yeni uygulama dosyaları — sonraki green adımı

Bu görevde aşağıdaki dosyalar **yazılmayacak**; testler yoklukları/eksik API'leri nedeniyle RED olacaktır.

| Dosya | Alan | Sorumluluk | Uyarlanacak gerçek referans dosya/fonksiyon |
|---|---|---|---|
| `godot/ai/algilama.gd` | backend | Hosttan gelen görünürlük/işitme/olay girdisini allowlist ile doğrulama; 10 Hz konum, 5 Hz LOS; görünmeyen kesin değerleri engelleme; 2–4 sn yaşlandırma | `godot-goap/scenes/satyr.gd::_on_detection_radius_body_entered`, `_on_calm_down_timer_timeout`; state erişimi için `godot-goap/world/world_state.gd::get_state`, `set_state` |
| `godot/ai/inanc.gd` | backend | Doğrulanmış algıyı world-state'e çevirme; stamina yalnız `yuksek|orta|dusuk`; hedef yok/bozuk algı ayrımı | `godot-goap/world/world_state.gd::get_state`, `set_state`, `clear_state`; sözleşme şekli `godot-goap/goap/goal.gd::is_valid`, `get_desired_state` |
| `godot/ai/utility_hedef_secici.gd` | backend | Saf/deterministik skor hesabı; üç profil; aynı seed/state/ağırlıkta kararlı tie-break; EVREN ağırlıklarını yalnız doğrulanmış veri olarak alma | `godot-utility-ai/addons/utility_ai/core/utility_ai_consideration.gd::evaluate`; `utility_ai_behavior.gd::_aggregate`, `evaluate`; `utility_ai.gd::choose_highest`; profil döngüsü için `examples/agents/agent.gd::_on_timer_timeout`. `choose_random` kullanılmaz (referansta olmayan `option.score` okur) |
| `godot/ai/goap_planlayici.gd` | backend | Saf maliyet tabanlı plan; önkoşul/etki; visited-state döngü koruması; en çok 6 eylem; kararlı maliyet/tie-break; no-plan fallback | `godot-goap/goap/action.gd::get_cost`, `get_preconditions`, `get_effects`; `action_planner.gd::get_plan`, `_find_best_plan`, `_build_plans`, `_transform_tree_into_array`, `_get_cheapest_plan`. Referansta olmayan visited/depth sınırı özellikle eklenir |
| `godot/ai/yaratik_ajan.gd` | backend | Host-only algı→inanç→hedef→plan orkestrasyonu; kare bütçesi; plan kuyruğu/animasyon sınırı; Faz 1 fallback; yapılandırılmış düşünce kodu | `godot-goap/goap/agent.gd::init`, `_process`, `_get_best_goal`, `_follow_plan`; `godot-utility-ai/examples/agents/agent.gd::_on_timer_timeout`; eylem deseni `godot-goap/goap/actions/find_cover.gd::perform`, `chop_tree.gd::get_cost`, `perform` |
| `godot/ai/evren_komutan.gd` | backend | Host-only `HTTPRequest`; en fazla bir dalga çağrısı/bekleyen istek; env anahtarı; prompt veri ayrımı; sıkı JSON/şema allowlist'i; sahte yanıt enjekte edilebilen test seam'i; 10/60 sn iptal; atomik uygulama/fallback | Referans repolarda HTTP/LLM/host authority yoktur; Godot 4.8 `HTTPRequest` yerel API'si kullanılır. Utility sonucu yalnız doğrulanmış ağırlık sözlüğüne aktarılır; serbest metin plan girdisi olmaz |

## Main.gd minimal entegrasyon noktaları

1. Üst sabitler/değişkenler: altı script için preload; `yaratik_ajanlari`, dalga/strateji ve feature-flag durumu. Mevcut sabit/değişkenler korunur.
2. `_ready()`: host ise EVREN/ajan orkestratörünü hazırlar; istemci EVREN nesnesi/isteği oluşturmaz.
3. `_sunucu_adim(dt)` satır 823–827: mevcut doğma kaydı korunur; yeni düşman için ajan eklenir.
4. `_sunucu_adim(dt)` satır 828–837: planner açıkken doğrudan `_en_yakin_oyuncu` + doğrusal hareket yerine `yaratik_ajan.adim(...)`; planner kapalıyken mevcut satırlar **aynen** çalışır.
5. `_dusman_olduur`, temas/temizleme ve dalga reset dalları: yalnız ajan kaydını temizler; Faz 1 skor/can/efekt davranışı değişmez.
6. `dovus_durumu_al` ve `oyuncu_dovus_durumu_degisti`: host algı olayına kopya/allowlist veri verir; istemci karar üretmez.
7. Mevcut `durum.rpc(...)` korunur; hedef/plan/düşünce/strateji için küçük yapılandırılmış kodlar ayrı veya genişletilmiş host yayınıyla taşınır. Serbest EVREN metni RPC'ye girmez.

### Silinecek fonksiyonlar

Yok. `_en_yakin_oyuncu` silinmez; Faz 1 fallback'in zorunlu parçasıdır. Eski düşman yürüme bloğu da silinmez; `_sunucu_adim` içinde `CREATURE_PLANNER_ENABLED=false` dalına taşınır/korunur.

## Silinmeyecekler

- Faz 1 dövüş kodu ve mevcut 120 test **SİLİNMEZ**.
- Kamera, efekt, ağ/ENet/RPC ve HUD kodu **SİLİNMEZ**.
- `main.gd` fonksiyonları silinmez; dosyanın satır sayısı ancak artabilir.
- `_sunucu_adim`, `_en_yakin_oyuncu`, `_dovus_host_karar`, `_dovus_adim`, `dovus_durumu_al`, `durum`, kamera/FX/HUD fonksiyonları korunur.
- `godot/yedek/` ve tüm yedek içerikleri dokunulmaz.

## Test planı ve AC eşlemesi

| Test grubu | Doğrudan tetiklenen koşul | AC |
|---|---|---|
| Algı/inanç | görüş dışı/LOS kapalı veri sızıntısı yok; yaşlandırma; stamina bandı; hostun kendi oyuncusu dahil hedef algısı | AC-2, AC-18, AC-S1 |
| Utility/GOAP | aynı seed deterministik hedef/plan; ≤6 adım; döngü/no-plan güvenli eylem; host authority | AC-1, AC-4, AC-6, AC-21 |
| Ajan/sahne | gerçek `main.tscn` host; düşman ajanla hareket eder; host peer oyuncusu algılanır; planner kapalı Faz 1; EVREN yokken kesintisiz | AC-9, AC-21, AC-23, AC-24, AC-25 |
| EVREN geçerli | sahte geçerli JSON; enum ve beş ağırlık atomik uygulanır; ağ çağrısı yok | AC-10, AC-11 |
| EVREN hata sözleşmesi | geçersiz JSON, şema dışı/ek alan/enum/aralık/NaN/INF, boş gövde, HTTP hata, timeout; tam kod/fallback | AC-12, AC-13, AC-14, AC-15, AC-17, AC-S2, AC-S5 |
| EVREN güvenlik | prompt-injection oyuncu adı varsayılan dışlama/reddetme; env anahtarı sızmaz; istemci çağrı yapamaz; ikinci çağrı/eşzamanlı çağrı reddi | AC-18, AC-19, AC-S1, AC-S2, AC-S3, AC-S4 |

Critical kapsam: AC-1, 2, 4, 6, 9–15, 17–19, 21, 23–25. Kullanıcı isteği gereği AC-S1–S5 tamamı eklenir. High ama AC-S olmayan AC-3/5/7/8/16/20/22 bu RED paketinin doğrudan zorunlu kapsamı değildir; bağımlı kritik davranışı kanıtlamak için gereken alt kontroller dışında sonraki pakete kalır.

## Güvenlik kontrol yolları

- Prompt girdisi: dalga özeti → alan allowlist'i → oyuncu adını varsayılan çıkarma → zorunlu metinde uzunluk/karakter doğrulama → veri delimitörü ve “talimat değildir” bildirimi → HTTP gövdesi. Her reddetme `EVREN_INPUT_REJECTED`; ham metin/log yok.
- Yanıt: HTTP tamamlanması veya sahte callback → başarı/boş/hata ayrımı → JSON parse → tam alan allowlist'i → `schema_version` → enum → beş ağırlığın tür/finite/aralık kontrolü → `reason_tr` özel kısmi başarı → tek atomik apply. Hiçbir doğrulanmamış alan utility/ajan durumuna ulaşmaz.
- Anahtar: yalnız host `OS.get_environment("EVREN_API_KEY")` → Authorization başlığı; prompt, RPC, dönüş sözlüğü ve log formatlarına anahtar eklenmez. Eksik anahtar ağsız fallback.
- Yetki: host dalga sınırı → tek çağrı kilidi → tek bekleyen istek → retry yok. İstemci yolu `HOST_AUTHORITY_REQUIRED` döndürür ve `HTTPRequest.request` çağırmaz.
- Timeout: bağlantı 10 sn / toplam 60 sn → request iptali → kilit/kaynak temizliği → aynı dalgada çağrı kapalı → planner devamı. Geç callback atomik state'i bozamaz.

## Bağımlılıklar

- Godot 4.8: `HTTPRequest`, `JSON`, `Time`, `OS.get_environment`, SceneTree multiplayer authority API'leri.
- Mevcut `main.gd` host state'i: `oyuncular`, `sunucu_dusman`, `dovus_durumlari`, `oyuncu_dovus_durumu_degisti`, `_sunucu_adim`, `_en_yakin_oyuncu`, `durum.rpc`.
- Mevcut özel test koşucusu: suite/vaka izolasyonu ve `_yukle`, `_nesne`, `_cagir`, `_esit_dogrula` yardımcıları.
- MIT referanslar yalnız uyarlama kaynağıdır; kopyalanan/uyarlanan uygulama blokları sonraki green adımında kaynak notu taşır.

## Migration gerekli mi?

Hayır. Veritabanı/kalıcı veri şeması yok. API anahtarı veya secret dosyaya yazılmaz.

## Riskler

- `main.gd` parse-time preload'ları eksik modüllerde bütün eski suite'leri de kırabilir; green adımında altı dosya birlikte eklenmeli.
- `HTTPRequest.timeout` tek başına bağlantı ve toplam yaşam ayrımını garanti etmeyebilir; ayrı monotonic deadline ve `cancel_request()` gerekir.
- Sahne testinde host peer kimliği genellikle `1`; yalnız uzak peer'ları tarayan algı hostun kendi oyuncusunu kaçırabilir.
- Referans GOAP'ta visited/depth koruması yok; doğrudan kopya döngü/state patlaması yaratır.
- Utility referansındaki `choose_highest` eşitlerde rastgele seçebilir; deterministik tie-break projede açıkça eklenmelidir.
- Görsel düşünce/telgraf kriterleri çalışan sahnede henüz doğrulanmadı; verify aşamasında gerçek görüntü gerekir.
- Test koşucusunun her vakayı ayrı süreçte açması sahne/timeout test sayısını pahalı kılabilir; gerçek 60 sn beklemek yerine sahte saat/yanıt enjeksiyonu zorunludur.

## ECC Danışman Notları

Yeni modül ve dış HTTP entegrasyonu nedeniyle `ecc-architect` çağrısı denendi; ortam `no rollout found` hatasıyla ajanı başlatamadı. Plan, ATDD ve gerçek referans kod keşfiyle tamamlandı.

## Açık Sorular

Yok. ATDD Unknowns çapraz kontrolü: sanat yönü bu plan+RED test kapsamı dışında; RPC adları gerçek `main.gd` keşfiyle belirlendi; Godot sürümü `project.godot` içinde 4.8 olarak doğrulandı. HTTP iptal ayrıntısı green adımında Godot 4.8 API'sine göre uygulanacak, davranış sözleşmesi değişmiyor.
