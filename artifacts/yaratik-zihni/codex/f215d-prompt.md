Proje: Çizgi Kılıç. Son durum PASS 210 / FAIL 1:
```
FAIL f212_vaka_0: F212_BALANCED_YAKLAS_SEPARATE_FARKLI_HEDEF_DUSUNCE: beklenen=["yaklas", "yaklas", "takimi_ayir", "takimi_ayir"] gercek=["yaklas", "yaklas", "yaklas", "yaklas"]
```
Neden: senaryoda oyuncular 8 m uzak; F2.15 kuralına göre SEPARATE koşulu (≤5 m) sağlanmadığı için yaklas DOĞRU. Kod doğru, senaryo testin amacına uymuyor.
Claude kararı: Bu vakanın amacı "farklı strateji → farklı hedef ve düşünce". Senaryoyu şöyle değiştir: iki oyuncu birbirine 4 m (≤5 m) VE hedef blok yapıyor (yaklas koşulu sağlanıyor). İlk yarı strateji BALANCED yerine BLIND_SPOT ağırlıklarıyla (blind_angle 2.0) → beklenen yaklas/yaklas; ikinci yarı SEPARATE → takimi_ayir/takimi_ayir. Beklenti listesi AYNEN kalsın: ["yaklas", "yaklas", "takimi_ayir", "takimi_ayir"]. Satırın yanına `# F2.15: senaryo yakın+blok, BALANCED yerine BLIND_SPOT (Claude kararı)` yorumu. Test adını değiştirme.
Yalnız `godot/tests/calistir.gd` içinde bu vaka. Başka hiçbir şeyi değiştirme; silme yok; satır sonları aynı; `var x := <tipsiz>` kullanma; Godot çalıştırma; commit yapma. Kısa rapor.
