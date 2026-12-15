Proje: Çizgi Kılıç (Godot 4.8, GDScript).
WEB_TARAMA: artifacts/yaratik-karar/tarama-f221.md

F2.21 3. tur (son inceleme hakkı). Düzelt:
1. [CİDDİ] ai/utility_hedef_secici.gd ~38: hayatta_kal_izinli false (soğuma) iken hayatta_kal puanı koşulsuz -INF olsun (koşul kalkmış olsa da). Vaka ekle: soğumada koşul yokken de hayatta_kal seçilmez.
2. [ORTA] tests/calistir.gd ~2605 yüksek rakip skor testi: başlangıçta hayatta_kal seçildiğini ve rakip skorun yaklas skorundan yüksek olduğunu da doğrula.
Gevşetme yok. CRLF koru. `:=` tipi çıkarılamayana yok. Godot çalıştırma, commit yapma. Rapor en çok 3 satır.
