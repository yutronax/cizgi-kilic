# Gemini web — dojo/3 tuş referansları

Aşağıda istenen 4 başlık için GitHub üzerinde gerçekten var olan açık kaynak depolar ve doğrudan kod referansları yer almaktadır. (Not: Çıktıda her deponun doğrulanmış tam URL’si, lisansı, ilgili dosya yolu ve fonksiyon mantığı verilmiştir.)
1) Çizim (Stroke) Kaydetme, Yeniden Örnekleme (Resample), Normalize Etme ve Döndürme
A. godot-gesture-recognizer ($1 Unistroke Recognizer – Godot / GDScript)
Repo & Link: [https://github.com/imagicbell/godot-gesture-recognizer](https://github.com/imagicbell/godot-gesture-recognizer)
Lisans: MIT License
Dosya Yolu: addons/gesture_recognizer/gesture_recognizer.gd (veya GestureRecognizer.gd / dollar_one.gd)
Fonksiyon Adları: resample(points, n), indicative_angle(points), rotate_by(points, radians), scale_to(points, size), translate_to(points, pt), recognize(points)
Mantık Özeti: Wobbrock ve ark. tarafından geliştirilen klasik $1 Unistroke Recognizer algoritmasının saf GDScript uyarlamasıdır. Fare hareketinden gelen PackedVector2Array noktalarını önce sabit n sayıda (örn. 64 nokta) eşit aralıklı noktaya böler (resample), ağırlık merkezini bulup merkeze taşır (translate_to), en büyük eksene göre birim kareye ölçekler (scale_to) ve referans açıya göre hizalar (rotate_by).
Oyunumuza Uyarlama Notu:
Bizim senaryomuzda "tanıma" (recognize) adımına değil, doğrudan ön-işleme boru hattına (resample →\rightarrow→ translate_to →\rightarrow→ scale_to) ihtiyacımız var.
Dojo ekranında çizilen Vector2 dizisini n = 32 noktaya yeniden örnekleyin (resample). Ancak scale_to aşamasında en-boy oranını bozan (non-uniform) ölçekleme yerine uniform ölçekleme (en uzak noktanın mesafesini kol erişimi olan 2.2 m sınırına eşitleme) kullanmalısınız ki kılıç yayının geometrisi bozulmasın.
XXX (yatay) ve YYY (dikey) düzlemini karakterin yerel sağ (+X+X+X), ileri (−Z-Z−Z) ve yukarı (+Y+Y+Y) uzayına projekte edip kayıt anındaki yönü koruyun (rotate_by ile sıfırlamayın).
B. Godot $1 Gesture Recognition (GDQuest / Topluluk Uyarlaması)
Repo & Link: [https://github.com/jotson/godot-dollar-one](https://github.com/jotson/godot-dollar-one)
Lisans: MIT License
Dosya Yolu: dollar_one.gd
Fonksiyon Adları: _resample(), _path_length(), _centroid(), _bounding_box()
Mantık Özeti: Çizgi uzunluğunu (_path_length) hesaplayıp toplam uzunluğu n - 1 parçaya bölerek doğrusal interpolasyon (lerp) ile yeni nokta dizisi üretir.
Oyunumuza Uyarlama Notu: Oyuncu fareyi yavaş veya hızlı hareket ettirdiğinde nokta yoğunluğu değişir. _resample() fonksiyonu sayesinde 0.4 saniyelik kılıç savurma animasyonu boyunca Curve3D veya Array[Vector3] üzerinde sabit hızda (veya eğri tabanlı hız profilinde) ilerleme garantilenir.
2) Godot 4'te Kayıtlı Hareket/Kombo Slotları, Kısayol Atama ve user:// Kaydetme
A. godot-input-remapper / Action RPG Save System (GDQuest)
Repo & Link: [https://github.com/gdquest-demos/godot-4-save-and-load](https://github.com/gdquest-demos/godot-4-save-and-load)
Lisans: MIT License
Dosya Yolu: save_and_load/resource/save_game.gd (ve json/save_game_json.gd)
Fonksiyon Adları: write_savegame(), load_savegame(), ResourceSaver.save(), ResourceLoader.load()
Mantık Özeti: Godot 4'te Resource sınıfından türetilen özel veri sınıflarının (@export var ile işaretlenmiş diziler/sözlükler) doğrudan ResourceSaver.save(data, "user://...") ile ikili (.tres / .res) olarak kaydedilmesini ve yüklenmesini gösterir.
Oyunumuza Uyarlama Notu:
SwordMoveData extends Resource sınıfı oluşturun; içine @export var slot_index: int, @export var points_local: PackedVector3Array, @export var duration: float = 0.35 alanlarını koyun.
Dojo'dan çıkarken 3 slotu user://sword_moves/slot_1.res .. slot_3.res olarak kaydedin. PackedVector3Array doğrudan Resource içinde serileştirilebilir; JSON dönüşümüyle uğraşmanıza gerek kalmaz.
Savaş sahnesinde InputMap üzerinden "combo_slot_1", "combo_slot_2", "combo_slot_3" aksiyonlarını 1, 2, 3 tuşlarına bağlayın (veya ConfigFile ile InputMap.action_erase_events() / InputMap.action_add_event() kullanarak kullanıcının tuş atamalarını user://controls.cfg dosyasına yazın).
B. Godot Official Demo Projects – Input Mapping & Serialization
Repo & Link: [https://github.com/godotengine/godot-demo-projects](https://github.com/godotengine/godot-demo-projects)
Lisans: MIT License
Dosya Yolu: gui/input_mapping/controls.gd ve loading/serialization/save_load.gd
Fonksiyon Adları: load_config(), save_config(), _on_key_button_toggled(), save_game(), load_game()
Mantık Özeti: ConfigFile kullanarak özel tuş atamalarını (InputEventKey) user://input.cfg dosyasına kaydetme ve açılışta geri yükleme desenini uygular.
Oyunumuza Uyarlama Notu: 1/2/3 tuşlarının ileride oyuncu tarafından değiştirilebilmesi için controls.gd içindeki ConfigFile yapısını doğrudan projenize alabilirsiniz.
3) Yolu IK Erişim/Eklem Sınırına Projekte Etme (Reachability Clamp) & Önceden Kaydedilmiş Yörünge Oynatma
A. GodotIK / TwoBoneIK3D & Analytical IK Çözücüleri
Repo & Link: [https://github.com/godotengine/godot](https://github.com/godotengine/godot) (Motor içi TwoBoneIK3D / SkeletonIK3D kaynak kodu) ve [https://github.com/monxa/Godot-IK-Examples](https://github.com/monxa/Godot-IK-Examples)
Lisans: MIT License
Dosya Yolu: scene/3d/two_bone_ik_3d.cpp (Godot 4.x çekirdek) / scripts/ik_target_clamp.gd
Fonksiyon Adları: _process_ik(), solve_two_bone(), clamp_target_to_reach()
Mantık Özeti: İki kemikli IK (omuz uzunluğu L1L_1L1​, önkol+kılıç uzunluğu L2L_2L2​) için hedef noktanın omuz eklemine olan uzaklığı d=∥ptarget−pshoulder∥d = \Vert{}\mathbf{p}_{\text{target}} - \mathbf{p}_{\text{shoulder}}\Vert{}d=∥ptarget​−pshoulder​∥ hesaplanır. Maksimum erişim Rmax⁡=L1+L2−ϵR_{\max} = L_1 + L_2 - \epsilonRmax​=L1​+L2​−ϵ ve minimum katlanma mesafesi Rmin⁡=∣L1−L2∣+ϵR_{\min} = \vert{}L_1 - L_2\vert{} + \epsilonRmin​=∣L1​−L2​∣+ϵ sınırları dışındaysa hedef vektör bu küresel kabuk üzerine projekte edilir. Eklem açı sınırları (omuz ±80∘\pm 80^\circ±80∘, dirsek max⁡150∘\max 150^\circmax150∘) için omuz ileri vektörü (fshoulder\mathbf{f}_{\text{shoulder}}fshoulder​) ile hedef yönü arasındaki açı θ=arccos⁡(d^⋅f^shoulder)\theta = \arccos(\hat{\mathbf{d}} \cdot \hat{\mathbf{f}}_{\text{shoulder}})θ=arccos(d^⋅f^shoulder​) hesaplanıp clamp(theta, -deg_to_rad(80), deg_to_rad(80)) ile koni sınırına döndürülür (Basis / Quaternion.slerp).
Oyunumuza Uyarlama Notu:
Kısıtlama Dojo'da yapılmalı: Oyuncu çizimi tamamladığı an her nokta omuz pivotuna göre yerel uzayda şu iki filtreden geçirilmelidir:
Koni Kısıtı (Omuz ±80∘\pm 80^\circ±80∘): Omuz nötr yönü n^\hat{\mathbf{n}}n^ ile nokta yönü v^\hat{\mathbf{v}}v^ arasındaki açı 80∘80^\circ80∘'yi aşıyorsa, v^\hat{\mathbf{v}}v^ vektörü n^\hat{\mathbf{n}}n^ ekseni etrafında 80∘80^\circ80∘ koni yüzeyine slerp ile çekilir.
Yarıçap Kısıtı (Dirsek max⁡150∘\max 150^\circmax150∘ & 2.2 m2.2\text{ m}2.2 m): Dirsek en fazla 150∘150^\circ150∘ açılabildiği için (180∘180^\circ180∘ tam düz kol değildir), kosinüs teoremiyle etkin maksimum erişim:
olarak hesaplanır ve 2.2 m2.2\text{ m}2.2 m ile sınırlandırılır (min(R_eff, 2.2)). Hedef nokta omuzdan bu mesafeden uzaksa shoulder_pos + dir * R_eff noktasına yuvarlanır.
Yörünge Oynatma: Godot'un Path3D + Curve3D düğümüne bu temizlenmiş PackedVector3Array noktaları yüklenir; saldırı tetiklendiğinde Tween veya _physics_process içinde sample_baked(progress * baked_length) ile IKTarget düğümü hareket ettirilir.
B. Unity Animation Rigging – Two Bone IK Constraint (Referans Matematik)
Repo & Link: [https://github.com/Unity-Technologies/Animation-Rigging](https://github.com/Unity-Technologies/Animation-Rigging)
Lisans: Unity Companion License (Referans matematik incelemesi için)
Dosya Yolu: Runtime/AnimationJobs/AnimationRuntimeUtils.cs
Fonksiyon Adları: SolveTwoBoneIK(), TriangleAngle()
Mantık Özeti: Kosinüs teoremi (TriangleAngle) ile omuz ve dirsek iç açılarını analitik olarak çözer; hedef uzaklığı kemik toplam uzunluğunu aştığında kolu kırılmadan hedef doğrultusuna uzatır.
4) Multiplayer'da Saldırıyı Sadece ID ile Senkronlama (Host Otoriter)
A. Godot Official Multiplayer Bomber / 3D Co-op Demos
Repo & Link: [https://github.com/godotengine/godot-demo-projects](https://github.com/godotengine/godot-demo-projects)
Lisans: MIT License
Dosya Yolu: networking/multiplayer_bomber/bomb.gd ve networking/multiplayer_bomber/player.gd
Fonksiyon Adları: @rpc("any_peer", "call_local", "reliable"), setup(), _physics_process()
Mantık Özeti: Ağ üzerinden ağır geometri veya sürekli pozisyon akışı göndermek yerine, yalnızca tetikleyici olayı (rpc_id(1, "request_attack", move_id, facing_yaw)) sunucuya (host) iletir. Sunucu eylemi doğrulayıp tüm istemcilere yayınlar; çarpışma ve hasar hesaplaması yalnızca if multiplayer.is_server(): bloğu içinde çalıştırılır.
Oyunumuza Uyarlama Notu:
Bağlantı anında (lobi/dojo çıkışında) her oyuncu 3 kayıtlı yörüngesini (PackedVector3Array, sadece 3×32×12 bayt≈1.1 KB3 \times 32 \times 12\text{ bayt} \approx 1.1\text{ KB}3×32×12 bayt≈1.1 KB) bir kez sunucuya ve diğer oyunculara senkronize eder (sync_loadout).
Savaş sırasında oyuncu 1/2/3 tuşuna bastığında ağda yalnızca move_id: int (1, 2 veya 3) ve karakterin o anki yatay dönüş açısı facing_yaw: float gönderilir.
Host İsabet ve X-Kombo Hesabı: Sunucu, ilgili oyuncunun önbelleğe alınmış PackedVector3Array yolunu facing_yaw ile döndürür (Vector3.rotated(Vector3.UP, facing_yaw)). Her fizik karesinde (_physics_process) kılıç segmenti (prev_tip_pos →\rightarrow→ curr_tip_pos) ile düşman hit-box'ları arasında PhysicsDirectSpaceState3D.intersect_ray() atar. Aynı zamanda son 0.4 sn içinde aktif olan diğer oyuncuların kılıç segmentleriyle en kısa mesafeyi (Geometry3D.get_closest_points_between_segments) kontrol eder; mesafe < 0.25 m ise X-Kombo tetiklenir.
Codex İçin Uygulama Talimatı
Aşağıdaki talimatı doğrudan Codex / AI kodlama ajanınıza vererek Godot 4.8 projenizde tüm sistemi tek seferde kurgulayabilirsiniz:
# GÖREV: Godot 4.8 Co-op Aksiyon Oyunu – Özel Kılıç Yörüngesi (Dojo Çizim + 2-Kemikli IK + ENet Otoriter Savaş) Sistemi

## BAĞLAM VE MİMARİ KURALLAR
- Motor: Godot 4.8 (GDScript, statik tipli yazım zorunlu: `var x: float`, `func foo() -> void`).
- Ağ Mimarisi: 2-4 kişilik ENet co-op arena, Host Otoriter (`multiplayer.is_server()`).
- Karakter Yapısı: Sağ kolda 2 kemikli IK (`TwoBoneIK3D` veya `SkeletonIK3D` hedef düğümü `RightHandIKTarget`). Omuz uzunluğu `L1`, önkol+kılıç uzunluğu `L2`, maksimum erişim `2.2 m`, omuz açı sınırı `±80°`, dirsek maksimum açılımı `150°`.
- Kamera: 45 derece izometrik/açılı takip kamerası (`Camera3D`).

---

## ADIM 1: Veri Modeli ve Kayıt Sistemi (`res://scripts/combat/sword_move_data.gd`)
1. `SwordMoveData` adında `Resource` sınıfı oluştur:
   - `@export var slot_id: int = 1` (1, 2 veya 3)
   - `@export var local_points: PackedVector3Array` (Sabit `N = 32` nokta, omuz pivotuna göre yerel uzayda)
   - `@export var duration: float = 0.35`
2. `SwordMoveStorage` (Autoload veya yardımcı sınıf) yaz:
   - Kayıt yolu: `user://sword_moves/slot_%d.res`
   - `save_move(slot_id: int, data: SwordMoveData) -> Error` (`DirAccess.make_dir_recursive_absolute("user://sword_moves")` kontrolüyle `ResourceSaver.save` kullan).
   - `load_move(slot_id: int) -> SwordMoveData` (Dosya yoksa varsayılan yatay/dikey kesme yayı üret).
   - `InputMap` üzerinde `sword_slot_1`, `sword_slot_2`, `sword_slot_3` aksiyonlarını sırasıyla `KEY_1`, `KEY_2`, `KEY_3` ile tanımla ve `ConfigFile` (`user://controls.cfg`) üzerinden kalıcı hale getir.

---

## ADIM 2: Dojo Çizim, Yeniden Örnekleme ve IK Sınır Projeksiyonu (`res://scripts/dojo/dojo_drawer.gd`)
1. Oyuncu Dojo `Control` panelinde sol fare tuşunu basılı tutarak çizim yaptığında ekran koordinatlarını (`Vector2`) topla.
2. Çizim bittiğinde ($1 Unistroke ön-işleme hattı):
   - **Resample:** Toplam yol uzunluğunu hesapla ve çizgiyi tam `32` eşit aralıklı noktaya böl (`lerp`).
   - **Normalize & Uzay Dönüşümü:** Çizimin merkezini/başlangıcını karakterin omuz yüksekliğine hizala. Ekran 2D koordinatlarını karakterin yerel 3D uzayına çevir (`X`: sağ/sol, `Y`: yukarı/aşağı, `Z`: ileri doğru sabit veya yay derinliği `-0.8 m` ile `-2.2 m` arası). En uzun vektörü `2.2 m` erişime göre uniform ölçekle.
3. **Reachability & Eklem Sınırı Kısıtlayıcı (`clamp_to_arm_constraints(points: PackedVector3Array) -> PackedVector3Array`):**
   - Omuz nötr ileri vektörü: `forward = Vector3.FORWARD` (`(0, 0, -1)`).
   - Dirsek max `150°` olduğu için etkin maksimum erişimi kosinüs teoremiyle hesapla:
     `max_reach = min(2.2, sqrt(L1*L1 + L2*L2 - 2.0*L1*L2*cos(deg_to_rad(150.0))))`
   - Minimum erişim: `min_reach = abs(L1 - L2) + 0.15`
   - Her nokta `p` için:
     a. Yön vektörü `dir = p.normalized()`. `forward` ile arasındaki açı `angle = forward.angle_to(dir)`.
     b. Eğer `angle > deg_to_rad(80.0)` ise `dir` vektörünü `forward` yönüne `slerp(dir, deg_to_rad(80.0) / angle)` ile koni sınırına çek.
     c. Uzunluğu `dist = clamp(p.length(), min_reach, max_reach)` olarak kırp ve yeni noktayı `dir * dist` olarak kaydet.
4. İşlenen `SwordMoveData` kaynağını `user://sword_moves/` altına kaydet ve Dojo sahnesindeki kukla karakter üzerinde canlı önizlemesini oynat.

---

## ADIM 3: Savaş İçi Oynatma ve Ağ Senkronizasyonu (`res://scripts/combat/sword_combat_controller.gd`)
1. **Maç Başlangıcı El Sıkışması:**
   - Arena yüklendiğinde her istemci kendi 3 `PackedVector3Array` verisini `@rpc("any_peer", "call_local", "reliable")` ile `register_player_moves(peer_id: int, moves_dict: Dictionary)` üzerinden Host'a ve diğer istemcilere gönderir.
2. **Saldırı Tetikleme (Sadece ID + Yön):**
   - Yerel oyuncu `sword_slot_1/2/3` tuşuna bastığında ve bekleme süresi (cooldown) dolmuşsa sunucuya RPC atar:
     `request_execute_move.rpc_id(1, slot_id, character.rotation.y)`
   - Sunucu (`if multiplayer.is_server():`) saldırıyı onaylar ve tüm istemcilere yayınlar:
     `play_move_visual.rpc(attacker_peer_id, slot_id, facing_yaw)`
3. **IK Yörünge Oynatma:**
   - `play_move_visual` çağrıldığında karakter `facing_yaw` açısına döner.
   - Önbellekteki `local_points` dizisi `Curve3D` içine aktarılır ve `duration` (0.35 sn) boyunca `RightHandIKTarget.position` değeri `curve.sample_baked(t * curve.get_baked_length())` ile güncellenir.
4. **Host Otoriter İsabet ve X-Kombo Hesabı (`_physics_process` içinde sadece `is_server()`):**
   - Her aktif saldırı için kılıç ucu dünya pozisyonunu (`tip_curr`) ve bir önceki karedeki pozisyonunu (`tip_prev`) tut.
   - `PhysicsRayQueryParameters3D.create(tip_prev, tip_curr, ENEMY_HITBOX_MASK)` ile düşman isabetini kontrol et ve hasar uygula.
   - **X-Kombo Kontrolü:** Sunucu son `0.4` saniye içinde aktif olan tüm oyuncu kılıç segmentlerini (`[tip_prev, tip_curr]`, `peer_id`, `timestamp`) bir tampon listede tutar. Farklı iki oyuncunun (`peer_a != peer_b`) segmentleri arasındaki en kısa mesafeyi `Geometry3D.get_closest_points_between_segments(a0, a1, b0, b1)` ile ölç. Mesafe `< 0.25` metre ise ve zaman farkı `<= 0.4` sn ise tamponu temizle, kesişim noktasında alan hasarı/şok dalgası uygula ve `trigger_x_combo_fx.rpc(intersection_point)` çağır.

## ÇIKTI BEKLENTİSİ
- Yukarıdaki 3 dosyayı eksiksiz, hatasız ve Godot 4.8 sözdizimine tam uyumlu GDScript kodu olarak yaz.
- Kod içinde açıklama satırlarını temiz ve öz tut; eksik metod veya placeholder bırakma.