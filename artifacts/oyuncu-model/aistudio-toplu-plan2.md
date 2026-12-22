[CİDDİ] godot/main.gd:91+, godot/tests/calistir.gd:1+ — İnceleme paketi kırpılmış; uygulama ve testler görülemiyor / test sonuçları yok

Durum: Kısmen yanlış alarm (diff kırpılması kısmı bu ekteki diff itibarıyla geçersiz), kısmen gerçek (test sonuçlarının sunulmamış olması).

Diff kanıtı: Ekteki diff'te ne godot/main.gd ne de godot/tests/calistir.gd kırpılmıştır; incelemede görülmediği belirtilen tüm bölümler tam olarak mevcuttur:

Saldırı maliyeti: godot/dovus.gd:85-87 (host_istek_dogrula içinde normal saldırı için 10 stamina eşiği), godot/main.gd:54 (NORMAL_MALIYET), godot/main.gd:2366-2382 (_dovus_host_karar içinde maliyet hesaplama, iptal edilen normalin iadesi ve stamina_harca).

Host otoritesi: godot/dovus.gd:85-87, godot/main.gd:1470-1482 (_sunucu_adim), godot/main.gd:1527 (_yaratik_saldiri_adim), godot/main.gd:2366-2382 (_dovus_host_karar), godot/main.gd:2446-2459 (_darbe_uygula, _oyuncu_olum_durumu_ayarla).

İstemci senkronizasyonu: godot/main.gd:2451-2459 (_oyuncu_olum_durumu_ayarla üzerinden _dovus_durumu_yayinla), godot/main.gd:2613-2615 (_dovus_durumu_yayinla ile olu alanının RPC yayını), godot/main.gd:2628 (dovus_durumu_al içinde olu senkronu).

Animasyon seçimi: godot/main.gd:1066-1149 (_oyuncu_hips_quaternion_surekliligi, _oyuncu_animasyon_oynat, _oyuncu_animasyon_sec ve _animasyon — olu, saldir1, OYUNCU_SALDIRI_HIZI, yerel_girdi_var, yeniden_baslat).

Zorunlu regresyon testleri: godot/tests/calistir.gd dosyası 4095 satır olarak tam diff içinde yer almakta; suiteler (godot/tests/calistir.gd:57), _alt_kosucu (godot/tests/calistir.gd:214-215) ile _dovus_testleri, _dovus_sahne_testleri, _dovus_v2_testleri, _o3_testleri ve _h0_testleri eksiksiz görünmektedir.

Gerçek kalan eksik (test sonuçları): İnceleme notunda da belirtildiği üzere ekte çalıştırılmış Godot test çıktısı (PASS ... / FAIL ...) yer almamaktadır.

Düzeltme planı (yalnız test kanıtı eksiği için):

Dosya: godot/tests/calistir.gd (ve tüm proje test koşusu).

Fonksiyon: _ana_kosucu ve _alt_kosucu üzerinden tüm suiteler (özellikle dovus, dovus_sahne, dovus_v2, main, o3, h0).

Değişiklik: Kod değişikliği gerekmez; aşağıdaki [ORTA] bulgu düzeltildikten sonra Godot headless test koşucusu çalıştırılarak tam çıktı rapora eklenmelidir.

Eklenecek / sunulacak test kanıtı: Tüm suitelerin sıfır hata (FAIL 0), sıfır motor/betik hatası (script error / parse error yok) ve çıkış kodu 0 ile tamamlandığını gösteren tam test çıktısı inceleme paketine eklenmelidir.

[ORTA] godot/dovus.gd:130, godot/main.gd:91 — Hiper saldırı bekleme süresi 0,9 sn; O12'deki 1,2 sn kuralı ve ortak bekleme mekanizmasıyla uyumsuzluk

Durum: Gerçek bulgu (not: godot/main.gd:91 satırı önceki kırpılmış diff sınırından kalmıştır; tam diff'te ilgili tanımlar godot/main.gd:42-43 ve godot/main.gd:88'dedir).

Diff kanıtı:

godot/dovus.gd:9 ve godot/main.gd:42 NORMAL_BEKLEME_SN / NORMAL_BEKLEME sabitini 1.2 sn olarak belirlerken, godot/dovus.gd:130 (siklik_gecerli) "hiper" dalında 0.9 sn kullanmakta ve godot/main.gd:43 HIPER_BEKLEME değerini 0.9 sn tutmaktadır.

