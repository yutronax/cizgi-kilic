WEB_TARAMA: artifacts/yaratik-dovus/tarama-harita.md

Görev F2.30 (Çizgi Kılıç, Godot 4.8). Görüş alanı karesel ızgara yerine DAİRE olsun (kullanıcı kararı):
- Yarıçap 4.5 m (GORUS_YARICAP_M = 4.5), merkez = oyuncunun anlık konumu; oyuncuyla birlikte yumuşak kayar (3 m hücre atlaması ve 9×9 ızgara mantığı kaldırılsın).
- gorus_bolgesinde(nokta): oyuncuya yatay mesafe ≤ 4.5 m VE nokta arena içinde. Yaratık kararları (görüş içi/dışı puanı) ve ekranda yaratık görünürlüğü aynı fonksiyonu kullansın (şimdiki gibi).
- Yerdeki gösterge: tek düz saydam daire (çizgisiz, ~64 dilim, tek mesh). Arena dışına taşan kısmı çizilmesin (daire arena dikdörtgeniyle kırpılsın: dilim köşelerini arena sınırına sıkıştır ya da kesişimi hesapla). Gösterge her karede yeniden kurulmasın: yalnız konumu güncellensin; kırpma yalnız oyuncu arena kenarına 4.5 m'den yakınsa yeniden hesaplansın.
- Eski kare/hücre sabitleri ve testleri yeni kurala uyarlansın (gevşetme): mesafe 4.4 m içeride, 4.6 m dışarıda; arena kenarında dışarı taşan nokta görüş dışı; gösterge oyuncuyla kayar (hücre atlaması yok); kenarda kırpılmış göstergenin hiçbir köşesi arena dışında değil.
GDScript: Variant ifadelerde `:=` kullanma. Rapor en çok 5 satır.
