WEB_TARAMA: artifacts/yaratik-dovus/tarama-harita.md

# O3: Oyuncuyu yeni iskeletli modele geçir
Yeni model: `godot/assets/oyuncu_samuray.glb` (Mixamo iskeleti `mixamorig_*`, 1,8 m, yön +Y). Animasyonlar: idle, yuru, kos, geri, saldir1, saldir2, blok, olum, comel, comel_idle, yarali_idle.
Bugün oyuncu eski modelin eklem düğümleriyle (Omuz_R, Dirsek_R vb.) koddan canlandırılıyor. Yap (godot/main.gd ve ilgili oyuncu kodu):
- Oyuncu görseli yeni GLB olsun; yaratıktaki gibi AnimationPlayer callback_mode_process MANUAL + oyun döngüsünde advance(dt) (yaratık kodundaki mevcut desen).
- Durum → animasyon: duruyor→idle; yürüyor→yuru; hızlı/koşu→kos; geri gidiyor→geri; saldırı→saldir1 (kombo/ağır vuruş varsa saldir2); blok→blok; ölüm→olum (döngüsüz, son karede kal); çömelme→comel/comel_idle; can düşükse duruyorken yarali_idle. Geçişlerde kısa blend (0,15 sn).
- Eski eklem-tabanlı kol/kılıç kodu yeni modelde no-op olsun ya da kaldırılsın; ağ senkronu (oyuncu durumu) aynı kalsın, istemciler de aynı animasyonu oynatsın.
- Cel/mürekkep malzemesi yaratıkta nasıl uygulanıyorsa oyuncuya da uygula; takım rengi/ton varsa koru.
- Kılıç: modelde el kemiğinde kılıç yoksa şimdilik mevcut kılıç görselini `mixamorig_RightHand` kemiğine BoneAttachment3D ile bağla.
- Testler (godot/tests/calistir.gd): yeni model yüklenir; hareket ederken yuru/kos oynar ve kemik pozu değişir; saldırıda saldir1; ölümde olum. Eski oyuncu testlerini gevşetme, eklem adı varsayan testleri yeni modele uyarla.
Godot'u koşamıyorsan raporla (Claude koşar). Kısa rapor: dosyalar + vaka sayısı.
