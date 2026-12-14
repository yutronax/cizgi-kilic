Proje: Çizgi Kılıç. F2.8 düzeltme turu. Kaynaklar: Claude'un test koşusu + Gemini web incelemesi (`artifacts/yaratik-zihni/inceleme-818beac6d7d1.md`, KARAR: RED).

DÜZELT:
1) [Gemini ORTA] `godot/main.gd` `_dusunce_gosterimleri_guncelle`: `dusunce_gosterimleri` kayıtları hiç silinmiyor → süresi (2.5 sn) dolan ya da yaratığı artık `dusmanlar`'da olmayan (ve `bekleyen_dusunce`'de de olmayan) kayıtları `erase` et. Ancak "aynı kod tekrar gelirse yeniden gösterme" kuralı bozulmasın: son kodu ayrı küçük bir sözlükte (`dusunce_son_kod`, did→kod) tut, ölen yaratıkta onu da sil. Test ekle: ölen yaratığın kaydı temizlenir; süresi dolan kayıt temizlenir ama aynı kod yeniden gelince tekrar tetiklenmez.
2) [Gemini KÜÇÜK] Solarken `outline_modulate.a` de `modulate.a` ile aynı oranda düşsün; görünür olunca 1.0'a dönsün. Mevcut solma testine outline alfası kontrolü ekle.
3) [Claude test koşusu] 2 test float32 hassasiyetinden düşüyor:
   `FAIL f28_vaka_0: F28_ETIKET_BOYUT_AYARLARI: beklenen=[32, 0.006, 6, 1.9] gercek=[32, 0.00600000005215, 6, 1.89999997615814]`
   `FAIL f28_vaka_7: F28_FARKLI_KOD_DIKEY_KATMAN: beklenen=[true, true, 0.35] gercek=[true, true, 0.35000002384186]`
   Kod doğru; testlerde float alanları `is_equal_approx` ile karşılaştır (beklenen değerleri koru, gevşetme yok).
Yalnız `godot/main.gd`, `godot/tests/calistir.gd`. Silme yok; `main.gd` ≥ 2054; satır sonları aynı; `var x := <tipsiz>` kullanma; Godot çalıştırma; commit yapma. Kısa rapor.
