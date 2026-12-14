Aşağıdaki özellik için ATDD netleştirme sorularını YANITLA.
BU BİR ARAŞTIRMA GÖREVİ DEĞİL — hiçbir tool KULLANMA, kod tabanını tarama. SADECE aşağıdaki bağlamdan en makul cevabı üret; bağlam yetersizse en makul varsayımı gerekçesiyle yaz.

Kullanıcının orijinal isteği: "köşede kamera tam üstünde olmalı ayrıca tasarım kötü — oyun tasarım ve mekanikleri için Manus'a ve Gemini'ye görev ver, kodu Codex yapsın."

Proje bağlamı (task_slug: oyun-tasarim-iyilestirme): Godot 4.8 co-op arena oyunu "Çizgi Kılıç". Tek betik godot/main.gd (oyun mantığı, ENet multiplayer, host otoriter), modeller blender/varliklar.py ile Blender 5.3'te üretilip godot/assets/*.glb olarak dışa aktarılıyor. Mevcut: fareyle çizilen çizgiyi kılıç takip ediyor (kol IK), eklem sınırları, koşma/atılma, 120° görüş konisi, tombul chibi karakter, sekizgen arena, oyuncuyu 45° açıyla takip eden kamera. Otomatik test: godot --write-movie ile host(--host --demo)+istemci(--join) çalıştırıp kare görüntüsü alınıyor; test çerçevesi (GUT vb.) yok.

Araştırma sonuçları (Gemini + Manus ortak önerileri, öncelik sırasıyla):
1. Kenara yaklaşınca kamera tepeye geçsin: kenara <5 m'de geçiş başlar, <2.5 m'de/köşede ~85° tepe görünümü, yükseklik 10→16 m, FOV 58→68, geçiş 0.35-0.45 sn ease-out, dönüş 0.6 sn. Görüşü kapatan direkler saydamlaşsın.
2. Hit-stop (~0.05 sn) + küçük ekran sarsıntısı + isabet parıltısı.
3. Kılıç/çizgi için parlak iz (trail) efekti; çizim/savurma/isabet aşamaları ayrı görünsün.
4. Renk paleti ve ışık: daha canlı palet, sıcak ana ışık, rim/ambient, düz koyu arka plan yerine gökyüzü/sis.
5. Düşman ölümü: kesilince çizgi açısına göre ikiye ayrılıp fırlasın.
6. Model detayları: karaktere eşarp/şapka bandı, düşmanlara göz; arena zemini karolu/katmanlı (merkez, kenar halkası, direk kaideleri).
7. X kombo daha görünür (X biçimli patlama).
8. Sade HUD: takım canı çubuğu, düşük can uyarısı.
(Ses efektleri ve yeni düşman türleri/dalga sistemi de önerildi.)

Sorular:
1. Persona: kim oynayacak, hangi bağlamda?
2. Ana hedef: bu iş hangi sorunu çözüyor?
3. Kapsam: yukarıdaki 8 maddenin hangileri bu görevde yapılsın? (ses, yeni düşman türleri, dalga sistemi dahil mi?)
4. Kamera happy path: adım adım somut değerler (eşikler, yükseklik, açı, FOV, süre) ne olsun?
5. Edge case'ler: oyuncu tam köşede, kenarda hızla gidip gelirken (titreme/histerezis), atılma ile kenara fırlarken, çok oyunculu durumda kamera kimi takip eder?
6. Davranış sözleşmesi: glb asset yüklenemezse, multiplayer bağlantısı yokken, efektler aynı anda çok fazla tetiklenirse (performans) ne olur; host'ta ve istemcide görsel efektler nasıl senkron?
7. Başarı ölçütü: ölçülebilir hedefler (FPS, kare görüntüsünde kontrol edilecek şeyler, hata kaydı sayısı).
8. Kapsam dışı: ne yapılmayacak?
9. Etkilenen dosyalar: hangileri değişecek?
10. Performans kısıtı: hedef FPS ve parçacık sınırı?
11. Rollback: görsel değişiklik beğenilmezse nasıl geri alınır?
12. Test stratejisi oranı (unit/integration/e2e) — test çerçevesi olmayan bir Godot prototipi için makul varsayılan?

Yanıt formatı: her soru için 'N. <seçilen cevap> — <gerekçe>'.
Dosya yazma, sadece cevap ver.
