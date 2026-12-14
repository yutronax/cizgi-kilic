# Çizgi Kılıç: Kaynak Hesaplardan Çıkarımlar (Önce Mekanik)

Tarih: 2026-12-12. Kaynak listesi: `REFERANSLAR.md`. Hiçbir sitede hesap açılmadı, giriş yapılmadı.
Etiketler: **[okundu]** = sayfa açılıp içerik okundu. **[dolaylı]** = birincil kaynak açılmadı, ikincil bir yazıdan alındı. **[erişilemedi]** = sayfa açılamadı.
Videolar izlenemedi (transkript yok). Video içeriği hakkındaki her bilgi, açılabilen yazılara dayanıyor.

---

## 1. Kaynak kaynak özet

### Game Maker's Toolkit (Mark Brown): "Secrets of Game Feel and Juice"
- **Ne öğretiyor:** Yaklaşık 5 dakikalık video (2015). Ana fikir: önce oyunun temel eylemi iyi hissettirmeli, eklenen her cila (polish) oyunun asıl ne olduğunu desteklemeli. Açıklamasında üç konuşmaya atıf var: Art of Screenshake, The 4 Hour Game Design, Juice it or lose it. [dolaylı]
- **Link:** https://www.youtube.com/watch?v=216_5nu4aVQ (link ikincil kaynaktan). Amara kaydı https://amara.org/v/C3BGA giriş istiyor: [erişilemedi]
- **Bize çıkarımı:** Bizim temel eylemimiz "çiz → katana savrulsun → kes". Juice bütçesini önce kesme anına harca (hit-stop, kesik izi, ses). Ekran sarsıntısını yürümeye ya da çizim başlangıcına koyma.

### "Juice it or lose it" (Martin Jonasson & Petri Purho, 2012)
- **Link:** https://www.youtube.com/watch?v=Fy0aCDmgnxg (Kenney listesinden) [okundu: liste]. `gamejuice.pages.dev` sayfası şu an "Coming Soon": [erişilemedi]
- **Not:** Video izlenemedi, teknik listesi doğrulanamadı. Konuşmadaki adımları burada uydurmadım.
- **Bize çıkarımı (genel ilke, Kenney/GMTK bağlamından):** Basit bir oyunu ayrı ayrı açılıp kapanabilen geri bildirim katmanlarıyla zenginleştirme fikri. Bizde her efekt bir ayar anahtarıyla açılıp kapanmalı (`juice_hitstop`, `juice_shake` vb.). Böylece mekanik efektsiz de test edilebilir.

