Proje: Çizgi Kılıç. G2 — ayırt edici bayrak.
WEB_TARAMA: artifacts/gorsel-tur/tarama-g2-celshader.md

Claude teşhisi: `CEL_MALZEME` logu renklerin DOĞRU verildiğini gösterdi (DusmanPiramit sonuc_renk=(0.90,0.69,0.41), Direk=(0.42,0.39,0.40)) ama gerçek karede piramit ve direkler SİYAH. Şüphe: post-process dış çizgi, düşük poli keskin yüzlü modellerde her yüz sınırını (normal farkı) kenar sayıp nesneyi siyaha boyuyor.
YAP: `--cizgisiz` komut satırı bayrağı ekle (yalnız dış çizgi quad'ını eklemez; cel aynen kalır). `--duz-gorsel` davranışı değişmez. Test: `--cizgisiz` ile outline quad yok ama oyuncu/yaratık malzemesi hâlâ cel. Başka bir şey değiştirme. Kurallar aynı (silme yok, satır sonları, `var x := <tipsiz>` yok, Godot çalıştırma yok, commit yok). Kısa rapor.
