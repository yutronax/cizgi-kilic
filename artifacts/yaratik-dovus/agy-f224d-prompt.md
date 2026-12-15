Proje: Çizgi Kılıç (Godot 4.8, GDScript, host-otoriteli).
WEB_TARAMA: artifacts/yaratik-dovus/tarama-harita.md

F2.24 web inceleme RED. Hepsini düzelt:
1. [CİDDİ] main.gd ~1653: görüş bilgisi _en_yakin_oyuncu() ile hesaplanıyor. Algılanan HER oyuncu için (gorus_icinde, gorus_aci) hesapla ve algılananlar listesine ekle; karar_ver/hedef_sec SEÇİLEN hedefin değerini kullansın. Vaka: iki oyuncu, yakın olan yaratığı görüyor, seçilen hedef (uzak) sırtı dönük → karar gorus_icinde=false kullanır.
2. [CİDDİ] ai/yaratik_ajan.gd ~60: gorus_disi_aci derece (float) olarak aktarılsın; boolean gereken yerler ayrı alan (gorus_icinde) kullansın. Mevcut tüketicileri uyumla.
3. [CİDDİ] Log testi gerçek _utility_logla çıktısını yakalayıp `gorus=` ve `aci=` alanlarını doğrulasın.
4. [CİDDİ] Açı aktarım testi: host'un hesapladığı gerçek açı değerinin karar_ver girdisine ulaştığını sayısal olarak doğrula.
5. [KÜÇÜK] DURUM.md'de F2.24 günlük satırlarını tek satırda birleştir.
Gevşetme yok. Variant'a `:=` yok. CRLF koru. Godot çalıştırma. Rapor en çok 5 satır.
