# Eski iş (O4–O13, H0) açık notlar

## 2026-12-22 17:20 ChatGPT parçalı inceleme ebbf8bf33725 (9/10, KARAR: EKSIK, CİDDİ yok; 9. parça yalnız ikili ses içeriği)
- [ORTA] godot/dovus.gd:96 — Hiper saldırıya yükseltme koşulunda host_durum.has("bekleyen") yalnızca anahtarın varlığını denetliyor; değer null veya boş olsa bile ortak bekleme sınırı aşılabilir — gerçekten bekleyen ve henüz uygulanmamış normal saldırının varlığını doğrula.
ÇAPRAZ: godot/main.gd — Normal saldırı hipere yükseltilirken önceki saldırı iptal ediliyor, 10 stamina iade ediliyor ve toplam maliyet 20 olarak uygulanıyor mu?
ÇAPRAZ: godot/main.gd — Doğrudan gönderilen hiper saldırı isteğinin çift tıklama koşulu host tarafında doğrulanıyor mu?
ÇAPRAZ: godot/tests/calistir.gd — DURUM.md kaydında iki kez başarısız olduğu belirtilen O12_1_2_SN testinde zamanlama kararsızlığı veya kare hızına bağımlılık var mı?
[ORTA] godot/harita/cati_soldur.gd:68 — _exit_tree() özgün malzemeleri geri yüklerken mesh görünürlüğünü geri yüklemiyor. Çatı gizliyken sahne ağaçtan çıkarılıp yeniden kullanılırsa görünmez kalabilir — özgün visible değerlerini kaydet ve çıkışta geri yükle.
[ORTA] godot/harita/cati_soldur.gd:18 — _exit_tree() takip dizilerini temizliyor ancak aynı sahne yeniden ağaca eklendiğinde _ready() kendiliğinden tekrar çalışmaz; çatı soldurma işlevi kaybolur — yeniden girişte hazırlığı tekrarla ve sinyal bağlantılarını güvenli yönet.
ÇAPRAZ: godot/main.gd:768 — Oyuncu kökü artık düz Node3D; çatı algılaması için yerel oyuncuya ait, uygun collision layer ve yerel_oyuncu işareti taşıyan Area3D veya fizik gövdesi oluşturuluyor mu?
ÇAPRAZ: godot/main.gd:51 — SAVUR_SURE artık 0,66 sn; saldırı animasyon kilidi bundan bağımsız olarak 0,76 sn korunuyor mu?
- [ORTA] godot/main.gd:1069 — Quaternion sürekliliği düzeltmesi idle, yuru, kos ve geri animasyonlarındaki bütün Hips dönüş anahtarlarını sabit referansla değiştirerek özgün kalça hareketlerini siliyor — yalnız quaternion işaretini düzelt, özgün dönüşleri koru.
ÇAPRAZ: godot/main.gd:1309 — Koşu hızı seçiminde stamina ve host onayı kontrol edilmiyor; stamina sıfırken veya koşu isteği reddedildiğinde istemcinin koşmaya devam etmesi host tarafından engelleniyor mu?
ÇAPRAZ: godot/main.gd:2470 — Ölüm durumuna geçerken bekleyen saldırılar, girdi kuyruğu ve atılma durumu temizleniyor mu? Ölümden sonra bekleyen saldırının hasar üretmesi engellenmeli.
ÇAPRAZ: godot/main.gd:2382 — Hiper saldırının bekleyen normal saldırıyı iptal etmesine izin verilirken ortak 1,2 saniyelik bekleme süresi host tarafında nasıl uygulanıyor?
[ORTA] godot/tests/calistir.gd:554 — Kamera testinde tek 0,4 saniyelik güncelleme yerine 30 güncelleme yapılarak toplam simülasyon süresi 12 saniyeye çıkarılmış; kamera geçişinin hedeflenen sürede tamamlanmaması artık testi başarısız kılmayabilir — Toplam 0,4 saniyeyi küçük delta adımlarına bölerek süre beklentisini koru.
[ORTA] godot/main.gd:2652 — Eski kısa durum paketinde olu alanı bulunmadığında mevcut ölüm durumu false ile eziliyor; ölüm kilidi devam ederken yanlış diriliş durumu oluşabilir — Eksik alanlarda mevcut değeri koru.
ÇAPRAZ: godot/main.gd:2627 — HUD bekleme hesabında kullanılan saldırı zaman damgası istemci ve host arasında ortak zaman referansına sahip mi?
ÇAPRAZ: godot/main.gd:2647 — dovus_durumu_al RPC tanımı yalnız authority çağrılarına izin veriyor mu?
[ORTA] godot/tests/calistir.gd:685 — Normal saldırı bekleme sınırı normal_bekleme değişkeninden türetiliyor; üretim sabiti yanlışlıkla değiştirilirse test de yeni değere uyum sağlayabilir — 1,2 saniyelik sözleşmeyi bağımsız olarak doğrula.
[ORTA] godot/tests/calistir.gd:852 — Beş saldırının kuyruktan eksiksiz işlenmesini doğrulayan test kaldırılmış; yerine eklenen stamina testleri kuyruk davranışını ölçmüyor — Yeni bekleme süresine uygun kuyruk testi ekle.
[ORTA] godot/tests/calistir.gd:3717 — Vuruş anının yalnızca sıfırdan büyük ve animasyon süresinden küçük olması doğrulanıyor; hatalı 0,15 saniyelik temas süresi bile testi geçebilir — TEMAS_SURE değerinin 0,66 saniye olduğunu ve temas öncesinde hasar oluşmadığını doğrula.
ÇAPRAZ: godot/tests/calistir.gd:695 — Host, hiper saldırıya geçişte bekleyen normal saldırının bulunmasının yanında gerçek çift tıklama süresini ve stamina >50 koşulunu doğruluyor mu?
[ORTA] godot/tests/calistir.gd:3782 — Saldırı sırasında yavaş dönüş testi yalnız üst hız sınırını doğruluyor; oyuncu hiç dönmese bile geçer — Açısal değişimin sıfırdan büyük olduğunu ve beklenen yarı hızlı dönüş miktarını doğrula.
[ORTA] godot/tests/calistir.gd:3890 — O10 gerçek girdi testi yalnız dönüşün üst sınırını ölçüyor; hareket girdisi tamamen işlenmese ve oyuncu hiç dönmese bile geçer — Son yönün hedefe ulaştığını ve oyuncunun hareket ettiğini doğrula.
[ORTA] godot/tests/calistir.gd:3928 — O8c bas-bırak testi gerçekte bırakma durumunu çalıştırmıyor; yalnız aynı yön girdisini art arda uyguluyor — Her yön girdisinin arasına sıfır yönlü güncelleme ekle.
[ORTA] godot/tests/calistir.gd:4100 — O5 tek hasar testi temas zamanından önce düşmanın canını kontrol etmiyor; saldırı kabulünde anında hasar veren hatalı uygulama da testi geçebilir — Temastan hemen önce 50, temas anında 25 ve sonraki güncellemede yine 25 can beklentisini doğrula.
[ORTA] godot/tests/calistir.gd:_h0_testleri — H0_CATI_SON_OYUNCU_CIKANA_KADAR_GIZLI testi çatının başlangıçta görünür olduğunu doğrulamıyor; önceki vakadan gizli kalan çatı nedeniyle hatalı çoklu oyuncu takibi testi geçebilir — Her vakayı bağımsız sahneyle başlat ve giriş öncesinde çatının görünür olduğunu doğrula.
[ORTA] godot/tests/calistir.gd:_h0_testleri — Çatı soldurma testleri _govde_girdi ve _govde_cikti fonksiyonlarını doğrudan çağırıyor; Area3D sinyal bağlantıları veya çarpışma maskeleri bozuk olsa bile testler geçebilir — Gerçek fizik gövdesiyle alana giriş ve çıkışı sınayan entegrasyon testi ekle.

