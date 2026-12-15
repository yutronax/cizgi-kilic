Proje: Çizgi Kılıç (Godot 4.8, GDScript, host-otoriteli). Önce DURUM.md oku.
WEB_TARAMA: artifacts/yaratik-karar/tarama-f221.md

Görev F2.21: Yaratıklar "Geri çekil"de (hayatta_kal / mesafe_koru) takılı kalıyor; oyuncu neden ve ne zaman bittiğini bilmiyor. Tarama dosyasını oku (kök neden + dosya:satır).
Yap:
1. Geri çekilme süreli olsun: yaratık başına hayatta_kal tetiği en çok GERI_CEKILME_AZAMI_SN (4 sn) sürer, sonra GERI_CEKILME_SOGUMA_SN (6 sn) boyunca hayatta_kal tetiklenmez → yaklas'a döner. Durum ajan/yaratık başına tutulur (karar_ver tarafı); hareket_hesapla imzası değişmez. Saf fonksiyonların determinizmi korunsun (zamanı parametre olarak al).
2. Karar sonucuna neden ekle: "can_az" (can_orani <= 0.35) ya da "cok_kayip" (olum_yogunlugu >= 0.5). UTILITY logu nedeni de yazsın (ör. neden=cok_kayip).
3. Tek oyuncu: oyuncu_sayisi < 2 iken SEPARATE stratejisi BALANCED olarak uygulansın; log satırı bunu belirtsin.
4. Düşünce yazısı nedeni göstersin: "Geri çekil: canım az" / "Geri çekil: çok kayıp"; soğuma bitince normal etiketler. Kümeleme bozulmasın.
5. Testler (yeni suite "f221", vaka_sayilari + _alt_kosucu match): (a) 4 sn sonra tetik kapanır, yaklas seçilir; (b) soğuma sırasında koşul sürse de hayatta_kal seçilmez; (c) soğuma bitince koşul sürüyorsa yeniden tetiklenir; (d) neden alanı doğru; (e) tek oyuncuda SEPARATE → BALANCED, iki oyuncuda SEPARATE kalır; (f) düşünce metni nedeni içerir. Mevcut testleri silme/gevşetme; tam sözlük eşitliği bekleyenleri gerçek yeni alanla güncelle.
Kurallar: main.gd ve calistir.gd CRLF. Silme yok. Tipi çıkarılamayan ifadeye `:=` yazma. Yeni fonksiyonlara "# Uyarlandı: YOK — glue: ..." notu. Godot çalıştırma, commit yapma. DURUM.md panoya F2.21 satırı + Günlük'e bir satır.
