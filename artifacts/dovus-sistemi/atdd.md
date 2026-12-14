---
task_slug: dovus-sistemi
jira_id: yok
threat_model: done
priority: critical
coverage_target: 85
performance_target: "<1 ms/kare saldırı işleme süresi @ 60 FPS"
memory_target: null
test_strategy:
  unit: 70
  integration: 25
  e2e: 5
affected_modules:
  - godot/main.gd
  - godot/main.tscn
  - godot/hareket_kaydi.gd
  - godot/dojo_kutusu.gd
  - godot/tests/calistir.gd
  - godot/project.godot
---

> Taslak: Codex (atdd-taslak), denetim: Claude. Netleştirme: Codex. Referans: catprisbrey/Third-Person-Controller---Godot-Souls-like (MIT, gh ile doğrulandı). Notion mirror: atlandı.


# ATDD - dovus-sistemi

## Jira Kaynağı
Jira yetkisi bulunmadığı için `jira-sync` atlandı; Jira issue oluşturulmadı ve `jira_id: yok` olarak kaydedildi.

User Story (Jira'dan birebir, varsa): Yok.

AC (Jira'dan birebir, varsa): Yok.

## Persona
Tek başına veya en fazla dört kişilik eşli oyunda klavye ve fare kullanan üçüncü şahıs aksiyon oyuncusu.

## Hedef (Neden)
Çizim, dojo ve önceden kaydedilmiş hareket hazırlığı olmadan oyuncunun doğrudan normal saldırı, savunma ve öne atılarak yapılan hiper saldırı döngüsüne girmesini sağlamak; ağ oyununda sonucu host tarafından doğrulamak ve Faz 2'de eklenecek yaratık zihninin okuyabileceği güvenilir oyuncu durumunu yayınlamak.

1400'lerde samurayların zombilere karşı savaştığı anlatı bu fazda yalnızca temadır.

## User Story
As a tek başına veya en fazla dört kişilik eşli oyunda klavye-fare kullanan üçüncü şahıs aksiyon oyuncusu  
I want sol tıkla normal saldırmak, sağ tık basılıyken blok yapmak ve yeterli stamina ile çift sol tıkla öne atılan hiper saldırı gerçekleştirmek  
So that dojo veya çizgi hazırlığı yapmadan anlaşılır, hızlı ve ağda doğrulanabilir bir yakın dövüş döngüsüne girebileyim.

## Acceptance Criteria (Given-When-Then, önceliklendirilmiş)
1. **AC-1 [Critical]** Given oyuncu saldırı yapabilecek durumda ve normal saldırı bekleme süresi dolmuşken, When oyuncu sol fare tuşuna bir kez tıklayıp 250 ms içinde ikinci kez tıklamazsa, Then hazırlık görseli ilk tıkta başlar, 250 ms sonunda 2,2 m menzilli ve önde 100° yaylı normal saldırı kesinleşir; saldırı 25 hasar, 0,45 saniye toplam süre ve saldırı başlangıçları arasında en az 0,55 saniye bekleme uygular.
2. **AC-2 [Critical]** Given ilk sol tıktan sonra 250 ms çift tıklama penceresi açık, oyuncunun host üzerindeki staminası 50'den büyük ve oyuncu saldırıya uygun durumdayken, When ikinci sol tık pencere içinde gelirse, Then bekleyen normal saldırı hasar vermeden atomik olarak iptal edilir, host 20 stamina düşürür ve oyuncu 0,35 saniyede en fazla 4 m öne ilerleyerek 40 hasarlı hiper saldırı yapar; hiper saldırı i-frame sağlamaz.
3. **AC-3 [High]** Given ilk sol tıktan sonra 250 ms çift tıklama penceresi açıkken, When ikinci tık pencere dışında gelirse, Then ilk tık yalnızca bir normal saldırı üretir ve sonraki tık yeni bir saldırı girişimi olarak değerlendirilir; tek girişten hem normal hem hiper hasarı çıkmaz.
4. **AC-4 [Critical]** Given stamina azamisi 100 iken, When oyuncu Shift ile koşar, Space ile atılır, hiper saldırı yapar veya bir darbeyi başarıyla bloklarsa, Then host sırasıyla saniyede 15, tek seferde 25, tek seferde 20 ve darbe başına 20 stamina düşürür; stamina 0–100 aralığında tutulur.
5. **AC-5 [High]** Given oyuncunun son stamina harcamasının üzerinden 0,75 saniye geçmişken, When oyuncu stamina harcayan bir eylem yapmadan oyunda kalırsa, Then stamina host üzerinde saniyede 20 puan hızla ve en fazla 100'e kadar yenilenir.
6. **AC-6 [Critical]** Given host üzerindeki stamina 50 veya daha azken, When oyuncu hiper saldırı isterse, Then saldırı ve ileri hareket başlamaz, stamina değişmez, `SALDIRI_RED reason=stamina_yetersiz tip=hiper mevcut=<n> gerekli_esik=50` logu üretilir, stamina çubuğu kısa süre kırmızı titreşir ve 0,8 saniye boyunca `Hiper için stamina %50'den fazla olmalı` metni gösterilir.
7. **AC-7 [High]** Given oyuncunun staminası koşmayı sürdürmeye yetmediğinde, When Shift basılı tutulursa, Then koşma yürümeye düşer; Given stamina Space atılmasının 25 puanlık maliyetine yetmediğinde, When Space'e basılırsa, Then atılma başlamaz ve stamina negatif olmaz.
8. **AC-8 [Critical]** Given oyuncu sağ fare tuşunu basılı tutuyor ve blok kırılması yaşamamışken, When öndeki 120° koniden bir darbe gelirse, Then yeterli stamina varsa hasarın %100'ü kesilir, host 20 stamina düşürür ve oyuncunun hareket hızı 5,0 m/sn'den 2,0 m/sn'ye iner.
9. **AC-9 [Critical]** Given blok aktifken oyuncunun staminası 20'den azsa, When bloklanabilir bir darbe gelirse, Then darbe tam hasar verir, blok kapanır ve oyuncu 1,0 saniye boyunca blok veya saldırı yapamaz.
10. **AC-10 [High]** Given blok aktifken, When darbe öndeki 120° koninin dışından gelirse, Then blok hasarı azaltmaz ve bloklanan darbe stamina maliyeti uygulanmaz.
11. **AC-11 [High]** Given oyuncu blok durumundayken, When normal veya hiper saldırı isterse, Then saldırı ve stamina değişikliği oluşmaz ve `SALDIRI_RED reason=blok_aktif` logu üretilir.
12. **AC-12 [Critical]** Given istemci bir dövüş eylemi istiyorken, When ağ isteğini gönderirse, Then yük yalnızca `{tip: "normal"|"hiper"|"blok_basla"|"blok_bitir", yaw, sequence}` alanlarını içerir; gönderen `peer_id` RPC bağlamından host tarafından belirlenir ve istemciden gelen stamina, hasar, konum veya isabet iddiası kabul edilmez.
13. **AC-13 [Critical]** Given bir saldırı host tarafından kabul edildiğinde, When isabet çözümlemesi tamamlanırsa, Then menzil, yay, hedefler, hasar, blok, stamina, saldırı zamanı ve sonuç bütünüyle host tarafından hesaplanır ve tüm peer'lara aynı yetkili sonuç yayınlanır.
14. **AC-14 [High]** Given iki oyuncunun hiper saldırıları 0,4 saniye içinde kesişirken, When host saldırıları çözümlerse, Then özel X kombo, patlama, ek hasar veya karşılıklı iptal oluşmaz; iki saldırı normal çarpışma ve hasar kurallarıyla bağımsız değerlendirilir.
15. **AC-15 [Critical]** Given yeni dövüş sistemi yüklendiğinde, When oyuncu sahneye girerse, Then çizgi çizme, dojo, üç hareket slotu, 1/2/3 hareket girdileri, X kombo, hareket RPC'leri ve canlı çizim rollback bayrağı bulunmaz; normal saldırı, blok ve hiper saldırı doğrudan kullanılabilir.
16. **AC-16 [High]** Given eski bir kurulumda `user://hareketler_v1.json` mevcutken, When yeni sürüm açılırsa, Then dosya okunmaz, yazılmaz veya otomatik silinmez ve oyunun açılışını etkilemez.
17. **AC-17 [High]** Given oyuncu oyundayken, When stamina veya blok durumu değişirse, Then HUD 0–100 stamina çubuğunu, sayısal stamina değerini ve sağ tık basılıyken belirgin `BLOK` göstergesini güncel değerle gösterir.
18. **AC-18 [Critical]** Given host üzerinde oyuncu durumu veya saldırı sonucu değiştiğinde, When değişiklik yetkili olarak kesinleşirse, Then Faz 2 yaratık zihninin tüketebilmesi için `{peer_id, blok_aktif, stamina, son_saldiri_turu, son_saldiri_zamani}` durumu yayınlanır; reddedilen saldırı `son_saldiri_turu` veya `son_saldiri_zamani` alanlarını değiştirmez.
19. **AC-19 [High]** Given geçerli bir normal veya hiper saldırı hiçbir hedefe değmezken, When host saldırıyı tamamladığında, Then `SALDIRI_OK tip=<tip> hit_count=0 stamina=<n>` sonucu ve logu üretilir; bu durum hata veya sessiz başarısızlık sayılmaz.
20. **AC-20 [Critical]** Given saldırının herhangi bir doğrulama veya uygulama adımı başarısızken, When saldırının hareketi ya da geçici durumu kısmen başlatılmışsa, Then hareket, hasar, hedef durumu, saldırı zamanı ve stamina değişikliklerinin tamamı geri alınır; `SALDIRI_RED reason=atomik_dogrulama` sonucu ve logu üretilir.
21. **AC-21 [High]** Given geçerli bir eylem isteği hiçbir durum değişikliği, isabet, açık ret veya tamamlanma sonucu üretmediyse, When işlem döngüsü biterse, Then sessiz başarı döndürülmez; `SALDIRI_RED reason=sonucsuz_islem` sonucu ve logu üretilir.
22. **AC-S1 [Critical]** Given aynı peer normal saldırı için 0,55 saniyeden veya hiper saldırı için 0,35 saniyeden kısa aralıklarla istek gönderirken, When host isteği doğrularsa, Then istek uygulanmaz ve `SALDIRI_RED reason=siklik_siniri tip=<tip> peer_id=<id>` logu üretilir.
23. **AC-S2 [Critical]** Given istemci hiper saldırı isteği gönderirken, When istemcinin bildirdiği veya yerel olarak gösterdiği stamina host durumuyla çelişirse, Then yalnızca host üzerindeki stamina kullanılır; host staminası 50 veya daha azsa istek reddedilir, 50'den büyükse tam 20 puan host üzerinde atomik olarak düşürülür.
24. **AC-S3 [Critical]** Given saldırı veya blok isteğindeki `yaw` NaN, pozitif/negatif sonsuz ya da son yetkili oyuncu yönünden izin verilen makul farkın dışındayken, When host isteği doğrularsa, Then istek uygulanmaz ve `SALDIRI_RED reason=gecersiz_yaw peer_id=<id>` logu üretilir.
25. **AC-S4 [Critical]** Given istemci sahte `blok_basla`, `blok_bitir`, tekrar sequence veya imkânsız durum geçişi gönderirken, When host isteği işlerse, Then host yalnızca kendi durum makinesindeki blok durumunu geçerli sayar; geçersiz geçiş hasarı engellemez ve `SALDIRI_RED reason=gecersiz_durum tip=<tip> peer_id=<id>` logu üretilir.
26. **AC-S5 [Critical]** Given hiper saldırı kabul edildiğinde, When oyuncunun başlangıç ve bitiş konumları host tarafından hesaplanırsa, Then yatay yer değiştirme 4 m'yi ve süre 0,35 saniyeyi aşmaz; istemci konum sıçraması veya daha uzak bitiş konumu gönderirse yok sayılır ve `SALDIRI_RED reason=hiper_mesafe_siniri peer_id=<id>` logu üretilir.
27. **AC-S6 [Critical]** Given bir peer daha önce kabul edilmiş veya reddedilmiş bir `sequence` değerini tekrar gönderirken ya da monoton artmayan bir değer kullanırken, When host isteği doğrularsa, Then istek yeniden uygulanmaz ve `SALDIRI_RED reason=sequence_tekrar peer_id=<id> sequence=<n>` logu üretilir.
28. **AC-22 [High]** Given referans repodan saldırı, blok, stamina, dodge veya kombo-penceresi mantığı uyarlanırken, When yeni ya da değiştirilen her uyarlanmış fonksiyon yazılırsa, Then fonksiyonun üzerinde kaynağı belirten `# Uyarlandı: artifacts/samuray-yaratik/referans/repolar/Third-Person-Controller---Godot-Souls-like/<dosya> (MIT) — <uyarlanan davranış>` notu bulunur; özgün proje glue fonksiyonları `# Uyarlandı: YOK — glue: <amaç>` biçiminde işaretlenir.

## Threat Model
`threat-model` çağrıldı — yeni saldırı, blok ve hiper saldırı ağ RPC'leri nedeniyle AC-S1–AC-S6 kriterleri Acceptance Criteria bölümüne eklendi. Kapsanan tehditler: istek sıklığı kötüye kullanımı, istemci stamina sahteciliği, NaN/sonsuz veya yetkisiz yaw, blok durumu sahteciliği, hiper atılma mesafesi manipülasyonu, tekrar oynatma ve monoton olmayan sequence.

## Davranış Sözleşmesi (hangi durumda ne döner)
| # | Durum | Dönen değer / durum kodu | Yan etki | Kullanıcı ne görür | AC |
|---|---|---|---|---|---|
| 1 | Tek tıkla geçerli normal saldırı ve en az bir isabet | `{"durum":"SALDIRI_OK","tip":"normal","hit_count":<n>,"hasar":25,"stamina":<n>}`; log: `SALDIRI_OK tip=normal hit_count=<n> stamina=<n>` | Host hedeflere 25 hasar uygular; saldırı zamanı güncellenir | Normal saldırı animasyonu ve isabet geri bildirimi | AC-1, AC-13 |
| 2 | Geçerli normal saldırı, hedef yok | `{"durum":"SALDIRI_OK","tip":"normal","hit_count":0,"hasar":0,"stamina":<n>}`; log: `SALDIRI_OK tip=normal hit_count=0 stamina=<n>` | Hedef veya stamina değişmez; saldırı zamanı güncellenir | Normal saldırı animasyonu, isabet efekti yok | AC-19 |
| 3 | Geçerli hiper saldırı ve en az bir isabet | `{"durum":"SALDIRI_OK","tip":"hiper","hit_count":<n>,"hasar":40,"stamina":<n>}`; log: `SALDIRI_OK tip=hiper hit_count=<n> stamina=<n>` | Bekleyen normal saldırı iptal edilir; host 20 stamina düşürür, oyuncuyu en fazla 4 m ilerletir ve hedeflere 40 hasar uygular | Hiper atılma/saldırı animasyonu ve güncellenmiş stamina | AC-2, AC-13 |
| 4 | Geçerli hiper saldırı, hedef yok | `{"durum":"SALDIRI_OK","tip":"hiper","hit_count":0,"hasar":0,"stamina":<n>}`; log: `SALDIRI_OK tip=hiper hit_count=0 stamina=<n>` | Host 20 stamina düşürür ve oyuncuyu en fazla 4 m ilerletir; hedef değişmez | Hiper atılma animasyonu, isabet efekti yok | AC-2, AC-19 |
| 5 | Geçerli blok başlangıcı | `{"durum":"BLOK_OK","aktif":true,"stamina":<n>}`; log: `BLOK_OK aktif=true peer_id=<id>` | Host blok durumunu açar, yürüyüş hızını 2,0 m/sn yapar ve durumu yayınlar | `BLOK` göstergesi görünür | AC-8, AC-17, AC-18 |
| 6 | Geçerli blok bitişi | `{"durum":"BLOK_OK","aktif":false,"stamina":<n>}`; log: `BLOK_OK aktif=false peer_id=<id>` | Host blok durumunu kapatır, normal yürüyüş hızını geri getirir ve durumu yayınlar | `BLOK` göstergesi kaybolur | AC-8, AC-17, AC-18 |
| 7 | Önden gelen darbe yeterli stamina ile bloklanır | `{"durum":"BLOK_DARBE_OK","hasar":0,"stamina_maliyeti":20,"stamina":<n>}`; log: `BLOK_DARBE_OK peer_id=<id> hasar=0 stamina=<n>` | Hasar uygulanmaz, host 20 stamina düşürür | Blok geri bildirimi ve azalan stamina | AC-8 |
| 8 | Blok aktif fakat stamina 20'den az | `{"durum":"BLOK_KIRILDI","hasar":<tam_hasar>,"kilit_suresi":1.0,"stamina":<n>}`; log: `BLOK_KIRILDI peer_id=<id> stamina=<n>` | Tam hasar uygulanır, blok kapanır, 1,0 sn saldırı/blok kilidi başlar | Blok kırılma geri bildirimi; `BLOK` göstergesi kapanır | AC-9 |
| 9 | Darbe blok konisinin dışından gelir | `{"durum":"HASAR_OK","bloklandi":false,"hasar":<tam_hasar>,"stamina":<n>}`; log: `HASAR_OK peer_id=<id> bloklandi=false neden=koni_disi` | Tam hasar uygulanır; blok stamina maliyeti yoktur | Normal hasar geri bildirimi | AC-10 |
| 10 | Geçersiz/eksik `tip`, `yaw` veya `sequence` | `{"durum":"SALDIRI_RED","reason":"gecersiz_istek"}`; log: `SALDIRI_RED reason=gecersiz_istek peer_id=<id>` | Saldırı, hareket, hasar ve stamina değişikliği yok | Eylem başlamaz | AC-12, AC-S3, AC-S6 |
| 11 | Hiper isteğinde host staminası 50 veya daha az | `{"durum":"SALDIRI_RED","reason":"stamina_yetersiz","tip":"hiper","mevcut":<n>,"gerekli_esik":50}`; log: `SALDIRI_RED reason=stamina_yetersiz tip=hiper mevcut=<n> gerekli_esik=50` | Saldırı ve hareket başlamaz; stamina değişmez | Stamina çubuğu kırmızı titreşir; 0,8 sn uyarı metni | AC-6, AC-S2 |
| 12 | Blok sırasında saldırı isteği | `{"durum":"SALDIRI_RED","reason":"blok_aktif"}`; log: `SALDIRI_RED reason=blok_aktif peer_id=<id>` | Saldırı ve stamina değişikliği yok | Saldırı başlamaz; blok göstergesi kalır | AC-11 |
| 13 | Normal veya hiper sıklık sınırı aşılır | `{"durum":"SALDIRI_RED","reason":"siklik_siniri","tip":"<tip>"}`; log: `SALDIRI_RED reason=siklik_siniri tip=<tip> peer_id=<id>` | İstek uygulanmaz | Yeni saldırı animasyonu başlamaz | AC-S1 |
| 14 | Sahte veya imkânsız blok/durum geçişi | `{"durum":"SALDIRI_RED","reason":"gecersiz_durum","tip":"<tip>"}`; log: `SALDIRI_RED reason=gecersiz_durum tip=<tip> peer_id=<id>` | Host durumu değişmez; sahte blok hasarı kesmez | Yetkili durum korunur | AC-S4 |
| 15 | Hiper hareketi 4 m veya 0,35 sn sınırını aşmaya çalışır | `{"durum":"SALDIRI_RED","reason":"hiper_mesafe_siniri"}`; log: `SALDIRI_RED reason=hiper_mesafe_siniri peer_id=<id>` | İstemci konum iddiası uygulanmaz; yetkili konum korunur | Yetkisiz sıçrama görülmez | AC-S5 |
| 16 | Tekrar veya monoton olmayan sequence | `{"durum":"SALDIRI_RED","reason":"sequence_tekrar","sequence":<n>}`; log: `SALDIRI_RED reason=sequence_tekrar peer_id=<id> sequence=<n>` | İstek ikinci kez uygulanmaz | Yinelenen animasyon/hasar görülmez | AC-S6 |
| 17 | **Kısmi başarı:** hareket başladı ancak kalan doğrulama ya da uygulama başarısız | `{"durum":"SALDIRI_RED","reason":"atomik_dogrulama"}`; log: `SALDIRI_RED reason=atomik_dogrulama peer_id=<id>` | Hareket, hasar, hedef durumu, saldırı zamanı ve stamina bütünüyle önceki yetkili duruma geri alınır | Saldırı sonucu gösterilmez; oyuncu yetkili konumuna döner | AC-20 |
| 18 | **Hiçbir şey yapılamadı ama hata yok:** geçerli görünen istek durum değişikliği, isabet, açık ret veya tamamlanma üretmedi | `{"durum":"SALDIRI_RED","reason":"sonucsuz_islem"}`; log: `SALDIRI_RED reason=sonucsuz_islem peer_id=<id> tip=<tip>` | Hiçbir oyun durumu değiştirilmez | Sessiz başarı oluşmaz; eylem tamamlanmış gösterilmez | AC-21 |
| 19 | İki hiper saldırı 0,4 sn içinde kesişir | Her saldırı için bağımsız `{"durum":"SALDIRI_OK","tip":"hiper","hit_count":<n>,"stamina":<n>}`; ayrı `SALDIRI_OK` logları | X kombo veya ek etki yok; sonuçlar host tarafından bağımsız uygulanır | Yalnız iki normal hiper saldırı sonucu | AC-14 |
| 20 | Faz 2 oyuncu durum yayını | `{"peer_id":<id>,"blok_aktif":<bool>,"stamina":<0..100>,"son_saldiri_turu":"normal"|"hiper"|null,"son_saldiri_zamani":<host_zamani>|null}`; log: `OYUNCU_DURUM_YAYIN peer_id=<id> blok=<bool> stamina=<n> son_saldiri=<tur|null>` | Yetkili durum yaratık zihninin okuyacağı kanala/sinyale yayınlanır | Doğrudan oyuncu bildirimi yok; HUD aynı yetkili durumu gösterir | AC-18 |

Kısmi başarı: Saldırı atomiktir. Hareket veya geçici saldırı durumu başlamış olsa bile doğrulama ya da uygulamanın kalan kısmı başarısızsa hareket, hasar, hedef durumu, saldırı zamanı ve stamina geri alınır; `SALDIRI_RED reason=atomik_dogrulama` döner ve aynı metin loglanır.

Hiçbir şey yapılamadı ama hata da yok: Geçerli görünen bir istek durum değişikliği, isabet, açık ret veya tamamlanma üretmezse başarı döndürülmez; `SALDIRI_RED reason=sonucsuz_islem` döner ve `SALDIRI_RED reason=sonucsuz_islem peer_id=<id> tip=<tip>` loglanır.

Boş sonuç ↔ hata ayrımı: Meşru ıskalama `SALDIRI_OK` ve `hit_count=0` ile gösterilir. Geçersiz, reddedilmiş veya sonuçsuz işlem `SALDIRI_RED` ve somut `reason` ile gösterilir. Bu iki durum aynı dönüş değeri veya log metnini kullanamaz.

Dış ağ/DB/API bağımlılığı satırı uygulanmaz; dövüş kararı oyunun host otoritesi ve mevcut Godot çok oyunculu oturumu içinde çözülür. Ağ üzerinden gelen RPC'nin reddi yukarıdaki güvenlik ve hata satırlarında ayrı ayrı sözleşmeye bağlanmıştır.

Zaman aşımı satırı ayrıca uygulanmaz; özellik beklemeli harici çağrı yapmaz. Çift tık penceresinin dolması hata değil, AC-1 ve AC-3 kapsamında normal saldırıyı kesinleştiren oyun kuralıdır.

Yetkisiz erişim ayrı kimlik doğrulama satırı olarak uygulanmaz; gönderen oyuncu kimliği istemci yükünden değil RPC'nin gönderen peer bilgisinden alınır. Başka peer adına durum üretme girişimi AC-12 ve AC-S4 kapsamında `gecersiz_istek`/`gecersiz_durum` olarak reddedilir.

LLM çağrısı bulunmadığı için LLM çıktı şeması, prompt ayrıştırması ve indeks tabanı satırları uygulanmaz.

## Test Strategy
Unit: %70 — çift tık durum makinesi, saldırı zamanlaması, menzil/yay hesabı, stamina tüketim-yenilenme kuralları, blok konisi, blok kırılması, atomik rollback, sequence ve yaw doğrulaması, hiper mesafe sınırı ve durum sinyali yükü.

Integration: %25 — istemci isteği → host doğrulaması → isabet/hasar/stamina çözümlemesi → tüm peer'lara sonuç yayını; blok ve saldırı geçişleri; eski dojo/çizgi bağlantılarının kaldırılması; `user://hareketler_v1.json` dosyasına dokunulmaması.

E2E: %5 — gerçek sahnede tek tık normal saldırı, çift tık hiper saldırı, sağ tık blok, stamina HUD geri bildirimi, 70° arkadan kamera, dört oyuncuya kadar host-istemci sonuç eşitliği ve ekran görüntüsü/kayıt tabanlı görsel doğrulama.

Kritik host doğrulama ve stamina durum makinesi dallarında %100 dal kapsamı zorunludur. Tüm yeni dövüş testleri geçmeli ve kapsam dışı mevcut testlerde regresyon olmamalıdır.

## Benchmark / Başarı Ölçütü
Coverage Target: İlgili yeni veya değiştirilen dövüş kodunda en az %85; kritik host doğrulama ve stamina durum makinesi dallarında %100.

Performance Target: 60 FPS hedefinde saldırı isteğinin doğrulama ve çözümleme maliyeti kare başına 1 ms'yi aşmamalı. Dört eşzamanlı oyuncunun geçerli saldırı isteklerinde kare süresi bütçesi korunmalı.

Memory: Yeni dövüş sistemi için ayrıca sayısal bellek bütçesi belirlenmedi; dojo/çizgi yolları ve slot kopyaları kaldırıldığı için sürekli büyüyen saldırı veya sequence koleksiyonu oluşmamalı. Tekrar koruma kayıtları sınırlı tutulmalı.

Görsel/UI kriteri (varsa): 70° arkadan kamera korunmalı; normal saldırının öndeki 100° yayı, hiper saldırının 4 m ileri hareketi, blok sırasında 2,0 m/sn yürüyüş, stamina tüketim/dolumu, `BLOK` göstergesi ve reddedilen hiper geri bildirimi ekran kaydı veya kare görüntüleriyle doğrulanmalı.

Diğer ölçülebilir kriterler:

- Yeni dövüş kapsamındaki otomatik testlerin %100'ü geçmeli.
- Mevcut kapsam dışı testlerde regresyon olmamalı.
- Kaynak kodda ve aktif testlerde dojo, çizgi saldırısı, hareket slotu, X kombo ve 1/2/3 hareket girdisi referansı kalmamalı.
- Host ile tüm istemciler aynı saldırı türü, `hit_count`, hasar, stamina ve blok sonucunu gözlemlemeli.
- Hiper saldırının yetkili yatay ilerlemesi hiçbir durumda 4 m'yi, süresi 0,35 saniyeyi aşmamalı.
- Geçerli bir saldırı ya açık bir `SALDIRI_OK` ya da nedenli `SALDIRI_RED` üretmeli; sessiz sonuç oranı %0 olmalı.
- Eski 143 testin kaldırılan dojo/çizgi davranışına ait olanları yeni dövüş testleriyle değiştirilirken kapsam dışı kalan testler geçmeye devam etmeli.

## Kapsam Dışı
- Faz 2 yaratık/zombi yapay zekâsının karar verme, hedef seçme veya saldırı davranışı.
- Yeni düşman türleri, yaratık animasyonları veya yaratık saldırıları.
- 1400'ler samuray-zombi temasının görev, hikâye, diyalog veya ilerleme sistemi.
- Normal saldırı için çok aşamalı kombo zinciri.
- X kombo, hiper saldırı kesişme patlaması veya iki oyuncuya özel saldırı.
- Hiper saldırıda i-frame.
- Eski çizgi/dojo sistemini çalışma zamanı bayrağıyla saklamak.
- Eski `user://hareketler_v1.json` dosyasını dönüştürmek, okumak veya silmek.
- İstemcinin hasar, stamina, isabet veya yetkili konum hesaplaması.
- Jira issue oluşturma veya güncelleme; yetki bulunmadığı için bu görevde atlanmıştır.

## Etkilenen Dosyalar/Modüller (bilinen)
- `godot/main.gd`: çizgi, dojo, slot, X kombo ve hareket RPC'lerinin kaldırılması; normal saldırı, çift tık/hiper, blok, stamina, host doğrulama, sonuç yayını, HUD ve Faz 2 durum sinyallerinin eklenmesi.
- `godot/main.tscn`: stamina çubuğu, sayısal stamina, `BLOK` göstergesi ve hiper ret geri bildirimi için gerekebilecek sahne/UI değişiklikleri.
- `godot/hareket_kaydi.gd`: çizgi ve kaydedilmiş hareket sistemiyle birlikte silinmesi.
- `godot/dojo_kutusu.gd`: dojo sistemiyle birlikte silinmesi.
- `godot/tests/calistir.gd`: dojo, çizim, slot, hareket RPC ve X kombo testlerinin kaldırılıp yeni dövüş, ağ güvenliği, HUD ve durum sinyali testleriyle değiştirilmesi.
- `godot/project.godot`: yeni giriş eylemleri gerekiyorsa sol tık, sağ tık, Shift ve Space eşlemelerinin doğrulanması.
- `artifacts/samuray-yaratik/referans/repolar/Third-Person-Controller---Godot-Souls-like/scripts/PlayerTemplate.gd`: MIT lisanslı saldırı, blok, stamina, dodge ve kombo-penceresi davranışları için salt okunur uyarlama kaynağı.
- `godot/LISANSLAR.md`: referans koddan gerçekten uyarlama yapıldığında MIT atfının doğrulanması/güncellenmesi.

## Proje Ortamı Kısıtı (arama/grep kapsamı)
Çalışma alanının gerçek kapsamı `C:\Users\kuyus\OneDrive\Belgeler\Masaüstü\fortnite` klasörüdür. Git deposunun bu klasörden daha geniş bir üst dizine kurulup kurulmadığı doğrulanmadı. Sonraki adımlarda kod keşfi, test, uygulama, doğrulama ve inceleme aramaları bu proje klasörüyle; referans kod aramaları ise yalnızca `artifacts/samuray-yaratik/referans/repolar/Third-Person-Controller---Godot-Souls-like` ile sınırlandırılmalıdır. Üst dizinden sınırsız geçmiş veya dosya taraması yapılmamalıdır.

## Rollback Beklentisi
Rollback yalnızca commit/revert ile eski sürüme dönerek yapılır. Eski çizgi sistemi için çalışma zamanı özelliği, gizli ikinci uygulama veya canlı çizim rollback bayrağı bırakılmaz.

Yeni dağıtım başarısız olursa kod değişiklikleri birlikte geri alınır. `user://hareketler_v1.json` yeni sürüm tarafından okunmadığı, yazılmadığı veya silinmediği için kullanıcı verisi kurtarma işlemi gerekmez.

Tek bir saldırı işlemi içindeki çalışma zamanı rollback'i atomiktir: doğrulama veya uygulama tamamlanamazsa hareket, stamina, hasar, hedef durumu ve saldırı zamanı birlikte önceki yetkili duruma döner.

## Risks
- İlk tık animasyonunun hemen başlayıp hasarın 250 ms sonra kesinleşmesi, istemci görseliyle host sonucu arasında yanlış eşleme oluşturabilir.
- Ağ gecikmesi çift tık algısının istemci zamanı ile host zamanı arasında farklı yorumlanmasına yol açabilir; kabul kararı ve saldırı sonucu host otoritesinde tekil olmalıdır.
- Normal saldırının 0,55 saniyelik başlangıç sınırı ile hiper saldırının 0,35 saniyelik sınırının farklı olması durum makinesinde yarış koşulu yaratabilir.
- Blok başlangıç/bitiş paketlerinin gecikmesi veya sırasının değişmesi, host doğrulaması yetersizse sahte blok durumuna yol açabilir.
- Hiper saldırının hareket ve hasarı aynı atomik işlemde çözülmezse stamina düşüp hareketin veya hasarın uygulanmadığı kısmi sonuç oluşabilir.
- Mevcut `main.gd` çizgi, dojo, ağ, görsel efekt ve oyun akışını birlikte taşıdığı için eski sistemi kaldırırken kapsam dışı davranışlarda regresyon riski yüksektir.
- Dojo/çizgi testlerinin çok sayıda olması, test sayısını korumaya odaklanılırsa kaldırılmış davranışın yanlışlıkla yaşatılmasına neden olabilir.
- `son_saldiri_zamani` için istemci saati kullanılması Faz 2 yaratık zihninde tutarsızlığa yol açar; host zamanı kullanılmalıdır.
- Referans repo Godot sürümü veya mimarisi mevcut projeden farklı olabilir; doğrudan kopyalama yerine davranış uyarlaması gerekir.
- Referans koddan uyarlanan fonksiyonlarda kaynak notu unutulursa lisans/izlenebilirlik kabul kriteri ihlal edilir.

## Assumptions
- Referans repo `artifacts/samuray-yaratik/referans/repolar/Third-Person-Controller---Godot-Souls-like` MIT lisanslıdır ve saldırı, blok, stamina, dodge ile kombo-penceresi davranışları mevcut projeye uyarlanacaktır.
- Referans koddan uyarlanan **her fonksiyonun** üzerinde `# Uyarlandı: artifacts/samuray-yaratik/referans/repolar/Third-Person-Controller---Godot-Souls-like/<dosya> (MIT) — <uyarlanan davranış>` notu bulunacaktır.
- Referanstan alınmayan proje-özel bağlantı/glue fonksiyonlarında mevcut izlenebilirlik biçimi korunarak `# Uyarlandı: YOK — glue: <amaç>` notu kullanılacaktır.
- Stamina azamisi 100 olduğu için “%50'den fazla” koşulu `stamina > 50`, “%20 harcama” ise 20 puan olarak uygulanacaktır.
- Normal saldırının 100° ve bloğun 120° açısı, oyuncunun host tarafından bilinen ileri yönü merkez alınarak yatay düzlemde ölçülecektir.
- Hiper saldırının 4 m sınırı yatay yer değiştirmedir; düşey fizik hareketi hiper menziline eklenmez.
- `son_saldiri_zamani` hostun tekdüze oyun zamanı üzerinden yayınlanacaktır.
- Yaratık zihni bu fazda uygulanmayacak; yalnızca okuyacağı yetkili oyuncu durum sözleşmesi ve sinyal/yayın mekanizması sağlanacaktır.
- Mevcut kamera karakterin arkasında 70° ve yatay fare dönüşlü yapısını koruyacaktır.
- Mevcut 143 testin dojo/çizgi sistemine özgü olanları artık ürün gereksinimini temsil etmediği için silinecek veya yeni dövüş davranışını doğrulayan testlerle değiştirilecektir.
- Yeni ağ RPC adları ve GDScript fonksiyon adları plan aşamasında belirlenecektir; bu ATDD dönüş yüklerini ve davranışı sabitler, iç isimlendirmeyi sabitlemez.

## Unknowns
- “Yaw'ın son yetkili oyuncu yönüyle makul farkı” için sayısal azami açı henüz belirlenmedi; plan aşamasında mevcut ağ güncelleme sıklığı ve fare dönüş hızı incelenerek sabitlenmelidir.
- Faz 2 oyuncu durumunun Godot `signal`, yerel durum deposu, RPC yayını veya bunların birleşimi olarak sunulacağı henüz belirlenmedi; dışarıdan okunabilir yük şeması AC-18 ile sabittir.
- Bir normal veya hiper saldırının aynı yay içinde birden fazla hedefe vurup vuramayacağı ve hedef başına tek isabet deduplikasyon anahtarı henüz belirlenmedi.
- Blok kırılması için özel animasyon/ses varlıklarının bulunup bulunmadığı bilinmiyor; davranış ve 1,0 saniyelik kilit zorunlu, varlık seçimi plan aşamasına bırakılmıştır.
- Hiper saldırının duvar veya arena sınırına çarptığında kalan mesafeyi iptal mi edeceği yoksa kayma uygulayıp uygulamayacağı belirtilmedi; her durumda host hareketi 4 m ile sınırlamalıdır.
- Mevcut düşmanların can/hasar modelinin 25 ve 40 hasarı hangi fonksiyon üzerinden kabul edeceği plan aşamasında kod keşfiyle kesinleştirilecektir.

## Sorular ve Cevaplar (ham kayıt)
1. Persona/hedef → Tek başına veya en fazla 4 kişilik eşli oyunda, klavye-fare kullanan üçüncü şahıs aksiyon oyuncusu; hedef, çizim/dojo hazırlığı olmadan doğrudan saldırı–savunma–hiper saldırı döngüsüne girmek ve ilerideki zombi YZ'sine okunabilir bir oyuncu durumu sunmaktır. Mevcut proje 4 oyunculu ağ yapısına, arkadan kameraya ve yakın dövüş arenasına dayanıyor; 1400'ler samuray-zombi anlatısı bu fazda yalnızca tema olacak. **(Codex tarafından yanıtlandı)**
2. Normal saldırı → 2,2 m menzil, önde 100° yay, 25 hasar, 0,45 sn toplam süre ve saldırı başlangıçları arasında 0,55 sn bekleme; normal saldırı kombosu olmayacak. Mevcut 2 m çizgi menziline yakın kalır, geniş yay fareyle yönelimi affeder ve bu fazdaki üç temel eylemi gereksiz kombo durumlarıyla karmaşıklaştırmaz. **(Codex tarafından yanıtlandı)**
3. Çift tık/hiper → Çift tık penceresi 250 ms olacak; ilk tık saldırı hazırlığını/animasyonunu hemen başlatacak fakat normal hasar 250 ms sonunda kesinleşecek. İkinci tık zamanında ve stamina uygunsa normal saldırı iptal edilip hiper saldırıya dönüşecek. Hiper 4 m'yi 0,35 sn'de kat edecek, 40 hasar verecek ve i-frame vermeyecek. Böylece tek tık tepkisiz görünmez, aynı çift tıktan hem normal hem hiper hasarı çıkmaz ve hiper saldırı Space atılmasının savunma amaçlı dokunulmazlığını taklit etmez. **(Codex tarafından yanıtlandı)**
4. Stamina → Azami 100; son harcamadan 0,75 sn sonra saniyede 20 dolar. Shift koşma saniyede 15, Space atılma 25, hiper saldırı 20 puan harcar. Blok tutmak ücretsiz, başarıyla bloklanan her darbe 20 stamina harcar. Hiper yalnız stamina `>50` iken başlar ve kabul edildiğinde 20 puan düşer. Yetersiz stamina durumunda koşma yürümeye döner, Space/hiper başlamaz; blok darbesinde blok kırılır. Yüzde tabanlı istek 100 puanlık çubukta doğrudan yüzde puanına dönüşür ve tüm tüketiciler tek kaynak kullanır. **(Codex tarafından yanıtlandı)**
5. Blok → Öndeki 120° koniden gelen hasarı %100 keser, yürüyüş hızını 5,0'dan 2,0 m/sn'ye düşürür ve başarılı blokta 20 stamina tüketir. Stamina 20'nin altındaysa darbe tam hasar verir, blok kapanır ve oyuncu 1,0 sn blok/saldırı yapamaz. “Önden gelen hasarı keser” seçimini karşılar; arka saldırı, kaynak yönetimi ve blok kırılması savunmanın sürekli güvenli kalmasını engeller. **(Codex tarafından yanıtlandı)**
6. Ağ/host doğrulaması → İstemci yalnız `{tip: "normal"|"hiper"|"blok_basla"|"blok_bitir", yaw, sequence}` gönderir. Host gönderen peer'i RPC'den belirler; yaw'ın son yetkili oyuncu yönüyle makul farkını, monoton sequence'i, eylem durumunu, normal için 0,55 sn/hiper için 0,35 sn sıklık sınırını ve stamina yeterliliğini doğrular. Stamina, hasar, blok, saldırı zamanı ve isabet tamamen hostta tutulur. Konum sıçraması, tekrar sequence, NaN/sonsuz yaw, imkânsız eylem geçişi ve istemci stamina/hasar iddiası reddedilir. YZ için host `{peer_id, blok_aktif, stamina, son_saldiri_turu, son_saldiri_zamani}` durumunu yayınlar. **(Codex tarafından yanıtlandı)**
7. X kombo → Tamamen kaldırılır. İki oyuncunun hiper saldırısı 0,4 sn içinde kesişirse özel patlama, ek hasar veya iptal oluşmaz; iki saldırı host tarafından bağımsız çözülüp normal çarpışma/hasar kurallarını uygular. Kullanıcı çizgi sistemini kaldırıyor; eski mekaniği yalnız yeniden adlandırarak yaşatmak yeni sade savaş sözleşmesine aykırı olur. **(Codex tarafından yanıtlandı)**
8. Eski dojo/hareket sistemi → `hareket_kaydi.gd` ve `dojo_kutusu.gd` ile bunların çizim, slot, kayıt, X kombo ve dojo testleri silinir. `main.gd` içindeki preload, dojo UI, 1/2/3 girdileri, canlı çizim rollback bayrağı ve hareket RPC'leri kaldırılıp yeni savaş testleriyle değiştirilir. Mevcut `user://hareketler_v1.json` okunmaz, yazılmaz veya otomatik silinmez. Sistem bütünüyle kaldırılırken kullanıcının yerel dosyasına yıkıcı biçimde dokunulmaz ve eski kurulumlar yeni oyunun açılışını etkilemez. **(Codex tarafından yanıtlandı)**
9. HUD → 0–100 stamina çubuğu ve sayısal değer, sağ tık basılıyken belirgin `BLOK` göstergesi bulunur. Reddedilen hiper için çubuk kısa süre kırmızı titreşir ve 0,8 sn `Hiper için stamina %50'den fazla olmalı` metnini gösterir. Oyuncu kaynağı, savunma durumunu ve çift tıkın neden hiper üretmediğini doğrudan anlayabilir. **(Codex tarafından yanıtlandı)**
10. Davranış sözleşmesi → Geçersiz tip/yaw/sequence `SALDIRI_RED reason=gecersiz_istek`; yetersiz hiper `SALDIRI_RED reason=stamina_yetersiz tip=hiper mevcut=<n> gerekli_esik=50`; blok sırasında saldırı `SALDIRI_RED reason=blok_aktif`; saldırının hareketi başlayıp host doğrulamasının kalan kısmı başarısız olursa tüm saldırı ve stamina değişikliği geri alınarak `SALDIRI_RED reason=atomik_dogrulama`; geçerli saldırı hedefe değmezse `SALDIRI_OK tip=<tip> hit_count=0`; başarılı isabette `SALDIRI_OK tip=<tip> hit_count=<n> stamina=<n>` döner. Kısmi başarıyı yasaklayan atomik sonuç ve açık `hit_count=0`, sessizce hiçbir şey yapmama ile meşru ıskalamayı birbirinden ayırır. **(Codex tarafından yanıtlandı)**
11. Başarı ölçütü/görsel doğrulama → Yeni savaş kapsamındaki otomatik testlerin %100 geçmesi, mevcut kapsam dışı testlerde regresyon olmaması, hiçbir dojo/çizgi/1–2–3 referansı kalmaması, host–istemci saldırı sonucunun aynı olması ve 60 FPS hedefinde saldırı işlemenin kare başına 1 ms'yi aşmaması gerekir. Görsel doğrulamada 70° arkadan kamera, normal saldırı yayı, 4 m hiper ilerlemesi, blok yürüyüş yavaşlaması, stamina tüketim/dolumu ve üç HUD geri bildirimi ekran kaydı veya kare görüntüleriyle kontrol edilir. Mekanik, ağ ve görsel sonuçlar ayrı ayrı ölçülebilir hale gelir. **(Codex tarafından yanıtlandı)**
12. Test oranı/rollback → Yeni test dağılımı %70 birim, %25 entegrasyon ve %5 sahne/görsel E2E; ilgili kod kapsamı en az %85, kritik host doğrulama ve stamina durum makinesi dal kapsamı %100 olur. Rollback yalnız commit/revert ile eski sürüme döner; eski çizgi sistemi için çalışma zamanı bayrağı bırakılmaz. Dağıtım başarısız olursa eski `user://` dosyası değiştirilmediği için veri kurtarma gerekmez. Savaş kurallarının çoğu deterministik birim testine uygundur, ağ akışı entegrasyon ister ve kaldırılması istenen sistemi gizli ikinci uygulama olarak taşımak bakım riskini artırır. **(Codex tarafından yanıtlandı)**