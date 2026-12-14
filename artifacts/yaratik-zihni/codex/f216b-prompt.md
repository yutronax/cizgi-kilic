Proje: Çizgi Kılıç. İki küçük düzeltme; başka hiçbir şeye dokunma.

1) F2.16 KÖK NEDEN (Claude ölçtü): Ollama yalnız IPv4 `127.0.0.1:11434` dinliyor. Godot `localhost`'u önce IPv6 `::1` deniyor ve ~30 sn bekliyor. `OLLAMA_URL=http://127.0.0.1:11434/api/chat` ile istek 34 sn → 3.6 sn oldu.
   YAP: `godot/ai/evren_komutan.gd` içinde varsayılan Ollama adresini (sabit ve ısınma isteği dahil, `grep -n "localhost" godot/ai/evren_komutan.gd`) `http://127.0.0.1:11434/...` yap. `Connection: close` ve `use_threads` değişiklikleri kalabilir. Yanına yorum: `# F2.16: localhost önce IPv6 deneniyor (~30 sn); Ollama yalnız IPv4 dinliyor`. URL'yi bekleyen testler varsa beklentiyi 127.0.0.1'e güncelle (silme). Yeni test: varsayılan Ollama URL'si `127.0.0.1` içerir, `localhost` içermez.
2) KURAL İHLALİ: önceki turda `godot/ai/yaratik_ajan.gd` içindeki `_takim_arasi_acik()` fonksiyonu SİLİNDİ. Fonksiyonu son commit'teki hâliyle (`git show HEAD:godot/ai/yaratik_ajan.gd`) geri ekle. Artık kullanılmıyorsa üstüne `# Kullanılmıyor (F2.15'te _takim_mesafesi ile değişti); silme kuralı gereği korunuyor` yorumu koy.

Kurallar: silme yok; satır sonları aynı; `var x := <tipsiz>` kullanma; Godot çalıştırma; commit yapma. DURUM.md F2.16 satırına kök nedeni yaz. Kısa rapor.
