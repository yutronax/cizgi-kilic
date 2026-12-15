Proje: Çizgi Kılıç. G2 — TEŞHİS LOGU (davranış değişmez).
WEB_TARAMA: artifacts/gorsel-tur/tarama-g2-celshader.md

Claude gerçek oyun karesi (`artifacts/gorsel-tur/kanit/g2_yeni3.png`, `g2_yeni3b.png`): zemin ✓, yazı ✓; ama tip 1 hızlı yaratık (prizma) SİYAH (yalnız ucunda turuncu nokta) ve direkler SİYAH. Testler 243/0 geçiyor → test gerçek yolu sınamıyor.
YAP (`godot/main.gd`): cel malzeme atanan HER mesh için (oyuncu parçaları, `_asset_cel_uygula`, zemin, direk) bir kez (düğüm adı başına) log:
`CEL_MALZEME dugum=<yol/ad> kaynak=<override|aktif_malzeme|yuzey|vertex_color|fallback> albedo=<renk> doku=<var/yok> yuzey=<i> sonuc_renk=<cel'e verilen renk>`.
Ayrıca cel shader uniform'larını (taban renk, gölge tabanı) direk ve tip1 yaratık için bir kez yaz. Başka bir şey değiştirme. Kurallar aynı; Godot çalıştırma; commit yok. Kısa rapor.
