ROLÜN: code-copilot — REFERANS KODA DAYALI uygulama. Kullanıcı kuralı: "Sıfırdan kod/mantık yazılmasın; GitHub'da bu mekaniği nasıl kullanıyorlarsa örnek alınsın."

Referans dosyası: artifacts/oyun-tasarim-iyilestirme/referans/gemini-referans.md (Gemini'nin Google aramasıyla bulduğu repolar ve mantık özeti — önce oku).
İndirilmiş repolar (yalnız OKU, değiştirme; hepsi MIT): artifacts/oyun-tasarim-iyilestirme/referans/repolar/
- phantom-camera (ramokz, 3.7k yıldız) — takip kamerası, damping, sınır/bölge davranışı
- saltmire-juice — trauma ekran sarsıntısı, hit-stop, flash
- godot-whumpkit-lite — trauma kamera sarsıntısı
- godot-enemy-ai (CodingQuests) — telegraph'lı saldırı durum makinesi, knockback
- godot-top-down-controller (CodingQuests) — dash + i-frames, takip kamerası + shake
(ssebs/multiplayer-poc-godot AGPL olduğu için KULLANILMAYACAK.)

Proje bağlamı: artifacts/oyun-tasarim-iyilestirme/atdd.md, plan.md, code_diff.md; kod godot/main.gd, godot/kamera_mantigi.gd, godot/efekt_butcesi.gd, godot/varlik_secimi.gd, testler godot/tests/calistir.gd.

Görev A (önce bu — mevcut başarısız testler): Köşe/kenar tepe kamerası. Önceki turlarda main_kose_kamera_api_1280/1920 testleri düştü (_kamera_guncelle null/tamamlanmıyor; oyuncu köşede ekranın alt kenarına kayıyor). Kamera takip ve sınır davranışını phantom-camera'nın follow/damping/look-at mantığından (ve top-down-controller'ın takip kamerasından) UYARLAYARAK yeniden kur: kamera hedefi = oyuncu; kenara yaklaşınca yükseklik/açı/FOV yumuşak geçiş (atdd.md değerleri), tepe açısında oyuncu ekranın orta %60'ında. Testi zayıflatma.

Görev B: Görsel hit-stop (Engine.time_scale KULLANMADAN, yalnız yerel) ve trauma tabanlı sarsıntıyı saltmire-juice / whumpkit-lite'taki trauma formülünden uyarla (mevcut kendi sarsıntı kodunu bununla değiştir).

Kurallar:
- Her uyarlanan fonksiyonun üstüne kaynak yorumu yaz: "# Uyarlandı: <repo>/<dosya> (MIT)". Kopyalanan önemli kod bloğu varsa godot/LISANSLAR.md'ye repo, lisans ve telif satırını ekle.
- 2D referansı 3D'ye uyarlarken ne değiştiğini code_diff.md'ye not et.
- Mevcut özellikleri bozma (kol IK, eklem sınırları, atılma, görüş kuralı, X kombo, host otoritesi, --host/--join/--demo/--demo-kose). Mevcut geçen testler geçmeye devam etmeli; her değişiklik için önce test.
- Godot'u çalıştıramazsan söyle; testleri Claude koşacak.
Bitince: hangi referansın hangi dosyasından ne uyarlandığını listele.

GÜNCELLEME (Claude, bu turu başlatmadan önce): Önceki tur sonrası testler 56/56 PASS ve görsel koşuda köşe kamerası doğru (oyuncu tepe görünümde ekran ortasında). Bu yüzden Görev A İPTAL — kameraya dokunma.
Bu turda yap: Görev B (referanslı hit-stop + trauma sarsıntısı) ve Görev C: --quit-after ile çıkışta hâlâ şu hatalar var (host ve istemci):
ERROR: 5 RID allocations of type 'N10RendererRD11MeshStorage4MeshE' were leaked at exit.
ERROR: 2 RID allocations of type 'N10RendererRD15MaterialStorage8MaterialE' were leaked at exit.
ERROR: 1 RID allocations of type 'N10RendererRD15MaterialStorage6ShaderE' were leaked at exit.
ERROR: 5 RID allocations of type 'N17RendererSceneCull8InstanceE' were leaked at exit.
ERROR: Pages in use exist at exit in PagedAllocator: N33RendererSceneRenderImplementation22RenderForwardClustered32GeometryInstanceSurfaceDataCacheE
ERROR: Pages in use exist at exit in PagedAllocator: N33RendererSceneRenderImplementation22RenderForwardClustered32GeometryInstanceForwardClusteredE
ERROR: 1 shaders of type SceneForwardClusteredShaderRD were never freed
WARNING: Leaked instance dependency: Bug - did not call instance_notify_deleted when freeing.
WARNING: Leaked instance dependency: Bug - did not call instance_notify_deleted when freeing.
WARNING: Leaked instance dependency: Bug - did not call instance_notify_deleted when freeing.
WARNING: Leaked instance dependency: Bug - did not call instance_notify_deleted when freeing.
WARNING: Leaked instance dependency: Bug - did not call instance_notify_deleted when freeing.
WARNING: Leaked instance dependency: Bug - did not call instance_notify_deleted when freeing.
WARNING: Leaked instance dependency: Bug - did not call instance_notify_deleted when freeing.
WARNING: 2 RIDs of type "UniformBuffer" were leaked.
WARNING: 5 RIDs of type "IndexArray" were leaked.
WARNING: 5 RIDs of type "IndexBuffer" were leaked.
WARNING: 10 RIDs of type "VertexBuffer" were leaked.
WARNING: 25 ObjectDB instances were leaked at exit (run with `--verbose` for details).
Kapanışta serbest bırakılmayan Mesh/Material/Shader/Instance kaynaklarını bul (ör. ImmediateMesh, material_override, havuzdaki MeshInstance3D'ler, autoload dışı statik referanslar) ve düzelt. Mümkünse referans repolardaki kapanış/temizlik kalıbını kullan.
