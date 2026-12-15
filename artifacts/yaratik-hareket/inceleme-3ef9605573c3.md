WEB_INCELEME: chatgpt
AGAC: 3ef9605573c3
TARIH: 2026-12-15 16:01

- [CİDDİ] godot/ai/yaratik_ajan.gd:145-155 — mesafe_koru yalnız mesafe<6 iken uygulanıyor; ["yaklas","mesafe_koru"] planında güvenli mesafeye varınca yaklaş dalına düşüp ileri-geri salınıyor — mesafe_koru varsa güvenli mesafede dur, diğer dallara geçme.
- [CİDDİ] godot/ai/yaratik_ajan.gd:149 — geri çekilme adımı GUVENLI_MESAFE ile sınırlı değil (5 m'den 3 m adımla 8 m) — minf(adim, GUVENLI_MESAFE - mesafe).
- [ORTA] godot/tests/calistir.gd:2177-2259 — tuket_hamle, ritmi_boz, boş plan, birden çok diğer oyuncudan en yakın seçimi, görünmeyen oyuncu filtresi, güvenli mesafe aşımı ve karma planda güvenli mesafe davranışı test edilmemiş.
KARAR: RED

ENGEL: VAR
