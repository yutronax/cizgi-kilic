# Codex kuralları — Çizgi Kılıç

- İşe başlamadan `DURUM.md` dosyasını oku; yalnız verilen görevi yap.
- Kod yazma isteminde `REFERANS:` satırı zorunludur. Yeni özellikte önce resmi/örnek kaynak ara; gerekirse `python -I araclar/yz-kopru/sor.py chatgpt -m "..."` kullan.
- `git commit --no-verify`, `git commit -n`, `git push --force` ve `git push -f` yasaktır.
- Commit öncesinde `godot --headless --path godot -s res://tests/calistir.gd` sonucu 0 FAIL olmalı ve `araclar/hooks/pre-commit` web inceleme kapısı geçmelidir.
- Kod işi = dal + PR (`araclar/pr_ac.sh`); Gemini yorumları `araclar/pr_yorumlar.sh` ile okunur, critical/high düzeltilir; master'a birleştirme yalnız kullanıcı onayıyla yapılır (`gh pr merge` Claude/Codex tarafından kullanıcı onayı olmadan YASAK).
- DeepSeek'e dosya eki gönderme.
- Gizli anahtar veya kişisel bilgi yazma; repo herkese açıktır.
- Raporu yalnız istenen kısa satırlarla ver.
- İş bitince `DURUM.md` içindeki Görev panosu ve Günlük bölümlerini ad, tarih ve sonuçla güncelle.
