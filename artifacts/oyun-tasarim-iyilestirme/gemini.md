# Gemini (gemini-3.5-flash)

Harika bir ana mekaniğe (çizgi çizerek kılıç savurma) sahip bir konsept. Ancak "prototip" görüntüsünden sıyrılıp cilalı (polished) bir party/co-op oyununa dönüşmesi için hem görsel hem de hissiyat tarafında radikal dokunuşlar gerekiyor. 

İşte deneyimli bir oyun tasarımcısı ve sanat yönetmeni gözüyle somut çözümler:

---

### 1. Görsel Tasarım İyileştirmeleri (Art Direction)

#### A. Renk Paleti ve Işıklandırma
*   **Renk Paleti:** Monoton kum/gri yerine **"Gece Festivali"** veya **"Mistik Tapınak"** paletine geçin. 
    *   *Zemin:* Koyu Turkuaz / Gece Mavisi (Doygunluğu düşük).
    *   *Oyuncular:* Parlak Neon Pastel (Oyuncu 1: Mercan Kırmızı, O2: Elektrik Sarısı, O3: Nane Yeşili, O4: Parlak Mor).
    *   *Arka Plan:* Derin Lacivert / Siyah gradyan.
*   **Işıklandırma (Godot 4 WorldEnvironment):** 
    *   Sadece güneş ışığı kullanmayın. Yumuşak bir **DirectionalLight3D** (sıcak tonlu) + arkadan vuran mavi/mor **Rim Light** (Kenar Işığı) ekleyin. Bu, karakterleri koyu arka plandan jilet gibi ayırır.
    *   **Glow/Bloom:** Kılıç çizgilerine ve "X kombo" patlamalarına hafif Glow ekleyin.

#### B. Arena ve Arka Plan (Blender Önerileri)
*   **Düz Sekizgen Yerine:** Zemin karolarını tek parça yapmak yerine Blender'da `Grid` üzerinden hafif boşluklu taş/ahşap karolar halinde modüler bölün.
*   **Gri Direkler Yerine:** Direkleri **Japon Torii Kapısı sütunları** veya **Işıldayan Taş Fenerler (Kasuga-dōrō)** ile değiştirin. 
    *   *Blender Tüyosu:* Silindirlere `Bevel Modifier` uygulayarak keskin köşeleri yuvarlatın (Low-poly ancak yumuşak dokunuş).
*   **Arka Plan:** Düz renk yerine arenanın altında uçsuz bucaksız bir sis denizi (**GPUParticles3D** ile yüzen bulutlar/yapraklar) ve uzakta süzülen kayalar/adalar oluşturun.

#### C. Karakter ve Düşman Tasarımı
*   **Karakterler (Chibi Gezgin):**
    *   *Eşarp/Pelerin:* Arkalarına hareket ederken fizikle (veya kemikle) dalgalanan uzun bir pelerin/eşarp ekleyin. Hareket hissini 10 kat artırır.
    *   *Şapka altında parlak iki nokta:* Yüz çizmek yerine şapkanın gölgesi içinde sadece iki ışıldayan göz noktası koyun (Mystic/Cute havası).
*   **Düşmanlar (Küp ve Piramitlikten Çıkarma):**
    *   *Kırmızı Küp -> "Kızgın Taş Daruma":* Küpün köşelerini Blender'da yuvarlatın (`Bevel`), üzerine kırmızı çatlaklar ve ortasına tek göz çizin.
    *   *Sarı Piramit -> "Kağıt Origami Tilki/Bıçak":* Piramitin tepe noktasını hafif eğin, arkasına sarı iz bırakan bir efekt verin.

---

### 2. Kamera Sistemi (Dynamic Camera & Edge Handling)

Geri bildirim haklı: Oyuncu duvar kenarındayken 45° açı, duvarların görüşü kapatmasına veya derinlik algısının bozulmasına sebep olur.

#### Kamera Davranış Kuralları:
1.  **Ağırlık Merkezi (Center of Mass):** Kamera tüm aktif oyuncuların ve en yakın 2 düşmanın tam ortasını (bounding box center) takip etmeli.
2.  **Dinamik Uzaklaşma (Auto-Zoom):** Oyuncular birbirinden uzaklaştıkça kamera yukarı doğru yumuşakça uzaklaşmalı.
3.  **Köşe/Kenar Adaptasyonu (Tepe Açı Geçişi):**

#### Somut Sayılar ve Parametreler (Godot 4):
*   **Normal Durum (Merkezde):**
    *   Açı (Pitch): `-45°`
    *   Yükseklik (Y): `12 metre`
    *   Mesafe (Z): `10 metre`
    *   Görüş Açısı (FOV): `50°`
*   **Kenar/Köşe Durumu (Arena Kenarına 3m Yaklaşınca):**
    *   Açı (Pitch): `-75°` veya `-80°` (Neredeyse Tam Top-down)
    *   Yükseklik (Y): `16 metre`
    *   Mesafe (Z): `3 metre`
*   **Geçiş Yumuşaklığı (Lerp/Tween):**
    *   Geçiş Süresi: `0.35 saniye`
    *   Geçiş Eğrisi: `Tween.EASE_OUT`, `Tween.TRANS_CUBIC` (Ani sarsıntı yapmaz, akıcı hissettirir).

