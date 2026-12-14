Proje: Çizgi Kılıç (Godot 4.8). Önce `DURUM.md` oku.

KULLANICI KARARI (2026-12-15): Komutan ağırlıkları MODELDEN DEĞİL, strateji tablosundan gelir. Model yalnız stratejiyi (ve reason_tr) seçer.
Neden: canlı ölçümde (`godot/tests/komutan_cesitlilik.gd`) qwen3:4b ağırlıkları stratejiyle tutarsız verdi, bir cevapta hepsi 0 (tüm hedef skorlarını sıfırlar).

## YAP
1. `godot/ai/evren_komutan.gd` (veya ağırlığın uygulandığı `godot/main.gd` `_komutan_uygula`): sabit tablo
   ```
   STRATEJI_AGIRLIKLARI = {
     "BLIND_SPOT":   {"survive":0.6,"blind_angle":2.0,"exhaust":0.6,"break_rhythm":0.6,"separate":0.6},
     "EXHAUSTION":   {"survive":0.6,"blind_angle":0.6,"exhaust":2.0,"break_rhythm":0.6,"separate":0.6},
     "RHYTHM_BREAK": {"survive":0.6,"blind_angle":0.6,"exhaust":0.6,"break_rhythm":2.0,"separate":0.6},
     "SEPARATE":     {"survive":0.6,"blind_angle":0.6,"exhaust":0.6,"break_rhythm":0.6,"separate":2.0},
     "BALANCED":     {"survive":1.0,"blind_angle":1.0,"exhaust":1.0,"break_rhythm":1.0,"separate":1.0}
   }
   ```
   Geçerli strateji gelince uygulanan ağırlık = tablo[strategy]. Modelin `goal_weights` alanı YOK SAYILIR (şema doğrulaması yine yapılsın; geçersiz şema yine tümden reddedilir — AC-12/13 değişmez).
   Log: `EVREN_STRATEGY_APPLIED strategy=<X> wave=<n> agirlik_kaynagi=tablo` (mevcut log satırına alan ekle, satırı silme).
2. Fallback/BALANCED da aynı tablodan.
3. Ollama istek şeması ve istemde `goal_weights` hâlâ istenebilir (EVREN ile uyum), değiştirme. Sadece uygulama tablo olacak.
4. Gecikme teşhisi: Ollama isteğinde süre logu: `KOMUTAN_SAGLAYICI ad=ollama sonuc=ok sure=<sn>` (yoksa ekle). `godot/tests/komutan_cesitlilik.gd` çıktısına ayrıca `load_duration`/`total_duration` (Ollama cevabında varsa, ns→sn) yazdır.

## TESTLER (`godot/tests/calistir.gd`)
- Model `goal_weights` hepsi 0 gönderse bile SEPARATE → separate=2.0, diğerleri 0.6 uygulanır.
- Her strateji için uygulanan ağırlık tablo satırına birebir eşit.
- Aynı world-state'te SEPARATE ve BLIND_SPOT farklı hedef seçer (iki oyuncu yakın ve blok yüksek senaryoları).
- Mevcut F2.7/F2.12 testlerinde model ağırlığını bekleyen beklentiler varsa: beklentiyi silme; tabloya göre güncelle ve yanına `# Kullanıcı kararı 2026-12-15: ağırlıklar strateji tablosundan` yorumu koy.
`vaka_sayilari` güncelle.

## KURALLAR
Değiştirebileceğin: `godot/ai/evren_komutan.gd`, `godot/ai/utility_hedef_secici.gd`, `godot/main.gd`, `godot/tests/calistir.gd`, `godot/tests/komutan_cesitlilik.gd`, `DURUM.md`. Silme yok; `godot/main.gd` ≥ 1861 satır; satır sonlarını değiştirme; yeni fonksiyona `# Uyarlandı: YOK — glue: <neden>`. Godot'yu ÇALIŞTIRMA. Commit YAPMA.
DURUM.md: F2.14 satırına "ağırlıklar strateji tablosundan (kullanıcı kararı), Codex yazdı, Claude doğrulayacak"; Günlük'e Codex satırı.
Kısa rapor: değişen dosya:fonksiyon, güncellenen eski test beklentileri (adlarıyla), eklenen testler.
