Godot 4.8 projesi --quit-after veya pencere kapanınca çıkışta şu hataları veriyor:
ERROR: 1 RID allocations of type 'N10RendererRD15MaterialStorage6ShaderE' were leaked at exit.
ERROR: 1 shaders of type SceneForwardClusteredShaderRD were never freed
ERROR: 2 RID allocations of type 'N10RendererRD15MaterialStorage8MaterialE' were leaked at exit.
ERROR: 5 RID allocations of type 'N10RendererRD11MeshStorage4MeshE' were leaked at exit.
ERROR: 5 RID allocations of type 'N17RendererSceneCull8InstanceE' were leaked at exit.
ERROR: Pages in use exist at exit in PagedAllocator: N33RendererSceneRenderImplementation22RenderForwardClustered32GeometryInstanceForwardClusteredE
ERROR: Pages in use exist at exit in PagedAllocator: N33RendererSceneRenderImplementation22RenderForwardClustered32GeometryInstanceSurfaceDataCacheE
WARNING: 10 RIDs of type "VertexBuffer" were leaked.
WARNING: 2 RIDs of type "UniformBuffer" were leaked.
WARNING: 25 ObjectDB instances were leaked at exit (run with `--verbose` for details).
WARNING: 5 RIDs of type "IndexArray" were leaked.
WARNING: 5 RIDs of type "IndexBuffer" were leaked.
WARNING: Leaked instance dependency: Bug - did not call instance_notify_deleted when freeing.
Oyun: tek main.gd (Node3D), ENet multiplayer, ImmediateMesh ile çizgi/koni, material_override, efekt havuzu (MeshInstance3D), Tween'ler, glb PackedScene instance'ları, preload edilmiş yardımcı script'ler (static func).
Google aramasıyla GitHub/Godot issue/forum'da bu "RID allocations leaked at exit / ObjectDB instances leaked / instance_notify_deleted" hatalarının gerçek nedenini ve çözümünü gösteren kaynakları bul (godotengine/godot issue numaraları, çözümü uygulayan açık kaynak repo dosyaları). Uydurma link yazma; bulamazsan "bulunamadı". Türkçe:
1) Olası nedenler (ör. --quit-after/get_tree().quit() sırasında queue_free edilmeyen düğümler, static/global değişkende tutulan Resource'lar, Tween, ImmediateMesh, döngüsel referanslar, motor hatası olup bizim kodla ilgisi olmayanlar).
2) Her biri için kanıt linki (issue/PR/kod).
3) Bunun bilinen bir motor hatası olup olmadığı (Godot 4.x sürümlerinde --write-movie / --quit-after ile görülen sızıntılar).
4) Codex için uygulama talimatı: hangi kalıpla temizlenmeli (_notification(NOTIFICATION_WM_CLOSE_REQUEST/PREDELETE), _exit_tree, free vs queue_free, kaynak referanslarını null'lama) — hangi kaynak koddan örnek alınmalı.
