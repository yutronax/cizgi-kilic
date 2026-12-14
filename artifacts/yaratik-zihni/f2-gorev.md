# F2 görev paketi — Haiku (caveman full, effort low)

Kök: `C:\Users\kuyus\OneDrive\Belgeler\Masaüstü\fortnite`. ÖNCE `DURUM.md` oku. ATDD: `artifacts/yaratik-zihni/atdd.md`, plan: `artifacts/yaratik-zihni/plan.md`.
DeepWiki'nin bulduğu yaklaşık yerler: `artifacts/yaratik-zihni/deepwiki-yerler.md` (satırlar yaklaşık; `grep -n` ile kesinleştir, tüm dosyayı okumaya gerek yok).

Godot: `godot` (PATH'te). Testler: `godot --headless --path godot -s res://tests/calistir.gd` → sonda `PASS n / FAIL m`.

## İşler (sırayla; her birinden sonra testleri koş)
- **F2.4** `godot/ai/evren_komutan.gd` ~296: ortam değişkeni `EVREN_API_KEY` → `EVREN_LLM_API_KEY`; yoksa `~/.config/evren/api_key`. Base URL `https://evren-llmapi.ssyz.org.tr/v1`, model `deepseek-v4.1-flash`. Anahtar ASLA koda/loga/print'e. Anahtar yoksa log: `KOMUTAN_DEVRE_DISI reason=anahtar_yok`. Yorumdaki eski adı da düzelt; testlerde eski ad geçiyorsa güncelle.
- **F2.1** `godot/tests/calistir.gd` `_evren_testleri()` (~1012-1034): AC_S1↔AC_18 ve AC_S5↔AC_14 çelişiyor. Birebir Dictionary eşitliği yerine "zorunlu anahtarlar var ve değerleri doğru" kontrolü. AC_S5 çıktısında `pending`, `resources_released`, `game_blocked` anahtarları bulunsun (gerekirse evren_komutan.gd çıktısına ekle).
- **F2.2** Faz 1 zamanlama testleri (`grep -n "0.149\|0.15" godot/tests/calistir.gd godot/dovus.gd`): float karşılaştırmasına 1e-3 tolerans ya da enjekte zaman. Testleri **3 kez üst üste** koş, hepsinde FAIL 0.
- **F2.3** Dalga sistemi (`godot/main.gd`, spawn ~120-170): dalga N'de `4+2N` yaratık; hepsi ölünce 5 sn ara; HUD'da "Dalga N" etiketi. Dalga başında `evren_komutan` ARKA PLANDA çağrılır (oyunu bekletmez, zaman aşımı 60 sn); geç gelen cevap sonraki dalgaya uygulanır ve `KOMUTAN_GEC_CEVAP` loglanır. `_dalga_testleri()` (~1048) bunları kapsasın.
- **F2.5** Düşünce metni (`godot/ai/yaratik_ajan.gd` ~80-110): gerçek oyunda Label3D ile yaratığın kafası üstünde görünsün. Host'un KENDİ oyuncusu da algılamaya kayıtlı olsun (geçmişte 2 kez unutuldu). Gerçek sahne testi: 5 sn içinde en az bir yaratık düşünce kodu üretsin.

## Kurallar (ihlal = iş geçersiz)
1. Var olan özelliği/testi SİLME. `godot/main.gd` ≥ 1548 satır kalmalı (`wc -l`). Silinen test sayısı 0.
2. Yeni fonksiyonun üstüne `# Uyarlandı: <repo/yol>` ya da `# Uyarlandı: YOK — glue: <neden>`.
3. Bitince sırayla:
   a. Testler: FAIL 0 (3 koşu).
   b. Kapı: `git stash`'siz yöntem → `git worktree add ../f2-once HEAD` sonra `python -I ~/.claude/skills/referans-kod/kontrol.py --proje godot --yedek ../f2-once/godot --repolar artifacts/samuray-yaratik/referans/repolar --repolar artifacts/oyun-tasarim-iyilestirme/referans/repolar --repolar artifacts/dojo-3-tus/referans/repolar` → "KAPI: GEÇTİ"; sonra `git worktree remove ../f2-once --force`.
   c. Gerçek koşu: host `godot --path godot --write-movie artifacts/yaratik-zihni/kanit/h.png --fixed-fps 30 --quit-after 600 -- --host --demo` (arka planda), 4 sn sonra istemci `godot --path godot --quit-after 500 -- --join 127.0.0.1 --demo`. Log'larda `grep -ciE "error|leak"` = 0; `KOMUTAN_` ve düşünce satırlarını say. `kanit/` içinde birkaç kare kalsın (geri kalanını sil, en çok 5 kare).
4. COMMIT ETME, PUSH ETME (Claude doğrulayıp yapar).
5. `DURUM.md` Görev panosunda F2.x satırlarını güncelle, Günlük'e "Haiku" satırı ekle.

## Rapor (`artifacts/yaratik-zihni/f2-rapor.md`, kısa)
Her F2.x için: yapıldı/yapılmadı, değişen dosya:fonksiyon. Son: 3 test koşusunun PASS/FAIL'i, kapı çıktısının son 5 satırı, `wc -l godot/main.gd`, gerçek koşu error/leak sayısı, KOMUTAN_ ve düşünce log sayıları, kare dosya adları. Yapamadığını açıkça yaz.
