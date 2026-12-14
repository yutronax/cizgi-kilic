# Muromachi Laneti: Durumun Farkında Olan Yaratıklar

Aşağıdakiler "düşman YZ'si" değil, **oyuncunun kendisini gözleyen yapılar**. Hiçbiri sürü, kuşatma, yaralı seçme ya da öğrenme yapmaz; hepsi tek bir şeyi "fark eder" ve o farkı silah olarak kullanır.

---

## 1) ALTI ÖZGÜN YARATIK

### 1. Hōkō-gami — 方向神 "Yön Tanrısı"
- **Neyin farkında:** Senin **120° görüş konini**. Sensoru yok, gözü yok; sadece koninin *nerede bittiğini* bilir. Bu yüzden koninin dışında kalan "boş açıyı" yaşam alanı olarak kullanır.
- **Ne yapar:** Asla önüne çıkmaz. Koninin arka yarısında (120° dışında) kaldığı sürece hızlanır ve sırtına doğru ok gibi kısa atışlar yapar. Sen ona *baktığın anda* – koni içine girdiği anda – dumana dönüşüp kaybolur. Koni dışına çıktığında tekrar "doğar."
- **Oyuncunun karşı hamlesi:** Yalnız kalamazsın. İki oyuncu sırt sırta verince koniler birleşir. Hōkō-gami *iki koni arasındaki boşluk* olmadığında geçici olarak "ölür". Okunabilir ipucu: sana yakın olan bir yerde **tozun ters yöne akması** (koni boşluğuna kaçış izi).
- **Mekaniklerle etkileşim:** Görüş konisini bir *multiplayer puzzlesine* çevirir. Blok yaparak bekleyen oyuncu konisini kapatmadığı sürece yanını koruyamaz; bu yüzden blok + eş zamanlı bakış açısı gerekir.
- **Godot:** **Kolay.** Her frame `angle = enemy.global_position - player.global_position` ile oyuncunun `-global_transform.basis.z` yönü arasındaki açıyı ölç; 60° > angle ise "görünmez" durumuna geç. Veri: `player.rotation`, `player.global_position`.

---

### 2. Mōrō — 毛籠 "Tüy Kafesi"
- **Neyin farkında:** Senin **nefesini / stamina barını**. Stamina doluyken seni sakin bulur; boşalırken (özellikle hiper saldırı sonrası çöküşte) koku alır gibi üşüşür.
- **Ne yapar:** Uzun, saç örgüsü gibi bir gövde. Stamina > %60 ise **mesafede salınır**, sadece bakışır. Stamina < %40 ise **hız kazanır, kuşatmadan** cephe daraltır (kuşatma değil: tek hat hâlinde üstüne atlar). %20'nin altında neredeyse ışınlanır.
- **Oyuncunun karşı hamlesi:** Hiper saldırıyı boşa atmamak. Stamina'yı **bilinçli yönetmek** oyunun temel kararı olur. İpucu: Mōrō'nun tüyleri *nefes alırken uzar* (stamina düştükçe senkronize uzar) – yani rakibin, senin stamina barını sana okuyor.
- **Mekaniklerle etkileşim:** Hiper saldırının %20 maliyeti bir "intihar kapısı" olur. Eş tarafından blok + yavaş blok (right-click hold) ile nefes toplamak yeni meta.
- **Godot:** **Kolay.** Sadece `player.stamina` threshold'ları. Veri: `stamina`, `last_hyper_attack_time`.

---

### 3. Kotodama-nushi — 言霊主 "Söz Ruhu"
- **Neyin farkında:** **Sesini ve hızını**. Yürümeni, koşmanı, bloğunu, saldırı çıkışını ayrı ayrı duyar. Ama görmez. Gözü yok, kulağı var.
- **Ne yapar:** Her gürültü olayından sonra en son "sesli" olan oyuncuyu takip eder. Yaklaştığında **tam sessizlik alanı** yaratır (müzik kesilir, rüzgâr susar) — saldırmadan hemen önce. Saldırısı ağır ama tek vuruşluk değil; bloklanırsa geri savrulur (blok = sessiz olduğu için seni resetsin diye bekler).
- **Oyuncunun karşı hamlesi:** **Sessiz hareket**. Normal yürüyüş (WASD) orta gürültü, Shift koş çok gürültülü, dash/hiper **çok yüksek**. Blok sessiz. Yani "koş = ölüm" değil, "koş = yönlendirme" olur: koşarak Kotodama-nushi'yi tuzağa çekebilirsin.
- **Mekaniklerle etkileşim:** Stamina (Shift) ile gizlilik çatışır. Hiper saldırı gürültüsü Kotodama'yı farkında olarak çağırır — yani yüksek hasar = yüksek "ses imzası."
- **Godot:** **Kolay.** Her frame `player.velocity.length()` üzerinden gürültü seviyesi (`0`, `0.5`, `1`) hesapla; saldırı event'lerine +1 ekle. Veri: `velocity`, `is_blocking`, `on_attack_signal`.

---