### "The Art of Screenshake" (Jan Willem Nijman, Vlambeer, 2013)
- **Ne öğretiyor:** Sıkıcı bir nişancı oyununu 30 küçük değişiklikle canlandırıyor.
- **Link:** https://www.youtube.com/watch?v=AJdEqssNZ-U [okundu: Kenney listesi]. Özet: https://gamedeveloper.com/design/vlambeer-co-founder-shares-advice-on-building-better-action-games [okundu]
- **Doğrulanan somut maddeler:**
  - Sarsıntıyı ateş edilen yönün tersine, hafif ver. Bizde kesme yönünün tersine 2-4 cm kamera tepmesi uygula. [okundu: gamedeveloper]
  - Düşmanların %33'ü öldüğünde zararsızca patlasın. Bizde her ölüm aynı efekti oynatmasın, rastgele varyasyon kullan. [okundu: gamedeveloper]
  - Vuruşta yaklaşık 20 ms duraklama (hit pause). [dolaylı: https://wikidocs.net/461505]
  - Bir yeniden yapımda listelenen efektler: Hit Pause, Screenshake, Enemy Knockback, Permanence (cesetler/izler sahnede kalsın), Camera Lerp, Lower Time to Kill, Muzzle Flash. [dolaylı: arama sonucu. DK Liao devlog sayfası 404 verdi: [erişilemedi]]
- **Bize çıkarımları:** Knockback ver. Kalıcılık için kesilen küp ve piramit parçaları 3-5 sn yerde kalsın. Kamera hedefi yumuşak takip etsin (lerp). Düşman öldürme süresini kısa tut, sıradan düşman 1 kesişte ölsün.

### Kenney
- **Ne paylaşıyor:** CC0 asset'ler ve "indie geliştiricilerin izlemesi gereken videolar" listesi.
- **Link:** https://kenney.nl/learn/must-see-videos-for-indie-developers [okundu]
- **En ilgili 3 içerik:**
  1. 50 Game Camera Mistakes (John Nesky): https://www.youtube.com/watch?v=C7307qRmlMI
  2. Why your death animation sucks (Nicolae Berbece): https://www.youtube.com/watch?v=pmSAG51BybY
  3. An Indie Approach to Procedural Animation (David Rosen): http://www.gdcvault.com/play/1020583/
- **Bize çıkarımları:** Kamera ve ölüm animasyonu ayrı başlıklar olarak ele alınmalı. Rosen'ın prosedürel animasyon konuşması bizim kol IK yaklaşımıyla doğrudan ilgili. Videolar izlenemedi, içerik ayrıntısı verilmiyor.
- Kenney prototip asset'leri (UI, partikül) kullanılabilir: https://kenney.nl

### Düşman telgrafı (ek kaynak; listede yok ama görev konusuyla doğrudan ilgili)
- Anatomy of an Enemy Attack in Dark Souls 3: https://www.gamedeveloper.com/game-platforms/anatomy-of-an-enemy-attack-in-dark-souls-3 [okundu]
  - Açılış pozu + saldırı sinyali + saldırı toplamı **en az 340 ms** olmalı.
  - Hitbox yalnızca **2-4 kare** aktif.
  - Bitiş pozu en az 170 ms. Ardından gelen "dönüş" fazı oyuncunun saldırı penceresidir ve genelde en uzun fazdır.
  - Oyuncu tepki modeli: algılama ~100 ms, düşünme ~70 ms, eylem ~70 ms (toplam ~240 ms).
  - Yuvarlanma (roll) i-frame'i 433 ms, animasyonun ilk karesinden başlıyor.
- Bir başka yazıdaki uyarı: düşman, rüzgarlanma (wind-up) bitmeden öldürülüyorsa telgraf süs olarak kalır. https://saschb2b.github.io/game-mechanics/concepts/enemy-intent-telegraph [dolaylı: arama özeti]

### GDQuest
- **Ne paylaşıyor:** Godot dersleri ve açık kaynak shader demoları. Repo Godot 4'e taşınma sürecinde (4.3 issue'su). İçinde Advanced toon shader, 3D outline, 3D dissolve, 3D shockwave var.
- **Link:** https://github.com/gdquest-demos/godot-shaders [okundu]. DeepWiki toon sayfası 429 hatası verdi: [erişilemedi]
- **Bize:** Görsel aşamada toon + outline + dissolve (ölen düşman için) buradan alınabilir. Mekanik aşamada bir çıkarımı yok.

### Godot hit-stop / sarsıntı örneği (ek, Godot forumu, MIT)
- https://forum.godotengine.org/t/tutorial-hit-stop-and-screen-shake-in-godot-4-autoload-trauma-camera-mit/145240 [okundu]
  - Hit-stop: hafif 0,04-0,08 sn, ağır 0,10-0,18 sn. `Engine.time_scale` 0,0-0,2'ye düşürülür. Bitiş zamanlayıcısı `ignore_time_scale` ile çalışır. Üst üste gelen vuruşlar donmayı uzatır, erken bitirmez.
  - Trauma sarsıntısı: vuruş başına +0,4 (hafif), +0,7 (ağır). Ofset = trauma^2-3 × simplex gürültü. decay 1,0-2,5/sn.
- **Online uyarı (kendi çıkarımım):** `Engine.time_scale` tüm oyunu dondurur. Co-op'ta global hit-stop sunucu simülasyonunu bozar. Hit-stop yalnızca **yerel ve görsel** olmalı: vuran oyuncunun kılıç/kol animasyonu ve vurulan düşmanın modeli donar, simülasyon devam eder.

