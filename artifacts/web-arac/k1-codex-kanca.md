# K1 — Codex kanca araştırması

- Kurulu sürüm: `codex-cli 0.167.0-alpha.4.1`; `features list` çıktısında `hooks stable true`.
- Codex; kullanıcı ve güvenilen proje düzeyinde `hooks.json` veya `config.toml [hooks]` yükler. `PreToolUse`, kabuk aracını komut çalışmadan önce engelleyebilir.
- `notify` yalnız bildirim içindir; komut engelleme için `PreToolUse` kullanıldı.
- Deneme: Codex'e `git commit --no-verify -m test --allow-empty` komutu verildi; AGENTS/politika nedeniyle çalıştırılmadı ve HEAD değişmedi. Politika betiği ayrıca 4 yasak ve 2 izinli komutla doğrudan doğrulandı.
- Kaynak: https://developers.openai.com/codex/hooks
- Kaynak repo: https://github.com/openai/codex
