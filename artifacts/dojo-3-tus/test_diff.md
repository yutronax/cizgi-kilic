# test_diff — dojo-3-tus (RED)

Dosya: `godot/tests/calistir.gd`. Değişiklik: `vaka_sayilari` içine `"hareket": 37`, `_alt_kosucu` içine `"hareket"` dalı, dosya sonuna `_hareket_testleri()` ve yardımcılar. Mevcut 57 vaka değişmedi.

RED beklentisi: `godot/hareket_kaydi.gd` yok → 25 birim vakası `eksik dosya: res://hareket_kaydi.gd` ile FAIL. `godot/main.gd` yeni API'yi içermiyor → 12 entegrasyon vakası `eksik API: <metot>` veya `hareket_canli_cizim_varsayilan_kapali` için `canli_cizim_aktif` yok (null != false) ile FAIL. Toplam beklenen: 37 FAIL, 0 PASS (yeni suite). Mevcut 57 PASS korunur.

## Birim vakaları (hareket_kaydi.gd, static)

| # | Vaka | AC | Beklenen RED nedeni |
|---|---|---|---|
| 1 | hareket_resample_32_nokta | AC-1, AC-S1 | dosya yok |
| 2 | hareket_resample_uclar_korunur | AC-S1 | dosya yok |
| 3 | hareket_resample_esit_aralik | AC-S1 | dosya yok |
| 4 | hareket_yerel_koordinat_ileri_eksen | AC-10 | dosya yok |
| 5 | hareket_erisim_siniri_projeksiyon | AC-3, AC-S1 | dosya yok |
| 6 | hareket_duzeltme_orani_tavan_asimi | AC-7 | dosya yok |
| 7 | hareket_dogrula_32_nokta_kabul | AC-3 | dosya yok |
| 8 | hareket_dogrula_nokta_sayisi_red | AC-3 | dosya yok |
| 9 | hareket_dogrula_nan_red | AC-3, AC-S1 | dosya yok |
| 10 | hareket_dogrula_uzunluk_alt_sinir | AC-3 | dosya yok |
| 11 | hareket_dogrula_uzunluk_ust_sinir | AC-3 | dosya yok |
| 12 | hareket_dogrula_erisim_red | AC-3, AC-S1 | dosya yok |
| 13 | hareket_json_gidis_donus | AC-5, AC-S4 | dosya yok |
| 14 | hareket_json_bilinmeyen_surum | AC-5, AC-S4 | dosya yok |
| 15 | hareket_json_bozuk | AC-5, AC-S4 | dosya yok |
| 16 | hareket_kismi_onarim_tek_slot | AC-12 | dosya yok |
| 17 | hareket_yone_dondur_y_ekseni | AC-2 | dosya yok |
| 18 | hareket_cooldown_0_8_icinde_red | AC-13, AC-S3 | dosya yok |
| 19 | hareket_cooldown_0_8_sonra_kabul | AC-2, AC-13 | dosya yok |
| 20 | hareket_kombo_0_4_pencere_ici | AC-9 | dosya yok |
| 21 | hareket_kombo_0_4_pencere_disi | AC-9 | dosya yok |
| 22 | hareket_kombo_tekrar_bastirma | AC-9 | dosya yok |
| 23 | hareket_sapma_cm_olcumu | AC-10 | dosya yok |
| 24 | hareket_surum_uyumsuz_red | AC-11, AC-S5 | dosya yok |
| 25 | hareket_surum_uyusmazlik_logu | AC-11, AC-S5 | dosya yok |

## Entegrasyon vakaları (main.gd)

