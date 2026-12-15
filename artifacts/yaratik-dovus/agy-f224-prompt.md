Proje: Çizgi Kılıç (Godot 4.8, GDScript, host-otoriteli). Önce DURUM.md oku.
WEB_TARAMA: artifacts/yaratik-dovus/tarama-harita.md

Görev F2.24: Görüş alanı puanı (kullanıcı: "geri çekilme ve saldırıya, görüş alanımda mı değil mi puan ekle ki saldırı ona göre planlansın"). Tarama C bölümünü oku (utility_hedef_secici.gd hedef_sec; main.gd yaratik_zihni_adim ~1610; gorus_disi_aci karar_ver'de okunuyor ama gönderilmiyor; görüş konisi GORUS_ACI 120 / GORUS_MESAFE 10).
Yap:
1. yaratik_zihni_adim'da hedef oyuncu için host'ta hesapla: oyuncunun bakış yönü (rotation.y) ile oyuncudan yaratığa vektör arasındaki açı → `gorus_icinde` (açı <= GORUS_ACI/2 ve mesafe <= GORUS_MESAFE) ve `gorus_disi_aci` (derece). karar_ver → hedef_sec girdisine bağla.
2. hedef_sec puanları (sabitler adlandırılmış): görüş DIŞINDAYKEN yaklas ×1.4 (arkadan saldırı fırsatı); görüş İÇİNDE ve can_orani <= 0.5 iken hayatta_kal +0.3 (görülüyor ve yaralı → çekil); görüş içinde ve can yüksekken ritmi_boz +0.15 (yüz yüze aldatma). F2.21 soğuma kuralı (-INF / zorunlu yaklas) her şeyin üstünde kalır.
3. UTILITY logu `gorus=ic|dis aci=<derece>` yazsın; düşünce yazısı görüş dışı yaklaşmada "Arkadan yaklaş" göstersin.
4. Testler (yeni suite "f224"): (a) arkadaki yaratık gorus_icinde=false, önündeki true; (b) görüş dışında yaklas skoru görüş içine göre yüksek; (c) görüş içinde + can düşük → hayatta_kal artar; (d) soğumada görüş ne olursa olsun hayatta_kal seçilmez; (e) log alanları; (f) gorus_disi_aci gerçekten karar_ver'e ulaşır. Mevcut testleri gevşetme; skor tam eşitliği bekleyenleri gerçek yeni değerle güncelle (görüş girdisi yoksa varsayılan davranış eskisiyle aynı kalsın).
Kurallar: CRLF koru. Silme yok. `:=` tipi çıkarılamayana yok. Yeni fonksiyona "# Uyarlandı: YOK — glue: ..." notu. Godot çalıştırma, commit yapma. DURUM.md F2.24 🟡 + Günlük tek satır. Rapor en çok 5 satır.
