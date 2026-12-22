WEB_TARAMA: artifacts/yaratik-dovus/tarama-harita.md
REFERANS: https://github.com/Jeh3no/Godot-Third-Person-Controller (MIT; hareket/kamera/AnimationTree)
REFERANS: https://github.com/gdquest-demos/godot-4-3d-third-person-controller (kod MIT, varlıklar CC-BY-NC-SA — yalnız kod fikri, varlık kopyalama YOK)

# O9: oyuncu kontrolcüsünü referansa göre sağlamlaştır + gerçek oyunda yürüme
1. Referansları repo DIŞINA klonla: `git clone --depth 1 <url> C:/Users/kuyus/referans/<ad>`. İlgili dosyaları (oyuncu, kamera, animasyon ağacı) oku; bizim godot/main.gd oyuncu hareket/kamera/animasyon zinciriyle karşılaştır. Kısa karşılaştırma notu: artifacts/oyuncu-model/o9-karsilastirma.md.
2. **Asıl hata:** gerçek oyunda (klavye girdisiyle) yürüme animasyonu oynamıyor; headless testler geçiyor çünkü girdiyi taklit etmiyor. Testte `Input.action_press("ileri")` vb. (projedeki gerçek aksiyon adları) ile 1 sn yürüt → "yuru" oynamalı ve kemik pozu değişmeli. Bu test şu an KALMALI; kök nedeni bul ve düzelt.
3. Referanstaki sağlam desenleri al (kendi kurallarımız korunur: kamera yalnız fareyle orbit, WASD kameraya göre, karakter hareket yönüne en kısa yoldan yumuşak döner, S'de kameraya döner): animasyon seçimini hız/konum farkı yerine girdi + hız durumundan yap; mümkünse AnimationTree (BlendSpace1D idle/yuru/kos + saldırı OneShot) — dönüşüm büyükse yalnız seçim mantığını referansa göre düzelt.
4. Koş: `godot --headless --path godot --import`, testler `godot --headless --path godot -s res://tests/calistir.gd` (0 FAIL), sonra `sh araclar/video_kontrol.sh artifacts/video-kontrol/o9 20 "Oyuncu yürürken bacakları hareket ediyor mu?"` (açık oyun varsa portu tutar; kapatma, raporla).
5. Web incelemesi: değişiklikleri `git add` et; `python -I araclar/web_inceleme.py calistir --gorev artifacts/oyuncu-model --site chatgpt --tam --istem artifacts/oyuncu-model/codex-o9-prompt.md`. RED ise CİDDİ'leri düzelt (en çok 2 tur). Commit ETME.
Rapor (yalnız): `KARSILASTIRMA: <dosya>`, `TEST: PASS n / FAIL m`, `VIDEO: <EVREN kararı>`, `INCELEME: ONAY|RED`, `KOK_NEDEN: <tek satır>`.
