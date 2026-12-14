ROLÜN: Kıdemli Godot 4 (GDScript) ve Blender Python geliştiricisi. Bu depoda artifacts/oyun-tasarim-iyilestirme/atdd.md dosyasındaki kabul kriterlerini UYGULA. Önce atdd.md'yi, sonra godot/main.gd, blender/varliklar.py, godot/project.godot ve araştırma raporlarını (artifacts/oyun-tasarim-iyilestirme/gemini.md, manus.md) oku.

Ortam:
- Godot 4.8 (GDScript 2). Blender 5.3 (bpy). Windows.
- Proje git deposu değil; yedek yedek/oncesi-tasarim/ altında — ona dokunma.
- Modeller blender/varliklar.py ile üretiliyor ve godot/assets/*.glb'ye yazılıyor. Sen Blender'ı çalıştırma; betiği düzenle, ben çalıştıracağım. Godot'u da çalıştırma; doğrulamayı ben yapacağım.
- Mevcut çalışan özellikleri BOZMA: ENet host/katıl, --host/--join/--demo argümanları, çizgiyi takip eden kol IK'sı (_kol_ik), eklem sınırları, koşma/atılma, görüş konisi, X kombo, host otoritesi ve menzil doğrulaması. Blender'daki düğüm adları (Omuz_R/L, Dirsek_R/L, El_R/L, Kalca_R/L, Govde, UstKol, OmuzTop) ve kol uzunlukları (UST_KOL 0.4, ön kol 0.35, katana 1.41) korunmalı; yeni parça eklenebilir.

Uygulama kuralları:
- Kapsam: atdd.md'deki AC'ler (kenar/köşe tepe kamera + histerezis + direk saydamlaştırma, hit-stop/sarsıntı/parıltı, kılıç izi, palet/ışık/gökyüzü/sis, ikiye bölünen ölüm, model/arena detayları, X kombo görseli, HUD, efekt sınırları, özellik bayrakları, asset fallback ve log satırları, --demo-kose test argümanı). Ses, yeni düşman türü, dalga sistemi YOK.
- Görsel olay RPC'leri yalnız "authority" çağrılabilir olsun; kesim girdisinin menzil doğrulaması kalsın.
- Hit-stop ve kamera yalnız yerel sunumu etkilesin; host simülasyonunu (_sunucu_adim) durdurmasın.
- Özellik bayrakları main.gd başında const/var olarak dursun.
- Log satırları atdd.md'deki metinlerle birebir aynı olsun (print/push_warning).
- Kod okunur kalsın; gerekiyorsa godot/ altında yeni .gd dosyaları oluşturabilirsin (main.tscn'i değiştirmeden main.gd'den preload et).
- GDScript tip çıkarımı (:=) Variant'tan yapılamaz; Dictionary alanlarından okurken açık tip kullan.

Bitince: değiştirdiğin/eklediğin dosyaları ve hangi AC'yi nerede karşıladığını kısa bir liste olarak yaz; uygulayamadığın AC varsa nedenini belirt.
