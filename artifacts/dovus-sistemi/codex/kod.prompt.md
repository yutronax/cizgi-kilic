ROLÜN: code-copilot (GREEN), referans-kod kuralı ZORUNLU. Proje kökü bu klasör.
OKU: artifacts/dovus-sistemi/atdd.md, plan.md, test_diff.md, godot/tests/calistir.gd (yeni dövüş testleri şu an FAIL), godot/main.gd.
REFERANS (yalnız oku, MIT): artifacts/samuray-yaratik/referans/repolar/Third-Person-Controller---Godot-Souls-like/scripts/PlayerTemplate.gd (attack1, attack2, bigattack, roll, _physics_process) ve EVREN özeti artifacts/samuray-yaratik/referans/Third-Person-Controller---Godot-Souls-like-ozet.md.
Claude'un headless test sonucu (RED): PASS 53 / FAIL 55, script hatası yok.
YAP: plan.md'ye göre godot/dovus.gd yaz, main.gd'yi güncelle; dojo/hareket_kaydi.gd/dojo_kutusu.gd/X kombo/1-2-3/canlı çizim kodunu ve preload'larını SİL (dosyaları da sil). Tüm testler PASS olsun. Testleri değiştirme (yalnız açık API yazım hatası → test_diff.md'ye not).
ZORUNLU NOT: yazdığın/değiştirdiğin HER fonksiyonun hemen üstüne:
# Uyarlandı: <repo-klasör-adı>/<repo içindeki dosya yolu> (MIT) — <neyi aldın>
yoksa: # Uyarlandı: YOK — glue: <neden>
(yol artifacts/samuray-yaratik/referans/repolar/ veya artifacts/oyun-tasarim-iyilestirme/referans/repolar/ altında gerçekten olmalı)
Mevcut özellikleri bozma: kamera arkada 70° + kenar 85°, fare yatay yaw, WASD karaktere göre, görüş konisi, hit-stop/sarsıntı, efekt bütçesi, sızıntısız kapanış, host otoritesi, --host/--join/--demo/--demo-kose (--demo artık normal/hiper/blok'u otomatik denesin).
GDScript: Variant'tan := ile tip çıkarma yok. Godot'u çalıştıramazsan söyle; Claude koşacak. yedek/ dokunma.
BİTİNCE 4 satır: değişen/silinen dosyalar, referanslı/glue sayısı, kalan sorun.