godot/main.gd:43 yorumu saldırı animasyonu bitmeden yenisinin başlamayacağını belirtmesine karşın godot/main.gd:88 (OYUNCU_SALDIRI_GOSTERIM_SN := NORMAL_BEKLEME), godot/main.gd:1125-1126 (_oyuncu_animasyon_sec) ve godot/main.gd:2604 (_hud) hem normal hem hiper saldırı için son_saldiri_zamani üzerinden 1.2 sn süresince saldırı/bekleme durumu göstermektedir.

godot/main.gd:2374 (_dovus_host_karar) son_normal ve son_hiper zamanlarını ayrı anahtarlarda saklamakta, godot/dovus.gd:128-130 (siklik_gecerli) tek bir son değeri denetlediği için normal ve hiper saldırılar host tarafında birbirinin bekleme süresini kilitlememektedir (ör. hiper sonrası son_normal güncellenmediği için 1,2 sn dolmadan normal saldırı kabul edilebilir). Ayrıca godot/main.gd:2250 (_kuyruk_isle) bekleme denetimini yalnızca normal dalında yapmaktadır.

godot/tests/calistir.gd içinde _dovus_testleri şu an hiper için 0.9 sn sınırını (hiper_090, hiper_090_ic) doğrulamaktadır.

Düzeltme planı:

Dosya 1: godot/dovus.gd

Fonksiyon / Sabit: NORMAL_BEKLEME_SN (ortak saldırı bekleme sabiti olarak), siklik_gecerli, host_istek_dogrula.

Değişiklik: siklik_gecerli içindeki 0.9 değerini kaldırarak hem normal hem hiper saldırı için 1.2 sn (NORMAL_BEKLEME_SN) sınırını uygula. host_istek_dogrula içinde normal ve hiper saldırıların sıklık denetimini ortak son saldırı zamanı (son_saldiri_zamani veya son_normal ile son_hiper'in en yenisi) üzerinden yap; yalnızca bekleyen normal varken çift tıklamayla hipere yükseltme istisnasını koru.

Dosya 2: godot/main.gd

Fonksiyon / Sabit: HIPER_BEKLEME (satır 43), _kuyruk_isle (satır 2250), _dovus_host_karar (satır 2363-2388), _hud (satır 2604).

Değişiklik: HIPER_BEKLEME değerini DOVUS.NORMAL_BEKLEME_SN (1.2 sn) ile eşitle (veya tek ortak bekleme sabiti kullan). _dovus_host_karar içinde ortak son saldırı zamanı kuralının hem normalden hipere (çift tık penceresi dışı) hem hiperden normale geçişlerde 1.2 sn beklemeyi zorunlu kıldığını doğrula; çift tıkla bekleyen normali iptal eden hiperde bekleme sayacının hiper başlangıcından itibaren 1.2 sn saymasını sağla. _kuyruk_isle içinde hiper ile normal saldırıların aynı bekleme penceresine (son_baslangic ve 1.2 sn) tabi olmasını sağla.

Dosya 3: godot/tests/calistir.gd

Fonksiyon: _dovus_testleri, _dovus_v2_testleri.

Eklenecek / güncellenecek testler: _dovus_testleri içindeki hiper_090 / hiper_090_ic sınır vakalarını 1.2 sn (hiper_120 / hiper_120_ic) olarak güncelle; normal saldırıdan sonra 1.2 sn dolmadan doğrudan hiper isteğinin, hiper saldırıdan sonra ise 1.2 sn dolmadan normal isteğin reddedildiğini ve 1.2 sn sonrasında kabul edildiğini doğrulayan ortak bekleme vakaları ekle; çift tık (cift_tik_temas_oncesi_hiper) sonrası yeni saldırının 1.2 sn boyunca engellendiğini test et.

ÖNCELİK SIRASI

[ORTA] godot/dovus.gd, godot/main.gd ve godot/tests/calistir.gd üzerinde normal ve hiper saldırıları 1.2 sn'lik ortak bekleme mekanizmasına bağlamak ve ilgili regresyon testlerini güncellemek/eklemek.

[CİDDİ] (Kalan gerçek eksik) Değişiklikler sonrası tüm Godot test suitelerini çalıştırıp hatasız PASS / FAIL ve çıkış kodu kanıtını inceleme paketine eklemek (diff kırpılması kısmı mevcut tam diff ile zaten çözülmüştür).

PLAN_SONU
