WEB_TARAMA: artifacts/yaratik-dovus/tarama-harita.md

# O6: fareyle kamera dönüşü, yumuşak WASD dönüşü (kullanıcı kararı; O5'teki "kamera sabit" kuralının yerine geçer)
1. **Fareyle kamera:** fare yatay hareketi kamerayı oyuncu etrafında Y ekseninde döndürür (orbit); dikey açı sabit kalsın (ya da dar aralıkta, ör. 35°–60°). Hassasiyet ayarlanabilir sabit. Fare imleci oyunda yakalı (Escape ile serbest bırak). Kamera oyuncu dönünce kendiliğinden DÖNMEZ; yalnız fare döndürür.
2. **WASD kameraya göre:** W = kameranın baktığı yön (yatay düzlemde), S geri, A/D sol/sağ.
3. **Yumuşak dönüş:** oyuncu modeli hareket yönüne yumuşak döner (açısal hız sınırlı, ör. 8–10 rad/sn, ya da slerp); ani 180° dönüşlerde de yumuşak. Saldırı sırasında dönüş hızı düşük (ör. yarısı).
4. **Kontrol:** O5 stamina çubuğu ekranda görünüyor mu (demo modunda da görünür olsun) ve saldırı animasyonu demo oyuncusu saldırdığında oynuyor mu — demo/test modunda doğrula; görünmüyorsa düzelt.
Ağ: kamera yerel; oyuncu yönü mevcut senkronla.
Testler: fare girdisi kamerayı döndürür, oyuncu dönünce kamera dönmez; W kamera yönünde hareket; ani yön değişiminde model yönü bir karede ≤ (hız×dt) döner; stamina çubuğu düğümü görünür. O5'in "kamera sabit" testini bu yeni kurala göre güncelle (gerekçe yorumu ekle); diğer testleri gevşetme. Kısa rapor.
