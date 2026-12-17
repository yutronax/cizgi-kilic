WEB_TARAMA: artifacts/yaratik-dovus/tarama-harita.md

# O2: Oyuncu samurayı GLB (iskelet + animasyonlar)
Girdiler: `blender/oyuncu/samurai_rig.fbx` (Mixamo iskeletli, dokulu), `blender/oyuncu/anim/*.fbx` (Mixamo, iskelet aynı):
Two Hand Sword Combo, One Hand Sword Combo, Fast Run, Running Backward, Walking (1), Air Squat Bent Arms, Death From The Front, Blocking.
Yap: Blender betiği `blender/oyuncu_birlestir.py` (mevcut `blender/mixamo_aktar.py` mantığına bak; iskeletler aynı olduğundan aktarım doğrudan olabilir, yine de dinlenme pozu farkı varsa aynı düzeltmeyi uygula):
- Animasyon adları: idle (Blocking'in ilk karesi yoksa Air Squat yerine — Mixamo 'Idle' yok; idle için Blocking'i kullan ve döngüle), yuru (Walking (1)), kos (Fast Run), geri (Running Backward), saldir1 (One Hand Sword Combo), saldir2 (Two Hand Sword Combo), blok (Blocking), olum (Death From The Front), comel (Air Squat Bent Arms).
- Kök (Hips) yatay kayması sıfır (yerinde), dikey korunur.
- Çıktı: `godot/assets/oyuncu_samuray.glb` (boy 1,8 m, yön oyuncu modeline uyumlu, dokular 1024 px).
- Her animasyonu oyun dışı kontrol için 1 kısa mp4: `artifacts/oyuncu-model/video/<ad>.mp4` (Blender render, ön-yan görünüm, ~2 sn).
Koştur: `"/c/Program Files/Blender Foundation/Blender 5.3/blender.exe" -b --python blender/oyuncu_birlestir.py -- ...`. Başarı: GLB'de 9 animasyon, videolarda karakter hareket ediyor. En çok 4 deneme. Commit yok. Rapor kısa Türkçe: GLB boyutu, animasyon listesi (ad, sn), video yolları.
