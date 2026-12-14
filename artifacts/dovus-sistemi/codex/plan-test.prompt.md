ROLÜN: pipeline `plan` + `test-copilot` (RED). Proje kökü bu klasör (Godot 4.8, GDScript 2, godot/).
OKU: artifacts/dovus-sistemi/atdd.md (tek gerçek kaynak; X kombo KALDIRILACAK — kullanıcı onayladı), godot/main.gd, godot/tests/calistir.gd (şu an 143 PASS), godot/hareket_kaydi.gd, godot/dojo_kutusu.gd.
REFERANS (yalnız oku, MIT): artifacts/samuray-yaratik/referans/repolar/Third-Person-Controller---Godot-Souls-like/ (saldırı, blok, stamina, dodge).
YAP:
1. artifacts/dovus-sistemi/plan.md: silinecekler (dojo, hareket_kaydi.gd, dojo_kutusu.gd, X kombo, 1/2/3, canlı çizim + ilgili testler), yeni dosyalar (öneri: godot/dovus.gd — saf static fonksiyonlar: stamina güncelle/harca, çift tık ayrımı, normal/hiper isabet yayı, blok açısı/kırılma, host istek doğrulama), main.gd değişiklikleri, her fonksiyon için souls-like reposundan hangi DOSYA/fonksiyondan uyarlanacağı (gerçek yolu bul), AC eşlemesi, riskler.
2. godot/tests/calistir.gd: dojo/hareket/X kombo testlerini SİL; atdd.md AC'lerini (özellikle Critical ve AC-S1..S6) DOĞRUDAN tetikleyen yeni testler ekle (henüz olmayan godot/dovus.gd ve main.gd API'lerini kullanan testler şimdi FAIL olmalı). Diğer mevcut testleri (kamera, efekt, varlık, sızıntı, fare yaw vb.) KORU.
3. artifacts/dovus-sistemi/test_diff.md: test→AC, silinen testler listesi, beklenen RED nedeni.
YASAK: uygulama kodu (dovus.gd vb.) yazma, main.gd'yi değiştirme, yedek/ klasörüne dokunma. Godot'u çalıştıramazsan söyle.
BİTİNCE 4 satır: eklenen/silinen test sayısı, yeni dosyalar, kullanılacak referans dosyaları.
