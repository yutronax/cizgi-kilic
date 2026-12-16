
## 2026-12-16 14:19 inceleme 92cf01cdde1f
[ORTA] main 807 — ızgara aralıkları kaldırılmış, 1 m / 3 m sınırları kaybolur. (Not: kullanıcı kararı "hiç çizgi olmasın" — bilinçli, bulgu geçersiz.)
[KÜÇÜK] tani_anim 40 — eski playback_process_mode yerine callback_mode_process okunmalı.

## 2026-12-16 15:39 inceleme a53163b90d3a
[ORTA] F229_ANIMASYON_BOYUNCA_YERINDE: oyuncu uzaklaşınca yaratığın yerinde kaldığı doğrulanmıyor; F220 planner telegraf testi uyarlanmak yerine silinmiş.
[KÜÇÜK] F229_OLUNCE_VURUS_IPTAL: ölüm sonrası 1.5 sn ilerletip hasar olmadığı doğrulanmıyor.

## 2026-12-16 16:24 inceleme 53db66232d73
[ORTA] tests:82 — sayım alt sürecinin çıkış kodu kontrol edilmiyor; sıfır vaka sessizce geçebilir.

## 2026-12-16 19:58 inceleme db2f6393c79e
[ORTA] godot/main.gd:868 — Kırpma sınıflandırması 0.0001 toleranslı, kesişim hesabı toleranssız; kesişim segment dışına taşabilir — Her iki hesapta aynı sınırı kullan.
[KÜÇÜK] godot/tests/calistir.gd:3197,3319 — Eski testler return sonrasında erişilemez durumda bırakılmış — Geçersiz test bloklarını tamamen kaldır.

## 2026-12-16 20:11 inceleme db2f6393c79e
[ORTA] godot/main.gd:868 — Kırpma ve kesişim hesaplarındaki tolerans uyumsuzluğu giderilmemiş — Aynı sınırı kullan.
[KÜÇÜK] godot/tests/calistir.gd:3197,3319 — Erişilemeyen eski test blokları kaldırılmamış — Ölü kodları sil.

## 2026-12-16 20:56 inceleme c755cc50a7bd
[KÜÇÜK] godot/tests/calistir.gd:3198,3320 — Önceki incelemede belirtilen erişilemeyen eski test blokları hâlâ duruyor — return sonrasındaki geçersiz test kodlarını kaldır.
