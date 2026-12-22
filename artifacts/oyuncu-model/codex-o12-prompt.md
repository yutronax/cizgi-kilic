WEB_TARAMA: artifacts/yaratik-dovus/tarama-harita.md
REFERANS: https://github.com/gdquest-demos/godot-4-3d-third-person-controller (yalnız saldırı/bekleme kodu fikri; varlık kopyalama YOK)

# O12: tek el saldırı + saldırı barı (kullanıcı kararı)
1. **Tek el saldırı:** normal saldırı `saldir1` (Stable Sword Inward Slash, tek el) oynasın; `saldir2` kullanılmasın. Vuruş anını bu animasyondan ölç (kılıcın en hızlı anı) ve tek sabitte tut; 1,6× hız kuralı varsa yeniden değerlendir — animasyon doğal hızda akıcı görünmeli (gerekirse 1,2×).
2. **Saldırı barı:** can barının yanında/altında ayrı "saldırı barı" (mevcut stamina çubuğu bu olsun, adı/rengi ayrışsın). Her saldırı %10 harcar (önceki 25 yerine; kullanıcı kararı), saldırıdan sonra bir sonraki saldırı için 1,2 sn bekleme (bekleme sırasında bar dolmaz, barın üzerinde bekleme göstergesi — ör. soluk renk). Dolum hızı aynı (≈20/sn) kalabilir. Host yetkili, istemciye senkron.
3. Testler: saldırıda assigned_animation "saldir1"; saldırı %10 düşürür; 1,2 sn dolmadan ikinci saldırı başlamaz, sonra başlar; bar 0'a yakınken saldırı yok. Eski 25/saldir2 testlerini gerekçeli güncelle ("O12 kullanıcı kararı").
4. Koş: import, testler 0 FAIL, `sh araclar/video_kontrol.sh artifacts/video-kontrol/o12 20 "Oyuncu tek elle kılıç sallıyor mu? Ekranda can barının yanında ikinci bir saldırı barı var mı?"`.
5. Commit ETME, inceleme YAPMA (birikmiş değişiklikler toplu incelenecek).
Rapor yalnız: `TEST:`, `VIDEO:`, `VURUS_ANI:`.