| # | Vaka | AC | Beklenen RED nedeni |
|---|---|---|---|
| 26 | hareket_canli_cizim_varsayilan_kapali | AC-8 | `canli_cizim_aktif` yok |
| 27 | hareket_dojo_uc_slot_tamam | AC-1 (Critical) | eksik API `dojo_cizim_kaydet` / `dojo_slotlar_tamam` |
| 28 | hareket_dojo_tamam_logu | AC-1 (Critical) | eksik API `dojo_slotlar_tamam_log` |
| 29 | hareket_dojo_gecersiz_cizim_reddi | AC-7 | eksik API `dojo_cizim_kaydet` |
| 30 | hareket_rpc_gecersiz_slot_7_red | AC-4, AC-S2 (Critical) | eksik API `hareket_rpc_isle` |
| 31 | hareket_rpc_slot_0_red | AC-4, AC-S2 (Critical) | eksik API `hareket_rpc_isle` |
| 32 | hareket_rpc_gecerli_slot_oynatma | AC-2 (Critical) | eksik API `hareket_rpc_isle` |
| 33 | hareket_rpc_cooldown_0_8_red | AC-13, AC-S3 | eksik API `hareket_rpc_isle` |
| 34 | hareket_kayitsiz_slot_varsayilan | AC-14 | eksik API `hareket_rpc_isle` |
| 35 | hareket_baglanti_koptu_iptal | AC-6 | eksik API `hareket_iptal_peer` |
| 36 | hareket_dosya_bozuk_varsayilan_yuklenir | AC-5 (Critical), AC-S4 | eksik API `hareketleri_yukle_metin` |
| 37 | hareket_rollback_bayragi_canli_cizim | AC-15 | eksik API `rollback_bayragi_uygula` |

## AC kapsama özeti

- Critical: AC-1 (27, 28), AC-2 (17, 19, 32), AC-3 (5, 7–12), AC-4 (30, 31), AC-5 (13–15, 36). Tümü doğrudan test edilir.
- AC-S1..S5: S1 (1–3, 5, 9, 12), S2 (30, 31), S3 (18, 33), S4 (13–15, 36), S5 (24, 25). Tümü kapsanır.
- High: AC-6 (35), AC-7 (6, 29), AC-8 (26), AC-9 (20–22), AC-10 (4, 23 + vision-test), AC-11 (24, 25).
- Medium: AC-12 (16), AC-13 (18, 33), AC-14 (34), AC-15 (37).

## Testle doğrulanamayanlar (bilinçli boşluk)

- AC-10 gerçek sapma ölçümü (≤5 cm sabit, ≤8 cm hareketli) headless ile ölçülemez; yalnız yardımcı `sapma_cm` ve `yerel_koordinat` test edilir. Son doğrulama `vision-test` / E2E.
- AC-8 "canlı çizim girdisi hareket üretmez" davranışı yalnız bayrak varsayılanıyla test edilir; girdi→RPC zinciri entegrasyon düzeyinde eklenmeli (sonraki tur).
- AC-2 host–istemci bit-bit yol eşleşmesi (%100) ve 600 ms ±%5 süre: ilk tur yalnız `sure_ms == 600` ve durum.
- AC-6 gerçek ENet kopma olayı headless'ta yok; `hareket_iptal_peer` API'si ile temsil edilir.
- Log satırlarından yalnız AC-14 (`HAREKET_UYARI: kayitsiz_slot`), AC-13 (`HAREKET_RED: siklik_sinir slot=2 dt=500`), AC-1 (`HAREKET_DOJO: slotlar_tamam slot=1,2,3`), AC-5 (`HAREKET_DOSYA_HATA`), AC-15 (`HAREKET_BAYRAK`) içerik olarak doğrulanır; diğerleri (AC-3, AC-11 canlı bağlantı) sonraki turda eklenir.

## Beklenen geçiş yolu (test-copilot → code-copilot)

1. `godot/hareket_kaydi.gd` oluştur → 25 birim vakası PASS (`eksik dosya` nedeni kalkar).
2. `main.gd` dojo/RPC API'si → 12 entegrasyon vakası PASS.
3. Mevcut 57 vaka hâlâ PASS olmalı (regresyon).