### 4. Nurikabe-oni — 塗り壁鬼 "Sıva Duvarı Şeytanı"
- **Neyin farkında:** Senin **hareket taahhüdünü.** Hiper saldırının (2×sol tık) hazırlık anını okur — yani *atacağını* bilir, atmandan önce.
- **Ne yapar:** Hiper saldırı windup'ı bittiğinde **varış noktanla mevcut konumun arasına** bir sıva duvarı örer. Duvara çarparsan hiper boşa gider ve 0.5 sn "sersem" kalırsın. Duvar 3 sn kalır; **etrafından dolaşmak** mümkün. Ama dash'ten vazgeçmek zor.
- **Oyuncunun karşı hamlesi:** Hiper saldırının **zamanlamasını** seç. İpucu: Nurikabe-oni belirdiğinde önünde **küçük kuru toprak kabarcıkları** oluşur (hangi yöne duvar öreceğinin işareti). Bloklarsan duvar çatlar; hiper ile duvara vurursan duvar kırılır ama stamina harcarsın. Ya da eşin bloğuyla duvarı kırar.
- **Mekaniklerle etkileşim:** Oyunun **imza mekaniğini** (double-click hiper) cezalandırma değil, "okuma" mekaniğine çevirir. Stamina yönetimiyle iç içe geçer.
- **Godot:** **Orta.** Double-click sinyalini bir "commitment event" olarak yayınla; o event'i yerde bir "duvar yeri" olarak işaretle. Veri: hiper tetikleyicisi, `player.velocity` yönü, `player.global_position`.

---

### 5. Utsusemi-jorō — 空蝉女郎 "Boş Kabuk Kadını"
- **Neyin farkında:** Son 2 saniyede yaptığın **tek eylemi.** Blok mu, normal saldırı mı, hiper mi? Bunu ezberlemez; sadece "şu an senin son hamlen buysa, ben de tersini yaparım" der.
- **Ne yapar:**
  - Son hamlen **blok** ise → **blok kıran, ağır bir tek vuruş** hazırlar.
  - Son hamlen **saldırı** ise → **çelik blok** açar, seni bekler.
  - Son hamlen **hiper** ise → **yana kayar**, sen boşa vurduğunda karşılık verir.
  - Saldırmazsan saldırmaz. Pasif agresif bir ayna.
- **Oyuncunun karşı hamlesi:** **Ritmi kır.** İpucu: gövdesi son hamlenin rengini alır (blok yaptıysan mavi, saldırdıysan kırmızı, hiper yaptıysan sarı). Rengi görür görmez bir sonraki hamleni ona göre seç. Eşinle çaprazlama saldırmak en temiz çözüm — çünkü ayna *sadece son eylemi* tutar, iki eş zamanlı saldırıyı tutamaz.
- **Mekaniklerle etkileşim:** Oyunun "son hamlen neyse o" mantığına **düşman tarafından** bakış. Co-op'ta "biri aynayı kırar diğeri vurur" rolü doğar.
- **Godot:** **Orta.** Her oyuncu için `last_combat_action` (enum) sakla, 2 sn sonra temizle. Veri: `player.action_log[-1]`, `is_blocking`, `hyper_fired_last_2s`.

---

### 6. Wasuregami — 忘れ神 "Unutulmuş Tanrı"
- **Neyin farkında:** **Ölümlerin yerini.** Bir oyuncu düşüp kalktığında orada küçük bir anıt kalır. Wasuregami bu anıtları gezer; onların etrafında "dua" yapar.
- **Ne yapar:**
  - Anıtın etrafında durduğu sürece, **o bölgede düşen oyuncuyu canlandırmak** zorlaşır (canlandırma süresi 2× uzar).
  - Ama daha sinsi olan: 30 sn içinde *aynı yerde* ikinci kez düşen oyuncu, o anıtı **kalıcı bir bölgeye** çevirir; orada Wasuregami kalıcı olur.
  - Saldırısı yok. Sadece "orada düştüğünü hatırlıyor."
- **Oyuncunun karşı hamlesi:** Anıtı **kır.** Anıtın çevresinde duran Wasuregami'yi 3 saniye blokla (right-click) uzak tutarsan anıt dağılır — blok burada *saldırı değil ritüel* olur. Ya da anıtı görmezden gelip hızlı canlandır.
- **Mekaniklerle etkileşim:** Blok mekaniğine **yeni bir anlam** yükler: pasif ritüel aracı. Co-op'ta "biri Wasuregami'yi bloklarken diğeri canlandırsın" rolü doğar.
- **Godot:** **Orta.** Düşen oyuncunun `global_position`'ını `memorial_positions` array'ine ekle. Veri: `player.is_downed`, `revive_position_history`, `is_blocking`, `revive_progress`.

---

## 2) ORTAK "FARKINDA" SİSTEM — Lanetin Kendisi Karakter

### A) Yōhō no Yami — 方向の闇 "Yönün Karanlığı" (FOV Boşluğu Sistemi)

Bu bir yaratık değil; **arenanın kendi farkındalığı.**