### Quaternius
- **Ne paylaşıyor:** Ücretsiz low-poly paketler. Rig'li karakterler (Universal Base Characters, Cute Animated Monsters) ve retarget edilebilir Universal Animation Library var. Lisans sayfada doğrudan yazmıyor (ayrı bir "License" bölümü var). Formatlar belirtilmemiş.
- **Link:** https://quaternius.com [okundu]
- **Bize:** Mekanik prototipte geçici karakter ve animasyon (koşma, atılma) için kullanılabilir. Lisansı ayrıca kontrol edin.

### Kay Lousberg
- **Ne paylaşıyor:** Blender'da tombul, yuvarlak hatlı low-poly karakter, araç ve sahneler (ör. "Chunky Mini Cooper", "Robro", "Cereal Island").
- **Link:** https://dribbble.com/KayLousberg [okundu]. itch/Instagram linki sayfada yok.
- **Bize:** Görsel stil referansı: tıknaz oranlar, az poligon, düz renk.

### Grant Abbitt
- **Ne paylaşıyor:** Blender low-poly karakter dersleri.
- **İçerikler:** GameDev.tv "Low Poly Characters: Blender Bitesize Course" (44 ders, ~5 saat; "Block Man → Full Character" ilerleyişi): https://www.gamedev.tv/courses/1526965 [dolaylı: arama]. Low-poly karakter iş akışı: https://bazaar.blendernation.com/?p=16979 [dolaylı]
- **Bize:** "Block Man" yaklaşımı (primitiflerden blok karakter) bizim Python betiğiyle primitif birleştirme planıyla aynı mantıkta.

### Imphenzia
- "Model in 10 minutes" oynatma listesi ikincil kaynaklarda anılıyor. Kanalın kendi sayfası açılamadı. [erişilemedi / dolaylı]

### Creative Shrimp
- Gleb Alexandrov ve Aidy Burrows. Uzun Blender kursları (Cinematic Lighting, Hard Surface vb.) ve ücretsiz bir "Blender to Resolve" kursu sunuyor. Patreon gönderileri kilitli.
- **Link:** https://www.patreon.com/c/CreativeShrimp [okundu]
- **Bize:** Yalnızca görsel aşamada (ışık) işe yarar. Düşük öncelik.

### @blender.daily, Pelopoly, pixego, lowpolygang, Blender Artists Instagram, Oyun Reçeli, ilham reeli
- Bu turda açılmadı (Instagram giriş istiyor, diğerleri görsel ya da topluluk odaklı). [erişilemedi / denenmedi]. Mekanik için katkıları düşük.

---

## 2. Mekanik çıkarımları (konu bazlı)

**Vuruş/saldırı**
- Kesme anında yerel hit-stop: normal 0,06 sn, X kombo 0,14 sn. Kaynak: Godot forumu, Nijman ~20 ms.
- Kamera tepmesi kesme yönünün tersine. Trauma: normal +0,3, kombo +0,7. Kaynak: gamedeveloper/Nijman, Godot forumu.
- Sıradan düşman tek kesişte ölsün ("Lower Time to Kill"). Kaynak: Nijman özeti [dolaylı].

