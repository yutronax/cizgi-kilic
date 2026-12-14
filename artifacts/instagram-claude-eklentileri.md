# Instagram gönderisi DgxnIH-kUUn — Gemini (gemini-3.5-flash)

Görsellerdeki 8 slayta göre sorularınızın yanıtları aşağıdadır:

---

### 1) Slaytlardaki Claude / Claude Code Eklentileri, Skill'leri ve Araçları

#### **Slayt 1 ("Ofis ekibi" Kartı)**
*   **ECC** (Rozet: *OPERASYON MÜDÜRÜ* | ★ 314B)
    *   **Açıklama:** "Beceriler, hafıza ve güvenlik için tam bir bakım."
    *   *Kurulum/Link:* Slaytta yer almıyor.
*   **Karpathy Skills** (Rozet: *KURAL BEKÇİSİ* | ★ 238B)
    *   **Açıklama:** "Kötü alışkanlıkları düzelten tek bir kural dosyası."
    *   *Kurulum/Link:* Slaytta yer almıyor.
*   **Caveman** (Rozet: *TASARRUFÇU* | ★ 124B)
    *   **Açıklama:** "Cevapları kısa tutar, böylece limitin yeter."
    *   *Kurulum/Link:* Slaytta yer almıyor.
*   **Claude-Mem** (Rozet: *HAFIZA* | ★ 121B)
    *   **Açıklama:** "Son sohbetini bir sonrakine taşır."
    *   *Kurulum/Link:* Slaytta yer almıyor.
*   **I Have ADHD** (Rozet: *DOBRA* | ★ 63B)
    *   **Açıklama:** "Önce cevap. Her seferinde."
    *   *Kurulum/Link:* Slaytta yer almıyor.
*   **Agent Skills** (Rozet: *EL KİTABI* | ★ 28B)
    *   **Açıklama:** "Kendi becerilerini oluşturma rehberi."
    *   *Kurulum/Link:* Slaytta yer almıyor.

#### **Slayt 2 ("Boş depoyla gitme" Kartı)**
*   **Superpowers**
    *   **Açıklama:** "Vaktin az mı? Şununla başla: Superpowers"
    *   *Kurulum/Link:* Slaytta yer almıyor (Metinde yorumlara "EKLENTİ" yazılması yönlendiriliyor).

#### **Slayt 3, 4 ve 5**
*   *Bu slaytlarda herhangi bir eklenti, MCP veya araç adı geçmemektedir.* (Sokak röportajı videolarından görseller yer alıyor).

#### **Slayt 6 ("Claude'a Kurulacak 42 Şey" Mimari Görseli)**
*   **Claude Code** (Rol: *CEO*)
    *   **Açıklama:** Ana CLI / kodlama ajanı.
*   **Kategori Ekipleri:**
    1.  **YAPIM** (8 eklenti) — *Alt eklenti isimleri okunamadı / bu slaytta listelenmemiş.*
    2.  **TASARIM** (9 eklenti) — *Alt eklenti isimleri okunamadı / bu slaytta listelenmemiş.*
    3.  **BÜYÜME** (8 eklenti) — *Alt eklenti isimleri okunamadı / bu slaytta listelenmemiş.*
    4.  **ÜRETİM** (8 eklenti) — *Alt eklenti isimleri okunamadı / bu slaytta listelenmemiş.*
    5.  **OFİS** (9 eklenti) — *Alt eklenti isimleri okunamadı / bu slaytta listelenmemiş.*

#### **Slayt 7 ("Videonu Kurgula")**
*   *Eklenti / MCP adı açıkça belirtilmemiş.* (Video kurgu rehberi kapak görselleri yer alıyor).

#### **Slayt 8 ("ChatGPT ile -600 TL")**
*   *Eklenti / MCP adı açıkça belirtilmemiş.*

---

### 2) Godot + Blender ile Çok Oyunculu Oyun Geliştiren Birine En Faydalı 8 Öğeli Liste ve Nedenleri

**Godot** (GDScript/C#), **Blender** (3D modelleme/Python betikleri) ve **Çok Oyunculu Sistemler** (Ağ senkronizasyonu, sunucu mantığı, veri yapısı) üzerinde çalışan bir oyun geliştiricisi için ilk 8 faydalı öge:

1. **Claude Code (Slayt 6 - CEO):**
   * *Neden:* Doğrudan terminal üzerinden Godot projenizin klasör yapısını, GDScript/C# dosyalarınızı inceleyebilir, hata ayıklayabilir ve Blender Python script'lerinizi otomatik çalıştırabilir.

2. **Claude-Mem (Slayt 1):**
   * *Neden:* Çok oyunculu bir oyunda ağ mimarisi (RPC'ler, authority mantığı, paket yapıları) oldukça karmaşıktır. Hafıza eklentisi, önceki sohbetlerde kurduğunuz ağ mimarisi kurallarını ve oyun içi veri yapılarını unutmadan sonraki oturumlara taşır.

3. **Caveman (Slayt 1):**
   * *Neden:* Oyun kodu (özellikle senkronizasyon ve döngüsel kodlar) uzun bağlamlar (context) tüketir. Claude'un gereksiz laf kalabalığı yapmadan yanıtları kısa ve öz tutması, Claude token limitinizi hızlıca doldurmanızı engeller.

4. **Karpathy Skills (Slayt 1):**
   * *Neden:* Oyun geliştirmede kod optimizasyonu ve performans çok kritiktir (ör. `process` fonksiyonu içinde memory allocation yapmamak). Kötü kodlama alışkanlıklarını engelleyen bir kural seti, daha temiz GDScript ve Blender Python kodları yazmanızı sağlar.

5. **Agent Skills (Slayt 1):**
   * *Neden:* Godot Engine API'si veya Blender'ın `bpy` kütüphanesine özel rehberler ve custom skill'ler tanımlayarak AI'ın bu oyun motorlarına özel doğru fonksiyonları kullanmasını sağlayabilirsiniz.

6. **Yapım Ekip Eklentileri (Slayt 6):**
   * *Neden:* Çok oyunculu (multiplayer) oyunlarda fizik hesaplamaları, sunucu-istemci mimarisi ve mantık optimizasyonu gibi saf kodlama/mimari ihtiyaçları çözmek için "Yapım" kategorisindeki araçlar zorunludur.

7. **ECC (Slayt 1):**
   * *Neden:* Multiplayer oyun geliştirirken sunucu IP'leri, API anahtarları, yetkilendirme (auth) mekanizmaları ve veritabanı bağlantıları gibi güvenlik ve düzen gerektiren taraflarda projenin temiz ve güvenli tutulmasına yardımcı olur.

8. **Superpowers (Slayt 2):**
   * *Neden:* Karmaşık refactoring işlemleri (örneğin tek oyunculu bir Godot mekaniğini çok oyunculu senkronize yapıya dönüştürme) için Claude'a gelişmiş ve çok adımlı görev yapabilme yeteneği kazandırır.
