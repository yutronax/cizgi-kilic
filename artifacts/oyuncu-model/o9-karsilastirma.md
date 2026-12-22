# O9 oyuncu kontrolcüsü karşılaştırması

- Jeh3no: Girdi eylemleri tek bileşende toplanıyor; `Input.get_vector` kameranın yaw açısıyla döndürülüyor; yürüme/koşma durumları animasyon durumunu doğrudan seçiyor; görsel kök `rotate_toward` ile hareket yönüne dönüyor; kamera yalnız fare hareketiyle orbit yapıyor.
- GDQuest: Kamera yönlü girdi `Input.get_vector` ile okunuyor; güçlü son yön saklanıyor; görsel kök quaternion slerp ile kısa yoldan dönüyor; AnimationTree hareket durumu ve hız blend değeriyle sürülüyor.
- Çizgi Kılıç önce: WASD fiziksel tuşları doğrudan sorgulanıyor, animasyon yalnız iki kare arasındaki konum farkına göre seçiliyordu. Bu nedenle gerçek InputMap girdisi animasyon seçimine ulaşmıyor ve headless konum-taklit testleri hatayı saklıyordu.
- Çizgi Kılıç O9: `ileri/geri/sol/sag/kos` eylemleri InputMap'e bağlandı; kamera yönlü hareket `Input.get_vector` kullanıyor; yerel animasyon girdi + hız durumundan seçiliyor. Fare orbit, kameraya göre WASD, kısa-yol yumuşak dönüş ve S yönünde kameraya dönme korunuyor.
- AnimationTree dönüşümü mevcut manuel AnimationPlayer/ağ senkronu zincirini geniş ölçüde değiştireceği için yapılmadı; referanstaki güvenilir durum seçimi deseni mevcut yapıya uygulandı.
