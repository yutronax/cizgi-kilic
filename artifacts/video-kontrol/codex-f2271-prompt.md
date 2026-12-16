WEB_TARAMA: artifacts/yaratik-dovus/tarama-harita.md

Görev F2.27.1 (Çizgi Kılıç, Godot 4.8). İki kullanıcı şikâyeti, önce teşhis sonra düzelt:

1) Görüş ızgarası: kullanıcı kararı "hiç çizgi olmasın". 9×9 m dünyaya sabit alan tek düz saydam yüzey olarak çizilsin; 1 m ve 3 m aralıkları (GORUS_KUCUK_ARALIK_M / GORUS_BUYUK_ARALIK_M) kaldırılsın. Arena dışına düşen 1 m kareler yine çizilmesin (kenarda alan basamaklı kırpılır). Mümkünse 81 ayrı yüzey yerine tek mesh (SurfaceTool). Aynı hücrede yeniden kurulmama davranışı korunsun. gorus_bolgesinde() mantığı değişmesin.

2) Yaratık modeli eğik duruyor: kamera tepeden bakarken yaratık (yaratik_samuray.glb, Mixamo iskeleti + Mixamo zombi animasyonları) gövdesi öne/yana yatık görünüyor; kullanıcı dik istiyor. Kök nedeni bul (olasılıklar: look_at hedefinde Y farkı ile pitch, kök/Hips kemiğinde animasyon dönüşü, Tripo A-poz ile Mixamo T-poz farkı, model düğümünün dönüşü/ölçeği). Düzelt: yaratık yalnız Y ekseninde dönsün, gövde dik kalsın; gerekirse Hips kemiğinin X/Z dönüş izlerini oyunda sıfırla veya ana düğümün pitch/roll'unu kilitle. Animasyonlar (idle/yuru/saldir/darbe/olum) oynamaya devam etsin; olum düşüşü bozulmasın.

Testler: ızgarada aralık/çizgi kalmadığını ve arena kırpmasını, yaratığın hareket ederken üst vektörünün (global_basis.y) dünya yukarısıyla ~1 olduğunu (ölüm hariç) doğrulayan vakalar ekle. Var olan testleri gevşetme.
Rapor: kök neden + değişen dosyalar, en çok 5 satır.
