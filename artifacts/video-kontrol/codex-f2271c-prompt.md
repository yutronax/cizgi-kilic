WEB_TARAMA: artifacts/yaratik-dovus/tarama-harita.md

F2.27.1 3. tur — KÖK NEDEN TEŞHİSİ. Kullanıcı oyunda doğruladı: yaratıkların animasyonu HİÇ oynamıyor (kemikler hareket etmiyor, model sabit pozda kayıyor). Ama:
- godot/assets/yaratik_samuray.glb içinde idle/yuru/saldir/darbe/olum animasyonları var, Blender'da 53 Mixamo kemiğine (mixamorig:Hips, mixamorig:LeftUpLeg ...) anahtar kare içeriyor (yeni yuru = kullanıcının Walking.fbx'i, yerinde).
- Mevcut test "current_animation == yuru ve zaman ilerliyor" geçiyor → AnimationPlayer çalışıyor ama kemiğe etki yok gibi.

Olası nedenler, sırayla kontrol et (headless betikle kanıtla): animasyon izlerinin yolu (track path) Skeleton3D ve kemik adlarıyla eşleşiyor mu (':' karakteri, "Armature/Skeleton3D:mixamorig_Hips" gibi dönüşüm); AnimationPlayer root_node doğru mu; oyunda Hips/kemik dönüşü her karede kod tarafından (F2.27.1 dik tutma kilidi, set_bone_pose_rotation, reset_bone_poses) eziliyor mu; .import ayarları animasyonu dışarıda bırakıyor mu; model sahnede yeniden örneklenip başka bir AnimationPlayer mı oynatılıyor; AnimationTree var mı.

Kanıt testi ekle: yaratık yürürken 0.5 sn ilerlet, mixamorig:LeftUpLeg (veya eşleşen ad) kemiğinin global pozu belirgin değişmeli; idle'da da küçük değişim. Bu test şu anki kodda KALMALI, düzeltmeden sonra GEÇMELİ.
Düzelt. Dik tutma gerekiyorsa yalnız kök düğümün pitch/roll'unu kilitle, kemik pozlarını ezme.
Doğrula: `godot --headless --path godot -s res://tests/calistir.gd` FAIL 0 (sandbox engellerse belirt).
Rapor en çok 5 satır, ilk satır kök neden.
