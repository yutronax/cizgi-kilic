WEB_TARAMA: artifacts/ses/tarama-ses.md
REFERANS: https://github.com/insideout-andrew/godot-audio-manager (MIT; oynatıcı yaşam döngüsü)

# S1b: Çıkışta sızan ortam sesi test takımını kırıyor
Kanıt: `godot --headless --verbose --quit-after 300 --path godot -s res://tests/calistir.gd -- --test-suite=dovus_sahne --test-case=1`
çıkışta `ERROR: 2 resources still in use at exit`; sızan: `ortam_ruzgar_gece.ogg` (AudioStreamOggVorbis + AudioStreamPlaybackOggVorbis). S1 öncesinde yoktu (406/0). Bu ERROR yüzünden `cikis_sayim`, `dovus_sahne_sayim`, `dovus_v2_sayim` FAIL.
Yap:
1. `godot/ses.gd` (gerekirse `main.gd`): başsız sürücüde (`DisplayServer.get_name() == "headless"`) gerçek oynatma başlatma; ayrıca normal çıkışta tüm oynatıcıları durdurup stream'lerini bırak. Oyunda ses çalmaya devam etmeli.
2. Testleri gevşetme, sayım denetimini veya ERROR filtresini değiştirme. Mantık testleri (varyant, havuz, bir kez) başsızda da gerçek kararı ölçsün.
3. Yukarıdaki komut 0 ERROR/0 leak vermeli. Sonra TÜM takımı sonuna kadar koş; son satır `PASS n / FAIL 0` olmadan bitti deme.
Başka değişiklikleri geri alma. DURUM.md/belgelere dokunma. Commit ETME.
Rapor: `KOK_NEDEN:`, `TEST:` (son satırı aynen yaz), `NOT:`.
