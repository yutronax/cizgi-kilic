# YZ araçları

Linux/macOS: `sh araclar/yz-global/kur.sh`; Windows: `powershell -File araclar/yz-global/kur.ps1`.
Kurulum dosyaları `~/.yz-araclar` altına kopyalar ve boşsa global `core.hooksPath` ayarını yapar.

Repo kökündeki isteğe bağlı `.yz-araclar.json` alanları:

- `artifacts_dizini`: inceleme kayıtlarının kökü (varsayılan `artifacts`).
- `durum_dosyasi`: proje durum dosyası (varsayılan `DURUM.md`).
- `inceleme_yollari`: web inceleme kapısına giren yollar.
- `ek_pre_commit`: repoya özel ek kontrol betiği.

Kaldırma: `sh ~/.yz-araclar/kaldir.sh`. Yalnız ilgili global Git ayarı kaldırılır; dosyaları kullanıcı siler.
