Bu repoya global YZ araçlarını (C:/Users/kuyus/.yz-araclar) bağla. Araçlar zaten kurulu; global git core.hooksPath = C:/Users/kuyus/.yz-araclar/hooks. Kurulum betiğini tekrar çalıştırma, global git ayarını değiştirme.

1. Kontrol: `ls C:/Users/kuyus/.yz-araclar` ve `git config --global --get core.hooksPath` çıktısını göster. Yoksa dur, bana söyle.
2. Repoyu tanı: dil/çatı, test komutu, kaynak kod klasörleri. Kısa özetle.
3. Repo köküne `.yz-araclar.json` yaz:
   {
     "artifacts_dizini": "artifacts",
     "durum_dosyasi": "DURUM.md",
     "inceleme_yollari": ["<kaynak kod klasörleri, ör. src>"],
     "ek_pre_commit": "araclar/hooks/proje-pre-commit"
   }
4. `araclar/hooks/proje-pre-commit` oluştur (POSIX sh, çalıştırılabilir): bu reponun test komutunu koşsun, başarısızsa exit 1. Test yoksa yalnız `exit 0`.
5. `DURUM.md` yoksa oluştur: proje adı, Görev panosu, Günlük bölümleri (boş şablon). `artifacts/` klasörünü oluştur (.gitkeep).
6. `AGENTS.md` / `CLAUDE.md` yoksa kısa ekle: "İş başı DURUM.md oku, iş sonu pano+günlük güncelle. Kodu Codex yazar: `sh C:/Users/kuyus/.yz-araclar/codex_calistir.sh <istem.md> <cikti.md>` (istemde `WEB_TARAMA:` ve `REFERANS:` satırları zorunlu; tarama: `python -I C:/Users/kuyus/.yz-araclar/web_tarama.py deepwiki --gorev artifacts/<gorev> --ad <ad> --soru \"...\"`). Kota dolarsa `C:/Users/kuyus/.yz-araclar/agy_calistir.sh`."
7. Doğrula: boş bir değişiklikle `sh C:/Users/kuyus/.yz-araclar/hooks/pre-commit` çalıştır, çıktıyı göster. Hata varsa nedenini yaz, kendin global dosyaları düzeltme.
8. Commit etme; değişen dosyaları listele, onay iste.
