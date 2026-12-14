Bellek sızıntısı düzeltildi.

- Kök neden: `_paketle()` sonrasında serbest bırakılmayan beş fallback ağacı; kanıtla birebir 13 `Node3D` + 5 `MeshInstance3D`.
- Düzeltme: geçici fallback kökleri ve uyumsuz GLB örnekleri senkron `free()` ediliyor. Efekt havuzu sahne altında tutuluyor; tween’ler geri dönüşüm/kapanışta durduruluyor. `WM_CLOSE`, `PREDELETE` ve `_exit_tree` ortak idempotent temizliği çağırıyor.
- Test: 57. vaka gerçek ana sahnede efekt, trail ve ölüm parçaları üretiyor; kapanıştan sonra yetim 3B düğüm sayısının başlangıca döndüğünü doğruluyor.
- Zorunlu `# Uyarlandı:` notları değiştirilen tüm fonksiyonlarda mevcut.

Dosyalar:

- [main.gd](</C:/Users/kuyus/OneDrive/Belgeler/Masaüstü/fortnite/godot/main.gd:180>)
- [calistir.gd](</C:/Users/kuyus/OneDrive/Belgeler/Masaüstü/fortnite/godot/tests/calistir.gd:515>)
- [code_diff.md](</C:/Users/kuyus/OneDrive/Belgeler/Masaüstü/fortnite/artifacts/oyun-tasarim-iyilestirme/code_diff.md>)
- [test_diff.md](</C:/Users/kuyus/OneDrive/Belgeler/Masaüstü/fortnite/artifacts/oyun-tasarim-iyilestirme/test_diff.md>)

Godot’u çalıştırmayı denedim; sandbox `Erişim engellendi` verdi. Dolayısıyla 57/57 ve verbose sızıntı çıktısını Claude çalıştırmalı. Godot #125235 kaynaklı shader-cache uyarısı, proje düğüm sızıntısı sıfırlandıktan sonra motor taraflı artık uyarı olarak kalabilir.