- **Neyin farkında:** Partinin **ortak görüş konisi birleşimini**. Hangi açılar örtülüyor, hangi açılar **hiç kimsenin konisinde değil**. Bu açıyı "yön boşluğu" olarak işaretler.
- **Ne yapar:** Düşmanlar (veya yeni yaratıklar) sadece **yön boşluğundan** doğar. Yani "arkadan gelen" değil — **kimse bakmadığı yönden** gelen. Boşluk ne kadar büyükse yaratık o kadar güçlü doğar. Bütün takım aynı yöne bakarsa, ölüm arkadan gelir.
- **Okunabilir ipucu:** Yön boşluğunda **havadaki toz ters yöne akar** (birkaç parçacık motu). Küçük bir "basınç" işareti. Oyuncu bunu gördüğü an geri döner.
- **Karşı hamle:** Yakın dur (koniler kesişsin), arkadaşının baktığı yönde bir *diğerinin* kolonu olmalı. Co-op'un mekansal zorunluluğu.
- **Godot:** **Orta.** Her frame `Ω = bütün oyuncuların koni açıları` birleşimi hesapla; `delta = 360° - Ω`. Bu boşluktan spawn et. Veri: tüm oyuncuların `global_position` + `rotation` + FOV açısı.

---

### B) Kaze no Kotodama — 風の言霊 "Rüzgârın Sesi" (Ses-Toplama Sistemi)

- **Neyin farkında:** Partinin çıkardığı **toplam ses yükünü** zamana yayarak.
- **Ne yapar:** Ortamdaki her ses bir "yaprak" düşürür. Yapraklar birikince ortaya **Kotodama-ağacı** çıkar. Ağaç, oyuncuların *en son ses çıkardığı* bölgeye "gölge kök" salar. Kök yayıldıkça o bölgedeki yaratıklar güçlenir / yeni Kotodama-nushi'ler doğar.
- **Okunabilir ipucu:** Havada süzülen küçük yapraklar. Yaprak sayısı = birikim. Patronlama anında yapraklar aniden döner.
- **Karşı hamle:** "Sessiz pencere" yaratmak — blok (sessiz), yürüme (orta), koşma (yüksek). Ekip belirli bir süre sessiz kalırsa ağaç kurur. Bu, oyunculara **dövüş arasında nefes alma** ritmi kazandırır.
- **Godot:** **Orta.** Global bir `sound_accumulator: float` değişkeni; her `noise_event` bunu artırır; zamanla azalır. Eşik aşılınca bölge işaretle. Veri: tüm `noise_events` (yukarıda Kotodama-nushi'de olduğu gibi).

---

## 3) UYGULANABİLİRLİK ÖZETİ

| Fikir | Zorluk | Okuduğu Veri |
|---|---|---|
| Hōkō-gami | Kolay | `rotation`, `global_position` |
| Mōrō | Kolay | `stamina`, `last_hyper_time` |
| Kotodama-nushi | Kolay | `velocity`, `is_blocking`, `on_attack` |
| Nurikabe-oni | Orta | hiper tetikleyicisi, `velocity`, `global_position` |
| Utsusemi-jorō | Orta | `last_combat_action`, `is_blocking`, `hyper_fired_last_2s` |
| Wasuregami | Orta | `is_downed`, `downed_position_history`, `is_blocking` |
| Yōhō no Yami | Orta | tüm oyuncuların `rotation` + FOV birleşimi |
| Kaze no Kotodama | Orta | global `noise_events` birikimi |

---

## 4) EN ÇARPICI + UYGULANABİLİR İLK 3

**1. Hōkō-gami (Yön Tanrısı)** — Çünkü oyunun en **özgün mekaniğini** (120° görüş konisi) doğrudan bir *co-op zorunluluğuna* çevirir. Tek başına uygulanabilir, kolay; ama etkisi oyunun tüm uzamsal kimliğini belirler. Oyuncu ilk kez "göremediğim şey beni görüyor" hissini yaşar.

**2. Nurikabe-oni (Sıva Duvarı Şeytanı)** — Çünkü oyunun **imza mekaniği olan hiper saldırıyı** cezalandırmadan yeniden yorumlar. "Atak = her zaman iyi" mantığını kırar; oyuncu *atraksiyon zamanlaması* üzerine düşünmeye başlar. Okunabilirliği yüksek (kabarcık sinyali) ve orta zorlukta — hemen prototiplenebilir.

**3. Yōhō no Yami (Sistem)** — Çünkü tek bir yaratık değil, **arenanın kendisini bir bilinç** yapar. Oyuncular onu "düşman" olarak değil, "bizi izleyen bir boşluk" olarak hatırlar. 2-4 kişilik co-op için mekansal takım oyunu yaratır ve diğer yaratıkların hepsine **doğma kaynağı** olur.

> Önerim: İskelet olarak önce **Yōhō no Yami** sistemini kur (tüm yaratıklara spawn omurgası olur), ilk oynanabilir yaratık olarak **Hōkō-gami**'yi yerleştir, sonra **Nurikabe-oni** ile imza mekaniğine ayna tut. Diğerleri bunların üzerine serilir.
