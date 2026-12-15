Proje: Çizgi Kılıç. F2.6 ADIM 1b — yalnız teşhis logu genişletme (davranış değişmez).
WEB_TARAMA: artifacts/yaratik-zihni/tarama-f26.md

Claude ölçümü: istemcide `ISTEMCI_DURUM ... ilk_dugum=0 ... konum0=(6.054199, 0.0, -5.165797)` her saniye AYNI kalıyor (yaratık hiç hareket etmiyor gibi), host ekranında ise yaratıklar oyunculara yaklaşıyor.
YAP (`godot/main.gd`): mevcut `HOST_DURUM_YAYIN` satırına `id0=<ids[0]> konum0=<konumlar[0]>` ekle; ayrıca host'ta aynı satırda `dugum0=<dusmanlar[ids[0]].global_position>` (varsa). Başka hiçbir şeyi değiştirme. Kurallar aynı (silme yok, satır sonları, `var x := <tipsiz>` yok, Godot çalıştırma yok, commit yok). Kısa rapor.