---

### 3. Oyun Hissi (Game Feel / Juice) — Öncelik Sırasıyla

Bir aksiyon oyununu "kötü"den "harika"ya taşıyan şey bu katmandır:

1.  **Hit-Stop (Kare Donması - En Önemli):** Kılıç bir düşmanı kestiği an oyun süresi çok kısa durmalıdır.
    *   *Normal Kesme:* `0.04 saniye` donma (`Engine.time_scale = 0.05`).
    *   *X Kombo Patlaması:* `0.12 saniye` donma.
2.  **Dinamik Kılıç İzi (Neon Slash Trail):** Farenin çizdiği çizgi ekranda kalitetsiz bir UI çizgisi gibi kalmamalı. Çizgi çekilirken arkasından mürekkep/ışık saçan bir **Ribbon/Trail Mesh** oluşmalı, bırakılınca kılıç o hattı yarıp geçmeli.
3.  **Düşman Parçalanması (Slicing/Mesh Splitting):** Düşmanlar öldüğünde sadece yok olmamalı. Çizilen çizginin açısına göre 2 parçaya bölünüp zıt yönlere fırlamalı ve 1 saniye sonra yok olmalı.
4.  **Ekran Sarsıntısı (Screen Shake):**
    *   Normal Vuruş: Çizginin doğrultusunda hafif vektörel sarsıntı.
    *   X Kombo: 0.2 saniyelik yüksek frekanslı dairesel sarsıntı + Chromatic Aberration (renk kayması) efekti.
5.  **Ses Tasarımı (Audio Layering):**
    *   *Çizgi çizerken:* Rüzgar fısıltısı / Kılıç çekme sesi (Pitch farenin hızına göre artsın).
    *   *Vuruş:* Keskin, metalik "SHING!" + etli bir darbe sesi.
    *   *X Kombo:* Derin bir bas patlaması (Sub-bass) + Cam kırılma sesi.

---

### 4. Mekanik İyileştirmeleri (Çizgi-Kılıç & Co-op)

1.  **Kavisli Çizgi ve Kalkan (Curved Lines):** Düz çizgi kılıç darbesidir. Oyuncu fareyle kendi etrafına **"Çember"** çizerse 1.5 saniyelik dairesel bir **Mermi Kalkanı** oluşturur.
2.  **Elementer Çizgi Kombinasyonları:** Oyuncu 1 Kırmızı (Ateş), Oyuncu 2 Mavi (Buz) kılıç izine sahip olur. İki çizgi kesiştiğinde ("X Kombo") sadece patlama olmaz; "Buhar Patlaması" olup geniş bir alandaki tüm düşmanları 3 saniye kör eder.
3.  **Kesişen Hayat Bağı (Tether mechanic):** İki oyuncu birbirine yaklaştığında aralarında ince, ışıldayan bir ip oluşur. Bu ipin üzerinden çizgi çizen oyuncunun kılıç darbesi 3 kat daha uzun ve geniş bir dalgaya dönüşür.
4.  **Dönüşümlü Düşman Türleri:**
    *   *Zırhlı Yengeç (Kalkanlı):* Sadece arkasından çizgi çizilirse hasar alır.
    *   *Çizgi Kesici (Sniper):* Oyunculara doğru kırmızı bir hedef çizgisi çizer, 2 saniye sonra o hat boyunca ışın atar. Oyuncular bu çizgiyi kendi kılıçlarıyla **keserek** iptal edebilir.
5.  **Ritmik Dalga Ödülleri (Combo Multiplier):** Iskalamadan üst üste çizgiyle düşman kesen takıma geçici olarak hareket hızı ve çizgi uzunluğu bonusu verilir.

---

### 5. En Çok Etki Edecek İlk 8 Değişiklik (Öncelik Sırasıyla)

Projenizi en hızlı şekilde "profesyonel" gösterecek yapılacaklar listesi:

1.  **Kamera Kenar Adaptasyonu:** Arenanın kenarlarına yaklaşıldığında kameranın yumuşakça (0.35 sn) `-75°` açıya ve üst seviyeye çıkmasını kodlayın.
2.  **Hit-Stop ve Ekran Sarsıntısı:** Vuruş anına `0.05s` donma ve sarsıntı ekleyin (Oyun anında canlı hissettirecek).
3.  **Çizgi Visual Effect (Trail):** Fare çizgisini görsel bir neon/ışık izine dönüştürün.
4.  **Renk Paleti ve Işık Değişimi:** Koyu lacivert/turkuaz zemin, sıcak directional light ve karaktere vuran parlak rim-light ekleyin.
5.  **Düşman Ölüm Efekti (İkiye Bölünme):** Düşmanların kesilince çizgi açısına göre ikiye ayrılıp fırlamasını sağlayın.
6.  **Karakter ve Düşman Modellerine Bevel/Detay:** Blender'da primitiflerin keskin hatlarını yuvarlatın; karakterlere uçuşan eşarp, düşmanlara göz/çatlak ekleyin.
7.  **Ses Efektleri (SFX):** Keskin kılıç şakırtısı ve X-Kombo bas patlaması seslerini entegre edin.
8.  **Zemin ve Arka Plan Restorasyonu:** Arena zeminini karolara bölün, arka plana derinlik veren sis/bulut partikülleri koyun.
