# HANDOFF — Çizgi Kılıç (Godot co-op) + çok modelli YZ geliştirme akışı

Son güncelleme: 2026-12-14. Yerel git deposu: `fortnite/` (uzak depo YOK, hiçbir şey push edilmedi). Son commit `4fd08b9`, çalışma ağacı temiz.

## Hedef
1. **Oyun:** 1400'ler Japonyası, samuraylar lanetli yaratıklara karşı, 2–4 kişilik online co-op arena (Godot 4.8 + Blender 5.3). Dövüş: sol tık normal saldırı, çift sol tık öne atılan hiper saldırı (stamina >%50 ise %20 yer), sağ tık basılı blok, Shift koş, Space atıl. Kamera karakterin arkasında 70° kuşbakışı, fare yatay ile döner. Yaratıklar "durumun farkında, akıl yürüten" olmalı (aptal zombi değil).
2. **İş akışı:** Claude yalnız yönetir (ATDD, görev paketi, rapor okur; kodu kendisi OKUMAZ/YAZMAZ). Araştırma Manus/Gemini/Perplexity/ChatGPT web, metin/diff EVREN, kod önce ücretsiz `kod_hazirla.py` (EVREN diff + git apply + test), olmazsa Haiku alt ajanı, en son Codex. Codex kotası az; Codex sandbox'ında Godot ÇALIŞMIYOR.

