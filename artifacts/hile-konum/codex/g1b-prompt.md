Proje: Çizgi Kılıç. G1 testleri Claude tarafından koşuldu: PASS 220 / FAIL 1:
```
FAIL g1_vaka_1: G1_AC1_SINIRDA_KABUL: beklenen=true gercek=false
```
Sınırda (mesafe == izin) konum kabul edilmeli (ATDD AC-1: "uygunsa kabul", yani mesafe ≤ izin). Muhtemel neden: `<` yerine `<=` gerek, float hassasiyeti (küçük epsilon 1e-4 ekle), ya da testteki dt'nin 0.5 sn sınırına takılması / zaman kaynağının testte enjekte edilmemesi. Kök nedeni bul; KOD hatasıysa kodu düzelt, testi değiştirme. Test senaryosu ATDD ile çelişiyorsa (ör. dt > 0.5) senaryoyu düzelt, beklentiyi (true) koru ve `# G1:` yorumu koy.
Yalnız `godot/main.gd` ve `godot/tests/calistir.gd`. Silme yok; satır sonları aynı; `var x := <tipsiz>` kullanma; Godot çalıştırma; commit yapma. Kısa rapor: kök neden.
