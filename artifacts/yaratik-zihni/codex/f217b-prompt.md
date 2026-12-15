Proje: Çizgi Kılıç. F2.17 düzeltme turu.
WEB_TARAMA: artifacts/yaratik-zihni/tarama-f217.md

Claude test koşusu: PASS 233 / FAIL 1
`FAIL f28_vaka_12: F28_KUME_DAGILINCA_ESKI_UYE_BELIRMEZ: beklenen=[false, false, true, "Yaklaş"] gercek=[true, true, true, "Yaklaş"]`
Claude teşhisi: KOD doğru, SENARYO yanlış. Testte üye 1, 2.4 sn önce düşünmüş; kendi süresi (2.5) henüz dolmamış → görünmesi kurala uygun. Testin amacı "kendi süresi DOLMUŞ eski üye, kümeden ayrılınca yeniden belirmesin".
YAP (yalnız `godot/tests/calistir.gd`, bu vaka): t0'da üye 1 "yaklas"; +2.4 sn üye 2 "yaklas" (küme canlanır); +0.3 sn daha (üye 1'in kendi yaşı 2.7 > 2.5, kümenin yaşı 0.3); güncelle → küme hâlâ görünür (×2); sonra üye 1'i 10 m uzağa taşı ve güncelle → üye 1 GİZLİ ve kaydı silinmiş, üye 2 görünür "Yaklaş". Beklenti listesini koru; satıra `# F2.17: senaryo — üye 1'in kendi süresi dolmuş olmalı (Claude teşhisi)` yorumu.
Kurallar: silme yok, başka hiçbir şey değişmez, satır sonları aynı, `var x := <tipsiz>` yok, Godot çalıştırma, commit yok. Kısa rapor.
