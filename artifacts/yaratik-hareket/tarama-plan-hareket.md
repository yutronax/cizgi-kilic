WEB_TARAMA: chatgpt
TARIH: 2026-12-15 15:52

ChatGPT web (2026-12-15) yaratık plan→hareket önerisi:
- Kök neden (Claude ölçtü): yaratik_ajan.gd hareket_hesapla() yalnız plan "yaklas" içeriyorsa hareket ediyor; "hayatta_kal" planı ["mesafe_koru"] → yaratık donuyor; "takimi_ayir" harekete yansımıyor. Canlı log: 14 hayatta_kal kararı, hiçbiri geri çekilme üretmedi.
- yaratik_ajan.gd: `const GUVENLI_MESAFE := 6.0`; hareket_hesapla(konum, hedef, hiz, dt, plan, diger_oyuncular: Array = [], arena_yaricap: float = INF) — öncelik: mesafe_koru (hedef < 6 m ise hedeften uzağa, maks adım hiz*dt, mesafe 0 ise merkezden dışa deterministik yön) > takimi_ayir (diğer oyuncu varsa hedef ile ona en yakın oyuncunun orta noktasına move_toward; yoksa DURMA_MESAFESI'ne kadar yaklaş) > yaklas/tuket_hamle/ritmi_boz (DURMA_MESAFESI'ne kadar yaklaş, mevcut davranış). gozle/boş plan: hareket yok. Sonunda XZ'de arena yarıçapına kırp. Y korunur. Ek parametreler opsiyonel → eski 5 parametreli çağrılar/testler değişmez.
- main.gd ~1574 çağrı: diğer oyuncu konumları YALNIZ algılanan (visible) oyunculardan (algılananlar listesi), hedef hariç; arena yarıçapı main.gd'deki gerçek sabitten.
- Testler: yaklas 5 parametreli çağrı aynı; mesafe_koru hedef 3 m → uzaklaşır; 7 m → yerinde; aynı konum → deterministik uzaklaşma; takimi_ayir iki oyuncu → orta noktaya; tek oyuncu → yaklaşır; gozle → hareketsiz; arena sınırı aşılmaz; büyük dt hedefi aşmaz; Y korunur.
- Riskler: algı sızıntısı (görünmeyen oyuncu kullanılmamalı); arena kenarında geri çekilme sıkışabilir (yan adım bu sürümde yok); arena merkezi (0,0) varsayımı.
