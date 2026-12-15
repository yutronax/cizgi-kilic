Proje: Çizgi Kılıç (Godot 4.8, GDScript).
WEB_TARAMA: artifacts/yaratik-dovus/tarama-harita.md

F2.22 Gemini inceleme RED. Yalnız f222 testlerini düzelt:
1. tests/calistir.gd ~2764-2772: govde (find_child ... as MeshInstance3D) null ise ya da material_override ShaderMaterial değilse açık FAIL ver (çökme yok); varsa parlaklık kontrolü sürsün.
2. ~2790 yenilenme vakası 4(b): yaratığın uygulanan planının "yaklas" olduğunu assert et ve ayrıca saldırı (telegraf/darbe) durumunda can artmadığını ayrı vakada doğrula.
Gevşetme yok. `:=` tipi çıkarılamayana yok. CRLF koru. Godot çalıştırma. Rapor en çok 3 satır.
