ROLÜN: pipeline'ın `plan` adımı. artifacts/oyun-tasarim-iyilestirme/atdd.md'yi ve gerçek kodu (godot/main.gd, blender/varliklar.py, godot/project.godot) oku; artifacts/oyun-tasarim-iyilestirme/plan.md dosyasını yaz. Kod/test dosyası YAZMA, yalnız plan.md.

plan.md içeriği:
- Değişecek dosyalar ve her birinde hangi fonksiyonlar (yeni/değişen), hangi AC'yi karşıladığı.
- Yeni dosyalar (ör. godot/kamera.gd gibi saf, test edilebilir yardımcılar; godot/tests/ altında test betikleri).
- Test edilebilirlik tasarımı: proje GUT gibi bir çerçeve kullanmıyor. Saf mantığı (kenar mesafesi, kamera hedef/histerezis hesabı, efekt sınırı havuzu, fallback seçimi) sahneden bağımsız statik fonksiyonlara ayır ki `godot --headless --path godot -s res://tests/calistir.gd` ile çalışan, çıkış koduyla PASS/FAIL veren basit bir test koşucusu yazılabilsin. E2E: `--write-movie` + `--demo-kose` koşusu.
- Riskler ve sıra (önce saf yardımcılar, sonra main.gd entegrasyonu, sonra Blender).
Ortam: Godot 4.8, Blender 5.3, Windows, git deposu değil. Godot/Blender çalıştırma.
