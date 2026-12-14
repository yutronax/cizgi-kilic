Sen kıdemli bir Godot 4 geliştiricisisin. Google aramasını kullanarak GitHub'da (veya Godot Asset Library / GDQuest / herkese açık eğitim reposu) aşağıdaki mekanikleri GERÇEKTEN uygulayan açık kaynak projeleri bul. Uydurma repo veya dosya adı YAZMA; bulamadığını "bulunamadı" diye yaz. Türkçe cevap ver.

Oyunumuz: Godot 4.8 GDScript, 2-4 kişilik ENet co-op arena (host otoriter). Fareyle çizilen çizgiyi kılıç takip ediyor. Sekizgen arena, yukarıdan takip eden Camera3D.

Aranacak mekanikler (öncelik sırasıyla):
1. Arena/oda sınırına yaklaşınca açısı ve yüksekliği yumuşakça değişen (kenarda tepeden bakan) 3D takip kamerası; oyuncuyu ekranda ortada tutan; histerezisli kamera bölgeleri (camera zones / camera regions). Godot'ta "camera zone", "PhantomCamera" (phantom-camera eklentisi) gibi örnekler.
2. Yerel hit-stop (yalnız görsel, Engine.time_scale kullanmadan) ve trauma tabanlı ekran sarsıntısı (Godot 4).
3. Düşman saldırı ön uyarısı (telegraph: windup → saldırı → recovery durum makinesi) ve vurulunca geri itme (knockback).
4. Atılma (dash) sırasında dokunulmazlık (i-frames).
5. Godot 4 high-level multiplayer'da host otoriter, @rpc("authority") ile görsel olay yayınlama ve olay tekrarını (event id dedup) önleme.

Her mekanik için en iyi 1-3 referans:
- Repo adı + tam GitHub linki + lisans (MIT/CC0/Apache vb.)
- İlgili dosyanın yolu (biliyorsan) ve fonksiyon adları
- Mantığın adım adım özeti (hangi değerler, hangi formül, hangi düğümler) — bizim oyuna nasıl uyarlanacağıyla birlikte
- Godot sürümü (3.x ise 4.x'e uyarlama notu)

En sonda: "Codex için uygulama talimatı" başlığıyla, her mekanik için hangi referansın hangi kısmının alınacağını kısa maddelerle yaz.
