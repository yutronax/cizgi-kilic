# F2.7 görev paketi — komutan kararını yaratık davranışına bağla (Haiku, caveman full)

Kök: `C:\Users\kuyus\OneDrive\Belgeler\Masaüstü\fortnite`. ÖNCE `DURUM.md` oku.
Şartname: `artifacts/yaratik-zihni/atdd.md` → AC-4, AC-11, AC-12, AC-13, AC-15, AC-16, AC-17, AC-21 ve satır ~135-160 arası JSON şeması (`strategy` enum, `goal_weights` beş hedef, `reason_tr`, `schema_version`). Bu bölümleri oku; kod dosyalarını tümüyle okuma, `grep -n` ile yer bul.

Bugünkü durum (F2 commit 76b664d): `godot/main.gd` `_komutan_adim` cevabı alıyor, `komutan_strateji`ye yazıp `KOMUTAN_GEC_CEVAP` logluyor; DAVRANIŞA BAĞLI DEĞİL. Gerçek oyunda tüm düşünceler "yaklas".
İlgili yerler: `godot/ai/evren_komutan.gd` (`cevap_al`, `cevap_var`, şema doğrulama), `godot/ai/utility_hedef_secici.gd` (hedef skorları/ağırlıklar), `godot/ai/yaratik_ajan.gd` (`karar_ver`), `godot/main.gd` (`_komutan_adim`, `_yaratik_zihni_adim`).

## İş
1. Komutan cevabı gelince (zamanında ya da geç → sonraki dalga başında) şema doğrulamasından geçen `strategy` + `goal_weights` ATOMİK olarak host durumuna uygulanır; `EVREN_STRATEGY_APPLIED strategy=<enum> wave=<n>` loglanır. Geçersizse ATDD'deki ilgili log + son geçerli strateji ya da `BALANCED`.
2. Uygulanan `goal_weights`, her yaratığın utility hedef seçicisinde kişilik ağırlığıyla ÇARPILIR (ya da ATDD'nin tarif ettiği yolla birleşir). Aynı seed + aynı ağırlık → aynı hedef (AC-4).
3. Strateji, istemcilere durum paketiyle gider (AC-21); istemci karar üretmez. HUD'da küçük bir satır: `Strateji: <enum>`.
4. Düşünceler çeşitlensin: farklı ağırlıklarla en az 2 farklı `dusunce_kodu` görülmeli (ör. kuşat/yokla/geri çekil — mevcut kod listesinden).
5. Anahtar yoksa veya EVREN cevap vermezse `BALANCED` ile oyun aynen sürer.

## Testler (ÖNCE yaz, KIRMIZI gör, sonra düzelt — kırmızı çıktıyı rapora koy)
- Geçerli cevap → ağırlıklar uygulanır, log var, strateji durum paketinde.
- Geçersiz JSON / şema dışı / ağırlık 2,5 → hiçbir ağırlık uygulanmaz, BALANCED/son geçerli.
- Aynı world-state, iki farklı geçerli ağırlık seti → farklı hedef seçilir; aynı set iki kez → aynı hedef.
- Geç cevap → sonraki dalgada uygulanır.

## Kurallar
Silme yok; `godot/main.gd` ≥ 1699 satır. Yeni fonksiyona `# Uyarlandı:` notu. Satır sonlarını DEĞİŞTİRME (dosya nasılsa öyle kalsın). Bitince: 3 test koşusu FAIL 0; kapı (`git worktree add ../f27-once HEAD` + `python -I ~/.claude/skills/referans-kod/kontrol.py --proje godot --yedek ../f27-once/godot --repolar artifacts/samuray-yaratik/referans/repolar --repolar artifacts/oyun-tasarim-iyilestirme/referans/repolar --repolar artifacts/dojo-3-tus/referans/repolar` → GEÇTİ, sonra worktree kaldır).
Gerçek koşu (EVREN anahtarı `~/.config/evren/api_key` var): host `godot --path godot --write-movie <TMP>/h.png --fixed-fps 10 --quit-after 900 -- --host --demo` (90 sn oyun süresi, cevap gelsin). Log: `error|leak` = 0, `EVREN_STRATEGY_APPLIED` ya da açık fallback logu, `DUSUNCE` kod çeşitliliği (`grep DUSUNCE | sort | uniq -c`). Son karelerden birine Read ile BAK: HUD'da Strateji satırı. Kareyi `artifacts/yaratik-zihni/kanit/f27_host.png` olarak kopyala.
COMMIT/PUSH YAPMA. Rapor: `artifacts/yaratik-zihni/f27-rapor.md` (kısa: kırmızı→yeşil test çıktısı, değişen dosya:fonksiyon, 3 koşu, kapı, log sayıları, düşünce dağılımı, yapılamayan). DURUM.md: F2.7 satırı + Günlük.
