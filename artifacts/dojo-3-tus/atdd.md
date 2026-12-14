---
task_slug: dojo-3-tus
jira_id: yok (Jira yetkisiz, jira-sync atlandı)
threat_model: done
priority: high
coverage_target: 80
performance_target: "<4ms hareket başına host doğrulama; <80ms RPC yanıtı (mevcut istek sınırıyla uyumlu)"
memory_target: "<2MB user://hareketler_v1.json + çalışma zamanı yolu (32 nokta x 3 slot x 2 oyuncu)"
test_strategy:
  unit: 65
  integration: 25
  e2e: 10
affected_modules:
  - godot/main.gd
  - godot/kamera_mantigi.gd
  - godot/efekt_butcesi.gd
  - godot/varlik_secimi.gd
  - godot/tests/calistir.gd
  - blender/varliklar.py
  - godot/dojo sahnesi (gerçek dosya adı kod tabanı incelenince kesinleşecek — varsayım)
  - godot/hareket kaydı/doğrulama/oynatma yardımcı betiği (yeni veya mevcut — varsayım)
---

> Taslak: EVREN (deepseek-v4.1-flash) — Codex kullanım limiti doldu (13 Ara 01:02'ye kadar), glm-5.3 kapasite dolu. Denetim: Claude. Netleştirme: Codex. Referans repolar gh ile doğrulandı (Gemini'nin önerdiği 6 reponun 5'i yoktu). Notion mirror: atlandı.


# ATDD — dojo-3-tus

## Jira Kaynağı
Jira ID yok. `jira-sync` **atlandı** (Jira yetkisi yok). Görev, kullanıcı mesajıyla verilen ürün kararları ve `artifacts/dojo-3-tus/codex/atdd-sorular.out.md` netleştirme cevaplarından türetilmiştir. Sonraki bir Jira atamasında bu belge referans alınarak issue açılmalıdır.
User Story (Jira'dan birebir yok; kullanıcı hedefinden türetildi): "Hızlı tempolu co-op arena oyuncusu olarak, savaş öncesi dojo'da üç kılıç hareketimi önceden kaydedip savaşta 1/2/3 tuşlarıyla öngörülebilir ve görsel sadakati yüksek biçimde icra etmek istiyorum."
AC (Jira'dan birebir yok; aşağıdaki Acceptance Criteria bu görev için tek doğruluk kaynağıdır).

## Persona
Hızlı tempolu co-op arena oynayan, dövüş öncesinde kendi üç kılıç hareketini tasarlamak isteyen oyuncu. Ana hedefi, kaydettiği hareketlerin savaşta **öngörülebilir, görsel olarak sadık ve ağ üzerinde güvenli** biçimde 1/2/3 tuşlarıyla uygulanması; fareyle canlı çizim tamamen kaldırılarak çizim–mekanik uyuşmazlığının giderilmesi. Seçilen deneyim modeli: **"önceden tasarla, savaşta icra et"**.

## Hedef (Neden)
Mevcut canlı çizim sistemi fareyi zemine (y=0) yansıtıyor fakat çizgi y=1.0'da gösteriliyordu; 45° kamerada kalıcı kayma, erişim dışı noktalar, omuz ±80° sınırında takılma ve çizerken gövdenin kilitlenmesi gibi sorunlar üretiyordu. Bu görev, çizimi dojo sahnesine alarak (a) çizim düzlemini kılıç yüksekliğine taşır, (b) hareketleri 32 noktaya normalize edip IK erişimi içinde ön doğrular, (c) savaşta yalnız `{slot, yön, zaman}` RPC'siyle host yetkili oynatma yapar, (d) `user://hareketler_v1.json` üzerinden sürüm/karantina güvencesiyle kalıcılaştırır. Ayrıca X kombo kuralı, iki oyuncunun yetkili kılıç yolları 0,4 sn içinde kesiştiğinde tetiklenecek şekilde sıkılaştırılır.

## User Story
As a **hızlı tempolu co-op arena oyuncusu**
I want **dojo'da üç kılıç hareketini önceden kaydetmek ve savaşta 1/2/3 tuşlarıyla güvenli biçimde oynatmak**
So that **savaşta öngörülebilir, çizimle uyumlu ve ağ üzerinde hile edilemez saldırılar yapabileyim; savaş ortasında kayıt değiştiremediğim için adil bir denge korunsun**

## Acceptance Criteria (Given-When-Then, önceliklendirilmiş)

1. **[Critical]** Given dojo geçerli hareket kaydı olmadan açılır ve üç slot boştur, When oyuncu iki farklı yolu dojo çizim düzleminde çizip kaydeder ve üçüncü slot için hazır varsayılan "çapraz kesiş" üzerine "Kullan"a basar, Then üç slot da geçerli sayılır, savaşa giriş kilidi açılır ve `HAREKET_DOJO: slotlar_tamam slot=1,2,3` loglanır.

2. **[Critical]** Given oyuncunun üç geçerli hareketi host'a kaydedilmiş, When oyuncu savaşta 2 tuşuna basar ve slot 2 için cooldown geçmişse, Then host istemciden gelen `{slot=2, yön, sequence}` isteğini doğrular, yetkili 32 noktalı yolu oynatır ve istemci ile host aynı yolu aynı zamanda uygular; hareket süresi varsayılan 0,6 sn sabit ilerleme eğrisiyle tamamlanır.

3. **[Critical]** Given üç slotun geometrik sınırları (nokta sayısı 32, uzunluk 0,4–4,0 m, erişim ≤ ~2,2 m, NaN yok), When host maç hazırlığında istemcinin gönderdiği yolları doğrular, Then sınır dışı herhangi bir değer veya NaN içeren yol reddedilir, slot geçersiz sayılır ve `HAREKET_DOGRULAMA: sinir_disi slot=<n> neden=<...>` loglanır.

4. **[Critical]** Given savaş sırasında istemci geçersiz veya tanımsız bir slot isteği gönderir, When host RPC'yi işler, Then hareket başlamaz ve `HAREKET_RED: gecersiz_slot slot=<n>` loglanır. İstemci tarafında görsel bir ön-tahmin olabilir fakat host onayı olmadan hiçbir hasar/temas üretilmez.

5. **[Critical]** Given `user://hareketler_v1.json` tamamen bozuk veya bilinmeyen yeni bir `schema_version` içeriyor, When oyun dosyayı yüklemeye çalışır, Then dosya `.invalid` yedeği olarak korunur, üç varsayılan hareket belleğe yüklenir ve `HAREKET_DOSYA_HATA: varsayilanlar_yuklendi` loglanır.

6. **[High]** Given savaş sırasında oyuncu bir hareket oynatırken bağlantı kopar, When host kopmayı algılar, Then aktif hareket host tarafından iptal edilir, oyuncunun vuruş üretmesi durur ve `HAREKET_AG: oyuncu_koptu hareket_iptal` loglanır.

7. **[High]** Given dojo'da oyuncu bir slot için geçersiz çizim yapar (nokta taşması, erişim dışı, %20'den fazla IK düzeltmesi veya uzunluk dışı), When kaydetmeye çalışır, Then çizim kaydedilmez, o slotun önceki geçerli değeri korunur ve kullanıcıya reddetme nedeni görünür bir uyarıyla gösterilir. Log: `HAREKET_DOJO: cizim_gecersiz slot=<n> neden=<...>`.

8. **[High]** Given savaş aktif ve yeni mekanik etkin (bayrak kapalı), When kullanıcı fareyle çizim yapmaya çalışır (eski canlı çizim girdisi), Then hiçbir hareket, hasar veya RPC üretilmez; eski kod yolu üretim akışından kaldırılmıştır.

9. **[High]** Given iki oyuncu, sırasıyla A ve B, birer hareket oynatıyor; When A'nın yetkili kılıç yolu ile B'nin yetkili kılıç yolu host zamanında 0,4 sn'lik pencere içinde kesişir, Then X kombo **bir kez** tetiklenir ve tekrar tetiklenme en az bir sonraki pencereye kadar bastırılır. Log: `X_KOMBO: tetiklendi a=<id> b=<id> zaman=<t>`.

10. **[High]** Given dojo çizim düzlemi, karakterin kılıç yüksekliğinde ve karakterle birlikte dönen yerel düzlemdir (ileri=-Z), When oyuncu fareyle çizer, Then fare ışını bu düzleme yansıtılır; çizim ile kılıç ucu arasındaki görsel kayma ortadan kalkar. Doğrulama, kılıç ucunun kayıtlı yoldan sapmasının **sabit karakterde ≤ 5 cm**, hareket eden karakterde yerel uzaya dönüştürüldükten sonra **≤ 8 cm** olduğunu ölçer.

11. **[High]** Given host'a bağlanan istemci, When sürüm etiketi bu görevin protokolüyle uyumsuz bir istemci bağlanır, Then bağlantı sürüm uyuşmazlığı nedeniyle reddedilir ve `HAREKET_AG: surum_uyusmazligi istemci=<v> host=<v>` loglanır.

12. **[Medium]** Given üç slottan biri bozuk (sayısal/erişim sınırı dışında), diğer iki slot sağlam, When dosya yüklenir, Then sağlam iki slot korunur, yalnız bozuk slot varsayılana çevrilir ve `HAREKET_KISMI: slot_onarildi slot=<n>` loglanır.

13. **[Medium]** Given host cooldown penceresi (slot başına 0,8 sn) veya 80 ms istek sınırı zaten aşılmış, When istemci yeni bir istek gönderir, Then istek reddedilir, hareket başlamaz ve `HAREKET_RED: siklik_sinir slot=<n> dt=<ms>` loglanır.

14. **[Medium]** Given oyuncunun slotu kayıtsız ve savaşta tuşuna basılır, When host isteği işler, Then o slot için varsayılan hareket yüklenir, oynatılır ve `HAREKET_UYARI: kayitsiz_slot varsayilan_yuklendi slot=<n>` loglanır.

15. **[Medium]** Given rollback bayrağı açık (acil geri dönüş), When oyun başlatılır, Then eski canlı çizim akışı yeniden etkinleşir, `user://hareketler_v1.json` silinmez ve eski sürüm tarafından yok sayılır. Log: `HAREKET_BAYRAK: canli_cizim_aktif`.

## Threat Model
`threat-model` **çağrıldı — done**. Tetikleyiciler tespit edildi: (a) yeni ağ girdisi (istemci üç yolu host'a gönderiyor ve savaşta `{slot, yön, sequence}` RPC'si işleniyor), (b) `user://hareketler_v1.json` dosya okuma. Bu nedenle yukarıdaki Acceptance Criteria içine entegre edilen güvenlik kriterleri:
- **AC-S1 (yol doğrulama):** AC-3 — nokta sayısı = 32 zorunlu, erişim sınırı, NaN/inf yasak, uzunluk 0,4–4,0 m; host yetkili kopya tutar.
- **AC-S2 (slot sınırı):** AC-4 — yalnız 1..3 aralığı, tanımsız slot reddedilir.
- **AC-S3 (sıklık sınırı):** AC-13 — slot cooldown 0,8 sn + mevcut 80 ms istek sınırı; aşımda red.
- **AC-S4 (bozuk/kötü dosya):** AC-5, AC-12 — `.invalid` karantina, kısmi onarım, sürüm migrasyonu.
- **AC-S5 (sürüm uyuşmazlığı):** AC-11 — karışık protokol reddi.
Bu kriterler, RPC'de yol geometrisinin her vuruşta tekrar gönderilmemesi (yalnız `{slot, yön, sequence}`) sayesinde hile yüzeyini istemci-haritadan **host Yetkili Yol**'a taşır.

## Agentic Değerlendirme Kriterleri
Tetikleyici yok (görev LLM agent/sub-agent davranışını veya prompt'unu değiştirmiyor).

## Davranış Sözleşmesi (hangi durumda ne döner)
| # | Durum | Dönen değer / durum kodu | Yan etki | Kullanıcı ne görür | AC |
|---|---|---|---|---|---|
| 1 | Dojo'da üç geçerli çizim tamamlandı | `DOJO_OK {slotlar: 1,2,3}` | `user://hareketler_v1.json` yazılır; savaş kilidi açılır | "Üç hareket hazır" | AC-1 |
| 2 | Savaşta geçerli tuş basışı | `HAREKET_OK {slot, sure_ms: 600}` | host yetkili yolu oynatır; cooldown başlar | hareket oynatılır | AC-2 |
| 3 | Host yol doğrulaması başarılı | `DOGRULAMA_OK` | yetkili kopya maç için saklanır | — | AC-3 |
| 4 | Geçersiz slot isteği | `HAREKET_RED: gecersiz_slot slot=<n>` | hareket başlamaz; hasar üretilmez | "Hareket uygulanamadı" uyarısı | AC-4 |
| 5 | Tamamen bozuk veya bilinmeyen sürüm dosyası | `HAREKET_DOSYA_HATA: varsayilanlar_yuklendi` | dosya `.invalid` yedeği olarak korunur; üç varsayılan yüklenir | dojo'ya varsayılan üç hareketle açılır | AC-5 |
| 6 | Bağlantı koptu, aktif hareket var | `HAREKET_AG: oyuncu_koptu hareket_iptal` | hareket host tarafında iptal; vuruş üretimi durur | hareket iptal görünür | AC-6 |
| 7 | Dojo'da geçersiz çizim | `HAREKET_DOJO: cizim_gecersiz slot=<n> neden=<...>` | slot değişmez | reddetme nedeni görünür | AC-7 |
| 8 | Savaşta fareyle canlı çizim denemesi | sessiz yok sayma (loglanmaz, çünkü girdi üretim akışı yoktur) | yok | hiçbir şey olmaz | AC-8 |
| 9 | X kombo kesişimi 0,4 sn penceresinde | `X_KOMBO: tetiklendi a=<id> b=<id> zaman=<t>` | kombo etkisi bir kez üretilir | kombo geri bildirimi | AC-9 |
| 10 | Dojo çizimi → savaş görsel sapma | `GORSEL_SAPMA {sabit_cm, hareketli_cm}` | yok (ölçüm) | kayma yok | AC-10 |
| 11 | Sürüm uyuşmazlığı | `HAREKET_AG: surum_uyusmazligi istemci=<v> host=<v>` | bağlantı reddedilir | bağlantı hatası | AC-11 |
| 12 | Kısmi bozuk dosya (tek slot) | `HAREKET_KISMI: slot_onarildi slot=<n>` | yalnız o slot varsayılana çevrilir | "Kısmen onarıldı" bilgisi | AC-12 |
| 13 | Sıklık sınırı aşımı | `HAREKET_RED: siklik_sinir slot=<n> dt=<ms>` | hareket başlamaz | tuş etkisiz | AC-13 |
| 14 | Kayıtsız slot savaşta | `HAREKET_UYARI: kayitsiz_slot varsayilan_yuklendi slot=<n>` | varsayılan oynatılır | hareket oynatılır (uyarı loglanır) | AC-14 |
| 15 | Rollback bayrağı açık | `HAREKET_BAYRAK: canli_cizim_aktif` | eski akış aktif; yeni dosya silinmez | canlı çizim çalışır | AC-15 |

**Kısmi başarı:** Üç slottan yalnız biri bozuk olduğunda iki sağlam slot korunur, bozuk slot varsayılana çevrilir ve oyun kilitlenmez; sistem `HAREKET_KISMI: slot_onarildi slot=<n>` loglar ve kullanıcıya dojo'da ilgili slot için "onarıldı, gözden geçir" bilgisi gösterilir.

**Hiçbir şey yapılamadı ama hata da yok:** Bir hareket kaydı ya da oynatma isteği sonuçta **hiçbir durum değişikliği** üretmediyse (ör. host isteği aldı, doğruladı, ancak oyuncu cooldown'da olduğu için hiçbir şey başlatmadı ve bir yan etki doğmadı), sessiz başarı **YASAK**; kullanıcıya "Hareket uygulanamadı" durumu verilir ve `HAREKET_SONUC_YOK: durum_degismedi` loglanır.

**Boş sonuç ↔ hata ayrımı:** "Kayıtsız slot" (slot boş, oyuncu savaşta basmış) bir **uyarı** durumudur ve varsayılanla telafi edilir (`HAREKET_UYARI: kayitsiz_slot varsayilan_yuklendi`); buna karşın "geçersiz slot" (slot=0, 4 veya negatif) bir **yetki hatasıdır** ve reddedilir (`HAREKET_RED: gecersiz_slot`). Boş slot varsayılanla doldurulur, geçersiz slot hiçbir zaman oynatılmaz.

Uygulanmayan satır: LLM çağrısı satırı bu görevde LLM kullanılmadığı için silinmiştir.

## Test Strategy
Unit: **65%** — Yeniden örnekleme (yay uzunluğuna göre 32 nokta), koordinat dönüşümü (yerel karakter uzayı ↔ dünya uzayı, çizim düzlemi yansıtma), IK erişim sınırına projeksiyon + %20 düzeltme tavanı, omuz ±80° sınırına çekme, dosya doğrulama (şema, sürüm, NaN/inf, uzunluk, sayı aralığı), migrasyon fonksiyonu, 0,4 sn X kombo kesişim penceresi, slot/cooldown sıklık hesabı.

Integration: **25%** — Dojo çizimi → kayıt → `user://` yazımı → yeniden yükleme; 3 slotu host'a bağlantı hazırlığında gönderme → host doğrulaması → savaşta `{slot, yön, sequence}` RPC'siyle oynatma; RPC reddetme kuralları (geçersiz slot, cooldown, 80 ms sınırı); bağlantı kopunca aktif hareket iptali; sürüm uyuşmazlığı reddi.

E2E: **10%** — İki oyuncunun üç hareketinin savaşta uçtan uca icrası, yeniden bağlanma akışı, bozuk/kısmi dosya senaryosunda varsayılana düşme, sabit ve hareketli karakter görsel sapmasının (≤5 cm / ≤8 cm) ölçümü.

Mevcut 57 headless test korunur; yeni kabul kriterleri için unit/integration/e2e testler `godot/tests/calistir.gd` üzerine eklenir.

## Benchmark / Başarı Ölçütü
Coverage Target: **80%**
Performance Target: Host hareket doğrulaması < 4 ms/hareket; RPC yanıtı < 80 ms (mevcut istek sınırıyla uyumlu); hareket oynatım süresi varsayılan 600 ms ± %5.
Memory: `user://hareketler_v1.json` < 2 MB; çalışma zamanı hareket yolu belleği (32×3×2 oyuncu) < 2 MB.
Görsel/UI kriteri: Dojo çizimi ile savaşta gerçek kılıç ucu arasındaki sapma **sabit karakterde ≤ 5 cm**, **hareket eden karakterde yerel karakter uzayına dönüştürüldükten sonra ≤ 8 cm**; dojo ekranında geçersiz çizim reddi nedeni görünür olmalı (bu kriter `vision-test` ile doğrulanır).
Diğer ölçülebilir kriterler:
- Geçerli kaydı olan oyuncu 1/2/3'e bastığında doğru hareketin başlama oranı **%100**.
- Host ve istemcinin aynı slot için aynı 32 noktalı yolu kullanma oranı **%100** (bit-bit eşleşme).
- Geçersiz + cooldown içi isteklerin host tarafından reddedilme oranı **%100**.
- Savaş sırasında fareyle canlı çizim girdisinin hareket üretme oranı **%0**.
- X kombo, 0,4 sn penceresinde kesişen iki yetkili yol için **tam olarak 1 kez** tetiklenmeli.
- Referans repolarından uyarlanan her fonksiyon `# Uyarlandı:` yorumuyla işaretlenmiş olmalı (kaynak: `q-dollar-gesture-godot`, `onedollar-unistroke-coffee`, `GodotIK`, `godot-savekit`, `godot-demo-projects/networking`).

## Kapsam Dışı
- Dörtten fazla hareket slotu.
- Hareket paylaşımı / atölye / bulut senkronizasyonu.
- Savaş sırasında hareket düzenleme veya dojo açma.
- Serbest üç boyutlu çizim ve animasyon editörü.
- Hareket başına özel hasar eğrisi.
- Yeni silah sınıfları.
- Kamera sisteminin yeniden tasarlanması.
- X kombo kuralının 0,4 sn penceresi dışındaki değişiklikleri.

## Etkilenen Dosyalar/Modüller (bilinen)
- `godot/main.gd` — oyun mantığı, ENet, kesim RPC'si, `_kol_ik`, X kombo, kamera entegrasyonu; fare örnekleme ve canlı çizimden saldırı üretme kodunun kaldırılması.
- `godot/kamera_mantigi.gd` — dojo çizim düzlemi yansıtma ile kamera ışını etkileşimi.
- `godot/efekt_butcesi.gd` — durum değişiklikleriyle ilgili efekt bütçesi etkisine dair doğrulama (dokunulacaksa yalnız gerekli noktada).
- `godot/varlik_secimi.gd` — varsayılan üç hareketin (1=yatay, 2=dikey, 3=çapraz) sunumu.
- `godot/tests/calistir.gd` — yeni AC testleri + mevcut 57 headless testin korunması.
- `blender/varliklar.py` — bu görevde değişiklik beklenmez; yalnız hareket kaydı için varlık üretimi gerekirse.
- Dojo sahnesi (gerçek dosya adı kod tabanı incelenince belirlenecek — **varsayım**).
- Hareket kaydı/doğrulama/oynatma yardımcı betiği (yeni veya mevcut isim bilinmiyor — **varsayım**).

## Proje Ortamı Kısıtı (arama/grep kapsamı)
Doğrulanmadı. Git reposunun kökü proje klasöründen daha geniş bir dizin (örn. ev dizini) olabilir ve büyük bir geçmiş taşıyabilir. Sonraki adımlarda (özellikle `plan` kod keşfi, `code-copilot`/`test-copilot`/`red-team`) tüm Grep/Glob/Bash aramaları **yalnız proje klasörüyle sınırlanmalı**; sınırsız arama (`git log -p --all`, kök dizinden `grep -r`, tam-repo indexleme) yapılmamalıdır.

## Rollback Beklentisi
Tek bir geçici proje ayarı / özellik bayrağı (`HAREKET_BAYRAK: canli_cizim_aktif`) eski canlı çizim akışını yeniden etkinleştirir; `user://hareketler_v1.json` **silinmez** ve eski sürüm tarafından yok sayılır. Rollback yalnız acil sürüm geri dönüşü içindir; bir sonraki kararlı sürümde bayrak ve eski kod yolu kaldırılır. Ağ protokolü farkı nedeniyle eski ve yeni istemci/host eşleşmesi sürüm uyuşmazlığı nedeniyle reddedilir (AC-11).

## Risks
- Dojo çizim düzlemi yansıtması kamera türüne bağlıdır; farklı FOV/açılarda kenar durumlarda sapma 5 cm'yi aşabilir — sabit karakter toleransla ve test snapshotlarıyla takip edilmeli.
- IK sınırına %20'den fazla düzeltme gerektiren çizimlerde kullanıcı deneyimi hayal kırıklığı yaratabilir; reddetme nedeni çok açık metinle verilmeli.
- Host yetkili kopya maç boyunca bellekte tutulduğu için kötü niyetli bir istemci çok büyük ama geçerli görünen yollarla bellek sıkıştırmaya çalışabilir — 32 nokta ve 4,0 m üst sınırı ve 2 MB bellek hedefi bunu sınırlar (AC-3).
- 80 ms istek sınırı ile slot cooldown (0,8 sn) etkileşimi yüksek ping altında yanlış "sıklık sınırı" reddine yol açabilir — sunucu zamanı tabanlı hesaplama zorunlu.
- 0,4 sn X kesişim penceresi sunucu saatine bağlı; saat kayması varsa kombo kaçırılabilir — host zamanı referans alınmalı.
- Referans repolar MIT olsa da isim/API uyumu birebir olmayabilir; her uyarlamaya `# Uyarlandı:` yorumu ve kaynak linki eklenmeli.

## Assumptions
- Dojo sahnesine ait gerçek dosya adı bilinmiyor; "godot/dojo sahnesi" ifadesi soyut bir yer tutucudur. `plan` adımında kesinleştirilecektir.
- "Hareket kaydı/doğrulama/oynatma yardımcı betiği" gerçekte tek bir dosya mı yoksa birden çok mu bilinmiyor; ayrıştırma `plan` adımına bırakılmıştır.
- `godot/main.gd` içindeki mevcut `kesim_iste` RPC'sinin isim ve imzası korunacak ancak yük (payload) `{slot, yön, sequence}` olarak değiştirilecektir.
- `godot/varlik_secimi.gd` varsayılan üç hareketi (1=yatay kesiş, 2=dikey kesiş, 3=çapraz kesiş) hâlihazırda sağlamıyor olabilir; bu görevde varsayılan tanımları bu betikte barındırılacaktır (varsayım).
- "Kamera 45°" varsayılan doğrultu olarak kabul edilir; farklı kamera açıları için çizim düzlemi yansıtma mantığı kamera betiğinden türetilir.
- Referans repolar (`q-dollar-gesture-godot`, `onedollar-unistroke-coffee`, `GodotIK`, `godot-savekit`, `godot-demo-projects/networking`) MIT lisanslı ve `artifacts/dojo-3-tus/referans/repolar/` altında yerel olarak doğrulandı; uyarlamalar bu dosyalardan yapılacaktır.
- `~/.claude/skills/atdd/SKILL.md` şablonu ve YAML frontmatter alanları bu çıktıya **aynen** uygulanmıştır.

## Unknowns
- Dojo sahnesi ve hareket yardımcı betiğinin gerçek dosya yolları/isimleri.
- `godot/main.gd` içindeki mevcut `kesim_iste` RPC'sinin net imzası ve mevcut replaysizlik mantığı.
- Mevcut `_kol_ik` fonksiyonunun giriş/çıkış sözleşmesi (bu görevde `HareketOynat` entegrasyonunu etkiler).
- `godot/tests/calistir.gd`'deki 57 testin kategorizasyonu (unit/integration/e2e) ve hangilerinin bu görevde adapte edilmesi gerektiği.
- Dojo için hangi UI framework'ün kullanıldığı (Control/CanvasLayer) ve hazır varsayılan hareketlerin nasıl "Kullan" butonuyla onaylatılacağı.

## Sorular ve Cevaplar (ham kayıt)
1. Persona nedir, hangi bağlamda kullanılıyor? → Hızlı tempolu co-op arena oyuncusu; savaş öncesi kendi üç kılıç hareketini tasarlamak istiyor; ana hedef öngörülebilir, sadık ve ağ güvenli icra. (Codex tarafından yanıtlandı — `artifacts/dojo-3-tus/codex/atdd-sorular.out.md`)
2. Dojo ne zaman, nasıl açılır? → Yeni profil / geçerli kayıt yoksa oyun başında zorunlu; üç slot tamamlanmadan savaşa girilemez; sonradan ana menüden; savaşta açılamaz. Varsayılanlar "Kullan" ile onaylanmalı. (Codex tarafından yanıtlandı)
3. Hareket koordinat sistemi ve yeniden örnekleme nedir? → Karakter merkezli yerel, ileri=-Z, kılıç yüksekliğinde dönen düzlem; 32 noktaya yay-uzunluğuna göre eşit aralık; IK erişim sınırına çekme; %20 düzeltme tavanı geçilirse geçersiz; uzunluk 0,4–4,0 m; tekil erişim ≤ ~2,2 m; geçersiz çizim kaydedilmez. (Codex tarafından yanıtlandı)
4. Hareket süresi, kilit, cooldown, hız? → Varsayılan 0,6 sn sabit ilerleme; yön tuşa basış anında nişan yönüyle kilitli; slot başına 0,8 sn cooldown; aynı anda tek hareket; yürüme %50 hız; gövde saldırı yönüne bakar. (Codex tarafından yanıtlandı)
5. Ağ modeli nedir? → Savaşta yalnız `{slot, yön, zaman/sequence}`; üç yol bağlantı/hazırlık sırasında bir kez host'a; host doğrular (yeniden örnekleme, sayı, uzunluk, erişim, sınır, NaN); hasar/temas/X kombo host yetkisinde. (Codex tarafından yanıtlandı)
6. Kalıcılık nasıl? → `user://hareketler_v1.json` + `schema_version` + üç slot + 32 nokta + metadata; yüklemede tam doğrulama; bilinmeyen sürüm/tamamen bozuk dosya `.invalid` karantina + varsayılanlar; eski sürümler açık migrasyonla. (Codex tarafından yanıtlandı)
7. Davranış sözleşmesi log metinleri? → `HAREKET_RED: gecersiz_slot slot=<n>`, `HAREKET_UYARI: kayitsiz_slot varsayilan_yuklendi slot=<n>`, `HAREKET_DOSYA_HATA: varsayilanlar_yuklendi`, `HAREKET_AG: oyuncu_koptu hareket_iptal`, `HAREKET_KISMI: slot_onarildi slot=<n>`, `HAREKET_SONUC_YOK: durum_degismedi`. (Codex tarafından yanıtlandı)
8. Başarı ölçütleri neler? → Hareket başlama %100; host-istemci yolu aynı; geçersiz/cooldown reddi %100; canlı çizim savaşta hiç hareket üretmez; sabit karakterde sapma ≤ 5 cm; hareket eden karakterde yerel uzayda ≤ 8 cm; X kombo 0,4 sn içinde bir kez. (Codex tarafından yanıtlandı)
9. Kapsam dışı? → 4'ten fazla slot, paylaşım/atölye/bulut, savaş içi düzenleme, serbest 3B çizim, animasyon editörü, hareket başına özel hasar, yeni silah sınıfları, kamera yeniden tasarımı, X kombo 0,4 sn dışı değişiklik. (Codex tarafından yanıtlandı)
10. Değişiklik alanları? → `godot/main.gd`, yardımcı betikler, dojo sahnesi, `godot/tests/calistir.gd`; canlı çizim → savaş üretim akışından silinecek; geçici bayrak yalnız rollback için. (Codex tarafından yanıtlandı)
11. Rollback nasıl? → Tek bayrak eski canlı çizimi geri açar; yeni dosya silinmez, eski sürüm yok sayar; bir sonraki kararlı sürümde bayrak ve eski kod kaldırılır; sürüm uyuşmazlığı bağlantıyı reddeder. (Codex tarafından yanıtlandı)
12. Test dağılımı? → %65 unit / %25 integration / %10 e2e; mevcut 57 headless test korunur. (Codex tarafından yanıtlandı)
13. Dojo çizim düzlemi kayması nasıl çözülür? → Fare ışını kılıç yüksekliğindeki düzleme yansıtılır; eski zemin yansıtması terk edilir (teşhis: Claude — y=0 yansıtma, çizgi y=1.0, 45° kamera). (Kullanıcı mesajından, tekrar sorulmadı)
14. X kombo tanımı? → İki oyuncunun kılıç yolları 0,4 sn içinde kesişirse tetiklenir (kullanıcı mesajından). 0,4 sn pencere dışı değişiklik kapsam dışı. (Kullanıcı mesajından, tekrar sorulmadı)
15. Referans repolar nasıl kullanılacak? → MIT lisanslı dört repo `artifacts/dojo-3-tus/referans/repolar/` altında doğrulandı; plan ve kod bu repolardan uyarlanacak, her fonksiyona `# Uyarlandı:` notu eklenecek (`referans-kod` skill'i). (Kullanıcı mesajından, tekrar sorulmadı)
```

Kural: Çıktı yalnızca `atdd.md` içeriğidir.