WEB_TARAMA: artifacts/yaratik-dovus/tarama-harita.md

F2.27.1 6. tur. Yeni model (godot/assets/yaratik_samuray.glb, animasyonlar düzeltildi) oyunda yürüyor. İki iş:

1) Yön: kullanıcı "çoğu bana doğru bakmıyor; geri çekil dediğinde yönü değişmeli" dedi. Yaratık modeli hareket ettiği yöne baksın (yatay hız vektörü, yalnız Y ekseni, yumuşak dönüş ~10 rad/s). Hız ~0 iken (bekleme/saldırı) oyuncuya (hedefe) baksın. Geri çekilirken kaçtığı yöne dönsün. Modelin ileri ekseni GLB'de -Z mi +Z mi kontrol et (Mixamo/Tripo genelde +Z ileri): yanlışsa 180° ofset uygula. Host ve istemcide aynı görünsün.
2) Testler: t1_vaka_10/11 kalıyor (beklenen=[true,"yuru",true] gercek=[false,...]); ama tests/tani_anim.gd 'TANI DONGU' aynı yaratıkta LeftUpLeg pozunun kareden kareye değiştiğini gösteriyor (manuel advance ile). Testin ölçümü yanlış (muhtemelen advance çağrılmadan / process olmadan okuyor ya da yanlış skeleton). Testi tani_anim'deki akışla hizala; gevşetme, gerçek hareketi ölç.
Yeni testler: hareket yönüne bakma (yaklaşırken oyuncuya, geri çekilirken uzağa; ileri vektör ile hız açısı < 30°), duruyorken oyuncuya bakma.
Rapor en çok 5 satır.
