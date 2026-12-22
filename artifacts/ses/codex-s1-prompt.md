WEB_TARAMA: artifacts/ses/tarama-ses.md
REFERANS: https://github.com/insideout-andrew/godot-audio-manager (MIT; oynatıcı havuzu fikri)

# S1: Sesleri oyuna bağla
Dosyalar hazır: `godot/assets/ses/*.wav` ve `ortam_ruzgar_gece.ogg`. Ad biçimi `<olay>_<no>.wav`. Dosyaları değiştirme, silme, yeniden adlandırma.

Yap:
1. Yeni `godot/ses.gd`: olay adına göre varyantları yükler, rastgele varyant seçer (aynı varyant art arda gelmez), hafif perde farkı (0,95–1,05), sınırlı `AudioStreamPlayer3D` havuzu (en çok 24, dolunca en eskiyi kullan). Eksik ses dosyası oyunu durdurmaz; sessiz geçer.
2. Olaylar:
   - `kilic_savur`: saldırı animasyonu başlayınca
   - `kilic_isabet`: oyuncunun vuruşu yaratığa hasar verince
   - `yaratik_isirik`: yaratık darbesi oyuncuya hasar verince
   - `yaratik_fark_etti`: yaratık hedefsizken hedef edinince; yaratık başına en az 6 sn ara
   - `yaratik_hirilti`: canlı yaratıkta rastgele 5–12 sn arayla; aynı anda en çok 3
   - `yaratik_olum`, `oyuncu_olum`: ölünce bir kez
   - `ayak_tas`: oyuncu yürürken/koşarken, koşuda daha sık; dururken yok
   - `ortam_ruzgar_gece`: döngülü, kısık, konumsuz
3. Ağ: her eş her olayı tam bir kez duyar. Var olan durum paketi/RPC'den türet; hasar yetkisi hostta kalır, yeni hile yüzeyi açma. Ses yalnız sunumdur, oyun mantığını değiştirmez.
4. Başsız (headless) koşuda hata/uyarı üretme, düğüm sızdırma.
5. `godot/tests/calistir.gd` içine regresyon vakaları: her olay için en az bir varyant yükleniyor; art arda aynı varyant yok; havuz sınırı aşılmıyor; ölüm sesi bir kez; dururken adım yok; eksik dosyada çökme yok. Tüm takım 0 FAIL.

Sınır: yalnız `godot/ses.gd`, `godot/main.gd`, gerekirse `godot/dovus.gd` ve `godot/tests/calistir.gd`. Depoda commitlenmemiş başka değişiklikler var; onları geri alma. DURUM.md ve belgelere dokunma. Commit ETME.
Rapor 2-3 satır: `DOSYALAR:`, `TEST:`, `NOT:`.

Tarama kararı (Gemini + ChatGPT ortak; satırları kodda doğrula):
- savurma → `savur()` RPC içinde; isabet → `isabet_goster()`, yaratık ölümü → `olum_goster()`; son ikisinde `_event_ilk_uygulama` SONRASI.
- yaratık ölüm sesi yaratık silinince kesilmesin (bağımsız oynatıcı); ölümcül vuruşta yalnız ölüm + isabet, ayrı hasar sesi yok.
- oyuncu ölümü: yalnız canlı→ölü geçişinde; `durum()` tekrarları yeniden çalmaz.
- adım: her eş kendi ekranındaki oyuncu animasyonundan üretir, RPC yok.
- `dovus_iste`, `_temas_coz`, `dovus.gd` içinde ses çalma.
