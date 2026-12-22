WEB_TARAMA: artifacts/yz-global/tarama-kopru-kok.md
REFERANS: YOK - repoya özel küçük yol/kök düzeltmesi; mevcut ayar.py repo_koku deseni kullanılacak

# G3: Global araçlar proje kökünü yanlış buluyor
Kaynak: `araclar/yz-global/` (global kopya `~/.yz-araclar` buradan `kur.sh` ile kurulur). `yz-kopru` iki yerde var: `araclar/yz-kopru/` ve `araclar/yz-global/yz-kopru/`; ikisini aynı tut.

Kanıtlanmış hatalar:
A. `yz-kopru/sunucu.py` ve `sor.py`: `KOK = parents[2]` globalde kullanıcı klasörü oluyor; projedeki `artifacts/...` çıktısı 400 OUTPUT_PATH_REJECTED alıyor.
B. `yz-global/agac_ozeti.py`: `KOK = dirname(dirname(__file__))` globalde git reposu değil; git hatası yutuluyor, özet hep boş SHA-1 `da39a3ee5e6b`. Commit kapısı eski onayı her içeriğe geçerli sayıyor. Yol da `godot`a sabit.
C. `web_tarama.py hazirla`: alt süreç hata verse de çıkış 0; `--grep` yolu `godot`a sabit.

Yap:
1. sor.py: proje kökünü çalışılan dizinin git kökünden bul, isteğe `kok` ekle. Git reposu yoksa eski varsayılan.
2. sunucu.py: tek sunucu çok projeye hizmet eder. Çıktı yalnız `<kok>/artifacts` altında olabilir; `kok` mutlak, var olan ve `.git` içeren dizin olmalı. `..`, sembolik bağ kaçışı, başka kök reddedilsin. Hedef soru anında kimlik doğrulamalı istekten belirlenip saklansın; tarayıcı uzantısının cevap isteğindeki `cikti`/`kok` hedefi DEĞİŞTİREMESİN. Zaman aşımı ve `.hata.txt` aynı saklı hedefi kullansın. Anahtar ve origin denetimini gevşetme. `kok`suz eski istek çalışmaya devam etsin.
3. sor.py HTTP hatasında sunucunun `kod`/`hata` alanını yazsın (yalnız "400" değil).
4. agac_ozeti.py: `ayar.py` ile repo kökü ve `inceleme_yollari` (boşsa tüm repo). git hatasında sıfır olmayan çıkış; değişiklik yoksa boş SHA yerine açık hata. Çalışma ağacı ile staged aynıysa özet eşit kalsın. `python -I` altında çalışsın (sys.path).
5. pre-commit ve web_inceleme.py: özet boş/hatalı ya da `da39a3ee5e6b` ise ONAY kabul etme, kaydetme.
6. web_tarama.py hazirla: alt süreç kodunu döndür; `--grep` yolları `inceleme_yollari`.
7. Testler (`araclar/yz-global/tests`, `araclar/yz-kopru/tests`): iki ayrı geçici repo aynı sunucuyla kendi artifacts'ına yazar; repo dışı/`..`/bağ kaçışı 400; cevapta sahte `cikti` yok sayılır; içerik değişince özet değişir; globalden çalışınca doğru repo; git hatası kapıyı kapatır; hazirla hata kodu.

Sınır: `godot/` altına DOKUNMA (başka yazıcı çalışıyor). `~/.yz-araclar`a yazma, kur.sh çalıştırma, çalışan sunucu.py sürecini sonlandırma; testte ayrı port kullan. DURUM.md/belgelere dokunma. Commit ETME.
Rapor: `DOSYALAR:`, `TEST:`, `NOT:`.
