WEB_TARAMA: artifacts/yaratik-dovus/tarama-harita.md

F2.27.1 2. tur. Önceki turun main.gd'si parse hatası veriyor, oyun ve testler açılmıyor (PASS 193 / FAIL 163):
SCRIPT ERROR: Parse Error: Invalid argument for "_gorus_meshini_yaz()" function: argument 1 should be "ArrayMesh" but is "ImmediateMesh". (main.gd:1255)

1) Parse hatasını düzelt (tip uyumu; gösterge mesh tipini tek yerde tutarlı yap). Kendin doğrula: `godot --headless --path godot -s res://tests/calistir.gd` FAIL 0 olmalı.
2) Kullanıcı yeni bilgi verdi: "yürüme animasyonu yok, o yüzden eğik hissettiriyor". Yaratık hareket ederken 'yuru' animasyonu gerçekten oynuyor mu teşhis et (AnimationPlayer bulunuyor mu, animasyon adı eşleşiyor mu, her karede idle'a mı sıfırlanıyor, hız eşiği/YARATIK_DURMA_ESIK_SN istemcide/host'ta doğru mu, döngü modu açık mı). Hareket ederken yuru'nun oynayıp ilerlediğini (current_animation == yuru ve zaman ilerliyor) doğrulayan test ekle, düzelt.
Rapor en çok 5 satır.
