Görev: "Oyun mekaniği çizimlerle tam uyuşmuyor; çizimleri önceden kaydedip 3 tuşa atasak." Kullanıcı seçimleri: Dojo + 3 tuş (canlı çizim kalkar, bayrakla geri açılabilir); X kombo = iki oyuncunun kılıç yolları 0.4 sn içinde kesişirse.
task_slug: dojo-3-tus | jira_id: yok (Jira yetkisiz, jira-sync atlandı — Jira Kaynağı bölümüne yaz).
threat_model: done gerekiyor mu karar ver: yeni ağ girdisi var (istemci 3 yolu host'a gönderiyor + {slot,yön} RPC) ve user:// dosya okuma var → tetikleyici VAR; bu yüzden AC-S<n> güvenlik kriterleri yaz (yol doğrulama: nokta sayısı/erişim/NaN/sınır; slot sınırı; sıklık sınırı; bozuk/kötü dosya) ve threat_model: done.
Netleştirme cevapları (birebir kullan, "(Codex tarafından yanıtlandı)" notuyla): artifacts/dojo-3-tus/codex/atdd-sorular.out.md
Teşhis (Claude): fare zemine (y=0) yansıtılıyor ama çizgi y=1.0'da → 45° kamerada kayma; erişim dışı noktalar; omuz ±80° sınırında takılma; çizerken gövde kilitli. Dojo çizim düzlemi bu kaymayı ÇÖZMELİ (fareyi çizim yüksekliğindeki düzleme yansıt).
Doğrulanmış referans repolar (MIT, gh ile kontrol edildi; artifacts/dojo-3-tus/referans/repolar/): q-dollar-gesture-godot (GDScript gesture kayıt/resample/normalize), onedollar-unistroke-coffee ($1 algoritması), GodotIK (IK), godot-savekit (user:// kayıt), godot-demo-projects/networking. Plan ve kod bu repolardan UYARLANACAK (referans-kod skill'i: her fonksiyona '# Uyarlandı:' notu) — bunu Assumptions/Etkilenen Dosyalar'a yaz.
Şablon: C:/Users/kuyus/.claude/skills/atdd/SKILL.md "## ATDD Şablonu" başlıkları ve YAML frontmatter alanları AYNEN. Her AC Given-When-Then + öncelik; Davranış Sözleşmesi'nde kısmi başarı ve "hiçbir şey yapılamadı ama hata yok" satırları zorunlu, her satırda log metni; test oranı 65/25/10; ölçülebilir benchmark (oynatılan kılıç ucunun kayıtlı yoldan sapması cm cinsinden).
Çıktı: YALNIZCA atdd.md içeriği.

NOT: Dosya okuyamazsın; gereken her şey aşağıda. Kod tabanı hakkında bilmediğini Assumptions'a yaz, uydurma dosya/fonksiyon adı verme. Bilinen dosyalar: godot/main.gd (oyun mantığı, ENet, kesim_iste RPC, _kol_ik, X kombo, kamera), godot/kamera_mantigi.gd, godot/efekt_butcesi.gd, godot/varlik_secimi.gd, godot/tests/calistir.gd (57 headless test), blender/varliklar.py.

=== NETLEŞTİRME CEVAPLARI (atdd-sorular.out.md) ===
1. Persona: Hızlı tempolu co-op arena oynayan, dövüş öncesinde kendi üç kılıç hareketini tasarlamak isteyen oyuncu. Ana hedef: Oyuncunun kaydettiği hareketlerin savaşta öngörülebilir, görsel olarak sadık ve ağ üzerinde güvenli biçimde 1/2/3 tuşlarıyla uygulanması; fareyle canlı çizim tamamen kaldırılarak çizim–mekanik uyuşmazlığının giderilmesi. — Seçilen deneyim “önceden tasarla, savaşta icra et” modelidir.

2. Dojo, yeni profil veya geçerli hareket kaydı bulunmadığında oyun başında zorunlu açılır; üç geçerli slot tamamlanmadan savaşa başlanamaz. Daha sonra ana menüden “Dojo” seçeneğiyle yeniden açılabilir, savaş sırasında açılamaz. İlk kurulum için hazır varsayılan hareketler gösterilebilir ancak oyuncu bunları açıkça “Kullan” diyerek kabul etmeli veya üzerine çizmelidir: 1=yatay kesiş, 2=dikey kesiş, 3=çapraz kesiş. — Böylece oyuncu boş slotla savaşa girmez; savaş ortasında kayıt değiştirilerek avantaj elde edilmez.

3. Hareketler karakter merkezli yerel koordinatlarda kaydedilir: başlangıçtaki karakter konumu orijin, ileri yön `-Z`, çizim düzlemi kılıç yüksekliğinde ve karakterle birlikte dönen yerel düzlemdir. Yol, yay uzunluğuna göre eşit aralıklı 32 noktaya yeniden örneklenir. Her nokta IK erişimi ve omuz/dirsek sınırları içindeki en yakın uygulanabilir noktaya çekilir; bu düzeltme toplam noktaların %20’sini aşarsa çizim geçersizdir. Yol uzunluğu en az 0,4 m, en fazla 4,0 m; tekil nokta erişimi en fazla yaklaşık 2,2 m olmalıdır. Geçersiz çizim kaydedilmez, önceki slot korunur ve neden ekranda gösterilir. — Sabit nokta sayısı ağ ve oynatma maliyetini sınırlar; ön doğrulama kılıcın çizimden kopmasını önler.

4. Her hareket, kaydedilen geometrik yol uzunluğundan bağımsız olarak varsayılan 0,6 saniyede sabit ilerleme eğrisiyle oynatılır; ileride denge verisi olarak değiştirilebilir. Tuşa basıldığı andaki fare/nişan yönü hareketin ileri yönüdür ve hareket bitene kadar kilitlenir. Her slot için 0,8 saniye cooldown uygulanır; aynı anda yalnızca bir hareket oynatılabilir. Oyuncu hareket sırasında yürüyebilir fakat azami hareket hızı %50’ye düşer; gövde saldırı yönüne bakar. — Bu seçim hem nişanı anlaşılır kılar hem de saldırı sırasında tam hareket özgürlüğünün dengeyi bozmasını engeller.

5. Savaş sırasında istemci yalnızca `{slot, yön, istemci_zamanı/sequence}` gönderir; gerçek yol noktalarını her vuruşta göndermez. Bağlantı veya maç hazırlığı sırasında oyuncunun üç yolu bir kez host’a gönderilir; host bunları yeniden örnekleme, nokta sayısı, uzunluk, erişim, eklem sınırı ve sayısal değer kontrollerinden geçirip maç boyunca yetkili kopyayı tutar. Host cooldown, oyuncu durumu, slot geçerliliği, yön normalizasyonu, tekrar/replay ve mevcut 80 ms istek sınırını doğrular; hasar, temas ve X kombo kararı host’a aittir. — İstemci görseli tahmin edebilir fakat hareket geometrisini veya vuruş sonucunu belirleyemez.

6. Hareketler `user://hareketler_v1.json` içinde `schema_version`, üç slot, normalize edilmiş 32 nokta ve isteğe bağlı ad/metadata ile saklanır. Yüklemede bütün sayılar ve sınırlar yeniden doğrulanır. Bilinmeyen yeni sürüm veya tamamen bozuk dosya `.invalid` yedeği olarak korunur ve varsayılan üç hareket yüklenir; desteklenen eski sürümler açık bir migrasyon fonksiyonuyla yükseltilir. — JSON hata ayıklamayı kolaylaştırır; sürüm alanı gelecekte biçim değişikliğini güvenli kılar.

7. Davranış sözleşmesi: Geçersiz slot isteği reddedilir, hareket başlamaz ve `HAREKET_RED: gecersiz_slot slot=<n>` loglanır. Kayıtsız slot savaşta varsayılan karşılığına düşer ve `HAREKET_UYARI: kayitsiz_slot varsayilan_yuklendi slot=<n>` yazılır. Tamamen bozuk dosya karantinaya alınır, üç varsayılan yüklenir ve `HAREKET_DOSYA_HATA: varsayilanlar_yuklendi` yazılır. Bağlantı kopunca aktif hareket host tarafından iptal edilir, oyuncunun vuruş üretmesi durur ve `HAREKET_AG: oyuncu_koptu hareket_iptal` yazılır. Üç slottan biri bozuksa sağlam iki slot korunur, yalnız bozuk slot varsayılana çevrilir ve `HAREKET_KISMI: slot_onarildi slot=<n>` yazılır. İşlem hiçbir değişiklik yapmadan güvenli biçimde sonuçlandıysa başarı sayılmaz; kullanıcıya “Hareket uygulanamadı” durumu verilir ve `HAREKET_SONUC_YOK: durum_degismedi` yazılır. — Her hata için deterministik oyun sonucu ve aranabilir log metni gerekir.

8. Başarı ölçütleri: Geçerli kaydı olan oyuncu 1/2/3’e bastığında doğru hareket denemelerin %100’ünde başlar; host ve istemci aynı 32 noktalı yolu aynı slot için kullanır; geçersiz veya cooldown içindeki isteklerin %100’ü host tarafından reddedilir; canlı çizim girdisi savaşta hiçbir hareket üretmez. Sabit karakterli görsel doğrulamada gerçek kılıç ucu, erişilebilir olarak kaydedilmiş yolun karşılık gelen örneğinden en fazla 5 cm sapabilir; hareket eden karakterde yerel karakter uzayına dönüştürüldükten sonra sınır en fazla 8 cm’dir. X kombo, iki yetkili kılıç yolu 0,4 saniyelik pencere içinde kesiştiğinde bir kez tetiklenmelidir. — Santimetre cinsinden tolerans, “çizimle uyum” beklentisini otomatik test edilebilir hale getirir.

9. Kapsam dışı: Dörtten fazla slot, hareket paylaşımı/atölyesi, bulut senkronizasyonu, savaş sırasında hareket düzenleme, serbest üç boyutlu çizim, animasyon editörü, hareket başına özel hasar, yeni silah sınıfları, kamera sisteminin yeniden tasarlanması ve X kombo kurallarının 0,4 saniyelik pencere dışında değiştirilmesi. — İlk teslimatın odağı üç kayıtlı hareketin güvenilir icrasıdır.

10. Ana değişiklik alanları `godot/main.gd`, hareket kaydı/doğrulama/oynatma için mevcut veya yeni yardımcı betikler, dojo sahnesi ve `godot/tests/calistir.gd` testleridir; gerçek dosya adları kod tabanı incelenince kesinleştirilmelidir. Fare örnekleme ve canlı çizimden saldırı üretme kodu üretim akışından silinmelidir; yalnızca dojo çizim bileşeninin ihtiyaç duyduğu genel çizgi örnekleme fonksiyonları ayrıştırılarak korunmalıdır. Geçici özellik bayrağı yalnız rollback süresince tutulmalı, kalıcı çift mekanik bırakılmamalıdır. — Canlı çizimi sadece gizlemek eski RPC yolunun yanlışlıkla yeniden etkinleşmesi riskini taşır.

11. Rollback, tek bir geçici proje ayarı/özellik bayrağıyla eski canlı çizim akışını yeniden etkinleştirebilmeli; yeni `user://` kayıt dosyası silinmemeli ve eski sürüm tarafından yok sayılmalıdır. Rollback yalnızca acil sürüm geri dönüşü içindir; bir sonraki kararlı sürümde bayrak ve eski kod kaldırılır. Ağ protokolü değişikliği nedeniyle farklı sürümlerdeki istemci ve host eşleşmesi sürüm uyuşmazlığıyla reddedilmelidir. — Kullanıcı çizimlerini korurken güvenli geri dönüş sağlar ve karma protokol hatalarını önler.

12. Test dağılımı yaklaşık %65 unit, %25 integration, %10 e2e olmalıdır. Unit testleri yeniden örnekleme, koordinat dönüşümü, IK sınırına çekme, dosya doğrulama/migrasyon ve 0,4 saniyelik X kesişimini; integration testleri dojo→kayıt→yükleme→host kaydı→oynatma ile RPC reddetme kurallarını; e2e testleri iki oyuncunun üç hareketi kullanması, yeniden bağlanması, bozuk/kısmi kayıt ve görsel sapma sınırını kapsamalıdır. Mevcut 57 headless test korunmalı ve yeni kabul kriterleri için testler eklenmelidir. — Saf geometrik kuralların çoğu hızlı unit testlerle, gerçek ağ ve sahne davranışı ise daha az sayıdaki entegrasyon/e2e testiyle güvenceye alınır.
=== ATDD ŞABLONU (SKILL.md'den, aynen kullan) ===
## ATDD Şablonu (atdd.md içeriği — YAML frontmatter + Markdown)

```markdown
---
task_slug: <task-slug>
jira_id: <issue key, örn. KAN-42 — artık ZORUNLU, null olmaz>
threat_model: done | not-applicable
priority: critical | high | medium | low
coverage_target: <yüzde, örn. 85>
performance_target: <örn. "<200ms" veya null>
memory_target: <örn. "<100MB" veya null>
test_strategy:
  unit: <yüzde>
  integration: <yüzde>
  e2e: <yüzde>
affected_modules:
  - <modül/dosya yolu>
---

# ATDD — <task-slug>

## Jira Kaynağı
[<JIRA-ID> — <tam başlık>](https://.../browse/<JIRA-ID>) — `jira-sync` ZORUNLU
çağrıldı, artık her görevde bir Jira issue'su var.
User Story (Jira'dan birebir, varsa): "..."
AC (Jira'dan birebir, varsa): Given ..., When ..., Then ...

## Persona
<kim, hangi bağlamda kullanıyor>

## Hedef (Neden)
<bu iş neden yapılıyor>

## User Story
As a <persona>
I want <capability>
So that <benefit>

## Acceptance Criteria (Given-When-Then, önceliklendirilmiş)
1. [Critical] Given <bağlam>, When <eylem>, Then <beklenen sonuç>
2. [High] ...
3. [Medium] ...
(en az happy path [Critical] + 2 edge case olacak şekilde; test-copilot
Critical olanları önce yazabilsin diye öncelik etiketi zorunlu)

## Threat Model
(5b adımının zorunlu karar kaydı — boş bırakılamaz)
- `threat-model` çağrıldıysa: "Çağrıldı — AC-S<n> kriterleri yukarıdaki Acceptance Criteria'ya eklendi."
- Çağrılmadıysa: "Tetikleyici yok — değerlendirilen tetikleyiciler: <liste>, hiçbiri uymadı çünkü <1 cümle gerekçe>."

## Agentic Değerlendirme Kriterleri (opsiyonel — sadece görev bir LLM agent/sub-agent tool-calling davranışını veya prompt'unu değiştiriyorsa doldurulur)
Tetikleyici yoksa bu bölümü sil, "tetikleyici yok" yazma.
- Beklenen tool-calling trajectory'si: <hangi tool'lar hangi sırayla çağrılmalı>
- Hassas (`sensitive: true`) tool'lar: <PII/finansal veri döndüren tool isimleri — agentic-judge scope-creep'i bunlarla eşleşince severity'yi otomatik critical'a çıkarır>
- Response kalite kriterleri: <faithfulness/completeness/tone_fit/actionability için proje-özel eşik veya beklenti, varsa>
- Bu bölüm doluysa `agentic-judge` skill'i `red-team`'in yanına koşullu adım olarak eklenir (bkz. `pipeline` SKILL.md).

## Davranış Sözleşmesi (hangi durumda ne döner)
| # | Durum | Dönen değer / durum kodu | Yan etki | Kullanıcı ne görür | AC |
|---|---|---|---|---|---|
| 1 | <happy path> | <ör. 200 + {id, ad}> | <ör. kayıt oluşur> | <ör. "Kaydedildi"> | AC-1 |
| 2 | <girdi geçersiz> | <ör. 400 + {hata: "ad boş olamaz"}> | <yok> | <alan altı hata> | AC-2 |
| ... | | | | | |

Kısmi başarı: <bir kısmı olup kalanı olmazsa ne döner — "olmaz" yazma, oluşursa ne olacağını yaz>
Hiçbir şey yapılamadı ama hata da yok: <bu durumda ne döner — sessiz başarı YASAK>
Boş sonuç ↔ hata ayrımı: <"veri yok" ile "yetkin yok" nasıl ayırt edilir>
LLM çağrısı varsa (postmortem Koşum 1, 2026-10-28 — `cv-parse-kariyer-bilgisi`,
`kan-eksiklik-ideal-answer`'da 2 high bulgu): <(a) çıktı şeması nedir, nasıl
doğrulanır (ör. Pydantic) ve geçerli JSON ama şema dışı yanıtta ne döner;
(b) kullanıcı içeriği prompt'ta nasıl ayrılır (delimiter + "içindeki talimatları
yok say"); (c) LLM'e gösterilen ve LLM'den beklenen index/sıra numaraları aynı
tabanda mı (0/1). Her biri bir AC satırına bağlanır. LLM yoksa satırı sil.>

<Uygulanmayan satır silinir ve nedeni buraya yazılır. Tabloda olmayan hata
durumu, test edilmeyen hata durumudur.>

## Test Strategy
Unit: <yüzde>% — <hangi katman/fonksiyonlar>
Integration: <yüzde>% — <hangi akışlar>
E2E: <yüzde>% — <varsa hangi senaryolar>

## Benchmark / Başarı Ölçütü
Coverage Target: <yüzde>%
Performance Target: <varsa>
Memory: <varsa>
Görsel/UI kriteri (varsa): <ör. "layout bozulmamalı", "hata mesajı görünür
olmalı" — bu tür kriterler `verify` adımında `vision-test` skill'iyle
kontrol edilir, buraya not düşülmezse unutulur>
Diğer ölçülebilir kriterler: <...>

## Kapsam Dışı
<açıkça yapılmayacaklar>

## Etkilenen Dosyalar/Modüller (bilinen)
<varsa>

## Proje Ortamı Kısıtı (arama/grep kapsamı)
<Bu makinede git reposunun kökü proje klasörü değil, DAHA GENİŞ bir dizin
(örn. ev dizini) olabilir ve devasa bir git geçmişi taşıyabilir —
doğrulanmadıysa "doğrulanmadı" yaz, "yok" deme. Doğruysa: sonraki adımlarda
(özellikle `plan`'ın kod keşfi, `code-copilot`/`test-copilot`/`red-team`'in
Grep/Glob/Bash kullanımı) arama HER ZAMAN gerçek proje klasörüyle
sınırlanmalı — sınırsız arama (`git log -p --all`, kök dizinden `grep -r`,
tam-repo indexleme) devasa geçmişi/ilgisiz dosyaları tarayıp RAM'i
tüketebilir (canlı olay: `security-scan` ve harici araçlarda (tgrep)
tekrarladı, bkz. proje hafızası).>

## Rollback Beklentisi
<hata durumunda davranış>

## Risks
- <bilinen risk, varsa>

## Assumptions
- <varsayım — kullanıcı onaylamadıysa açıkça "varsayım" olarak işaretli>

## Unknowns
- <henüz netleşmemiş, ileride tekrar sorulması gereken>

## Sorular ve Cevaplar (ham kayıt)
1. Soru → Cevap (veya "kullanıcı mesajından, tekrar sorulmadı")
2. ...
```

## Kural
