# DURUM — ortak hafıza (TÜM ajanlar önce bunu okur)

> Bu dosya projedeki herkesin (Claude, Codex, Haiku, EVREN, Gemini, ChatGPT, Perplexity, Manus, DeepWiki) **tek doğruluk kaynağıdır.**
> Kural: İşe başlamadan OKU. İş bitince **"Görev panosu" ve "Günlük"** bölümlerini GÜNCELLE (kendi adınla), sonra commit + push.
> Ayrıntılı geçmiş: `HANDOFF.md`. Görev kayıtları: `artifacts/<görev>/` (atdd.md, plan.md).
> Repo: https://github.com/yutronax/cizgi-kilic (herkese açık; gizli anahtar/kişisel bilgi YAZMA).

## 1. Proje (tek paragraf)
**Çizgi Kılıç**: 1400'ler Japonyası, samuraylar lanetli yaratıklara karşı, 2–4 kişilik online co-op arena. Godot 4.8 (GDScript) + Blender 5.3 (`blender/varliklar.py` → `godot/assets/*.glb`). Dövüş: sol tık saldırı, çift sol tık hiper saldırı (stamina >%50 ise %20 yer), sağ tık blok, Shift koş, Space atıl. Kamera arkada 70° kuşbakışı. Yaratıklar "durumu anlayan, akıl yürüten" (GOAP + utility + LLM komutan).

