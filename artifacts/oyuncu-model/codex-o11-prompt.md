WEB_TARAMA: artifacts/yaratik-dovus/tarama-harita.md
REFERANS: YOK - animasyon verisi sorunu, projeye özgü Blender aktarımı (blender/oyuncu_birlestir.py)

# O11: her tuş basışında ~0,5 sn'lik TAM TUR dönme (kullanıcı; O8c/O10 kod düzeltmeleri yetmedi)
Gözlem: her yön tuşuna basışta karakter yarım saniyede kendi etrafında tam tur atıyor. Kod yaw'ı artık tek yazıcılı ve testler geçiyor → büyük ihtimalle sorun ANİMASYON GEÇİŞİNDE: idle→yuru/kos geçişinde (blend 0,15 sn) Hips (ve/veya kök) kemiğinin dönüşü animasyonlar arasında farklı yarıküredeki quaternionlarla tutuluyor ya da bir animasyonun Hips'i ~180°/360° Y dönüşü içeriyor; blend uzun yoldan dönüyor.
Yap:
1. Teşhis: blend süresini geçici 0 yap → tur kayboluyor mu? Her animasyonun ilk ve son karesinde `mixamorig_Hips` global Y-dönüşünü (yaw) ölç (Godot'ta Skeleton3D.get_bone_global_pose ya da Blender'da) ve listele: artifacts/oyuncu-model/o11-hips.md.
2. Düzelt (kaynakta): `blender/oyuncu_birlestir.py` — her action'da Hips rotasyonunun yatay (yaw) bileşenini tüm animasyonlarda aynı referansa sabitle (kök yönü düz ileri; yalnız eğilme/sallanma kalsın) ve quaternion sürekliliğini sağla (ardışık kareler ve animasyonlar arası q·q_prev<0 ise işaret çevir). GLB'yi yeniden üret (`godot/assets/oyuncu_samuray.glb`), `godot --headless --path godot --import`.
3. Gerekirse Godot tarafı: geçişte blend uzun yoldan dönmesin.
4. Test: idle→yuru geçişi boyunca her karede Hips global yaw değişimi ≤ 10°; mevcut testler 0 FAIL. Blender ve Godot'u sen koş.
5. `sh araclar/video_kontrol.sh artifacts/video-kontrol/o11 20 "Oyuncu yürümeye başlarken kendi etrafında tam tur dönüyor mu?"`.
6. `git add` + `python -I araclar/web_inceleme.py calistir --gorev artifacts/oyuncu-model --site chatgpt --tam --istem artifacts/oyuncu-model/codex-o11-prompt.md`. Commit ETME.
Rapor yalnız: `KOK_NEDEN:`, `TEST:`, `VIDEO:`, `INCELEME:`.
