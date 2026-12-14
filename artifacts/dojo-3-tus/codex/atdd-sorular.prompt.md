Aşağıdaki özellik için ATDD netleştirme sorularını YANITLA. Hiçbir tool kullanma, kod tabanını tarama; yalnız bu bağlamdan en makul cevabı gerekçesiyle üret.

Kullanıcı isteği: "Oyun mekaniği çizimlerle tam uyuşmuyor; çizimleri önceden kaydedip 3 tuşa atasak." Kullanıcı seçimleri (kullanıcı mesajından): (1) Dojo + 3 tuş: savaş öncesi dojo ekranında oyuncu 3 hareketi kendi çizer, kaydedilir; savaşta 1/2/3 tuşlarıyla baktığı yöne uygulanır; CANLI ÇİZİM KALKAR. (2) X kombo: iki oyuncunun kılıç yolları 0.4 sn içinde kesişirse tetiklenir (mantık aynı, yol tuştan gelir).
Proje: Godot 4.8 co-op arena "Çizgi Kılıç" (godot/main.gd + yardımcılar, 57 headless test godot/tests/calistir.gd). Mevcut: kol IK (omuz ±80°, dirsek max 150°, erişim ~2.2 m), kılıç ucu çizgiyi takip eder; kesim_iste RPC host'ta menzil+64 nokta+80 ms sınırıyla doğrulanır; X kombo; 45° takip kamerası. Uyuşmazlık nedenleri (Claude teşhisi): fare zemine (y=0) yansıtılıyor ama çizgi y=1.0'da (kamera açısı kayması), erişim dışı noktalar, omuz sınırında takılma, çizerken gövde kilitli.
Sorular:
1. Persona ve ana hedef?
2. Dojo ne zaman/nasıl açılır (oyun başında zorunlu mu, menüden mi, savaş sırasında açılabilir mi)? Kayıt yoksa varsayılan 3 hareket olsun mu, nasıl?
3. Çizim kaydı: koordinat sistemi (karakter merkezli, ileri=-Z), yeniden örnekleme nokta sayısı, erişim/eklem sınırına yuvarlama, en az/en çok uzunluk; geçersiz çizimde ne olur?
4. Oynatma: süre/hız, tuşa basınca gövde yönü (fare yönü mü, hareket yönü mü), bekleme süresi (cooldown), hareket sırasında yürüme serbest mi?
5. Ağ: istemci sadece {slot, yön} mü gönderir, host kayıtlı yolu nereden bilir (bağlanırken her oyuncunun 3 yolu host'a bir kez gönderilir ve doğrulanır mı)? Hile koruması sınırları?
6. Kayıt: user:// dosya biçimi, sürümleme, bozuk dosyada ne olur?
7. Davranış sözleşmesi: geçersiz slot, kayıtsız slot, bozuk dosya, bağlantı kopması, kısmi başarı (3 slottan biri bozuk), hiçbir şey yapılamadı ama hata yok — her biri için somut sonuç ve log metni.
8. Başarı ölçütü (ölçülebilir) ve görsel doğrulama (oynatılan kılıç ucu kayıtlı yoldan en fazla kaç cm sapabilir?).
9. Kapsam dışı?
10. Etkilenen dosyalar ve mevcut canlı çizim kodunun akıbeti (silinsin mi, bayrakla kapatılsın mı)?
11. Rollback?
12. Test oranı (unit/integration/e2e)?
Yanıt formatı: 'N. <cevap> — <gerekçe>'. Dosya yazma, sadece cevap ver.
