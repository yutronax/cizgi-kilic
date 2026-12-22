WEB_TARAMA: artifacts/yaratik-dovus/tarama-harita.md
REFERANS: https://developers.google.com/gemini-code-assist/docs/review-github-code

# PR1: Gemini Code Assist PR akışına geçiş (kullanıcı kurdu: yutronax/cizgi-kilic)
Yeni akış: kod işleri master'a doğrudan değil, dal + PR ile gider; inceleme Gemini Code Assist'in PR yorumları.
Yap:
1. `araclar/hooks/pre-commit`: master/main dışındaki dallarda web incelemesi şartını atla (inceleme PR'da yapılır); master'a doğrudan godot/ commit'inde eski kural aynen. Testler (Godot) yine her dalda commit öncesi koşulmalı mı — mevcut davranışı koru.
2. `araclar/pr_ac.sh <dal-adı> "<başlık>"`: mevcut sahnelenmiş değişikliklerden dal oluştur, commit et (mesaj argümanı), `git push -u origin <dal>`, `gh pr create --base master --title ... --body ...` (gövdede test sonucu satırı + "🤖 Generated with [Claude Code](https://claude.com/claude-code)"). PR URL'sini yazdır.
3. `araclar/pr_yorumlar.sh <pr-no>`: `gh pr view <no> --comments` ve `gh api repos/{owner}/{repo}/pulls/<no>/comments` ile Gemini (gemini-code-assist[bot]) yorumlarını `artifacts/pr/<no>-yorumlar.md`'ye yazsın; stdout'a yalnız yorum sayısı ve önem dağılımı (critical/high/medium/low varsa).
4. `AGENTS.md` ve `DURUM.md` kurallarına ekle: "Kod işi = dal + PR (araclar/pr_ac.sh); Gemini yorumları araclar/pr_yorumlar.sh ile okunur, critical/high düzeltilir; master'a birleştirme yalnız kullanıcı onayıyla (`gh pr merge` Claude/Codex tarafından kullanıcı onayı olmadan YASAK)."
5. Deneme: yalnız bu araç değişiklikleriyle `araclar/pr_ac.sh arac/pr-akisi "araçlar: Gemini Code Assist PR akışı"` → PR aç; 3 dk bekleyip `araclar/pr_yorumlar.sh <no>` çalıştır (Gemini yorum yazdı mı?). Birleştirme YAPMA.
Rapor yalnız: `PR: <url>`, `GEMINI_YORUM: <sayı / yok>`, `KANCA: master dışında inceleme atlanıyor (evet/hayır)`.
