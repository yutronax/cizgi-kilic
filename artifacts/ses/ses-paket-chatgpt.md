Üç dosyayı da gördüm: godot/ses.gd tam dosyası, godot/main.gd ses bağlantıları ve godot/tests/calistir.gd test değişiklikleri.

[ORTA] godot/main.gd:2960 — Oyuncu ölüm sesi tekilleştirmesi, yeniden doğma durumunun istemciye ulaşmasına bağımlı — Yeniden doğma güncellemesi ikinci ölüm RPC'sinden sonra ulaşırsa ikinci ölüm sesi engellenir; mevcut RPC kanallarının sıralama garantisi doğrulanamadı — Ölüm tekilleştirmesini yaşam döngüsü kimliği veya benzersiz ölüm event_id üzerinden yap.

[ORTA] godot/tests/calistir.gd:4095 — Tekrarlanan ölüm testi yanlış pozitif verebilir — İlk ölüm sesi hiç çalmazsa once sıfır olur ve ikinci çağrı da sıfır kaldığında test geçer — İlk çağrının sonucunu 1, ikinci çağrının sonucunu yine 1 olarak doğrula.

[ORTA] godot/tests/calistir.gd:4183 — PCK uyumluluğu testi gerçek dışa aktarılmış paketi sınamıyor — Editörde bütün varyantlar yüklenirken dışa aktarma filtreleri nedeniyle paket içerisinde sesler eksik kalabilir ve mevcut testler geçebilir — Dışa aktarılmış oyun üzerinde varyant sayılarını doğrula.

[ORTA] godot/tests/calistir.gd:4090 — Ağ testleri gerçek host/istemci RPC aktarımını ölçmüyor — call_local kaynaklı çift oynatma veya gönderim sıralaması problemi doğrudan fonksiyon çağrılarıyla yakalanamaz — İki gerçek ENet eşinde olay başına oynatma sayısını doğrula.

[ORTA] godot/tests/calistir.gd:4168 — Mantıksal zaman ilerletme testi yalnız başsız modda geçerli — Grafik modunda zamani_ilerlet(60.0) gerçek oynatıcıları tamamlamadığından dördüncü hırıltı engellenmeye devam eder — Testi açıkça mantıksal oynatma modunda çalıştır.

[KÜÇÜK] godot/ses.gd:147 — Temizlik fonksiyonu düğümün yeniden ağaca eklenmesini desteklemiyor — Ses yöneticisi silinmeden ağaçtan çıkarılıp tekrar eklenirse eski oynatıcı çocukları kalırken havuz referansları kaybolur ve yeni oynatıcılar oluşturularak fiziksel 24 sınırı aşılabilir; mevcut oyun akışında bu senaryo doğrulanamadı — Temizlikte çocuk oynatıcıları da serbest bırak veya yeniden giriş yaşam döngüsünü güvenli hâle getir.

ENGEL: YOK
KARAR: ONAY
