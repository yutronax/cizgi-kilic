Proje: Çizgi Kılıç (Godot 4.8, GDScript).
WEB_TARAMA: artifacts/yaratik-dovus/tarama-harita.md

F2.27 2. tur. Testler:
FAIL main_vaka_0: gorus_gostergesi_arena_disina_tasmaz: beklenen=true gercek=false
FAIL f224_vaka_0: F224_ARKADAKI_YARATIK_GORUS_DISI: beklenen=[true, false] gercek=[true, true]
FAIL f224_vaka_5: F224_GORUS_DISI_ACI_KARAR_VERE_ULASIR: beklenen=["yaklas:arkadan", true] gercek=["yaklas", true]
FAIL f224_vaka_6: F224_IKI_OYUNCU_SECILEN_HEDEF_GORUS: beklenen=[2, "yaklas:arkadan", true] gercek=[2, "yaklas", false]
1. main_vaka_0 (oyun davranışı): kullanıcı "kenara yaklaşınca bloklar gözükmeyecek" dedi → küçük kare YALNIZ TAMAMEN arena içindeyse alana dahil ve çizilir (merkez ölçütü yerine dört köşe ölçütü). Böylece gösterge arenadan taşmaz. gorus_bolgesinde() aynı ölçütü kullansın; f227 vakalarını buna göre güncelle.
2. f224 vakaları: yön artık görüşü etkilemiyor (kullanıcı kararı). Vakaların AMACI "görüş dışındaki yaratık arkadan yaklaşır / görüş içindeki görür" — senaryodaki görüş DIŞI yaratığı 9×9 alanın dışına (ör. merkez hücreden 2+ hücre uzağa) taşı, görüş İÇİ yaratığı alanın içine koy; beklentileri (yaklas:arkadan, gorus_icinde değerleri) KORU. Vaka adları yanıltıcıysa adı değiştirme, yorumla "F2.27: görüş = 9×9 ızgara" notu düş.
Gevşetme yok. CRLF koru. Variant'a `:=` yok. Rapor en çok 3 satır.
