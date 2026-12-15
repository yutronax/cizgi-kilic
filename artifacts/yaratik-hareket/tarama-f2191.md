WEB_TARAMA: aistudio
TARIH: 2026-12-15 18:56

AI Studio taraması (2026-12-15) — F2.19.1 eksik hareket testleri:
- ai/yaratik_ajan.gd:138-159 hareket_hesapla: mesafe_koru dalı öncelikli (144-151): mesafe < GUVENLI_MESAFE 6.0 iken minf(adim, 6.0 - mesafe) geri çekilir; >= 6.0 iken durur (karma planda da). takimi_ayir (152-156): _en_yakin_diger ile hedef ve en yakın diğer oyuncunun orta noktasına (y = konum.y) move_toward. yaklas/tuket_hamle/ritmi_boz (157-159): mesafe > DURMA_MESAFESI 1.2 ise minf(adim, mesafe - 1.2) yaklaş, değilse dur. Boş plan: konum değişmez.
- Görünmeyen oyuncu filtresi hareket_hesapla'da değil: main.gd:1626-1628 (visible ve id != hedef_id) → entegrasyon testi ya da küçük test edilebilir yardımcıya ayırma gerekir.
- Yardımcılar (tests/calistir.gd): _ai_nesne(AI_AJAN, v), _cagir(a, &"hareket_hesapla", [...], v), _esit_dogrula(v, _f219_yakin(s, beklenen), true). tuket_hamle yaklaşma testi var (~2359).
- Eksik vakalar: ritmi_boz yaklaş+dur; tuket_hamle 1.2 m'de dur; boş plan sabit; takimi_ayir 2+ diğer oyuncuda en yakını seç; büyük adımda 6.0 aşılmaz; karma planda (yaklas+mesafe_koru, takimi_ayir+mesafe_koru) >= 6 m'de durur; görünmeyen oyuncu orta noktayı etkilemez.
- Gerçek hata görülmedi; _en_yakin_diger gövdesi (XZ mi 3D mi) belirsiz — testte farklı y ile sına.
