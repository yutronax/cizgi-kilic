Proje: Çizgi Kılıç (Godot 4.8, GDScript, host-otoriteli). Önce DURUM.md oku.
WEB_TARAMA: artifacts/yaratik-dovus/tarama-harita.md

Görev F2.27: Görüş alanı yeniden (kullanıcı kararı 2026-12-16). F2.26'daki şekil (ön 4×3, arka 2×3, yanlar 2; oyuncuyla dönen) tamamen KALKIYOR, yerine:
- DÜNYAYA SABİT ızgara. Büyük blok = 3 m (GORUS_BUYUK_BLOK_M = 3.0). Oyuncunun bulunduğu büyük blok = floor(x/3), floor(z/3) hücresi; görüş alanı bu hücre ve çevresindeki 8 hücre = 3×3 büyük blok = 9×9 m. Oyuncu hücre değiştirince alan atlayarak kayar (yumuşak değil, hücreye hizalı).
- Her büyük blok 3×3 küçük kareye bölünür (1 m, GORUS_KUCUK_BLOK_M = 1.0) → 81 küçük kare.
- Arena sınırı: merkezi (ya da tamamı — tutarlı seç, rapora yaz) arena dışında kalan küçük kareler alana DAHİL DEĞİL ve ÇİZİLMEZ (kenara yaklaşınca o kareler görünmez).
- Oyuncunun yönü artık görüşü etkilemez.
1. Tek kaynak: gorus_bolgesinde() yeni kurala göre (nokta 9×9 alanın içinde VE arena içindeki bir küçük karede). AI (F2.24 gorus_icinde) ve ekran görünürlüğü (_gorus_uygula) bunu kullanır. gorus_aci log/düşünce için kalabilir. F2.24 ağırlık kuralları (görüş dışı yaklas ×1.4 vb.) aynen, yalnız "görüş" tanımı değişir.
2. Gösterge: koni/blok gösterge mesh'i yerine dünyaya sabit 1 m karelerden ızgara: her küçük kare ayrı yarı saydam kare (aynı renk/saydamlık), kareler arası ince çizgi; büyük blok sınırları biraz daha kalın/belirgin çizgi. Yalnız arena içindeki kareler çizilir; oyuncu hücre değiştirince güncellenir (her kare yeniden kurma yerine hücre değişince yenile).
3. Testler (yeni suite "f227"; f226 vakalarını yeni kurala göre güncelle ya da geçersiz olanları açıkça yeni karşılıklarına çevir — silme yok, gerekçe yorumu ekle): (a) hücre hizası: oyuncu (1.0, 1.0) ve (2.9, 0.5) aynı alan, (3.1, 0) bir hücre kaymış alan; (b) alan sınırı: merkez hücre ±1 hücre içinde true, dışında false; (c) yön etkisiz (oyuncu dönünce sonuç aynı); (d) arena kenarında: arena dışı küçük kareler alana dahil değil ve göstergede çizilmez (sayı 81'den az); (e) gösterge kare sayısı arena ortasında 81; (f) AI ve ekran aynı fonksiyonu kullanır.
Kurallar: CRLF koru. Silme yok (eski sabitler "kullanılmıyor (F2.27)" notuyla kalabilir). Variant'a `:=` yok. Yeni fonksiyona "# Uyarlandı: YOK — glue: ..." notu. Godot çalıştırma, commit yapma. DURUM.md F2.27 satırı 🟡 + Günlük tek satır. Rapor en çok 5 satır.
