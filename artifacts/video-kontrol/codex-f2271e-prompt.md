WEB_TARAMA: artifacts/yaratik-dovus/tarama-harita.md

F2.27.1 5. tur. tani_anim.gd çıktısı (artifacts/video-kontrol/tani_anim.txt) KANIT: model ve iz yolları DOĞRU. Hem doğrudan instantiate'te hem _yaratik_oyuncu_ornekle ile oluşturulan modelde 'yuru' oynatılınca mixamorig_LeftUpLeg ~0.65 rad dönüyor. Yani GLB/iz/iskelet sağlam.
Ama oyun döngüsünde (main.gd _process/_physics_process + yaratık güncellemesi) bacak kıpırdamıyor: t1_vaka_10 ve t1_vaka_11 kalıyor (beklenen=[true,"yuru",true] gercek=[false,"yuru",false]); kullanıcı oyunda da animasyonu görmüyor.

Oyun döngüsünde animasyonu durduran şeyi bul ve düzelt. Adaylar: her karede play()/stop()/seek(0)/play(…, from_end)/speed_scale=0 çağrısı; animasyonun her karede baştan başlatılması (aynı ad için play tekrar, custom_blend, queue); AnimationPlayer'ın process_mode / callback_mode_process (physics) ile oyunun pause/process ayarı; model veya Skeleton3D'nin her karede yeniden oluşturulması/duplicate edilmesi (F2.22 can rengi, malzeme yenileme, T1.1 tek malzeme); reset_bone_poses/set_bone_pose_* çağrıları; host→istemci senkronunda animasyon durumunun her pakette sıfırlanması; testin kemik pozunu yanlış düğümden okuması.
tani_anim.gd'ye 5) ekle: gerçek main sahnesi + --demo benzeri akışla 60 kare koştur, her 10 karede yaratığın AnimationPlayer current_animation, current_animation_position, is_playing ve LeftUpLeg pozunu yazdır (TANI DONGU ...).
Düzeltmeden sonra t1_vaka_10/11 geçmeli, diğer testler kalmamalı. Rapor en çok 5 satır, ilk satır kök neden.
