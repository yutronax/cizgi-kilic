Proje: Çizgi Kılıç (Godot 4.8, GDScript).
WEB_TARAMA: artifacts/yaratik-karar/tarama-f221.md

F2.21 2. tur: web inceleme RED (artifacts/yaratik-karar/inceleme-e77a8b95f501.md). Hepsini düzelt:
1. [CİDDİ] Soğumada hayatta_kal kesin seçilemez (skor yarışından çıkar); geri çekilme koşulu sürüyorsa yaklas zorunlu seçilir.
2. Koşul kalkınca aktif geri çekilme durumu (başlangıç zamanı) temizlensin.
3. Soğuma bitişi = başlangıç + 4 + 6 sn (aşımın fark edildiği andan değil).
4. f221 testleri: süre testi başlangıçta hayatta_kal seçildiğini de doğrulasın; strateji testi BALANCED ağırlıklarının uygulandığını skorlarla doğrulasın; 1–3 için vaka ekle.
Mevcut testleri gevşetme. CRLF koru. Tipi çıkarılamayana `:=` yok. Godot çalıştırma, commit yapma. Rapor en çok 4 satır.
