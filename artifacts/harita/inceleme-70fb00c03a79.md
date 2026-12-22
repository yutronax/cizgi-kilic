WEB_INCELEME: chatgpt
AGAC: 70fb00c03a79
TARIH: 2026-12-17 19:29

[CİDDİ] godot/sahneler/ev_sablon.tscn:9-10,37-39 — Gövde çarpışması evin tamamını kaplayan dolu bir BoxShape3D olduğundan oyuncu evin içine fiziksel olarak giremez. Gövde görseli de iç mekânı tamamen kapatmaktadır — Ayrı duvar ve zemin meshleri ile çarpışma şekilleri oluştur; giriş için kapı boşluğu bırak.
[CİDDİ] godot/harita/cati_soldur.gd:37-40 — _yerel_oyuncu() oyuncu kimliğini doğrulamadan multiplayer otoritesini kontrol ediyor. Varsayılan olarak host otoritesindeki yaratıklar ve diğer fizik nesneleri de çatıyı tetikleyebilir — Açık yerel oyuncu kimliği veya grup kontrolünü zorunlu tut.
[CİDDİ] godot/harita/cati_soldur.gd:57-72 — İçeride bulunan geçerli oyuncu/çarpışma nesneleri takip edilmiyor. Birden fazla geçerli alan veya gövde çakıştığında bunlardan birinin çıkması çatıyı erken geri getiriyor — Aktif çakışmaları takip et; yalnız son geçerli çakışma sona erdiğinde çatıyı göster.
[CİDDİ] godot/harita/cati_soldur.gd:26-33 — material_override kullanan meshlerde yüzey malzemesi kopyalanmasına rağmen aktif genel malzeme değiştirilmiyor. Saydamlaştırma ortak materyali değiştirebilir ve diğer evleri etkileyebilir — Genel materyal override'ını da örnek bazında kopyala ve yönet.
[ORTA] godot/harita/cati_soldur.gd:24-25 — Mesh kaynağı atanmamış MeshInstance3D düğümlerinde null erişimi oluşabilir — Mesh kaynağını doğrulamadan yüzeyleri işleme.

-
[ORTA] godot/harita/cati_soldur.gd:91-108 — Saydamlaştırma yalnız StandardMaterial3D ve alpha uniform'una sahip ShaderMaterial için uygulanıyor. Diğer materyallerde kademeli geçiş gerçekleşmez — Desteklenen materyal türlerini ve shader uniform'larını doğrula.

İnceleme statik olarak yapıldı. Test değişiklikleri ve kurulum/kullanım belgeleri pakette tam olarak bulunmadığından doğrulanamadı. Godot testleri çalıştırılmadı.
ENGEL: VAR
KARAR: RED

ENGEL: VAR
KARAR: RED

ENGEL: VAR
