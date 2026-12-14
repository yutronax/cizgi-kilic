Proje: Çizgi Kılıç (Godot 4.8, GDScript). Önce `DURUM.md` oku. Şartname: `artifacts/yaratik-zihni/atdd.md` (algı, AI_TARGET_UNAVAILABLE, AI_INVALID_PERCEPTION, AI_NO_PLAN ayrımı; "sessiz başarı veya sessiz donma yasaktır").

GÖREV F2.13: Gerçek koşuda kararların ~%54'ünde hedef boş (`secilen=`) ve tüm skorlar 0.

Kanıt: `artifacts/yaratik-zihni/kanit/f212_host.log` (UTILITY satırları) ve `artifacts/yaratik-zihni/kanit/f213_karar_dagilimi.txt` (yaratık başına tablo). Koşu: `--host --demo --dalga-hizli`, TEK oyuncu (host).
Desen:
- Dalga 1 yaratıkları (did 0-5): HER kararda `secilen=yaklas`.
- Dalga 2 (did 6-13): 7 ve 8 HEP boş, diğerleri yaklas.
- Dalga 3 (did 14-23): neredeyse HEPSİ HEP boş. Dalga 4 (did 24): boş.
- Boş kalan yaratıklar daha uzun yaşıyor (17-20 karar) → oyuncuya hiç yaklaşmıyorlar.
- Logda hiç `AI_TARGET_UNAVAILABLE`, `AI_NO_PLAN`, `AI_INVALID_PERCEPTION` satırı YOK → boşluk SESSİZ (ATDD ihlali).

## 1. Teşhis (kodu oku; Godot ÇALIŞTIRMA)
Dosyalar: `godot/main.gd` (`_dalga_basladi`, yaratık spawn, `_yaratik_zihni_adim`, ajan oluşturma/kayıt), `godot/ai/algilama.gd`, `godot/ai/inanc.gd`, `godot/ai/yaratik_ajan.gd`, `godot/ai/utility_hedef_secici.gd`.
Cevapla:
a) Sonraki dalgalarda doğan yaratıkların ajanı/inanç kaydı ilk dalgadakilerle aynı şekilde mi kuruluyor (ör. ajan yalnız oyun başında bir kez mi oluşturuluyor, id eşlemesi kayıyor mu)?
b) Spawn konumu algı menzili/görüş konisi dışında mı? Dalga büyüdükçe spawn yarıçapı büyüyor mu?
c) Algı boşsa skorlar neden tamamen 0 ve hedef boş? ATDD'ye göre beklenen: `AI_TARGET_UNAVAILABLE` + güvenli gözlem/arama davranışı (ör. son bilinen konuma git ya da arena merkezine doğru dolaş), sessiz donma değil.
d) Hedef boşken yaratık hareket ediyor mu, yoksa yerinde mi kalıyor?

## 2. Düzeltme
- Kök neden hatasını düzelt (a/b neyse).
- Hedef gerçekten yoksa: ATDD'deki kodla logla (`AI_TARGET_UNAVAILABLE did=<id>`, yaratık başına en çok saniyede 1) ve güvenli arama davranışı uygula (mevcut bir hedef/plan varsa onu kullan; yoksa en küçük ekleme). UTILITY logunda bu durumda `secilen=` yerine `secilen=YOK neden=<kod>` yaz.
- Düşünce kodu bu durumda da boş kalmasın (ATDD düşünce şablonlarından uygun olanı; uydurma kod yok).

## 3. Testler (`godot/tests/calistir.gd`)
- Dalga 1 ve dalga 3'te doğan bir yaratık, aynı konumdaki oyuncu için aynı şekilde hedef seçer (sonraki dalga yaratığı boş kalmaz).
- Algıda oyuncu yokken: `AI_TARGET_UNAVAILABLE` sonucu, boş olmayan düşünce kodu ve hareket eden bir plan.
- Spawn konumundan oyuncu algılanabilir (ya da algı yoksa arama davranışı devreye girer).
`vaka_sayilari` güncelle.

## KESİN KURALLAR
- Değiştirebileceğin dosyalar: `godot/main.gd`, `godot/ai/*.gd`, `godot/tests/calistir.gd`, `DURUM.md`.
- HİÇBİR fonksiyonu/testi SİLME; var olan test beklentilerini gevşetme. `godot/main.gd` ≥ 1773 satır.
- Satır sonlarını değiştirme. Yeni fonksiyona `# Uyarlandı: YOK — glue: <neden>`.
- Godot'yu ÇALIŞTIRMA. Commit YAPMA.
- `DURUM.md`: F2.13 satırı "🟡 Codex yazdı, Claude doğrulayacak" + kök neden (1 cümle); Günlük'e "Codex" satırı.

Rapor: a–d cevapları (kısa), kök neden, değişen dosya:fonksiyon, eklenen testler.