## 2. Görev panosu
| # | Durum | Görev | Sahip | Not |
|---|---|---|---|---|
| 2026-12-15 | Claude | Akış düzeltmeleri (kullanıcı onayı): önce teşhis kuralı, işe göre yazıcı (Codex/Haiku), inceleme son-tur diff + ≤3 tur + yalnız CİDDİ engeller, ortak özet `araclar/agac_ozeti.py`, Codex kota algılama (exit 4) | Kanca ve kota algılama denendi; commit + push |
| 2026-12-15 | Claude | G2 doğrulandı: 247/0, kapı GEÇTİ, son kareler alındı; 6. web incelemesi RED (kalite önerileri) kullanıcı kararıyla G2.1 açık iş; pre-commit kancasına `KULLANICI_KARARI:` istisnası eklendi | commit + push |
| F1 | ✅ BİTTİ | Faz 1 dövüş sistemi | — | Kullanıcı onayladı. 120 test, gerçek 2 kişilik koşu 0 hata. |
| F2 | ✅ | Faz 2 yaratık zihni (`godot/ai/`) | Codex/Haiku | Canlıda zincir çalışıyor: yerel Qwen komutan → strateji tablosu → hedef seçimi → düşünce yazısı. 234 PASS / 0 FAIL. Alt işler F2.1–F2.18 |
| F2.1 | ✅ | Çelişen testler AC_S1↔AC_18, AC_S5↔AC_14: birebir eşitlik yerine zorunlu anahtar kontrolü | Haiku | AC_S5 çıktısında pending, resources_released, game_blocked eklendi |
| F2.2 | ✅ | Kararsız zamanlama testleri (0,149 vs 0,15): tolerans 1,5 ms (ms çözünürlük) | Haiku | 3 kez üst üste FAIL 0 |
| F2.3 | ✅ | Dalga sistemi: dalga N'de 4+2N yaratık, ölünce 5 sn ara, HUD "Dalga N" | Haiku | evren_komutan arka planda; geç cevap → KOMUTAN_GEC_CEVAP (ağırlık davranışa bağlanmadı) |
| F2.4 | ✅ | EVREN anahtarı: ortam değişkeni `EVREN_LLM_API_KEY` (eski EVREN_API_KEY kaldırıldı) | Haiku | Anahtar ASLA koda/loga; yoksa `KOMUTAN_DEVRE_DISI reason=anahtar_yok` |
| F2.5 | ✅ | Düşünce metni Label3D ile kafa üstünde; host'un kendi oyuncusu da algılanıyor | Haiku | Host + istemci karesinde "yaklas" yazısı görüldü; istemci HUD "Dalga 1" (durum paketiyle senkron) |
| F2.6 | ✅ HATA DEĞİL | İstemcide yaratık az görünmesi | Claude (+Gemini tarama, Codex teşhis logu) | Teşhis: istemci düğümleri ağaçta, görünür, modelli; tüm yaratık konumları host ile BİREBİR aynı (`kanit/f26_teshis_*.log`). Yaratıklar oyuncudan 7–11 m uzakta, kamera görüşü dışında; önceki kare farkı kayıt zamanlaması. Teşhis logları geri alındı |
| F2.18 | ✅ KARAR | Yaratıkların 7–11 m uzakta beklemesi | Kullanıcı | Kullanıcı kararı 2026-12-15: uzakta beklemesi DOĞRU (takimi_ayir / mesafe_koru tasarım gereği). Değişiklik yok |
| F2.7 | ✅ | Komutan stratejisi hedef seçimine bağlandı | Haiku | F2.11/F2.12/F2.14/F2.15 ile canlıda doğrulandı |
| F2.8 | ✅ | Düşünce yazıları küçük, süreli, kümeli, Türkçe | Codex | 231/0, kapı GEÇTİ. Gemini web 1. inceleme RED (bellek sızıntısı + kontur solmuyor) → düzeltildi, 2. inceleme ONAY. Kare `kanit/f28_host_120.png`: tek 'Yaklaş ×6' |
| F2.17 | ✅ | Düşünce etiketi kümelemesi: kararlı temsilci, ömür en yeni üyeye göre, üye tabanlı dikey katman | Codex | İlk tam zincir: Gemini web tarama → Codex (tarama kilidiyle) → testler 234/0 → ChatGPT web inceleme RED (test zayıf) → güçlendirildi → ONAY; kapı GEÇTİ |
| F2.9 | ✅ | Godot HTTP zaman aşımı (EVREN) | Haiku | Kök: result=TIMEOUT; düzeltildi. Yerel model F2.16 ile ~5 sn |
| F2.10 | ✅ | Yerel model Ollama qwen3:4b (ollama → evren → BALANCED) | Haiku | F2.11 sonrası canlıda strateji uygulandı |
| F2.11 | ✅ | Demo `--dalga-hizli`: dalga ≤20 sn, ara 2 sn | Codex | Claude doğruladı: 190/0, kapı GEÇTİ. Gerçek koşu: 4 dalga, `EVREN_STRATEGY_APPLIED strategy=SEPARATE` (ollama), log `kanit/f211_host.log` |
| F2.12 | ✅ | Strateji ağırlıkları hedef seçimini değiştiriyor | Codex | Kök neden: puan ölçeği (uzak oyuncuda yaklas 2,25, takimi_ayir separate=2 ile bile 0,4). Eşleme: blind_angle→yaklas, exhaust→tuket, break_rhythm→ritmi_boz, separate→takimi_ayir, survive→hayatta_kal. 193/0, kapı GEÇTİ. Canlı koşuda model BLIND_SPOT seçti → yaklas beklenen; `UTILITY` logu var |
| F2.13 | ✅ | Boş karar (hedefsiz donma) giderildi | Codex | Kök neden: 11,5 m spawn halkasının karşı tarafı kenardaki oyuncunun 14 m algı menzili dışında; hedefsiz ajan hareketsiz/sessizdi. Spawn algılanabilir, hedef yoksa AI_TARGET_UNAVAILABLE + plan ATDD'ye uygun (gozle, mesafe_koru) + search_position ile arama. Claude: 196/0, kapı GEÇTİ, canlı boş karar %54 → %0 (315/315) |
| F2.14 | ✅ | Gerçek dalga özeti + ağırlıklar strateji tablosundan (kullanıcı kararı 2026-12-15, ATDD AC-11 notu) | Codex | 202/0, kapı GEÇTİ. Canlı 2 oyuncu: SEPARATE tablodan uygulandı, hata 0. Model çeşitliliği 3/5 (modelin sınırı) |
| F2.15 | ✅ | Strateji hedef seçimini canlıda değiştiriyor | Codex | Kök neden: takimi_ayir uzakken yükseliyordu, yaklas koşulsuz yüksek tabandaydı. Taban skorlar ATDD koşullarına bağlandı. Canlı 2 oyuncu: BLIND_SPOT→yaklas 118/118, SEPARATE→takimi_ayir 168/168; düşünce 21 takimi_ayir + 11 yaklas (`kanit/f215_host_2oyuncu.log`) |
| F2.16 | ✅ | Godot→Ollama 34 sn → ~5 sn | Codex+Claude | Kök neden (Claude ölçtü): Ollama yalnız IPv4 127.0.0.1 dinliyor, Godot `localhost`'u önce IPv6 deneyip ~30 sn bekliyordu. Varsayılan URL 127.0.0.1 |
| G1 | ✅ | Host konum/hız denetimi (ATDD `artifacts/hile-konum/atdd.md`) | Codex | 221/0, kapı GEÇTİ. Canlı: normal 2 oyuncu HILE_KONUM 0; `--hile-isinla` 30 m → reddedildi (izin 3,8 m). Açık: demo oyuncuları az koşuyor → gerçek koşu+atılmada yanlış alarm insan testiyle doğrulanmalı; istemci düzeltmesi kareyle doğrulanmadı |
| G2 | ✅ | Görsel tur: soluk palet, kademeli cel gölge + mürekkep dış çizgi (`--duz-gorsel` eski görünüm) | Codex+Haiku | 247/0, kapı GEÇTİ. Kök neden düzeltmesi: Godot #85817 (GLB ArrayMesh örneğe özel kopya). Kanıt `artifacts/gorsel-tur/kanit/g2_son_cel.png` / `g2_son_duz.png`. ChatGPT 6. inceleme RED (yalnız kalite önerileri) → kullanıcı kararıyla G2.1 açık iş |
| G2.1 | ✅ | Shader kalite önerileri | Haiku | Cel: ATTENUATION yönsel olmayan ışıkta ayrıca. Çizgi: eğim telafili (4 karşılıklı çift, ters derinlik düzlem tahmini). 247/0; web inceleme 1. tur ONAY |
| G2.2 | ✅ | Dış çizgi ekran kenarı | Haiku | Bir uç ekran dışındaysa geçerli yönde 2 komşuyla tek taraflı eğim telafili algılama; 2. komşu da dışarıdaysa tek komşu + 2x eşik. 247/0, kapı GEÇTİ, web inceleme 1. tur ONAY (SORUN YOK); kare `kanit/g22_cel.png` (kenardaki direklerde çizgi var) |
| F2.19 | ✅ | Yaratık kararları harekete yansıyor | Haiku | Kök neden (Claude): hareket_hesapla yalnız plan "yaklas" içerirse hareket ettiriyordu → "Geri çekil" donuyordu (kullanıcı canlıda fark etti). Artık mesafe_koru 6 m geri çekilir/durur, takimi_ayir algılanan iki oyuncunun ortasına girer, arena sınırı. 264/0, kapı GEÇTİ; web inceleme 1. tur RED (salınım + 6 m aşımı, CİDDİ) → 2. tur ONAY |
| F2.20 | ✅ | Yaratıklar oyuncuya hasar veremiyor | Codex | Kök neden: hasar < 0.7 m ama yaratık 1.2 m'de duruyor; saldiri_planini_kuyrukla çağrılmıyordu. Menzil DURMA_MESAFESI + 0.15, host-only telegraf, menzil dışı iptal, darbe anında silme. 278/0; web inceleme 1. tur RED (planner açık yol testsiz) → 2. tur ONAY |
| F2.20.1 | ✅ | F2.20 test sertleştirme | Codex | Planner vakası darbe öncesi can + telegraf başlangıcını, istemci vakası kuyruklanmış saldırının hasarsızlığını doğruluyor. 278/0, web inceleme 1. tur ONAY |
| A2 | ✅ | Oyuncu konumları istemcilere gidiyor (co-op senkron) | Codex | durum() paketi tüm oyuncuların id/konum/yönünü taşıyor; yalnız istemci uygular, hedef saklanıp _process'te 15/sn yumuşatılır, kendi id atlanır. 272/0, kapı GEÇTİ, 2 oyuncu koşusu hata 0, EVREN kare: 2 oyuncu görünür. Web inceleme 1. tur RED (host uygulaması + kesikli yumuşatma) → 2. tur ONAY |
| A2.1 | ✅ | A2 test sertleştirme | Codex | Host otoritesi vakasına uzak oyuncu (id 2) eklendi; ilk 5 vaka yeni hedef/yumuşatma yoluna bağlandı. 278/0, web inceleme 1. tur ONAY |
| A1 | ✅ BİTTİ | DeepWiki bu repoyu dizine ekledi | Kullanıcı | Test: hiper stamina + EVREN anahtarı soruları grep ile doğrulandı. Push sonrası otomatik yeniden dizinleme belirsiz. |

