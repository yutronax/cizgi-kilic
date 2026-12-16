WEB_TARAMA: artifacts/yaratik-dovus/tarama-harita.md

# F2.28 Kuşatma (DURUM.md panosundaki F2.28)
Sorun: yaratıklar oyuncunun hep aynı tarafında toplanıyor; oyuncu köşeye çekilip hepsini rahat öldürüyor.
İstenen (host yetkili yaratık zekâsı, godot/main.gd):
- Her yaratığa oyuncu etrafında ayrı yaklaşma açısı (slot); oyuncu çevresine eşit aralıkla yayılsınlar. Yaratık/oyuncu sayısı değişince yeniden dağıt; arena dışına düşen slotları atla, kalan açılara dağıt (köşede de mümkün açılardan sarsınlar).
- Karar puanına "arkadan yaklaşma" ödülü: oyuncunun bakış yönünün arkasındaki yarım dairedeki yaratığın yaklaşma/saldırı puanı artsın (görüş-dışı puanıyla toplanır, abartma).
- Düşünce yazısı: slota giderken "Kuşat", arkadan gelirken "Arkadan".
- Testler (godot/tests/calistir.gd, yeni f228 vakaları): 4 yaratık → 4 farklı açı (aralık ≥ 60°); köşede slotların hepsi arena içinde; arkadaki yaratığın puanı öndekinden yüksek. Eski testleri gevşetme.
Web modeli gerekirse: `python -I araclar/yz-kopru/sor.py <chatgpt|gemini|aistudio|deepseek> -m "<soru>"` (CEVAP=<dosya>).
Kısa rapor.
