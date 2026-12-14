Proje: Çizgi Kılıç (Godot 4.8, GDScript). Önce `DURUM.md` oku. Şartname: `artifacts/yaratik-zihni/atdd.md` (AC-4, LLM şeması: strateji enum ve `goal_weights` anahtarları survive, blind_angle, exhaust, break_rhythm, separate).

GÖREV F2.12: Strateji uygulanıyor ama yaratık düşünceleri hep `yaklas`.

Kanıt (gerçek koşu logu `artifacts/yaratik-zihni/kanit/f211_host.log`):
- `EVREN_STRATEGY_APPLIED strategy=SEPARATE wave=1 uygulandi_dalga=3` görünüyor.
- Ama 4 dalga boyunca 36 `DUSUNCE ... kod=yaklas` satırının hepsi `yaklas`; başka düşünce kodu YOK.

## 1. Teşhis (kodu oku; Godot ÇALIŞTIRMA)
İlgili dosyalar: `godot/ai/utility_hedef_secici.gd` (`komutan_carp` ve skor hesabı), `godot/ai/yaratik_ajan.gd` (`karar_ver`, düşünce kodu), `godot/ai/goap_planlayici.gd`, `godot/main.gd` (`_komutan_uygula`, `_yaratik_zihni_adim`, `_dusunce_yayinla`).
Şu soruları cevapla ve rapora yaz:
a) Komutan `goal_weights` anahtarları (survive, blind_angle, exhaust, break_rhythm, separate) utility seçicideki hedef adlarıyla birebir eşleşiyor mu? Eşleşmiyorsa ağırlıklar hiç etki etmiyor olabilir.
b) Gerçek oyunda `_komutan_uygula`'nın yazdığı ağırlıklar, her yaratığın `karar_ver` çağrısına gerçekten ulaşıyor mu (aynı değişken/sözlük mü)?
c) Hedef `yaklas` dışında bir şey seçilse bile düşünce kodu hedefi mi yansıtıyor, yoksa GOAP planının ilk eylemini mi (o da hep "yaklaş" olabilir)?
d) Hedef skorları gerçekçi dünya durumunda (oyuncu uzakta, stamina yüksek) diğer hedefleri hiç kazandıramıyor mu (ör. yaklas için sabit yüksek taban skor)?

## 2. Düzeltme
Teşhise göre en küçük doğru düzeltme. Ek olarak:
- Her karar anında (yaratık başına en çok saniyede 1 kez) debug log: `UTILITY did=<id> strateji=<enum> secilen=<hedef> skorlar=<hedef:skor,...>`. Bu satır yalnız host'ta.
- Düşünce kodu SEÇİLEN HEDEFİ yansıtsın (ATDD düşünce kodu listesine uygun bir eşleme; mevcut kodları kullan, yeni kod uydurma).

## 3. Testler (`godot/tests/calistir.gd`, mevcut f27/f210 vakalarının yanına)
- Aynı dünya durumu: BALANCED ağırlıklarla `yaklas`; SEPARATE ağırlıklarıyla (separate=2.0, diğerleri düşük) iki oyuncunun arası açıkken farklı hedef ve farklı düşünce kodu seçilir.
- `goal_weights` anahtar adı eşlemesi testi (her beş anahtar seçicide bir hedefe karşılık gelir).
- Aynı seed + aynı ağırlık → aynı hedef (AC-4) korunuyor.
Vaka sayısı sözlüğünü (`vaka_sayilari`) güncelle.

## KESİN KURALLAR
- Değiştirebileceğin dosyalar: `godot/ai/utility_hedef_secici.gd`, `godot/ai/yaratik_ajan.gd`, `godot/ai/goap_planlayici.gd`, `godot/main.gd`, `godot/tests/calistir.gd`, `DURUM.md`.
- HİÇBİR fonksiyonu/testi SİLME. `godot/main.gd` ≥ 1758 satır. Var olan kodu yeniden yazma; küçük değişiklik/ekleme.
- Satır sonlarını değiştirme. Yeni fonksiyona `# Uyarlandı: YOK — glue: <neden>`.
- Godot'yu ÇALIŞTIRMA. Commit YAPMA.
- `DURUM.md`: F2.12 satırını "🟡 Codex yazdı, Claude doğrulayacak" + kök neden (1 cümle); Günlük'e "Codex" satırı.

Rapor: teşhis cevapları (a–d, kısa), kök neden, değişen dosya:fonksiyon, eklenen testler.