Durum simgeleri: ⬜ yapılmadı · 🟡 sürüyor · ✅ bitti · ⏸ ertelendi · ❌ iptal

## 3. Kim ne yapar (iş bölümü)
- **Claude**: yönetir. ATDD, görev paketi, doğrulama. **Kod dosyası OKUMAZ.** Kontrol: test çıktısı, `git diff --stat`, log, oyun ekran karesi.
- **Tarama / "kod nerede değişecek"**: önce WEB modeller (DeepWiki, ChatGPT web, Gemini web, Perplexity, Manus→Notion), sonra EVREN API.
- **Claude kod okumaz — KANCA** (kullanıcı kararı 2026-12-15): Claude'un işi yalnız kurallar, görev gönderimi (Codex/Haiku/web modelleri) ve test doğrulaması. `.claude/settings.json` PreToolUse kancası (`araclar/hooks/claude_kod_kilidi.py`) ana oturumun oyun kod dosyalarını (GDScript, shader, sahne) dosya araçlarıyla ya da kabuk okuyucularıyla açmasını/düzenlemesini reddeder. Serbest: test/oyun koşusu, git, araclar/, DURUM.md, artifacts/. Alt ajanlar (yazıcı) etkilenmez. Kod sorusu → web modeli (aistudio tüm-repo taraması) ya da Haiku teşhis turu.
- **Kare kontrolü EVREN'de** (kullanıcı kararı 2026-12-15): ekran kareleri `araclar/kare_kontrol.py` ile EVREN görsel modeline sorulur; Claude PNG okumaz (şüphede tek kare istisna). Web modeli çağrıları kısa stub ile (Playwright çıktısı ~300 karakter).
- **Kod yazma** (kullanıcı kararı 2026-12-14, güncelleme 2026-12-15): işe göre yazıcı. **Codex**: kök nedeni belli, net yazma işleri (`sh araclar/codex_calistir.sh`, effort low, Godot ÇALIŞTIRMAZ). **Haiku** (effort low): Godot koşusu/kendi testini gerektiren işler, teşhis turları ve Codex kotası dolunca (sarıcı `exit 4` + "CODEX KOTA DOLU" verir). Küçük tek dosya: EVREN/yerel Qwen. Testleri, kapıyı, gerçek koşuyu ve kareyi Claude doğrular. Silme görülürse tur geri alınır.
- **Önce teşhis, sonra kod** (kullanıcı kararı 2026-12-15): test kırmızı ve neden belli değilse yazıcıya gitmeden önce hatayı yeniden üreten kısa prob betiği (`godot/.tmp_tani/`, iş bitince silinir) ile ölçülür; kanıt + ilgili kod parçası web modeline (`araclar/web_tarama.py --grep`) sorulur. Yazıcı yalnız kök neden kesinleşince yazar. (G2: tahminle 4 boşa Codex turu → kanıtla 1 tur.)
- **Web incelemesi ZORUNLU** (kullanıcı kararı 2026-12-15): her kod turunda Codex'ten sonra `python -I araclar/web_inceleme.py hazirla/kaydet` ile diff Gemini/ChatGPT web'e incelettirilir → `artifacts/<görev>/inceleme-<ağaç>.md`. `araclar/hooks/pre-commit` (core.hooksPath) godot/ değişikliğinde inceleme yoksa ya da KARAR: RED ise commit'i reddeder. `--no-verify` YASAK. Codex isteminden önce "nerede değişecek" sorusu da bir web modeline sorulur. **Kurallar (2026-12-15):** (a) İlk turdan sonra yalnız **son tur diff'i** gönderilir (önceki incelenen kopya `.git/inceleme-goz/`; tam diff için `--tam`). (b) Aynı ağaç ikinci kez incelenmez (`--zorla` hariç) — kod değişmediyse yazıcı çalışmamıştır. (c) **Yalnız CİDDİ bulgu commit'i engeller** (`ENGEL: VAR`); ORTA/KÜÇÜK `artifacts/<görev>/acik-isler.md`'ye yazılır, Claude DURUM.md panosuna taşır. (d) **En çok 3 inceleme turu**; sonra kullanıcıya sorulur, onay `KULLANICI_KARARI:` satırıyla kayda geçer. (e) Kanca ve inceleme aynı özeti kullanır: `araclar/agac_ozeti.py` (izlenmeyen yeni dosyalar dahil).
- **Web taraması ZORUNLU** (kullanıcı kararı 2026-12-15): Codex yalnız `sh araclar/codex_calistir.sh <istem.md> <cikti.md>` ile çalışır; istemde `WEB_TARAMA: artifacts/<görev>/tarama-<ad>.md` satırı ve geçerli tarama dosyası (`araclar/web_tarama.py` deepwiki|hazirla/kaydet) yoksa Codex ÇALIŞMAZ, `web_inceleme.py hazirla` da reddeder. Siteler: gemini, chatgpt, **aistudio** (Google AI Studio web, çok büyük bağlam — tüm repo taraması için tercih; 2026-12-15 eklendi).
- **Araştırma**: Manus (`web_sor.py manus --notion`), Perplexity, Gemini/ChatGPT web.
- **Kullanıcı**: karar verir, onaylar, gerçek oyunda dener.

