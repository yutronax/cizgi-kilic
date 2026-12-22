WEB_TARAMA: artifacts/yaratik-dovus/tarama-harita.md

# O4: Oyuncu modeli yön ve kılıç hataları (kullanıcı oynadı)
1. **Karakter ters duruyor:** yeni samuray modeli (godot/assets/oyuncu_samuray.glb, yüz +Y'den dışa aktarıldı) oyunda arkası dönük. Model kökünü 180° (Y ekseni) çevir — yaratık modelindeki yön kuralına bak; testte modelin ön yönü hareket yönüyle aynı olsun.
2. **WASD ile o yöne dönmüyor:** oyuncu görseli hareket yönüne dönmeli (yaratıkta olduğu gibi yumuşak dönüş, ~10 rad/sn); duruyorken son yönü korusun; saldırıda bakış/hedef yönü kuralı ne ise (fare/nişan varsa) onu bozma. Ağ: istemciler de aynı yönü görsün (mevcut senkron yön alanı varsa onu kullan).
3. **Kılıç karaktere göre ters:** `mixamorig_RightHand`'e bağlanan kılıcın yerel dönüşü yanlış (namlu ters/ele dik değil). Kabza avuçta, namlu el kemiğinin ileri ekseni boyunca, saldırı animasyonunda vuruş yönünde olacak şekilde BoneAttachment altındaki kılıç düğümüne sabit ofset dönüş/konum ver.
Testler: hareket yönü (+X, -Z vb.) verildiğinde model ön vektörü ~o yöne döner; model başlangıçta kameraya/ileriye doğru bakar; kılıç namlu ekseni el ileri ekseniyle ≤20°. Eski testleri gevşetme. Kısa rapor.

# Ek: H0 inceleme düzeltmesi
Harita altyapısı incelemesi RED: artifacts/harita/inceleme-cevap-1.txt — oku; CİDDİ bulguları düzelt, ORTA ucuzsa düzelt değilse DURUM.md H0.1 açık işi; yanlış alarmsa dosya:satır + gerekçe.
