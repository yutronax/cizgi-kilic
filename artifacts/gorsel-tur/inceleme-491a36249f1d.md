WEB_INCELEME: chatgpt
AGAC: 491a36249f1d
TARIH: 2026-12-15 14:08

- [CİDDİ] godot/main.gd:58 — preload edilen shader dosyaları, include zinciri ve LICENSES.md diff'te yok (Claude notu: yanlış pozitif — dosyalar izlenmeyen yeni dosyalardı, inceleme betiği göndermiyordu; düzeltildi).
- [ORTA] main.gd:712 — --duz-gorsel eski oyuncu görünümünü geri getirmiyor (eski StandardMaterial3D ışıklı; _duz_malzeme unshaded).
- [ORTA] main.gd:77 — RENKLER koşulsuz değişti; --duz-gorsel'de de soluk palet.
- [ORTA] main.gd:476-503 — çok yüzeyli GLB'de yalnız ilk yüzey okunuyor; her yüzey için set_surface_override_material.
- [ORTA] main.gd:486-503 — vertex color yalnız teşhiste; malzemeye aktarılmıyor.
- [ORTA] calistir.gd:1690-1708 — zemin/direk testi yapay BoxMesh; gerçek arena.glb yolu sınanmıyor.
- [ORTA] calistir.gd:1725-1758 — düz görünüm testi eski albedo/shading/paleti doğrulamıyor.
KARAR: RED
