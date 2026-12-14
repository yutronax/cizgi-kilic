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
| F1 | ✅ BİTTİ | Faz 1 dövüş sistemi | — | Kullanıcı onayladı. 120 test, gerçek 2 kişilik koşu 0 hata. |
| F2 | 🟡 YARIM | Faz 2 yaratık zihni (`godot/ai/`) | Haiku (sırada) | 153 PASS / 3 FAIL. ATDD: `artifacts/yaratik-zihni/atdd.md`. Alt işler aşağıda. |
| F2.1 | ⬜ | Çelişen testler AC_S1↔AC_18, AC_S5↔AC_14: birebir eşitlik yerine zorunlu anahtar kontrolü | | AC_S5 çıktısında pending, resources_released, game_blocked olsun |
| F2.2 | ⬜ | Kararsız zamanlama testleri (0,149 vs 0,15): 1e-3 tolerans | | 3 kez üst üste FAIL 0 |
| F2.3 | ⬜ | Dalga sistemi: dalga N'de 4+2N yaratık, ölünce 5 sn ara, HUD "Dalga N" | | evren_komutan arka planda; geç cevap → sonraki dalga |
| F2.4 | ⬜ | EVREN anahtarı: ortam değişkeni `EVREN_LLM_API_KEY` (yanlış: EVREN_API_KEY) — DOĞRULANDI: `godot/ai/evren_komutan.gd:296` hâlâ `EVREN_API_KEY` okuyor | | Anahtar ASLA koda/loga; yoksa `KOMUTAN_DEVRE_DISI reason=anahtar_yok` |
| F2.5 | ⬜ | Düşünce metni Label3D ile kafa üstünde; host'un kendi oyuncusu da algılansın | | Gerçek sahnede 5 sn içinde ≥1 düşünce |
| G1 | ⬜ | Hile açığı: host oyuncu konum/koşu hızını denetlemiyor | | Ayrı ATDD turu |
| G2 | ⏸ ERTELENDİ | Görsel tur: soluk palet, toon shader + dış çizgi | | |
| A1 | ✅ BİTTİ | DeepWiki bu repoyu dizine ekledi | Kullanıcı | Test: hiper stamina + EVREN anahtarı soruları grep ile doğrulandı. Push sonrası otomatik yeniden dizinleme belirsiz. |

Durum simgeleri: ⬜ yapılmadı · 🟡 sürüyor · ✅ bitti · ⏸ ertelendi · ❌ iptal

## 3. Kim ne yapar (iş bölümü)
- **Claude**: yönetir. ATDD, görev paketi, doğrulama. **Kod dosyası OKUMAZ.** Kontrol: test çıktısı, `git diff --stat`, log, oyun ekran karesi.
- **Tarama / "kod nerede değişecek"**: önce WEB modeller (DeepWiki, ChatGPT web, Gemini web, Perplexity, Manus→Notion), sonra EVREN API.
- **Kod yazma**: önce `kod_hazirla.py` (EVREN diff + git apply + test) → Haiku alt ajanı → en son Codex (effort low; yalnız verilen dosya listesi; sandbox'ında Godot YOK).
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
| 2026-12-14 | Claude + DeepWiki | DeepWiki ile repo testi | ✅ `dovus.gd` host_istek_dogrula/tik_ayir, `main.gd` HIPER_ESIK/HIPER_MALIYET doğru; F2.4 hatası teyit edildi |
| 2026-12-14 | Claude | DURUM.md ortak hafıza kuruldu; repo GitHub'a açıldı | DeepWiki dizini bekleniyor (A1) |
| 2026-12-14 | Claude | Manus→Notion köprüsü (`web_sor.py --notion`), DeepWiki MCP eklendi | Repo araştırmacı: Repomix + DeepWiki + Gitingest |
| 2026-12-14 | Claude | HANDOFF.md yazıldı | Sıradaki: F2 alt işleri (Haiku) |
