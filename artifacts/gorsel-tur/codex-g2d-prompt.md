Proje: Çizgi Kılıç. G2 görsel düzeltme turu 2.
WEB_TARAMA: artifacts/gorsel-tur/tarama-g2-celshader.md

Claude: PASS 242 / FAIL 1 — `FAIL g2_vaka_6: G2_AC9_ZEMIN_DIREK_CEL_TABANI_AYDINLIK: beklenen=[true, true] gercek=[false, true]` → ZEMİN taban parlaklığı hâlâ < 0.35 (kodu düzelt, testi değiştirme).
Kare `artifacts/gorsel-tur/kanit/g2_yeni2.png`: etiket okunuyor ✓, oyuncu aydınlık ✓. Ama: zemin hâlâ koyu mor (~#43363f), direklerin aydınlık yüzü bile koyu kahve-siyah (~#2a2420). Hedef eski görünüme yakın parlaklık (`g2_duz.png`: zemin ~#5f5566, direk ~#6e6266) + cel bantları + çizgi.
YAP: zemin ve direk cel taban renklerini/ışık katkısını yükselt (en koyu bant ≥ %55 parlaklık), direklerin aydınlık yüzü eski direk tonuna yakın olsun. Gerekirse bu iki malzeme için ayrı `shadow_floor`/`min_light` uniform'u. Ayrıca tip 1 (turuncu) yaratık gerçek oyunda turuncu kalmalı — testte doğrulanıyorsa yeter.
Yalnız `godot/shaders/**`, `godot/main.gd`, `godot/tests/calistir.gd`. Silme yok; satır sonları aynı; `var x := <tipsiz>` yok; Godot çalıştırma; commit yok. Kısa rapor.