## 2026-12-22 Haiku kod doğrulaması (yalnız okuma)
- [CİDDİ] Ölüyken saldırı: ölümde `bekleyen`/`girdi_kuyrugu`/atılma temizlenmiyor, host ölü oyuncunun isteğini reddetmiyor; bekleyen vuruş hasar veriyor (main.gd ~2360-2406, 2469-2497, 2550-2575) → D1'de düzeltiliyor.
- [ORTA] `dovus_iste` listede olmayan göndereni kabul edip durum oluşturuyor → D1.
- [ORTA] Eksik `olu` alanı ölümü false yapıyor (canlı akışta üretilmiyor) → D1.
- [ORTA] O12_1_2_SN testi duvar saatine bağlı, bu yüzden kararsız → D1.
- [ORTA] Testler: kamera 0,4→12 sn, beş saldırı kuyruğu silinmiş, TEMAS 0,66 sabitlenmiyor, temas öncesi can kontrolü yok → D1.
- [ORTA] Çatı: çıkışta görünürlük geri gelmiyor → D1. Çatı soldurma ana oyunda kullanılmıyor, yalnız deneme sahnesinde; oyuncuda algılanacak gövde yok → ayrı iş.
- [ORTA] HUD bekleme barı istemcide host saatiyle yerel saati karşılaştırıyor (yalnız görsel) → açık.
- [ORTA] Koşu: stamina 0 iken koşu sürüyor ve ücret istemci bildirimine bağlı → oyun kararı gerekiyor.
- [ORTA] Hips sabitlemesi yaw dışındaki kalça hareketini de siliyor → video ile bakılmalı.
- [KÜÇÜK] Host hiperde çift tık aramıyor; stamina>50 ve bekleme hostta denetleniyor.
- Yanlış çıkan: `bekleyen` null olamıyor; 0,66/0,76 çelişmiyor.