## 4. Değişmez kurallar
1. Sıfırdan mekanik yazdırma: önce GitHub'da çalışan örnek bul, `gh` ile varlık+lisans doğrula; her uyarlanan fonksiyona `# Uyarlandı: <repo/yol>` notu.
2. Testler geçti ≠ bitti. Her turdan sonra gerçek oyun: host + istemci koşusu, log'da `error|leak` = 0, bir kareye bak.
3. Var olan özelliği silip testini de silme. `main.gd` küçülürse (≥1548 satır) DUR.
4. Gizli anahtar, şifre, e-posta, kişisel bilgi bu repoya girmez (repo herkese açık).
5. Doğrulanan her committen sonra push → repo hep güncel (web modeller buradan okur).

## 5. Komutlar
- Testler: `godot --headless --path godot -s res://tests/calistir.gd` → sonda `PASS n / FAIL m`.
- Gerçek koşu: host `godot --path godot -- --host --demo`, 4 sn sonra istemci `-- --join 127.0.0.1 --demo`.
- Ayrıntılı ve test edilmiş komutlar: `HANDOFF.md` "Komutlar".

## 6. Günlük (en yeni üstte; her ajan 1 satır ekler)
| Tarih | Kim | Ne yaptı | Sonuç / sonraki |
|---|---|---|---|
| 2026-12-15 | Codex | A2.1 yalnız a2 test suite'i sertleştirildi: host paketinde id 1 + id 2 otorite koruması ve ilk 5 vakada yeni hedef kaydı/karelik uygulama yolu doğrulandı | A2 vaka sayısı 8; beklentiler korunup güçlendirildi, oyun koduna dokunulmadı, Godot çalıştırılmadı, commit yapılmadı |
| 2026-12-15 | Codex | F2.20.1 yalnız f220 test suite'i sertleştirildi: planner darbe öncesi can/telegraf ve istemcide başlangıç canının korunması açıkça doğrulandı | f220 6 vaka; oyun koduna dokunulmadı, Godot çalıştırılmadı, commit yapılmadı |
| 2026-12-15 | Claude | F2.20 canlı 2 oyuncu koşusu: host/istemci hata 0, yaratık darbesi HASAR_OK ×10, takım canı %81'e düştü; EVREN kare TAMAM (`artifacts/yaratik-hasar/kanit/`). Not: --write-movie göreli yolda Godot çöküyor, mutlak yol ver | commit + push |
| 2026-12-15 | Claude | F2.20 doğrulandı: 278/0, inceleme 2 turda ONAY | commit + push |
| 2026-12-15 | Codex | F2.20 2. tur web RED bulguları için yalnız test suite'i sertleştirildi: planner açıkken 3 m'den gerçek hareketle 1,2 m'de durup telegraf sonunda hasar, `_sunucu_adim` ile telegraf ilerletme ve hostta kuyruklanan saldırının istemcide ilerlememesi eklendi | F2.20 6 vaka; `main.gd` değişmedi, CRLF/statik kapsam kontrol edildi, Godot çalıştırılmadı, commit yapılmadı; Claude doğrulayacak |
| 2026-12-15 | Codex | F2.20 yaratık saldırısı: ajan durma mesafesinden türetilen menzil, host-only telegraf, menzil dışı iptal ve darbe anında yaratık silme eklendi | 5 F2.20 regresyon vakası eklendi; CRLF/statik kapsam kontrol edildi, Godot çalıştırılmadı, commit yapılmadı; Claude doğrulayacak |
| 2026-12-15 | Claude | A2 doğrulandı: 272/0, kapı GEÇTİ, 2 oyuncu koşusu hata 0, EVREN kare kontrolü TAMAM; inceleme 2. turda ONAY; ORTA bulgular A2.1 | commit + push |
| 2026-12-15 | Codex | A2 ikinci tur: host otoritesi korundu; istemci oyuncu hedef kaydı paket alımından ayrılıp karelik yumuşatmaya taşındı, ayrılmada temizlendi; host/entegrasyon/kendi-id testleri eklendi | A2 8 vaka; statik ve CRLF kontrolü yapıldı, Godot çalıştırılmadı, commit yapılmadı; Claude doğrulayacak |
| 2026-12-15 | Codex | A2 oyuncu senkronu: durum paketine tüm oyuncuların id/konum/yönü, istemcide kendi id'sini atlama ve 15/sn uzak oyuncu yumuşatması eklendi; bilinmeyen id mevcut ekleme yolunu kullanıyor | 5 A2 regresyon vakası eklendi; CRLF ve statik kapsam kontrol edildi, Godot çalıştırılmadı, commit yapılmadı; Claude doğrulayacak |
| 2026-12-15 | Claude | Kod okuma kilidi kancası eklendi (.claude/settings.json + araclar/hooks/claude_kod_kilidi.py); canlı denendi, bir oyun kod dosyasını okuma reddedildi | commit + push |
| 2026-12-15 | Claude | AI Studio ile ilk tüm-repo taraması (Repomix, 166 bin karakter, ~2 dk): çağrı zinciri doğru; 2 gerçek hata (F2.20, A2) buldu, grep ile doğrulandı | panoya eklendi |
| 2026-12-15 | Claude | Google AI Studio web (`aistudio`) web_sor/web_tarama/web_inceleme araçlarına eklendi; uçtan uca test 25 sn | commit + push |
| 2026-12-15 | Claude | F2.19 doğrulandı: 264/0, kapı GEÇTİ, canlı koşu hata 0; inceleme 2 turda ONAY. G1: kullanıcının canlı oyununda HILE_KONUM 0 | commit + push |
| 2026-12-15 | Haiku | F2.19 2. tur: mesafe_koru güvenli mesafede durur (salınım yok), geri çekilme 6 m ile sınırlı, ek testler | PASS 264 / FAIL 0; commit yok |
| 2026-12-15 | Haiku | F2.19: plan eylemleri harekete bağlandı (mesafe_koru geri çekilme, takimi_ayir orta nokta, arena sınırı) | Testler: kırmızı 9 FAIL (öncesi) → PASS 257 / FAIL 0; canlı koşu yapılamadı: port 7777 başka bir godot host tarafından dolu (ENet), SCRIPT ERROR 0; commit yok |
| 2026-12-15 | Claude | G2.2 doğrulandı: 247/0, kapı GEÇTİ, kare temiz; web incelemesi 1. turda ONAY (SORUN YOK) | commit + push |
| 2026-12-15 | Haiku | G2.2: dış çizgi ekran kenarında tek taraflı eğim telafili algılama (2 komşu, ters derinlik) | PASS 247 / FAIL 0, SHADER ERROR yok; demo çalıştı hata yok; commit yok |
| 2026-12-15 | Claude | G2.1 doğrulandı: 247/0, kapı GEÇTİ, kare temiz (`kanit/g21_cel.png`); yeni akışla ilk web incelemesi tek turda ONAY (CİDDİ yok); ORTA bulgu G2.2 açık iş; inceleme aracında tur sayacı ve ilk tur kapsamı düzeltildi | commit + push |
| 2026-12-15 | Haiku | G2.1: cel ATTENUATION yönsel olmayan ışıkta ayrıca uygulanır; dış çizgi eğim telafili (4 karşılıklı çift, ters derinlik tahmini) | PASS 247 / FAIL 0, SHADER ERROR yok; render koşusu (--host --demo) hatasız; commit yok |
| 2026-12-15 | Haiku | G2 son inceleme bulguları: GLB kök mesh + oyuncu shader eşitliği testi, derinlik filter_nearest, ALPHA_HASH notu | PASS 247 / FAIL 0, SHADER ERROR yok; commit yok |
| 2026-12-15 | Haiku | G2 web incelemesi bulguları: Compatibility derinlik, shadow_floor sınırı, GLB test sertleştirme, normal_threshold rezerv yorumu | PASS 247 / FAIL 0, SHADER ERROR yok; commit yok |
| 2026-12-15 | Codex | G2 vaka 6 regresyonu için örneğe özel mesh kopyalamayı yalnız ArrayMesh ile sınırladı; PrismMesh/BoxMesh/CapsuleMesh eski malzeme atama yolunda kaldı | Test beklentisi değiştirilmedi; statik kapsam ve CRLF kontrolü yapıldı, Godot çalıştırılmadı, commit yapılmadı; Claude vaka 6'yı doğrulayacak |
| 2026-12-15 | Codex | G2 Godot #85817 geçici çözümüyle cel uygulanacak mesh'i yüzey işlemlerinden önce örneğe özel kopyaladı; PackedScene canlıyken örneği ağaca ekle/çıkar/free eden regresyon vakası ekledi | G2 vaka sayısı 13 oldu; CRLF ve statik kapsam kontrol edildi, Godot çalıştırılmadı, commit yapılmadı; Claude doğrulayacak |
| 2026-12-15 | Codex | G2 vaka 7 cel malzeme yaşam döngüsü: shader null koruması, surface override slot sınırı ve oyuncu/direk geçerli shader denetimi ekledi | Test beklentileri korundu ve mevcut G2 kontrolleri shader/slot doğrulamasıyla güçlendirildi; CRLF ve statik kapsam kontrol edildi, Godot çalıştırılmadı, commit yapılmadı; Claude doğrulayacak |
| 2026-12-15 | Codex | G2 vaka 7 dummy renderer hatasının kökünü sahne ağacına hiç eklenmeden doğrudan serbest bırakılan cel yüzey override'lı arena GLB örneği olarak belirledi; örneği test sırasında ağaca ekleyip önce çıkardıktan sonra serbest bıraktı | Beklentiler korunarak yalnız test yaşam döngüsü düzeltildi; instance shader parametresi/null override yazımı bulunmadı; CRLF ve statik kapsam kontrol edildi, Godot çalıştırılmadı, commit yapılmadı; Claude doğrulayacak |
| 2026-12-15 | Codex | G2 ChatGPT web RED test zayıflıklarını giderdi: saf görsel bayrak ayrıştırıcı, düz GLB/zemin/direk, outline quad sözleşmesi ve direk alfa geri dönüş regresyonları | G2 11 vakaya çıktı; statik diff ve CRLF kontrolü yapıldı, Godot çalıştırılmadı, commit yapılmadı; Claude testleri doğrulayacak |
| 2026-12-15 | Codex | G2 referans kapısı için `_boya()` ve `_direk_saydamligi()` üstüne kaynak/glue notlarını ekledi | Yalnız notlar ve zorunlu DURUM kaydı değişti; Godot çalıştırılmadı, commit yapılmadı; Claude kapıyı doğrulayacak |
| 2026-12-15 | Codex | G2 son hata düzeltmesi: vertex-color tespitini ArrayMesh ile sınırladı, cel teşhis loglarını debug/`--gorsel-log` koşuluna bağladı ve vaka 6 null malzemede açık FAIL verecek hale getirildi | Statik kapsam ve satır sonu kontrolü yapıldı; Godot çalıştırılmadı, commit yapılmadı; Claude tam testi doğrulayacak |
| 2026-12-15 | Codex | G2 dış çizgiyi yalnız mesafeye göre ölçeklenen derinlik süreksizliğinden üretecek şekilde düzeltti; eşikleri ve kalınlığı `main.gd` sabitlerine bağladı | Statik uniform/sözleşme kontrolü geçti; testler gevşetilmedi, Godot çalıştırılmadı, commit yapılmadı; Claude test ve gerçek kareyle doğrulayacak |
| 2026-12-15 | Codex | G2 ayırt edici `--cizgisiz` bayrağını ve outline kapalıyken cel malzemenin açık kaldığını sınayan regresyon vakasını ekledi | Statik kontrol yapıldı; Godot çalıştırılmadı, commit yapılmadı; Claude G2 testini ve gerçek kareyi doğrulayacak |
| 2026-12-15 | Codex | G2 cel teşhis logu: cel atanan meshlerde düğüm adı başına kaynak, albedo, doku, yüzey ve sonuç rengini; direk/tip 1 için taban renk ve gölge tabanını ekledi | Yalnız teşhis logu eklendi; statik kontrol yapıldı, Godot çalıştırılmadı, test ve davranış değiştirilmedi, commit yapılmadı; Claude gerçek koşu logunu inceleyecek |
| 2026-12-15 | Codex | G2 görsel düzeltme turu 2: cel gölge tabanını ışık çağrısından bağımsız emission katkısına taşıdı, doğrudan ışık katkısını dengeledi ve zemin taban rengini açtı | Statik kontrol yapıldı; test değiştirilmedi, Godot çalıştırılmadı, commit yapılmadı; Claude tam suite ve kareyle doğrulayacak |
| 2026-12-15 | Codex | G2 görsel düzeltme: cel gölge tabanını/ortam ışığını açtı, zemin-direk tonlarını sabitledi, GLB albedo+dokusunu ve yaratık tip fallback rengini taşıdı, düşünce etiketini outline üstüne aldı | 3 yeni regresyon vakası eklendi (G2 toplam 9); statik kontrol yapıldı, Godot çalıştırılmadı, commit yapılmadı; Claude kare ve tam suite ile doğrulayacak |
| 2026-12-15 | Codex | G2 soluk palet, 3 bant cel shader, GLB/oyuncu/arena uygulaması, alpha hash direk saydamlığı, kamera outline quad'ı ve `--duz-gorsel` geri dönüşü ekledi | 6 regresyon vakası yazıldı; statik kontrol yapıldı, Godot çalıştırılmadı, commit yapılmadı; Claude doğrulayacak |
| 2026-12-15 | Kullanıcı | F2.18: yaratıkların uzakta beklemesi doğru davranış | Kapatıldı |
| 2026-12-15 | Claude + Gemini web + Codex | F2.6 teşhis: senkron doğru, sorun kamera/mesafe; F2.18 açıldı | — |
| 2026-12-15 | Codex | F2.6 Adım 1c: host/istemci teşhis loglarına tüm yaratık konumlarını, istemciye aktif kamera ve yerel oyuncu konumunu ekledi | Yalnız teşhis logu genişletildi; davranış değişmedi, Godot çalıştırılmadı, commit yapılmadı |
| 2026-12-15 | Codex | F2.6 Adım 1b: `HOST_DURUM_YAYIN` loguna `id0`, `konum0` ve varsa `dugum0` alanlarını ekledi | Yalnız teşhis logu genişletildi; davranış değişmedi, Godot çalıştırılmadı, commit yapılmadı |
| 2026-12-15 | Codex | F2.6 Adım 1: istemci durum düğümü/sahne teşhisi, host yayın sayıları ve tek-seferlik asset fallback logları ekledi | Yalnız statik kontrol; davranış değişmedi, Godot çalıştırılmadı, Claude gerçek koşuda logları inceleyecek |
| 2026-12-15 | Claude + Gemini + ChatGPT web | Tarama kilidi eklendi; F2.17 tam zincirle bitti (Gemini tarama, ChatGPT inceleme RED→ONAY) | — |
| 2026-12-15 | Codex | F2.17 küme temsilcisini kararlı tuttu; küme ömrünü en yeni üyeye, dikey katmanı en yakın üye çiftine bağladı | 3 regresyon vakası eklendi; statik kontroller yapıldı, Godot çalıştırılmadı, Claude doğrulayacak |
| 2026-12-15 | Claude + Gemini web | İlk zorunlu web incelemesi: Gemini 2 gerçek hata yakaladı (Claude kaçırmıştı); pre-commit kilidi kuruldu | F2.8 ✅ |
| 2026-12-15 | Codex | F2.8 RED düzeltmesi: gösterim kaydı yaşam döngüsü, ayrı son-kod kaydı, outline solması ve float32 yaklaşık testleri | 2 regresyon vakası eklendi; statik kontroller yapıldı, Godot çalıştırılmadı, commit yapılmadı |
| 2026-12-15 | Codex | F2.8 düşünce etiketlerini küçülttü; kod değişiminde 2,5 sn gösterim/solma, yakın aynı kod kümelemesi, farklı kod katmanlama ve Türkçe görünüm sözlüğü ekledi | 8 F2.8 regresyon vakası yazıldı; Godot çalıştırılmadı, doğrulama Claude'da |
| 2026-12-15 | Claude | G1 doğrulandı: hile ışınlanması yakalandı, normal oyunda yanlış alarm yok | — |
| 2026-12-15 | Codex | G1 host konum/hız denetimi, reliable düzeltme RPC'si, peer red penceresi ve `--demo --hile-isinla` kanıt bayrağını ekledi | 9 g1 regresyon vakası yazıldı; Godot çalıştırılmadı, doğrulama Claude'da |
| 2026-12-15 | Claude | F2.15+F2.16 doğrulandı: 212/0, kapı GEÇTİ, canlıda strateji→hedef→düşünce zinciri çalışıyor, komutan cevabı ~5 sn | Faz 2 çekirdeği tamam |
| 2026-12-15 | Codex | F2.16 varsayılan Ollama adresini IPv4'e çevirdi; silinen `_takim_arasi_acik()` fonksiyonunu HEAD'den geri ekledi | URL regresyon testi eklendi; Godot çalıştırılmadı, commit yapılmadı |
| 2026-12-15 | Codex | F2.15 koşulsuz utility tabanlarını düşürdü; F212 fark senaryosunu oyuncular >5 m olacak şekilde güncelledi | Beklenti korundu; Godot çalıştırılmadı, doğrulama Claude'da |
| 2026-12-15 | Codex | F2.15 utility tabanlarını ATDD koşullarına göre yeniden dengeledi; F2.16 Ollama HTTP bağlantısını yanıtla birlikte kapatıp iş parçacıklı yaptı | 9 regresyon vakası eklendi/güncellendi; Godot çalıştırılmadı, canlı süre ve tam suite doğrulaması Claude'da |
| 2026-12-15 | Claude | F2.14 bitti (tablo ağırlıkları); F2.15 puan ölçeği, F2.16 HTTP gecikmesi açıldı | — |
| 2026-12-15 | Codex | F2.14 strateji ağırlıklarını sabit tabloya bağladı; model ağırlıklarını yalnız şema doğrulamasında tuttu, BALANCED fallback ve Ollama süre tanısı ekledi | Kod ve regresyon testleri güncellendi; Godot çalıştırılmadı, doğrulama Claude'da |
| 2026-12-14 | Claude | F2.14 kısmi: gerçek dalga özeti + istem; canlı çeşitlilik 3/5, ağırlıklar tutarsız | Kullanıcı kararı bekleniyor |
| 2026-12-14 | Codex | F2.14 komutan karar tablosu, gerçek altı alanlı dalga özeti, Ollama temperature 0.2, canlı çeşitlilik betiği ve 3 regresyon vakası | Kod yazıldı; Godot çalıştırılmadı, doğrulama Claude'da |
| 2026-12-14 | Claude | F2.13 doğrulandı; kullanıcı kararı: plan ATDD'ye döndü | Sıradaki F2.14 |
| 2026-12-14 | Codex | F2.13 düzeltme turu: hedefsiz plan ATDD'ye döndü (`gozle`, `mesafe_koru`), arama hareketi `search_position` alanına bağlandı | Kod ve regresyon beklentisi güncellendi; Godot çalıştırılmadı, commit yapılmadı |
| 2026-12-14 | Codex | F2.13 spawn algı sınırı, `AI_TARGET_UNAVAILABLE` logu, `gozle` düşüncesi, merkeze arama hareketi ve 3 regresyon vakası | Kod yazıldı; Godot çalıştırılmadı, doğrulama Claude'da |
| 2026-12-14 | Claude | F2.12 doğrulandı (Codex): 193/0, canlı 4 dalga, strateji UTILITY loguna geçiyor; F2.13/F2.14 açıldı | — |
| 2026-12-14 | Codex | F2.12 utility skor ölçeği, hedef tabanlı düşünce kodu, 1 Hz host UTILITY logu ve 3 regresyon vakası | Kod yazıldı; Godot çalıştırılmadı, doğrulama Claude'da |
| 2026-12-14 | Claude | F2.11 doğrulandı (Codex'in ilk turu): yerel model stratejisi gerçek oyunda uygulandı; F2.12 açıldı | — |
| 2026-12-14 | Codex | F2.11 `--demo --dalga-hizli`: gerçek saatle 20 sn dalga sınırı, 2 sn ara ve 3 regresyon vakası eklendi | Kod yazıldı; Godot çalıştırılmadı, doğrulama Claude'da |
| 2026-12-14 | Claude | F2.10 doğrulandı (187/0); iş bölümü: kodu artık Codex yazar | Sıradaki F2.11 (Codex) |
| 2026-12-14 | Haiku | F2.10 ollama sağlayıcı sırası + ısınma + f210 testleri (f210-rapor.md) | 187/0 ×3, kapı GEÇTİ, canlı ollama SUCCESS. Host koşusunda dalga 1 cevabı gelmedi; açık: EVREN_STRATEGY_APPLIED. Commit/push YOK |
| 2026-12-14 | Claude | Ollama + qwen3:4b kuruldu, komutan şemasıyla test (şemasız 1/8, şemalı 8/8); F2.9 commit 1daf36c | F2.10 Haiku'da |
| 2026-12-14 | Haiku | F2.9 teşhis+düzeltme (f29-rapor.md) | Kök: result=TIMEOUT (4.8 enum 13); timeout 0 + komutan sayacı. evren_canli 200. 3×171/0, kapı GEÇTİ, main.gd 1717. Açık: strateji uygulanması 429 ile görülmedi. Commit/push YOK |
| 2026-12-14 | Claude | F2.7 doğrulandı: 171/0, HUD 'Strateji: BALANCED'; canlı EVREN code=0 → F2.9 açıldı | bağlantı kodu commit |
| 2026-12-14 | Haiku | F2.7 uygulandı (f27-rapor.md) | Kırmızı→yeşil f27 0 FAIL; tam suite 171/0 ×3; kapı GEÇTİ; main.gd 1717. Gerçek koşu EVREN code=0 (fallback). Açık: canlı EVREN etkisi, çoklu dalga. Commit/push YOK |
| 2026-12-14 | Claude | F2 doğrulama: testler 164/0, gerçek koşu kareleri (Dalga + Label3D) incelendi | ✅ çekirdek; açık: F2.6–F2.8 |
| 2026-12-14 | Claude + DeepWiki | DeepWiki ile repo testi | ✅ `dovus.gd` host_istek_dogrula/tik_ayir, `main.gd` HIPER_ESIK/HIPER_MALIYET doğru; F2.4 hatası teyit edildi |
| 2026-12-14 | Claude | DURUM.md ortak hafıza kuruldu; repo GitHub'a açıldı | DeepWiki dizini bekleniyor (A1) |
| 2026-12-14 | Claude | Manus→Notion köprüsü (`web_sor.py --notion`), DeepWiki MCP eklendi | Repo araştırmacı: Repomix + DeepWiki + Gitingest |
| 2026-12-14 | Haiku | F2 düzeltme turu: istemci HUD dalga senkronu (durum paketi), düşünce Label3D (bekleyen düşünce + paket) | 164/0 ×3, kapı GEÇTİ, main.gd 1697; kareler kanit/host_son.png, istemci_son.png. Açık: istemci yaratık sayısı eşitliği kanıtlanmadı. Commit/push YOK |
| 2026-12-14 | Haiku | F2.1–F2.5 uygulandı (artifacts/yaratik-zihni/f2-rapor.md) | 160/0 ×3, kapı GEÇTİ, main.gd 1654. Açık: kare kanıtı (movie writer signal 11), EVREN cevabı gerçek koşuda dönmedi. Commit/push YOK |
| 2026-12-14 | Claude | HANDOFF.md yazıldı | Sıradaki: F2 alt işleri (Haiku) |
