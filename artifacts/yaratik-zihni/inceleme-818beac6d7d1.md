WEB_INCELEME: gemini
AGAC: 818beac6d7d1
TARIH: 2026-12-15 01:34

- [ORTA] godot/main.gd:1254 — dusunce_gosterimleri içinde süresi dolmuş veya ölmüş/silinmiş yaratıklara (not dusmanlar.has(did)) ait kayıtlar hiç erase edilmiyor; uzun oyunda bellek sızıntısı, kayıt sonsuza dek döngüde kalır. — Süresi dolan ya da artık dusmanlar'da olmayan (ve bekleyen_dusunce'de de olmayan) kayıtları temizle.
- [KÜÇÜK] godot/main.gd:1278 — Label3D solarken yalnız modulate.a değişiyorsa outline_modulate.a da düşmeli, yoksa siyah dış çizgi havada kalır. Diff kırpıldığı için dikey katman ve bekleyen_dusunce entegrasyonu doğrulanamadı. — outline_modulate.a'yı da aynı oranda güncelle.
KARAR: RED
