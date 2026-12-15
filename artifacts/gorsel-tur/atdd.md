# ATDD — G2 Görsel tur (kısa)
Karar (kullanıcı 2026-12-15): kademeli cel gölge (eldskald/godot4-cel-shader, MIT) + siyah mürekkep dış çizgi (EMBYRDEV/godot-toon-outline, MIT) + soluk palet.
- AC-1 Oyuncu parçaları, glb yaratıklar, zemin, direkler cel ShaderMaterial kullanır (2-3 sert kademe).
- AC-2 Kameraya tam ekran post-process dış çizgi; opak meshlerin kenarında siyah çizgi.
- AC-3 VFX/UI (görüş konisi, kılıç izi, parçacıklar, düşünce yazıları, HUD) unshaded/eski hâliyle kalır; kararmaz.
- AC-4 Direk saydamlaştırma (oyuncu ile kamera arasındaki direk alfa 0.25) çalışmaya devam eder.
- AC-5 Soluk palet: oyuncu renkleri ayırt edilebilir kalır (RENKLER), doygunluk düşer; ortam ışığı cel bantlarını patlatmaz.
- AC-6 Performans: demo koşusu hata/sızıntı 0; kare süresi belirgin düşmez.
- AC-7 Lisans: kopyalanan shader dosyalarının başında kaynak + MIT telif satırı; `godot/shaders/LICENSES.md`.

## Uygulama notu (2026-12-15)
- Direk saydamlığı: cel shader `ALPHA` + `ALPHA_HASH_SCALE` ile ALPHA_HASH yöntemi seçildi; saydam direk derinliğe yazmaya devam eder, bu yüzden dış çizgi direğin arkasındaki nesnede kısmen kaybolabilir (kabul edildi, AC-4).
