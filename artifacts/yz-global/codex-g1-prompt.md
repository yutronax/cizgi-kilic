# G1 — YZ araçları ve kancaları global kurulum

WEB_TARAMA: artifacts/yz-global/tarama-g1.md
REFERANS: YOK - bu repodaki kendi araçlarımızın taşınması; dış örnek gerekmiyor, mevcut kod referans

## Amaç
`araclar/` altındaki YZ araçları ve git kancaları her git reposunda çalışsın. Tek komutla kullanıcı klasörüne (`~/.yz-araclar`) kurulsun.

## Kapsam
- yz-kopru (sunucu.py, sor.py, uzanti/), codex_calistir.sh, agy_calistir.sh, yazici_kisa.txt, web_tarama.py, tarama_denetle.py, web_inceleme.py (+ web_inceleme_calistir.js), hooks/pre-commit, hooks/claude_kod_kilidi.py, pr_ac.sh, pr_yorumlar.sh.
- Oyuna özgü olanlar (kare_kontrol.py, video_kontrol.sh, Godot test adımları) global çekirdeğe girmez.

## İstenen
1. Tarama dosyasındaki projeye özgü sabitleri kaldır: `KOK` artık betiğin konumu değil, çalışılan reponun kökü (`git rev-parse --show-toplevel`). Araç dosyaları `YZ_ARACLAR` (varsayılan `~/.yz-araclar`) altından bulunsun.
2. `artifacts/` yolu, DURUM.md, Godot vb. sabitler proje başına ayarlanabilir olsun: repo kökünde isteğe bağlı `.yz-araclar.json` (ör. `artifacts_dizini`, `durum_dosyasi`, `ek_pre_commit` = projeye özgü ek kontrol betiği). Dosya yoksa makul varsayılan.
3. pre-commit: genel kısım global; projeye özgü kontroller (Godot testleri vb.) `ek_pre_commit` ile çağrılsın. Bu repoda Godot kontrolü `araclar/hooks/proje-pre-commit` gibi bir dosyaya taşınsın ve `.yz-araclar.json` ile bağlansın — bu repodaki davranış DEĞİŞMESİN.
4. `araclar/yz-global/kur.sh` (ve Windows için `kur.ps1`): dosyaları `~/.yz-araclar`'a kopyalar, `git config --global core.hooksPath ~/.yz-araclar/hooks` yapar, mevcut global hooksPath varsa üzerine yazmadan uyarır. `kaldir.sh` geri alır.
5. Bu repodaki eski çağrılar (`sh araclar/codex_calistir.sh ...`) çalışmaya devam etsin (ince sarmalayıcı yeterli).
6. Testler: yz-kopru'nun 64 testi geçmeye devam etsin; yeni kur/yol çözümleme için birim test ekle (geçici dizinde sahte git repo).
7. `araclar/yz-global/README.md`: kurulum, `.yz-araclar.json` alanları, kaldırma — kısa.

## Yapma
- Gizli anahtar, kişisel bilgi yazma. Kullanıcının global git config'ini testlerde değiştirme (testler geçici HOME kullansın).
- Kur betiğini çalıştırma; yalnız yaz ve test et.
- DURUM.md / AGENTS.md'ye dokunma.

## Bitince
Değişen dosyalar + test komutu ve sonucu, kısa.
