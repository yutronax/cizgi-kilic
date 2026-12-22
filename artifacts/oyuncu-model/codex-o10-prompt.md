WEB_TARAMA: artifacts/yaratik-dovus/tarama-harita.md
REFERANS: https://github.com/Jeh3no/Godot-Third-Person-Controller (C:/Users/kuyus/referans altında klonlu; dönüş kodu)
ANALIZ: artifacts/oyuncu-model/o9-karsilastirma.md

# O10: aynı tuşa art arda basınca çok hızlı dönme (kullanıcı oynadı, O8c düzeltmesi yetmedi)
Gerçek oyunda W (ya da herhangi bir yön) bas-bırak-bas yapınca model çok hızlı döner/fırıl döner. O8c testi `_oyuncu_yonunu_guncelle`'yi doğrudan çağırdığı için yakalamıyor.
Yap:
1. Gerçek yolu taklit eden test yaz: `Input.action_press/release` ile aynı yön 6 kez (0,08 sn bas, 0,08 sn bırak), her karede `_process`/`_physics_process` gerçek akışıyla; her karede model yaw değişimini ölç. Beklenen: tek karede |Δyaw| ≤ OYUNCU_DONUS_HIZI*dt + 1e-3 ve toplam dönüş ≤ başlangıç farkı + 5°. Bu test şu an KALMALI.
2. Kök nedeni bul: adaylar — model yaw'ının başka bir yerde de yazılması (ağ senkronundan gelen yön ya da host yankısı yerel tahmini eziyor; 180° model ofseti her durum değişiminde yeniden uygulanıyor; animasyon kök dönüşü; hareket başlangıcında hız sıfırken atan2(0,0)); hepsini kontrol et, tek yazıcı kalsın (yerel oyuncu yaw'ını yalnız `_oyuncu_yonunu_guncelle` yazar, ağdan gelen yön yalnız uzak oyunculara uygulanır).
3. Testler 0 FAIL (`godot --headless --path godot -s res://tests/calistir.gd`), `sh araclar/video_kontrol.sh artifacts/video-kontrol/o10 20 "Oyuncu dönerken fırıl dönüyor mu?"`.
4. `git add` + `python -I araclar/web_inceleme.py calistir --gorev artifacts/oyuncu-model --site chatgpt --tam --istem artifacts/oyuncu-model/codex-o10-prompt.md`. Commit ETME.
Rapor yalnız: `KOK_NEDEN:`, `TEST:`, `VIDEO:`, `INCELEME:`.
