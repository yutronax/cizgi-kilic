ROLÜN: pipeline'ın `test-copilot` adımı (test-first, RED). artifacts/oyun-tasarim-iyilestirme/atdd.md ve plan.md'yi (sondaki "Açık Soruların Cevapları" dahil) oku.

Yapılacak:
- plan.md'deki test edilebilirlik tasarımına göre YALNIZ test dosyalarını yaz: godot/tests/ altında headless test koşucusu (res://tests/calistir.gd, SceneTree'den türeyen, her testi çalıştırıp "PASS <ad>"/"FAIL <ad>: <neden>" basan ve en sonda başarısızlık varsa quit(1), yoksa quit(0) yapan) ve AC'leri doğrudan tetikleyen testler (kenar mesafesi, kamera hedefi/histerezis/köşe, atılmada ani eşik geçişi, efekt havuzu sınırları, asset fallback/kısmi başarı, kamera hedefi yok → son geçerli, özellik bayrakları, görsel RPC'lerin authority-only olması).
- Testler henüz var olmayan implementasyon dosyalarını (plan.md'de adı geçen saf yardımcılar) preload/load eder; şu an RED olmaları beklenir. Uygulama kodu YAZMA.
- artifacts/oyun-tasarim-iyilestirme/test_diff.md yaz: hangi test hangi AC'yi kapsar, beklenen RED nedeni, çalıştırma komutu, test edilemeyen (yalnız e2e/görsel) AC'lerin listesi.
Ortam: Godot 4.8 GDScript 2, Windows. Godot'u çalıştırma.
