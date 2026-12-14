# Test Diff — yaratik-zihni (RED)

## Değişen test dosyası

- `godot/tests/calistir.gd`
- Eski 120 vaka korunur.
- Yeni suite'ler: `yaratik_zihni` 12 vaka, `evren` 24 vaka.
- Toplam kayıt: 156 vaka.
- Testler bu adımda çalıştırılmadı; uygulama henüz yoktur.

## Test → AC → beklenen RED nedeni

| Test/vaka | AC | Beklenen RED nedeni |
|---|---|---|
| `AC_1_algilama_inanc_hedef_plan_host_otoritesi` | AC-1 | `res://ai/yaratik_ajan.gd` ve `karar_ver` yok |
| `AC_2_gorunmeyen_kesin_bilgi_sizmaz_ve_4sn_eski` | AC-2 | `algilama.gd`/`guncelle` yok |
| `AC_2_gecersiz_algilama_guvenli_gozlem` | AC-2 | Algı doğrulama ve `AI_INVALID_PERCEPTION` sözleşmesi yok |
| `AC_2_6_hedef_yok_guvenli_plan` | AC-2, AC-6 | Hedef-yok ayrımı ve `AI_TARGET_UNAVAILABLE` planı yok |
| `AC_4_ayni_seed_ayni_hedef_ve_plan` | AC-4 | Utility/GOAP modülleri ve deterministik API yok |
| `AC_6_dongu_derinlik_no_plan_guvenli_eylem_tek_log` | AC-6 | Visited/depth sınırı, fallback ve tek-log sözleşmesi yok |
| `AC_9_telgraf_tepki_ve_animasyon_siniri` | AC-9 | Ajan plan kuyruğu/telgraf API'si yok |
| `AC_21_istemci_karar_uretmez_host_kodu_uygular` | AC-21 | Host/replica ajan sözleşmesi yok |
| `AC_23_evren_yokken_yerel_planner_kesintisiz` | AC-23 | Ajan dalga/fallback API'si yok |
| `AC_24_planner_kapali_faz1_legacy_devam` | AC-24 | Planner bayrağına bağlı legacy seçimi yok |
| `AC_25_moduller_ayri_ve_faz1_api_korunur` | AC-25 | Ayrı ajan modülü yok; Faz 1 API'leri korunmuş olsa da birleşik beklenti RED |
| `AC_1_21_25_gercek_host_sahnesi_ajan_hareketi_ve_kendi_oyuncusu` | AC-1, AC-21, AC-25 | Gerçek `main.tscn`de `yaratik_zihni_adim` entegrasyonu yok |
| `AC_10_host_tek_asenkron_istek_oyun_bloke_degil` | AC-10 | EVREN komutanı/enjekte sahte transport API'si yok |
| `AC_11_gecerli_json_atomik_tam_agirlik` | AC-11 | Sıkı şema ve atomik apply yok |
| `AC_12_gecersiz_json_tam_reddedilir` | AC-12 | Geçersiz JSON fallback sözleşmesi yok |
| `AC_13_extra_field_reddedilir` | AC-13, AC-S2 | Ek alan allowlist reddi yok |
| `AC_13_bilinmeyen_enum_reddedilir` | AC-13, AC-S2 | Strateji enum doğrulaması yok |
| `AC_13_eksik_weight_reddedilir` | AC-13, AC-S2 | Beş zorunlu ağırlık doğrulaması yok |
| `AC_13_aralik_disi_weight_reddedilir` | AC-13, AC-S2 | `0.0–2.0` sınırı yok |
| `AC_S2_nan_weight_reddedilir` | AC-S2 | Finite sayı kontrolü yok |
| `AC_S2_inf_weight_reddedilir` | AC-S2 | Finite sayı kontrolü yok |
| `AC_14_baglanti_10sn_timeout` | AC-14 | Sahte saatle bağlantı deadline/iptal API'si yok |
| `AC_14_toplam_60sn_timeout` | AC-14 | Toplam 60 sn deadline/iptal API'si yok |
| `AC_15_http_503_retry_yok` | AC-15, AC-S4 | HTTP hata/fallback ve retry-yok sözleşmesi yok |
| `AC_17_bos_200_basarili_sayilmaz` | AC-17 | Boş başarı ile hata ayrımı yok |
| `AC_18_oyuncu_adi_varsayilan_prompt_disi` | AC-18, AC-S1 | Güvenli prompt oluşturucu yok |
| `AC_18_zorunlu_untrusted_yasak_karakter_reddedilir` | AC-18, AC-S1 | Girdi karakter/uzunluk reddi yok |
| `AC_19_istemci_evrene_cagri_yapamaz` | AC-19, AC-21 | Host-only çağrı kapısı yok |
| `AC_19_secret_log_prompt_rpc_sonucta_yok` | AC-19, AC-S3 | Secret-sızıntı kanıt API'si yok |
| `AC_S1_untrusted_veri_delimitorde_talimat_degil` | AC-S1 | Yapısal delimiter/bildirim üretimi yok |
| `AC_S2_saldirgan_yanit_oyun_durumuna_ulasmaz` | AC-S2 | Doğrulanmamış yanıtı state öncesi kesme yok |
| `AC_S3_eksik_api_key_agsiz_fallback` | AC-S3 | `EVREN_KEY_MISSING` ağsız fallback yok |
| `AC_S4_ayni_dalgada_ikinci_cagri_reddedilir` | AC-S4 | Dalga başına tek çağrı kilidi yok |
| `AC_S4_eszamanli_ikinci_cagri_reddedilir` | AC-S4 | Tek bekleyen çağrı kilidi yok |
| `AC_S5_timeout_kaynak_serbest_host_bloke_degil` | AC-S5 | İptal/kaynak serbest bırakma/non-blocking sözleşmesi yok |
| `AC_23_evren_disabled_ag_cagrisi_yok` | AC-23 | EVREN kapalıyken request_count=0 fallback API'si yok |

## Ağ ve secret güvenliği

- Hiçbir gerçek ağ çağrısı yapılmaz; test sözleşmesi enjekte sahte transport/saat/yanıt ister.
- Dosyaya gerçek API anahtarı yazılmadı. Yalnız açıkça sahte `sk-test-FAKE_SECRET_9f7a` test verisi kullanılır.
- Timeout testleri gerçek 10/60 saniye beklemez; sahte zaman değerleriyle doğrudan tetiklenir.
