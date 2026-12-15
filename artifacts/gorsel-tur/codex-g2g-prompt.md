Proje: Çizgi Kılıç. G2 — dış çizgi eşik düzeltmesi.
WEB_TARAMA: artifacts/gorsel-tur/tarama-g2-celshader.md

Claude teşhisi KANITLANDI: `--cizgisiz` karesinde (`artifacts/gorsel-tur/kanit/g2_cizgisiz.png`) direkler gri, piramit yaratık turuncu; çizgi açıkken (`g2_yeni3.png`) ikisi de SİYAH. Neden: `godot/shaders/post_process_outline.gdshader` normal-farkı eşiği çok düşük; düşük poli keskin yüzlü modellerde her yüz sınırı kenar sayılıyor, küçük/uzak nesne tamamen çizgiyle doluyor.
YAP (yalnız `godot/shaders/post_process_outline.gdshader` ve gerekirse `godot/main.gd` uniform değerleri):
1. Çizgiyi esas olarak DERİNLİK süreksizliğinden üret (silüet). Normal tabanlı kenarı ya tamamen kapat ya da eşiği çok yükselt (ör. normal açısı > ~60° ve aynı zamanda derinlik farkı varsa). Böylece aynı nesnenin iç yüz sınırları çizilmez, dış hattı çizilir.
2. Derinlik eşiği mesafeye göre ölçeklensin (uzak nesnede yanlış pozitif olmasın).
3. Çizgi kalınlığı 1–1.5 px eşdeğeri; renk koyu mürekkep (#1a1612).
4. Uniform'ları main.gd'de sabit olarak ver (CIZGI_DERINLIK_ESIGI, CIZGI_NORMAL_ESIGI, CIZGI_KALINLIK).
TEST: uniform değerleri main.gd sabitleriyle aynı; normal eşiği ≥ belirlediğin yüksek değer. Mevcut testleri gevşetme.
Kurallar: silme yok; satır sonları aynı; `var x := <tipsiz>` yok; Godot çalıştırma; commit yok. Kısa rapor: hangi yöntemi seçtin, eşik değerleri.
