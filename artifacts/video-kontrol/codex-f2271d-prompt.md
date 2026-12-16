WEB_TARAMA: artifacts/yaratik-dovus/tarama-harita.md

F2.27.1 4. tur. Önceki tur Hips kilidini kaldırdı ama kanıt testleri hâlâ kalıyor (sen Godot'u sandbox'ta çalıştıramıyorsun, sonucu ben koştum):
FAIL t1_vaka_10: T1_YURU_SOL_UST_BACAK_POZU_DEGISIR: beklenen=[true, "yuru", true] gercek=[false, "yuru", false]
FAIL t1_vaka_11: T1_IDLE_SOL_UST_BACAK_POZU_DEGISIR: beklenen=[true, "idle", true] gercek=[false, "idle", false]

Bu tur YALNIZ teşhis betiği yaz, oyun kodunu değiştirme: `godot/tests/tani_anim.gd` (SceneTree betiği, `godot --headless --path godot -s res://tests/tani_anim.gd` ile koşulacak). Yazdırsın:
1) res://assets/yaratik_samuray.glb'yi instantiate et; sahnedeki tüm Skeleton3D yolları + kemik sayısı + ilk 8 kemik adı; tüm AnimationPlayer yolları, root_node, active, playback_process_mode, animasyon listesi; AnimationTree var mı.
2) 'yuru' animasyonunun ilk 8 izinin path'i ve tipi; bu path'ler AnimationPlayer root'una göre çözülüyor mu (get_node_or_null + find_bone ile, sonuç -1 mi).
3) yuru oynat, 10 kare process (await process_frame) ve 0.5 sn advance sonrası LeftUpLeg (adı neyse) get_bone_pose_rotation değerleri: önce/sonra.
4) Aynısını oyundaki yaratık yaratma yolu ile (main.gd'deki yaratık oluşturan fonksiyonla, mümkünse) tekrarla: model nasıl ekleniyor, kopya/duplicate mi, başka AnimationPlayer mı oynatılıyor.
Çıktı satırları "TANI " ile başlasın. Rapor en çok 3 satır.
