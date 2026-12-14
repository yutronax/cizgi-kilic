Proje: Çizgi Kılıç (Godot 4.8, GDScript). Önce `DURUM.md` oku. Şartname: `artifacts/hile-konum/atdd.md` (AC-1..AC-8) — harfiyen uygula.

Yer: `godot/main.gd` — istemci konum RPC'si `func konum(p: Vector3, yon: float)` (~589, `@rpc("any_peer","unreliable")`). Sabitler: `YURUME_HIZ`, `KOSMA_HIZ`, `ATILMA_HIZ`, `ATILMA_SURE`, `ATILMA_BEKLEME` (satır 10-14). Atılma ve hareket ~716-720. Arena sınırını mevcut koddan bul (`grep -n "ARENA\|sinir\|yaricap" godot/main.gd`). Bayrak okuma: `--demo` / `--dalga-hizli`'nin okunduğu yer.

YAP:
1. Host tarafı denetim fonksiyonu (saf fonksiyon olarak test edilebilir: girdi son_konum, yeni_konum, dt, atilma_hazir → {kabul, izin, mesafe, neden}). `konum` RPC'si bunu kullansın.
2. `konum_duzelt` RPC'si (authority, reliable) — istemci kendi oyuncusunu düzeltilen konuma alsın.
3. Peer başına durum: son geçerli konum, son zaman (Time.get_ticks_msec), son atılma zamanı, red sayaçları (10 sn pencere).
4. Loglar AC-3/4/5'teki biçimde, hız sınırlı.
5. `--hile-isinla` bayrağı (yalnız `--demo` ile, yalnız istemci): 10. saniyede bir kez kendi konumunu 30 m öteye gönderir.

TESTLER (`godot/tests/calistir.gd`, yeni `_g1_testleri` + `vaka_sayilari["g1"]`): AC-1 normal koşu kabul; AC-1 sınırda kabul / aşımda red; AC-2 atılma hazırken kabul, beklemedeyken ikinci atılma red; AC-3 red sonrası son geçerli konum korunur; AC-4 5 red → şüphe bir kez; AC-5 NaN ve sınır dışı red; AC-6 gönderen peer dışındaki oyuncu taşınamaz; AC-7 host oyuncusu denetlenmez.

KESİN KURALLAR: Değiştirebileceğin: `godot/main.gd`, `godot/tests/calistir.gd`, `DURUM.md`. Silme yok; var olan test beklentilerini gevşetme; `godot/main.gd` ≥ 1863 satır; satır sonlarını değiştirme; `var x := <tipsiz değer>` KULLANMA (Godot parse hatası verir; açık tip yaz); yeni fonksiyona `# Uyarlandı: YOK — glue: <neden>`. Godot'yu ÇALIŞTIRMA. Commit YAPMA.
DURUM.md: G1 satırını "🟡 Codex yazdı, Claude doğrulayacak"; Günlük'e Codex satırı.
Kısa rapor: değişen dosya:fonksiyon, eklenen testler, varsayımlar (arena sınırı değeri vb.).
