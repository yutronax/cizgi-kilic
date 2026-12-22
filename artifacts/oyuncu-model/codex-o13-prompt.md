WEB_TARAMA: artifacts/yaratik-dovus/tarama-harita.md
REFERANS: https://github.com/gdquest-demos/godot-4-3d-third-person-controller (saldırı animasyonu kısa/oturmuş; yalnız kod fikri)

# O13: saldırı animasyonu çok uzun ve oturmuyor (kullanıcı oynadı)
`saldir1` (Stable Sword Inward Slash) 2,23 sn × 1,2 hız ≈ 1,86 sn — çok uzun.
Yap:
1. Animasyonu yalnız asıl kesiş kısmına kırp: hazırlık + kesiş + kısa toparlanma; hedef toplam süre 0,6–0,8 sn (oyun içi). Kırpmayı Blender kaynağında (`blender/oyuncu_birlestir.py`, `saldir1` için başlangıç/bitiş karesi sabitleri) ya da Godot'ta ayrı kırpılmış animasyon (`saldir1_kisa`) olarak yap; kılıcın en hızlı anını ölç, vuruş anı (hasar) ona otursun.
2. Saldırı başında/sonunda idle/yürü ile geçiş yumuşak (0,08–0,1 sn blend), kök dönüşü O11 kuralına uygun (tam tur yok).
3. Saldırı barı kuralları aynı (%10, 1,2 sn bekleme).
4. Testler: saldırı animasyonu oyun içi süresi 0,6–0,8 sn; vuruş anı bu aralık içinde ve kılıcın hızlı anıyla eşleşen sabitte; eski O12 süre testlerini gerekçeli güncelle. Tüm takım 0 FAIL.
5. `sh araclar/video_kontrol.sh artifacts/video-kontrol/o13 20 "Oyuncunun kılıç saldırısı kısa ve akıcı mı?"` (port doluysa raporla).
Commit ETME, inceleme YAPMA. Rapor yalnız: `SURE:`, `VURUS_ANI:`, `TEST:`, `VIDEO:`.
