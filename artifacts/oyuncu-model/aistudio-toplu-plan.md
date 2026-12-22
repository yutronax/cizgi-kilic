1. [ORTA] godot/dovus.gd:130, godot/main.gd:91 — Hiper saldırı bekleme süresi (0,9 sn vs. 1,2 sn) ve ortak bekleme mekanizması

Karar: Gerçek (Not: godot/main.gd:91 referansı kırpılmış diff'in kesildiği noktadır; ilgili tanım godot/main.gd:43 ve 88dedir.)

Diff Kanıtı:

godot/dovus.gd:9: NORMAL_BEKLEME_SN := 1.2.

godot/dovus.gd:130 (siklik_gecerli): "normal" için NORMAL_BEKLEME_SN (1,2 sn), "hiper" için 0.9 kullanılıyor.

godot/main.gd:42-43: NORMAL_BEKLEME := DOVUS.NORMAL_BEKLEME_SN (1,2), HIPER_BEKLEME := 0.9 (# saldırı animasyonu bitmeden yenisi başlamaz). Oysa godot/main.gd:88 (OYUNCU_SALDIRI_GOSTERIM_SN := NORMAL_BEKLEME) ve godot/main.gd:1126 (_oyuncu_animasyon_sec) he
