WEB_TARAMA: artifacts/yaratik-dovus/tarama-harita.md

Görev P1: araclar/ altındaki yapay zekâ akışını HER PROJEDE çalışan genel pakete çevir. Oyun koduna (godot/) DOKUNMA. Mevcut araclar/ betiklerini bozma (bu proje çalışmaya devam etmeli); yeni paketi repo kökünde `yz-paket/` klasörüne yaz.

Paket içeriği (yz-paket/):
- `araclar/`: agac_ozeti.py, web_inceleme.py, web_tarama.py, tarama_denetle.py, kare_kontrol.py, codex_calistir.sh, agy_calistir.sh, video_kontrol.sh, yazici_kisa.txt, agy_izin.json — araclar/ altındakilerin kopyası ama projeden bağımsız:
  - Proje kökü = çalışılan dizinin `git rev-parse --show-toplevel`'ı (betiğin kendi yeri değil).
  - Projeye özel her şey proje kökündeki `.yz-paket.json` ayar dosyasından okunur (ortak `ayar.py` modülü): `kod_klasorleri` (ör. ["godot"]), `kod_uzantilari` (ör. [".gd",".gdshader",".gdshaderinc",".tscn",".tres"]), `test_komutu`, `repo` (deepwiki için, boş olabilir), `gorev_klasoru` (varsayılan "artifacts"), `video_komutu` (boşsa video_kontrol "video desteği yok" der). Ayar yoksa anlaşılır hata ver.
  - Şu sabitler ayardan gelsin: "godot" klasörü, uzantı listeleri, REPO="yutronax/cizgi-kilic", "artifacts" yolları, video_kontrol'daki godot komutu.
- `hooks/pre-commit` ve `hooks/claude_kod_kilidi.py`: aynı kurallar, ayardaki klasör/uzantılarla. pre-commit paket betiklerini paketin kendi yerinden çağırsın.
- `sablon/`: CLAUDE.md (ajan talimatı, bu repodakinin genel hâli), DURUM.md (boş pano + Günlük + Kurallar: yazıcı sırası Codex → agy → Haiku, web modeli sınıflandırması, video kontrolü, inceleme ≤3 tur — bu repodaki DURUM.md kurallar bölümünden genelleştir), .yz-paket.json örneği, .claude/settings.json (kod kilidi kancası `python -I "$HOME/.claude/yz-paket/hooks/claude_kod_kilidi.py"`), .amp/plugins/okur-koruma.ts (repodakinin kopyası).
- `kur.sh`: (1) paketi `~/.claude/yz-paket/` altına kopyalar/günceller; (2) `kur.sh <proje_yolu>` verilirse o projeye: şablonları YOKSA kopyalar (var olanın üzerine yazmaz, yalnız uyarır), `git config core.hooksPath "$HOME/.claude/yz-paket/hooks"` ayarlar, `.yz-paket.json` yoksa örneği koyar ve doldurulmasını söyler.
- `BENIOKU.md`: kısa kullanım (kurulum, ayar alanları, komutlar).

Kabul: `sh yz-paket/kur.sh` hatasız; geçici bir boş git deposunda `kur.sh <yol>` şablonları kurar; paket betikleri bu repoda `.yz-paket.json` (godot ayarlarıyla, repo köküne de koy) ile `python -I yz-paket/araclar/agac_ozeti.py` mevcut araclar/agac_ozeti.py ile AYNI değeri üretir. Gizli anahtar/kişisel bilgi yazma.
Rapor en çok 5 satır.
