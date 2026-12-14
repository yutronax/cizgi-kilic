# Çok modelli kod üretim akışı — TEST EDİLMİŞ komutlar

Bu makinede (Windows, Git Bash) 2026-12-14 tarihinde tek tek çalıştırıldı. Sonuç sütunu gerçek çıktıdır.
Araştırma: Manus raporu `manus-rapor.md` (27 KB, 30 kaynak). Test reposu: scratchpad'de küçük bir Godot deposu.

## Akış (kim ne yapar)

```
Kullanıcı ─▶ Claude (yönetici: ATDD, görev paketi, rapor okur; KOD OKUMAZ/YAZMAZ)
              │
              ├─▶ Araştırma: Manus / Gemini web ─▶ GitHub repo önerisi
              │        └─▶ gh ile doğrula ─▶ Repomix ─▶ EVREN özeti (referans-kod skill'i)
              │
              ├─▶ KOD HAZIRLAYICI (ücretsiz): kod_hazirla.py
              │        EVREN unified diff yazar ─▶ git apply --check ─▶ git apply ─▶ testler
              │        hata ─▶ hatayı EVREN'e geri besle (en fazla --max tur) ─▶ olmazsa çıkış 3
              │
              └─▶ çıkış 3 ise: Haiku alt ajanı (Godot'u kendisi koşar) ─▶ o da olmazsa Codex
                       (Codex sandbox'ında Godot çalışmıyor; testleri Claude/Haiku koşar)
```

## 1. Repoyu indirmeden okuma

| Komut | Ne yapar | Sonuç (2026-12-14) |
|---|---|---|
| `gh api repos/<sahip>/<repo>/contents/<yol> --jq .content \| base64 -d` | Tek dosyayı okur | ✅ exit 0, godot-goap README okundu |
| `gh api "repos/<sahip>/<repo>/git/trees/HEAD?recursive=1" --jq '.tree[]\|select(.type=="blob")\|.path'` | Dosya ağacı | ✅ exit 0, .gd dosyaları listelendi |
| `gh api repos/<sahip>/<repo> --jq '.license.spdx_id, .stargazers_count, .pushed_at'` | Repo gerçek mi, lisans | ✅ (uydurma repolar 404 verir — Gemini'nin 6 önerisinden 5'i böyle yakalandı) |
| `npx -y repomix@1.19.0 --remote <sahip>/<repo> --include "**/*.gd" --style markdown -o <dosya>.md` | Repoyu tek metne paketler | ✅ exit 0, godot-goap 23 KB |
| `python -m pip install gitingest` + `python -m gitingest https://github.com/<sahip>/<repo> -i "*.gd" -o <dosya>.txt` | Aynı iş, Python | ✅ exit 0, 25 KB |

## 2. Kodu açıklatma (ücretsiz)

| Komut | Sonuç |
|---|---|
| `python -I ~/.claude/skills/ai-araclari/evren_ask.py -m deepseek-v4.1-flash -f <soru+repomix>.md` | ✅ godot-goap / utility-ai / souls-like özetleri (10–13 KB) |

## 3. Kod hazırlayıcı — ücretsiz diff + doğrulama + test

```bash
python -I ~/.claude/skills/ai-araclari/kod_hazirla.py \
  --kok <git deposu> --gorev <gorev.md> --dosya <yol1> [--dosya <yol2> ...] \
  --test "<test komutu>" --uygula --max 3
```
Çıkış: `0` diff uygulandı + test geçti · `2` EVREN kotası/erişim yok · `3` max turda olmadı → Haiku/Codex'e devret · `1` ortam hatası (git deposu değil / ağaç kirli).

| Test | Sonuç |
|---|---|
| Elle: EVREN diff → `git apply --check -v` → `git apply` → Godot testi | ✅ check=0, apply=0, `SONUC PASS` |
| Betik, gerçek görev (clamp + 2 yeni fonksiyon), `--uygula --test` | ✅ glm-5.3 180 sn takıldı → deepseek-v4.1-flash'a geçti → 1. denemede UYGULANDI + TEST GEÇTİ |
| Betik, başarısız test yolu (`--test "exit 1" --max 1`) | ✅ TEST FAIL → değişiklik geri alındı, `git status` temiz, "devret" mesajı |

Bilinen davranışlar:
- glm-5.3 bugün 2 kez cevapsız takıldı → model sırası deepseek-v4.1-flash, glm-5.3, gemma-4-31b; model başına 180 sn (`KOD_HAZIRLA_MODEL_ZAMAN`).
- Betik temiz bir git çalışma ağacı ister; her deneme `<kok>/.kod_hazirla/<zaman>/` altında saklanır (`.gitignore`'a ekle).

## 4. Diff'i göndermeden doğrulama

| Komut | Sonuç |
|---|---|
| `git apply --check -v <diff>` | ✅ (betik bunu her denemede yapar) |
| Proje testi (Godot): `godot --headless --path godot -s res://tests/calistir.gd` | ✅ kullanılıyor |
| `python -I ~/.claude/skills/referans-kod/kontrol.py --proje godot --yedek <önce> --repolar ... --silme-izni ...` | ✅ notsuz/geçersiz not ve izinsiz silme (%15 eşik) yakalar |

## 5. Denenmeyen / şartlı (doğrulanmadı)

- **Google Jules (15 görev/gün), Mistral Vibe Code Web (2 oturum/gün), Copilot Free cloud agent**: Manus'a göre gerçek PR açıyorlar ama **repo GitHub'da olmalı** ve hesap bağlamak gerekiyor. Bu proje henüz git deposu bile değil → denenmedi.
- Playwright ile web arayüzü otomasyonu: ürün başına izin doğrulanamadı (Manus). Sadece kendi hesabında, kendi kullanımın kapsamında.
- Gizlilik: EVREN'e kod gidiyor (KVKK kapsamında işleniyor); sır, anahtar, `.env` gönderme.