## Mevcut durum
- **Faz 1 dövüş sistemi: BİTTİ, kullanıcı "düzgün" dedi.** `godot/dovus.gd` + `godot/main.gd`. 120 test geçiyordu; gerçek iki kişilik koşu 0 hata.
- **Faz 2 yaratık zihni: YARIM.** `artifacts/yaratik-zihni/atdd.md` onaylı (EVREN zaman aşımı 60 sn, arka planda — kullanıcı kararı). `godot/ai/` altında algilama, inanc, utility_hedef_secici, goap_planlayici, yaratik_ajan, evren_komutan yazıldı. Commit anındaki durum: **153 PASS / 3 FAIL**, kapı GEÇTİ, izinsiz silme 0, main.gd 1548 satır. Haiku'ya verilen düzeltme turunun (aşağıda "Sonraki adımlar" 1) sonucu GELMEDİ ve ağaçta değişiklik yok → **yapılmamış say.**
- Açık hile boşluğu (Faz 1'den): host oyuncu konumunu/koşu hızını denetlemiyor (konum istemciden geliyor).

## Önemli dosyalar
- Oyun: `godot/main.gd`, `godot/dovus.gd`, `godot/ai/*.gd`, testler `godot/tests/calistir.gd` (koşucu; sonda `PASS n / FAIL m`, hata varsa çıkış 1).
- Modeller: `blender/varliklar.py` (Blender betiği → `godot/assets/*.glb`).
- Görev kayıtları: `artifacts/<görev>/` (atdd.md, plan.md, test_diff.md, codex/*).
- Referanslar: `REFERANSLAR.md`; referans repolar `artifacts/**/referans/repolar/` (git'te değil, diskte).
- Test edilmiş komutlar: `artifacts/kod-hazirlayici/komutlar.md`; araştırma: `artifacts/kod-hazirlayici/manus-rapor.md`.

## Komutlar (hepsi test edildi)
- Godot: `"$LOCALAPPDATA/Microsoft/WinGet/Packages/GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe/Godot_v4.8-stable_win64_console.exe"` (kısaca `godot` PATH'te de var).
- Testler: `<godot> --headless --path godot -s res://tests/calistir.gd`
- Gerçek oyun (kanıt için): host `<godot> --path godot --write-movie <dizin>/h.png --fixed-fps 30 --quit-after 600 -- --host --demo` + 4 sn sonra istemci `-- --join 127.0.0.1 --demo`; log'da `grep -ciE "error|leak"` = 0 ve **bir kareye bak**.
- Referans kapısı: `python -I ~/.claude/skills/referans-kod/kontrol.py --proje godot --yedek <önceki hâl klasörü> --repolar artifacts/samuray-yaratik/referans/repolar --repolar artifacts/oyun-tasarim-iyilestirme/referans/repolar --repolar artifacts/dojo-3-tus/referans/repolar [--silme-izni a,b]` → "KAPI: GEÇTİ" + izinsiz silme ≤%15. (Git varken `--yedek` için `git worktree`/`git stash` ile önceki commit'i bir klasöre çıkar.)
- Ücretsiz kod hazırlayıcı: `python -I ~/.claude/skills/ai-araclari/kod_hazirla.py --kok . --gorev task.md --dosya <yol> --test "<test>" --uygula --max 3` (0 tamam · 2 EVREN kotası · 3 devret · 1 ağaç kirli/git yok).
- Web YZ tek çağrı: `python -I ~/.claude/skills/ai-araclari/web_sor.py <chatgpt|perplexity|gemini|manus> -m "soru"` → `mcp__playwright-edge__browser_run_code_unsafe filename=.playwright-mcp/istek.js`.
- Codex: `codex exec -s workspace-write --skip-git-repo-check --ephemeral -C <kök> -o out.md - < prompt.md` (ikili `$LOCALAPPDATA/OpenAI/Codex/bin/*/codex.exe`; model gpt-5.6-sol, effort low — kullanıcı low'da kalsın dedi).

## Ne işe yaradı
- **Her turdan sonra gerçek oyunu açıp log + ekran karesine bakmak.** Testler geçtiği hâlde yakalanan hatalar: host kendi oyuncusunu kaydetmiyordu (2 kez), saldırı düşman öldürmüyordu, main.gd 1742→226 satıra silinmişti (gri ekran), stamina her karede çöküyordu, istemci saldırıları "gecersiz_yaw" ile reddediliyordu.
- Referans akışı: Gemini/Manus öneri → `gh api repos/...` ile varlık+lisans doğrulama → Repomix → EVREN özeti → yazıcıya ver. Gemini'nin önerdiği repoların çoğu UYDURMA çıktı (6'dan 5'i, 8'den 0'ı farklı turlarda) — gh doğrulaması şart.
- `kontrol.py` kapısı: notsuz fonksiyon, uydurma kaynak yolu ve izinsiz silmeyi yakalar.
- Haiku alt ajanı (model haiku, effort low, "caveman full" önek): Godot'u kendisi koşabildiği için düzeltme turlarında Codex'ten verimli.
- EVREN `deepseek-v4.1-flash` güvenilir; `kod_hazirla.py` ilk denemede geçerli diff üretti.
- Kullanıcıya karar soruları AskUserQuestion ile seçenekli sorulunca hızlı ilerledi.

## Ne işe yaramadı (tekrarlama)
- Codex'e kod yazdırıp testi Codex'e bırakmak: sandbox'ında Godot yok ("Erişim engellendi"); bir turda main.gd'nin %77'sini sildi ve testleri de buna uydurdu.
- Yalnız headless testlere güvenmek (yukarıdaki olaylar).
- `glm-5.3`: sık "model dolu" (503) ve 15 dk cevapsız takılma → `kod_hazirla.py`'de son sırada.
- Gemini API anahtarları: gün içinde 429/402 kota → Gemini web'e düş.
- Manus web: gönderim çalışıyor ama sohbet paneli bazen DOM'a hiç çizilmiyor → okuma güvenilmez; Manus metni ~1700 karakterden uzunsa gönderilmiyor.
- Var olan bir `yedek/` klasörünün üstüne kopyalamak (bir kez oldu) → artık git var, klasör yedeği gerekmez.
- Kod içinde silinen özelliğin testlerini de silip "PASS" demek.

## Sonraki adımlar
1. **Faz 2'yi bitir** (Haiku'ya, aynı kurallarla; ATDD `artifacts/yaratik-zihni/atdd.md`, plan `.../plan.md`):
   - Çelişen testler (evren AC_S1↔AC_18, AC_S5↔AC_14): birebir Dictionary eşitliği yerine "zorunlu anahtarlar var ve doğru" kontrolü; AC_S5'in ek anahtarları (pending, resources_released, game_blocked) çıktıda olsun.
   - Faz 1'deki kararsız zamanlama testleri (0,149 vs 0,15): 1e-3 tolerans / enjekte zaman; 3 kez üst üste FAIL 0.
   - **Dalga sistemi**: dalga N'de 4+2N yaratık, hepsi ölünce 5 sn ara, HUD "Dalga N"; dalga başında `evren_komutan` arka planda, geç cevap sonraki dalgaya (`KOMUTAN_GEC_CEVAP`).
   - EVREN anahtarı ortam değişkeni adı **`EVREN_LLM_API_KEY`** (Haiku yanlışlıkla `EVREN_API_KEY` yazdı), yoksa `~/.config/evren/api_key`; base URL `https://evren-llmapi.ssyz.org.tr/v1`, model `deepseek-v4.1-flash`. Anahtar ASLA koda/loga yazılmaz; yoksa `KOMUTAN_DEVRE_DISI reason=anahtar_yok`.
   - Düşünce metni gerçek oyunda Label3D ile kafanın üstünde; gerçek sahne testinde 5 sn içinde en az bir yaratık düşünce kodu üretsin; **host'un kendi oyuncusu da algılansın**.
   - Bitince: testler, kapı (silme 0, main.gd ≥1548), gerçek iki kişilik koşu (log 0 hata) + kare; sonra commit.
2. Faz 1 açık hile boşluğu: host konum/koşu hızı denetimi (ayrı ATDD turu önerilir).
3. Görsel tasarım turu (ertelendi): soluk palet, toon shader + dış çizgi (Godot Shaders "Ultimate/Flexible Toon Shader", MIT), dojo yerine artık gerek yok.
4. `kod_hazirla.py`'yi bu projede gerçek bir görevle ilk kez kullan (git deposu hazır; `.kod_hazirla/` gitignore'da).
5. İsteğe bağlı: kullanıcı claude-mem kurdu (Codex bağlantısı `codex` PATH'te olmadığı için kurulamadı); ECC/Karpathy/i-have-adhd/agent-skills kurulum komutları verildi, kurulup kurulmadığı bilinmiyor.

## Kullanıcı tercihleri (kalıcı)
- Türkçe; **caveman zorunlu** (global CLAUDE.md). Kısa ve net yaz.
- Codex `low` seviyede kalsın; Codex kotası dolunca Haiku (effort low, caveman).
- Sıfırdan kod yazdırma: önce GitHub'da çalışan örnek bul (referans-kod skill'i), her fonksiyona `# Uyarlandı:` notu.
- Araştırma/özet işlerini harici YZ'lere ver (EVREN, Gemini, ChatGPT, Manus, Perplexity); Instagram'daki YZ/tasarım hesaplarını da tara (REFERANSLAR.md).
- Tek hafıza sistemi claude-mem; ECC hafızası kapalı kalmalı.
- İlgili skill'ler: `ai-araclari` (bölüm 3b–3f web YZ'leri, 4 kod hazırlayıcı), `atdd` ("Onaydan sonra: uygulama aşaması"), `referans-kod`, `pipeline`.