## 2026-12-22 17:36 ChatGPT yeniden inceleme 078a73970cca (10/10, KARAR: ONAY)
- [ORTA] DURUM.md:138 — O12_1_2_SN testi Haiku koşularında iki kez başarısız olmasına rağmen başarılı koşular üzerinden ONAY kaydedilmiş; saldırı bekleme süresinin deterministik doğrulandığı gösterilmemiş — Testi kontrollü zaman girdisiyle çalıştırarak aralıklı başarısızlığın kök nedenini gider.
ÇAPRAZ: godot/dovus.gd:95 — bekleyen anahtarının varlığı hiper yükseltmesi için yeterli sayılıyor; main.gd içinde anahtarın gerçekten aktif, tüketilmemiş normal saldırıyı temsil ettiği ve tek vuruş garantisinin korunduğu doğrulanmalı.
ÇAPRAZ: godot/dovus.gd:96 — Normal saldırı olmadan doğrudan hiper isteği, ortak bekleme süresi dolduğunda kabul edilebiliyor; host tarafında çift tık şartının ayrıca doğrulandığı kontrol edilmeli.
[ORTA] godot/harita/cati_soldur.gd:103 — Çatı tekrar gösterilirken başlangıçta visible = false olan meshler de görünür hâle getiriliyor; özgün görünürlük yalnız _exit_tree() sırasında geri yükleniyor — Her meshin özgün görünürlük durumunu geçiş sırasında da koru.
[ORTA] godot/harita/cati_soldur.gd:145 — Soldurma sonrasında bütün malzemelerin alpha değeri 1.0 yapılıyor; başlangıçta yarı saydam olan malzemeler opaklaşıyor — Özgün alpha değerlerini sakla ve geçiş katsayısıyla çarp.
[ORTA] godot/harita/cati_soldur.gd:70 — Sahne ağacından çıkarılıp yeniden eklenen evde _exit_tree() tarafından temizlenen mesh ve malzeme kayıtları yeniden hazırlanmıyor; _ready() varsayılan olarak yalnız bir kez çalışır — Yeniden girişte hazırlığın çalışmasını sağla ve sinyal bağlantılarının tekrarlanmasını önle.
ÇAPRAZ: godot/main.gd:768 — Oyuncu modelinin Gorsel alt düğümüne taşınması nedeniyle eski doğrudan düğüm yolları, animasyon erişimleri ve kılıç bağlantıları güncellendi mi?
- [ORTA] godot/main.gd:1489 — Beş saniyelik ölüm beklemesi sırasında dogma_sayac ve _dalga_adim(dt) çalışmaya devam ediyor; ölüm ekranında yeni düşmanlar doğabilir ve dalga ilerleyebilir — Diriliş gerçekleşene kadar dalga ve düşman üretimini durdur, ağ durumunun yayınlanmasını sürdür.
ÇAPRAZ: godot/main.gd:2389 — Hiper saldırının stamina >50 koşulu host tarafında, stamina iadesi ve harcaması öncesinde doğrulanıyor mu?
ÇAPRAZ: godot/main.gd:2407 — Hiper saldırının bekleyen normali iptal etmesi, ortak 1,2 saniyelik saldırı beklemesini aşmaya izin veriyor mu?
ÇAPRAZ: godot/main.gd:1314 — konum RPC'sinde istemcinin gönderdiği konum ve dönüş, ölüm kilidi ve hareket hızı bakımından host tarafından doğrulanıyor mu?
ÇAPRAZ: godot/main.gd:1158 — oynatici.advance(dt) kullanılırken AnimationPlayer otomatik ilerlemesi devre dışı mı? Aksi durumda saldırı animasyonu iki kat hızlı ilerleyebilir.
ÇAPRAZ: godot/main.gd:2498 — Ölü oyuncular için stamina güncellemesi ve koşu tüketimi durduruluyor mu; ölüm sırasında kosuyor durumunun temizlenmesi sağlanıyor mu?
ÇAPRAZ: godot/main.gd:2671 — İstemcide alınan olu bilgisi hareket, bekleyen vuruş, girdi kuyruğu ve atılma durumlarına da uygulanıyor mu?
ÇAPRAZ: godot/main.gd:2649 — stamina_bar oluşturulduğunda can_bar ve can_yazi düğümlerinin de oluşturulması garanti ediliyor mu?
[ORTA] godot/tests/calistir.gd:780 — Ölüm öncesi bekleyen vuruş testinde saldırının gerçekten kabul edildiği ve bekleyen kaydının oluştuğu doğrulanmıyor; saldırı baştan reddedilse bile test geçebilir — Ölüm tetiklenmeden önce bekleyen vuruşun varlığını doğrula.
[ORTA] godot/tests/calistir.gd:855 — Çatı çıkış testinde _catiyi_gizle() çağrısının açık mesh'i gerçekten gizlediği doğrulanmıyor; gizleme ve geri yükleme tamamen çalışmasa bile test geçebilir — Sahne ağacından çıkarmadan önce acik.visible == false koşulunu doğrula.
[KÜÇÜK] godot/tests/calistir.gd:3852 — assigned_animation kontrolü, önceki current_animation kontrolünün aksine animasyonun aktif olarak oynatıldığını garanti etmiyor — current_animation ve is_playing() kontrollerini ekle.
ÇAPRAZ: godot/tests/calistir.gd:1015 — Önceki bekleyen vuruş çözülmeden 1,2 saniye sonra yeni saldırı kabul edildiğinde eski vuruş kaydı eziliyor mu?
[ORTA] godot/tests/calistir.gd:3930 civarı — O4_DURURKEN_YON_KORUNUR_SALDIRIDA_YAVAS_DONER testi yalnız dönüşün üst sınırını doğruluyor; saldırı sırasında hiç dönmeyen oyuncu da testi geçer — dönüşün sıfırdan büyük olduğunu ve hedefe doğru gerçekleştiğini doğrula.
[ORTA] godot/tests/calistir.gd:4070 civarı — O10_GERCEK_GIRDI_BAS_BIRAK_DONUS_HIZI_SINIRLI testi hedefe yaklaşmayı doğrulamıyor; dönüş tamamen devre dışı bırakıldığında toplam_donus = 0 ile test geçebilir — son açısal sapmanın azaldığını da doğrula.
[KÜÇÜK] godot/tests/calistir.gd:4105 civarı — O8c_BAS_BIRAK_KENDI_ETRAFINDA_DONMEZ testi adının aksine bas-bırak davranışını uygulamıyor; sürekli aynı hareket yönünü gönderiyor — çağrılar arasına sıfır hareket girdisi ekle.
[ORTA] godot/tests/calistir.gd:H0_CATI_GIRINCE_SOLDUR — Test, fiziksel alan girişini gerçekleştirmek yerine _govde_girdi metodunu doğrudan çağırıyor. Area3D sinyal bağlantıları veya çarpışma maskeleri bozuk olsa bile geçebilir — CharacterBody3D ile gerçek giriş/çıkış gerçekleştirerek fizik sinyallerini doğrulayan entegrasyon testi ekle.
[ORTA] godot/tests/calistir.gd:H0_CATI_CIKISTA_OZGUN_MALZEME_GERI_GELIR — Test, sahnenin özgün malzemesini önceden yapay bir override ile değiştiriyor; başlangıçta override bulunmayan yüzeylerin doğru geri yüklenmesini doğrulamıyor — Override bulunan ve bulunmayan yüzeyleri ayrı test et.
[KÜÇÜK] godot/tests/calistir.gd:H0_CATI_SON_OYUNCU_CIKANA_KADAR_GIZLI — İkinci oyuncu çıktıktan sonra çatının yeniden görünür olduğu doğrulanmıyor; çoklu oyuncu takibindeki kalıcı gizlenme hatası testi geçebilir — Son çıkıştan sonra görünürlüğü ve alfa değerini doğrula.
