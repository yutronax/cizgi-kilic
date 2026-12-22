WEB_TARAMA: artifacts/yz-global/tarama-parcali.md

Godot 4.8 co-op samuray oyunu, host-otoriteli. O4–O13 + H0 işi: yeni oyuncu modeli/animasyonları, fare orbit kamera, saldırı/stamina/HUD, çatı soldurma sahneleri. TÜM değişiklikleri incele, yalnız ses değil.
Kararlaştırılmış davranış (hata sayma):
- Kamera yalnız fareyle döner; oyuncu dönünce kamera değişmez. WASD kameraya göre.
- Normal saldırı `saldir1`: süre 0,76 sn, vuruş 0,66 sn, stamina maliyeti 10, bekleme 1,2 sn. Hiper: çift tık, stamina >50 ise 20 yer.
- Ölüm 5 sn kilitli, dirilişte idle. Durum paketinde koşu/çömelme/olu alanları kasıtlı; eski kısa paket kabul edilir.
- Ses kodu ayrıca incelendi ve ONAY aldı; orada yalnız CİDDİ varsa yaz.
Bak: istemcinin host yetkisini aşması; stamina/bekleme/hasar mantığı; ağ paketi uyumu; null/geçersiz düğüm, çökme; sahne çıkışında malzeme sızıntısı ya da kayıp; kare hızına bağlı mantık; testlerin gevşetilmesi ya da boşa geçmesi.
- D1 düzeltmesi: ölüme geçişte bekleyen vuruş/kuyruk/atılma temizlenir, ölü oyuncunun isteği hostta reddedilir; listede olmayan gönderen reddedilir; kamera testi 1,0 sn (yumuşak kamera, ölçülen 0,48 sn).
- Bilinen, tekrar yazma: çatı soldurma yalnız deneme sahnesinde; HUD barında host/istemci saat farkı; stamina 0 iken koşu; Hips sabitleme.
- İkili dosyaların (.glb/.wav/.ogg) içeriği incelenmez; okunamaması BELİRSİZ değildir.
Bu görev parça parça geliyor. Kodun kalanının başka parçada olması NORMAL: bunun için BELİRSİZ yazma, yalnız bu parçayı değerlendir. Başka parçada kontrol edilmesi gereken somut şüpheyi `ÇAPRAZ: dosya:satır — soru` diye yaz. Satır başında BELİRSİZ'i yalnız bu parçanın kendisi okunamıyorsa kullan.
Yalnız somut senaryosu olan CİDDİ hata engeldir. Son iki satır: ENGEL: VAR|YOK ve KARAR: ONAY|RED.

SON TUR NOTU: Bu tur yalnız son ONAY'dan (078a73970cca) beri olan farktır. Üretim kodu bu turda DEĞİŞMEDİ; yalnız test dosyası (tek vakada iki sonuç birleştirildi, saate bağlı bir test sabit saate alındı) ve DURUM.md değişti. Bu beklenen durumdur, BELİRSİZ yazma. Son tam koşu 430/0.
