WEB_TARAMA: artifacts/ses/tarama-ses.md
REFERANS: https://github.com/insideout-andrew/godot-audio-manager (MIT; oynatıcı yaşam döngüsü)

# S1c: Haiku incelemesi bulguları (satırları kodda doğrula)
1. İstemcide ikinci oyuncu ölümü sessiz: `oyuncu_olum` tek-seferlik kaydı yalnız host yolunda sıfırlanıyor (main.gd ~1475, ~2461-2473). Diriliş istemcide de kaydı sıfırlasın; var olan `olu` durum bayrağının ölü→canlı geçişini kullan, yeni istemci→host RPC açma. Durum paketi tekrarları sesi yeniden çalmasın.
2. Ölüm sesi konumu `oyuncular.values()[0]` (~2470): ölen oyuncunun/yerel uygun konumun kullanılmasını sağla; takım canı ortaksa her eş kendi oyuncusunun konumunda duysun.
3. `d.get("hirilti_kalan", randf_range(...))` (~1493, ~1496) her karede RNG tüketiyor: değer yoksa bir kez ata.
4. Ses rastgeleliği (`ses.gd` ve hırıltı aralığı) kendi `RandomNumberGenerator` nesnesini kullansın; global RNG'ye dokunmasın.
5. Ölü oyuncuda adım sesi kesin olarak çalmasın.
6. Regresyon testleri, main.gd yolu üzerinden: ölüm→diriliş→ikinci ölüm istemcide tam 2 ses; aynı durum paketi tekrarında 0 ek ses; ses çağrıları global RNG sırasını değiştirmez; yürürken adım var, ölüyken yok; hırıltı aynı anda en çok 3.
Testleri gevşetme. Başka değişiklikleri geri alma. DURUM.md/belgelere dokunma. Commit ETME. Tüm takımı sonuna kadar koş.
Rapor: `DUZELTME:`, `TEST:` (son satır aynen), `NOT:`.
