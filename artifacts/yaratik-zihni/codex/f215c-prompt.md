Proje: Çizgi Kılıç. F2.15 testleri Claude tarafından koşuldu: PASS 209 / FAIL 2.
```
FAIL f212_vaka_0: F212_BALANCED_YAKLAS_SEPARATE_FARKLI_HEDEF_DUSUNCE: beklenen=["yaklas", "yaklas", "takimi_ayir", "takimi_ayir"] gercek=["takimi_ayir", "takimi_ayir", "takimi_ayir", "takimi_ayir"]
FAIL f215_vaka_5: F215_SEPARATE_YAKINDA_SECILIR_UZAKTA_SECILMEZ: beklenen=["takimi_ayir", true] gercek=["takimi_ayir", false]
```
1) f215_vaka_5 GERÇEK HATA: SEPARATE altında oyuncular UZAKKEN de takimi_ayir seçiliyor (taban 0.25 × 2.0 = 0.50, diğer hedeflerin koşulsuz tabanları × 0.6 bunu geçemiyor). Düzelt (`godot/ai/utility_hedef_secici.gd`): koşulu sağlanmayan hedefin tabanı, stratejinin 2.0 ağırlığıyla bile koşulsuz yaklas/diğer varsayılandan (× 0.6) yüksek OLMAMALI. Öneri: koşulsuz tabanları takimi_ayir 0.10, ritmi_boz 0.15, hayatta_kal 0.15, tuket düşük 0.15; koşulsuz yaklas 0.45 kalsın (varsayılan davranış yaklaşmak). Testi DEĞİŞTİRME; kod düzelsin.
2) f212_vaka_0: F2.15 kuralıyla (BALANCED altında en güçlü koşul kazanır) oyuncular yakın senaryoda BALANCED→takimi_ayir doğru davranış. Testin AMACI "BALANCED ile SEPARATE farklı hedef" ise: senaryoyu oyuncular UZAK (>5 m) olacak şekilde değiştir, beklentiyi koru ya da senaryo değişmeden beklentiyi yeni kurala göre güncelle; hangisini yaptığını rapora yaz ve satırın yanına `# F2.15: ...` yorumu koy. Beklentiyi silme.
Diğer hiçbir şeyi değiştirme. Silme yok; satır sonlarını değiştirme; `var x := <tipsiz>` kullanma (parse hatası verir); Godot çalıştırma; commit yapma. Kısa rapor.
