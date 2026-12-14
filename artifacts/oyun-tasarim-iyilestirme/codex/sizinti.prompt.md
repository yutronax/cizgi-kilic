ROLÜN: code-copilot (referans-kod akışı). Görev: Godot çıkışındaki bellek sızıntısını gider. Kod: godot/main.gd, godot/efekt_butcesi.gd, godot/kamera_mantigi.gd, godot/varlik_secimi.gd. Testler: godot/tests/calistir.gd (şu an 56/56 PASS — bozma).

KANIT (Claude, `godot --verbose --path godot --quit-after 200 -- --host --demo`; yalnız host, istemci yok):
     13 Leaked instance: Node3D: Node path: 
      7 WARNING: Leaked instance dependency: Bug - did not call instance_notify_deleted when freeing.
      5 Leaked instance: MeshInstance3D: Node path: 
      2 Leaked instance: StandardMaterial3D: Reference count: 1
      2 Leaked instance: BoxMesh: Reference count: 1
      1 WARNING: 5 RIDs of type "IndexBuffer" were leaked.
      1 WARNING: 5 RIDs of type "IndexArray" were leaked.
      1 WARNING: 25 ObjectDB instances were leaked at exit (run with `--verbose` for details).
      1 WARNING: 2 RIDs of type "UniformBuffer" were leaked.
      1 WARNING: 10 RIDs of type "VertexBuffer" were leaked.
      1 Leaked instance: PrismMesh: Reference count: 1
      1 Leaked instance: CylinderMesh: Reference count: 1
      1 Leaked instance: CapsuleMesh: Reference count: 1
      1 Hint: Leaked instances typically happen when nodes are removed from the scene tree (with `remove_child()`) but not freed (with `free()` or `queue_free()`).
      1 ERROR: 5 RID allocations of type 'N17RendererSceneCull8InstanceE' were leaked at exit.
      1 ERROR: 5 RID allocations of type 'N10RendererRD11MeshStorage4MeshE' were leaked at exit.
      1 ERROR: 2 RID allocations of type 'N10RendererRD15MaterialStorage8MaterialE' were leaked at exit.
      1 ERROR: 1 RID allocations of type 'N10RendererRD15MaterialStorage6ShaderE' were leaked at exit.
Yorum: "Node path:" boş = sahne ağacında OLMAYAN düğümler (ağaçtan remove_child ile çıkarılmış / hiç add_child edilmemiş / havuzda bekleyen). Ağaç kapanırken bunlar otomatik silinmez; onlara bağlı Mesh/Material RID'leri de sızar. Önceki turda eklenen _kaynaklari_temizle bunu çözmedi (aynı sayılar duruyor).

Araştırma: artifacts/oyun-tasarim-iyilestirme/referans/sizinti-referans.md (Gemini; Godot issue #125235 shader cache sızıntısı motor hatasıdır — bizim kodla ilgili olmayabilir, ayrıca not et).
Referans repolar (yalnız oku): artifacts/oyun-tasarim-iyilestirme/referans/repolar/ — özellikle saltmire-juice'taki pooled damage numbers/efekt havuzunun temizlik kalıbını bul ve uyarla.

Yap:
1. Ağaç dışında yaratılan/tutulan tüm düğümleri bul (efekt havuzu, ölüm parçaları, fallback modeller, PrismMesh üreten yer, glb instance'ları, tween hedefleri) ve sahiplik kur: ya ağaçta tutulsun (visible=false ile havuz) ya da çıkışta açıkça free() edilsin. Kapanış: _notification(NOTIFICATION_PREDELETE / NOTIFICATION_WM_CLOSE_REQUEST) ve _exit_tree.
2. Önce başarısız bir test ekle: testte main sahnesini kur, birkaç efekt/ölüm tetikle, sahneyi serbest bırak, Node3D/MeshInstance3D sayısının (Performance.OBJECT_NODE_COUNT veya ağaç dışı düğüm sayacı) başlangıca döndüğünü doğrula.
3. ZORUNLU not kuralı: değiştirdiğin/eklediğin HER fonksiyonun hemen üstüne:
# Uyarlandı: <repo-klasör-adı>/<repo içindeki dosya yolu> (<lisans>) — <neyi aldın>
Referansta karşılığı yoksa: # Uyarlandı: YOK — glue: <neden>
Dosya yolu referans/repolar/ altında gerçekten var olmalı.
Godot'u çalıştıramazsan söyle; Claude koşacak. Bitince: sızıntı kaynağı → düzeltme → test eşlemesi.
