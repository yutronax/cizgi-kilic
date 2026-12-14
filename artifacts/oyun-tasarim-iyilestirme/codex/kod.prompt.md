ROLÜN: pipeline'ın `code-copilot` adımı (GREEN). Önkoşullar hazır: artifacts/oyun-tasarim-iyilestirme/atdd.md, plan.md (sondaki "Açık Soruların Cevapları" dahil), test_diff.md ve godot/tests/calistir.gd. Bunları oku ve plan.md'ye göre uygulamayı yaz: saf yardımcılar (godot/kamera_mantigi.gd, efekt_butcesi.gd, varlik_secimi.gd vb.), godot/main.gd entegrasyonu ve blender/varliklar.py model/arena iyileştirmeleri.

Mevcut RED çıktı (headless koşu):
FAIL kamera_yardimcisi_yuklenir: eksik dosya: res://kamera_mantigi.gd
FAIL efekt_butcesi_yuklenir: eksik dosya: res://efekt_butcesi.gd
FAIL varlik_secimi_yuklenir: eksik dosya: res://varlik_secimi.gd
FAIL kesim_dogrula_api / kesim_az_nokta_api: eksik API: _kesim_dogrula
FAIL feature_flag_api / feature_flag_kapatma_api: eksik API: _ozellik_bayraklari
FAIL visual_rpc_ret_api: eksik API: _gorsel_rpc_dogrula
SCRIPT ERROR: Invalid call. Nonexistent function 'get_rpc_config' in base 'Node3D (main.gd)'.
→ Son satır testteki bir hata: Godot 4.8'de Node üzerinde get_rpc_config yok (Script.get_rpc_config() var: get_script().get_rpc_config()). Testte yalnız bu API çağrısını düzelt; testin neyi doğruladığını değiştirme ve test_diff.md'ye not düş.

Kurallar:
- Mevcut çalışan özellikleri bozma: ENet host/katıl, --host/--join/--demo, _kol_ik ve eklem sınırları, koşma/atılma, görüş konisi (koni dışı düşman görünmez kalır), X kombo, host otoritesi, menzil doğrulaması. Blender düğüm adları (Omuz_R/L, Dirsek_R/L, El_R/L, Kalca_R/L, Govde, UstKol, OmuzTop) ve kol/katana uzunlukları korunur.
- Hit-stop ve kamera yalnız yerel sunum; _sunucu_adim durmaz.
- Görsel olay RPC'leri "authority"; log metinleri atdd.md ile birebir.
- --demo-kose argümanı ekle (host oyuncuyu deterministik olarak bir köşeye yürütür).
- GDScript: Variant'tan := ile tip çıkarımı yapma.
- Godot'u ÇALIŞTIRABİLİRSİN (yalnız headless test için): "C:\Users\kuyus\AppData\Local\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.8-stable_win64_console.exe" --headless --path godot -s res://tests/calistir.gd — tüm testler PASS ve çıkış 0 olana kadar düzelt. Çalıştıramazsan bunu açıkça yaz. Blender'ı çalıştırma.
- yedek/ klasörüne dokunma.

Bitince: değişen/eklenen dosyalar, AC → yer eşlemesi, son test çıktısının özeti, uygulanamayan AC'ler ve nedenleri.
