RED test aşaması tamamlandı.

- Headless koşucu: [calistir.gd](C:\Users\kuyus\OneDrive\Belgeler\Masaüstü\fortnite\godot\tests\calistir.gd)
- AC eşlemesi ve RED raporu: [test_diff.md](C:\Users\kuyus\OneDrive\Belgeler\Masaüstü\fortnite\artifacts\oyun-tasarim-iyilestirme\test_diff.md)

Koşucu `SceneTree` tabanlı; her vakada `PASS/FAIL` basıyor ve uygun çıkış kodunu döndürüyor. Kamera, FX bütçesi, asset fallback, kesim doğrulaması, özellik bayrakları ve authority RPC sözleşmeleri kapsandı.

Talimat gereği Godot çalıştırılmadı. Uygulama koduna dokunulmadı. Sonraki aşama `code-copilot` ile GREEN implementasyonudur.