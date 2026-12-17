WEB_TARAMA: artifacts/yaratik-dovus/tarama-harita.md

# O1: Oyuncu samurayı — Sketchfab CC0 modeli Mixamo'ya hazırla
Girdi: `blender/oyuncu/samurai_sketchfab.glb` (CC0, Sketchfab; ~63k üçgen, 25 doku, 97 MB, kendi 96 kemikli iskeleti: HIP_01, rope... kemikleri).
Yaz: `blender/oyuncu_hazirla.py` (Blender 5.3, `blender -b --python blender/oyuncu_hazirla.py -- <girdi.glb> <cikti.fbx> <cikti_onizleme.png>`):
1. GLB içe aktar; mevcut armature ve skin modifier'larını kaldır (mesh'i dinlenme pozunda bırak), boş/yardımcı nesneleri sil.
2. Tüm mesh'leri birleştir; Decimate ile ~15 000 üçgene indir (silüeti koru).
3. Dokuları en çok 1024 px'e küçült, paketle.
4. Boy 1,8 m, ayak tabanı z=0, yüz -Y'ye (Mixamo/oyuncu yönü ile uyumlu; mevcut `blender/mixamo_aktar.py` ve yaratık modelinin yön kuralına bak).
5. Mixamo için FBX dışa aktar (gömülü doku, iskeletsiz), 1 önizleme PNG render et (ön görünüm).
6. stdout'a: üçgen sayısı, boyut (m), dosya boyutu.
`ATIFLAR.md`'ye ekle: "Oyuncu samurayı modeli — Sketchfab, CC0" (yazar adı bilinmiyor: "yazar: TODO" bırak).
Kısa rapor. Betiği Claude koşturacak.
