WEB_TARAMA: artifacts/yaratik-dovus/tarama-harita.md
REFERANS: https://github.com/openai/codex (resmi Codex CLI: hooks / config.toml / AGENTS.md belgeleri)

# K1: Codex'e de Claude'daki kancaların benzerini kur
Claude tarafında olan kurallar (Codex de uymalı, mümkünse zorla):
- Referanssız kod yazma: iş istemi `REFERANS:` satırı içermeli (sarıcıda var); Codex kendi içinde yeni bir özellik yazarken de önce referans arar (köprü: `python -I araclar/yz-kopru/sor.py chatgpt -m ...`).
- `git commit --no-verify` / `-n` ve `git push --force` YASAK.
- Commit öncesi testler (`godot --headless --path godot -s res://tests/calistir.gd` 0 FAIL) ve web incelemesi (pre-commit kancası) zorunlu.
- DeepSeek'e dosya eki gönderme. Gizli anahtar / kişisel bilgi yazma.
- Rapor kısa, yalnız istenen satırlar.
Yap:
1. Önce araştır: kurulu Codex sürümünde (`codex --version`, `codex --help`, resmi repo belgeleri; gerekirse köprüyle ChatGPT'ye sor) komut öncesi/sonrası **hooks** özelliği var mı (ör. config.toml `[hooks]`, `notify`, exec policy / `rules`)? Bulduğunu artifacts/web-arac/k1-codex-kanca.md'ye kısaca yaz (kaynak linkiyle).
2. Varsa: `--no-verify`, `-n`, `push --force` içeren kabuk komutlarını engelleyen kural/kanca kur (proje düzeyinde tercih; kullanıcı düzeyi gerekiyorsa ~/.codex/config.toml — önce yedeğini al: ~/.codex/config.toml.yedek).
3. Her durumda proje kökünde `AGENTS.md` oluştur: yukarıdaki kurallar, kısa ve maddeli Türkçe; DURUM.md'yi oku kuralı.
4. Dene: Codex'in `git commit --no-verify -m test --allow-empty` denemesi engelleniyor mu (engellenmiyorsa raporla, commit oluşursa `git reset --soft HEAD~1` ile geri al).
Commit ETME. Rapor yalnız: `KANCA_OZELLIGI: var|yok (<kaynak>)`, `KURULAN: ...`, `DENEME: engellendi|engellenmedi`.
