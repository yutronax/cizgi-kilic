Proje: Çizgi Kılıç. F2.6 ADIM 1c — yalnız teşhis logu (davranış değişmez).
WEB_TARAMA: artifacts/yaratik-zihni/tarama-f26.md

YAP (`godot/main.gd`): hem `HOST_DURUM_YAYIN` hem `ISTEMCI_DURUM` satırına `tum=[id:x,z;id:x,z;...]` ekle (x ve z 1 ondalık; host'ta konumlar paketi, istemcide dusmanlar düğümlerinin global_position'ı). Ayrıca istemci satırına `kamera=<aktif Camera3D global_position 1 ondalık>` ve `oyuncu=<kendi oyuncusunun global_position 1 ondalık>` ekle. Başka hiçbir şeyi değiştirme. Kurallar aynı (silme yok, satır sonları, `var x := <tipsiz>` yok, Godot çalıştırma yok, commit yok). Kısa rapor.