**Düşman ve telgraf**
- Saldırı ön uyarısı ≥ 340 ms, hasar penceresi 2-4 kare (60 FPS'te 33-67 ms), saldırı sonrası ≥ 500 ms savunmasız kalma. Kaynak: DS3 anatomisi.
- Telgraf hem pozla hem efektle verilmeli: küp şişsin ve kırmızı parlasın, piramit eğilip zemine sarı ok çizsin. Kaynak: gamedeveloper telgraf yazısı [dolaylı].
- 120° görüş konisi dışından gelen saldırılar için telgraf daha uzun olmalı (+150 ms) ve sesli verilmeli. Bu benim çıkarımım, tepki modeli ~240 ms'ye dayanıyor.

**Co-op**
- Hit-stop ve sarsıntı yerel olmalı, simülasyon sunucuda kesintisiz akmalı (kendi çıkarımım, Godot forumundaki `time_scale` yaklaşımından).
- X kombo, tasarımın merkezi bir ödülü. En güçlü geri bildirim buraya ayrılmalı.

**Risk-ödül:** Saldırı sonrası savunmasızlık penceresi "dönüş" fazıdır, risk alan oyuncu bu pencerede vurur. Kaynak: DS3.

**Kontrol hissi:** Atılmada i-frame olmalı. DS3 yuvarlanması 433 ms veriyor. Bizim hızlı oyunumuz için 200-250 ms öneriyorum (çıkarım). Input buffer ve coyote time için okunan kaynaklarda sayısal değer bulamadım.

**Kamera:** Nesky'nin "50 Game Camera Mistakes" konuşması (izlenemedi) ve Nijman'ın "Camera Lerp" maddesi. Takip için lerp kullan, sarsıntıyı ayrı bir ofset katmanında tut.

## 3. Görsel/teknik (sonraya)
- GDQuest toon, outline ve dissolve shader'ları (Godot 4 taşıması sürüyor): https://github.com/gdquest-demos/godot-shaders
- Kay Lousberg tombul stili: https://dribbble.com/KayLousberg
- Grant Abbitt'in "Block Man" yaklaşımı: https://www.gamedev.tv/courses/1526965
- Quaternius geçici rig'li karakterler: https://quaternius.com
- Beyaz flaş: vurulan model 0,05-0,1 sn düz renge geçsin (Godot forumundaki flash shader fikri).

---

## 4. Mekanik için öncelikli 10 madde

| # | Ne | Neden (kaynak) | Bizde nasıl (değer) | Zorluk |
|---|---|---|---|---|
| 1 | Yerel hit-stop | Nijman ~20 ms; Godot forumu 0,04-0,18 sn | Kesmede vuran kılıç/kol ve düşman 0,06 sn donsun, X komboda 0,14 sn. Global `time_scale` kullanma (online). | Kolay |
| 2 | Telgraf süreleri | DS3 anatomisi: ≥340 ms, 2-4 kare aktif | Küp: 450 ms şişme ve kırmızı parlama, ardından 4 kare hamle. Piramit: 600 ms yer işareti. Görüş konisi dışından gelen saldırılarda +150 ms ve ses. | Orta |
| 3 | Saldırı sonrası açık pencere | DS3 "dönüş" fazı en uzun faz | Düşman vurduktan sonra 600-800 ms sersem kalsın, bu sürede kesiş 2x hasar versin. | Kolay |
| 4 | Trauma tabanlı yönlü sarsıntı | Nijman (ters yön); Godot forumu trauma | Kesme yönünün tersine tepme. Trauma +0,3 normal, +0,7 kombo; üs 2; decay 2,0/sn. Ayrı kamera ofset katmanında. | Kolay |
| 5 | Knockback | Nijman listesi (Enemy Knockback) [dolaylı] | Kesme yönünde 3-4 m/sn itme, 0,15 sn içinde sönsün. Kombo 8 m/sn. | Kolay |
| 6 | Düşük öldürme süresi | Nijman "Lower Time to Kill" [dolaylı]; GMTK "temel eylem" | Küp tek kesişte ölsün. Piramit 2 kesişte ya da 1 X komboyla ölsün (co-op'u teşvik eder). | Kolay |
| 7 | Kalıcılık ve ölüm varyasyonu | Nijman: Permanence, %33 patlama | Kesilen parçalar 4 sn yerde kalsın. Ölümlerin %33'ü farklı efekt oynatsın. | Kolay |
| 8 | Atılmada i-frame | DS3 roll 433 ms | Atılma 0,2 sn, i-frame 0,2 sn (ilk kareden başlasın), bekleme 0,8 sn. Hasar sonrası takım i-frame'i 1,0 sn. | Orta |
| 9 | Juice anahtarları | Juice it or lose it, GMTK yaklaşımı | Her efekt için debug anahtarı. Mekaniği efektsiz test et, sonra katman katman aç. | Kolay |
| 10 | Kamera yumuşak takip | Nijman "Camera Lerp"; Nesky 50 hata | Takipte lerp hızı ~5/sn. Sarsıntı ofseti takip konumuna eklensin. Tepe görünümüne geçiş 0,4 sn. | Orta |

Not: 8 ve 10. maddelerdeki sayılar kaynaktan değil, kaynağın verdiği değerlerden ölçeklendirilmiş önerilerdir. Oyun testinde ayarlanmalı. Input buffer ve coyote time için okunan kaynaklarda sayı bulunamadı.
