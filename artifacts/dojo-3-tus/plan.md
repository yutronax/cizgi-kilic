# Plan — dojo-3-tus (pipeline: plan → test-copilot RED)

Kaynak: `artifacts/dojo-3-tus/atdd.md` (tek gerçek kaynak). Canlı çizim silinmez; `HAREKET_BAYRAK` ile kapatılır.

## Yeni dosyalar

1. `godot/hareket_kaydi.gd` — saf `static func` (sahne/düğüm bağımlılığı yok, headless test edilebilir).
   - `resample(noktalar, adet=32)` — yay uzunluğuna göre eşit aralık.
   - `yerel_koordinat(nokta, karakter_konum, ileri)` — ileri = -Z yerel düzlem.
   - `erisim_sinirla(noktalar, erisim)` → `{noktalar, duzeltme_orani, duzeltme_asimi}`; tavan %20.
   - `dogrula(noktalar)` → `{gecerli, neden}`; neden ∈ {`nokta_sayisi`, `nan`, `uzunluk`, `erisim`}. Sıra: nokta sayısı → NaN/inf → uzunluk (0,4–4,0) → erişim (≤2,2).
   - `serilestir(slotlar)` / `ayristir(metin)` → `{durum: OK|YENI_SURUM|BOZUK, ...}`; `schema_version = 1`.
   - `slot_onar(slotlar)` → `{slotlar, onarilan}` (yalnız bozuk indeks varsayılana döner).
   - `yone_dondur(noktalar, aci)` — Y ekseni etrafında.
   - `cooldown_hazir(son, simdi)` — 0,8 sn.
   - `kesisim_penceresinde(a, b)` — |a-b| ≤ 0,4.
   - `kombo_bastir(son_tetik, simdi)` — 0,4 sn içinde tekrar tetiklemeyi bastırır.
   - `sapma_cm(a, b)`.
   - `surum_uyumlu(protokol)`, `surum_uyusmazlik_logu(istemci, host)`.
   - Varsayılan üç hareket (1=yatay, 2=dikey, 3=çapraz kesiş) bu dosyada üretilir.

2. (Opsiyonel, ayrı dosya yok) dojo modu `godot/main.gd` içinde. Dojo sahnesi ayrı `.tscn` gerektirmez; ilk iterasyonda `main.gd` içinde `dojo_acik` durumu + çizim düzlemi. Kapsam büyürse `godot/dojo.gd` ayrılır.

## main.gd — değişecek / eklenecek fonksiyonlar

Test sözleşmesi (test_diff.md ile birebir):

| Fonksiyon / alan | Durum | AC |
|---|---|---|
| `var canli_cizim_aktif := false` | yeni (varsayılan kapalı) | AC-8, AC-15 |
| `dojo_cizim_kaydet(slot, noktalar) -> {durum: KAYDEDILDI|REDDEDILDI, neden, log}` | yeni | AC-1, AC-7 |
| `dojo_slotlar_tamam() -> bool` | yeni | AC-1 |
| `dojo_slotlar_tamam_log() -> String` (`HAREKET_DOJO: slotlar_tamam slot=1,2,3`) | yeni | AC-1 |
| `hareket_rpc_isle(slot, yon, sequence, gonderen, simdi) -> {durum, sure_ms, log}` | yeni; `@rpc("any_peer","reliable")` ile `kesim_iste` yerine geçer | AC-2, AC-4, AC-13, AC-14 |
| `hareket_iptal_peer(peer) -> bool` | yeni | AC-6 |
| `hareketleri_yukle_metin(metin) -> {log, slotlar_hazir}` | yeni (dosya okuma ince sarmalayıcı) | AC-5, AC-12 |
| `rollback_bayragi_uygula(args) -> String` | yeni (`--canli-cizim`) | AC-15 |
| `kesim_iste` / `_kesim_dogrula` / `_kesim_hiz_dogrula` | canlı çizim yolu; üretim akışından çıkarılır, bayrak arkasında kalır | AC-8 |
| `_zemin_noktasi(ekran)` | değişir: zemin (y=0) yerine kılıç yüksekliği düzlemi (y=KESIM_YUKSEKLIK) | AC-10 |
| `_cizgide_nokta`, `_kol_ik`, `_taban` | `hareket_kaydi.yerel_koordinat` / IK sınırı ile hizalanır; mevcut imza korunur | AC-10 |
| `_unhandled_input` (sol tık) | dojo açıkken çizim → `dojo_cizim_kaydet`; savaşta canli_cizim_aktif değilse yok sayılır | AC-7, AC-8 |
| `_sunucu_adim` / `_process` | hareket oynatma durumu (`aktif_hareket[peer]`), 0,6 sn ilerleme | AC-2, AC-6 |
| X kombo tetik noktası | `hareket_kaydi.kombo_bastir` / `kesisim_penceresinde` ile 0,4 sn | AC-9 |
| `_ready` | `hareketleri_yukle_metin` çağrısı; sürüm etiketi | AC-5, AC-11 |

Log satırları `atdd.md` ile birebir (`HAREKET_RED: ...`, `HAREKET_UYARI: ...`, `HAREKET_DOJO: ...`, `HAREKET_AG: ...`, `HAREKET_DOSYA_HATA: ...`, `HAREKET_BAYRAK: ...`, `X_KOMBO: ...`).

## AC → yer eşlemesi

| AC | Öncelik | Uygulama yeri | Test |
|---|---|---|---|
| AC-1 | Critical | main `dojo_cizim_kaydet`, `dojo_slotlar_tamam(_log)` | main vakaları |
| AC-2 | Critical | main `hareket_rpc_isle` + `hareket_kaydi.cooldown_hazir`, yön `yone_dondur` | unit + main |
| AC-3 | Critical | `hareket_kaydi.dogrula`, `erisim_sinirla` | unit |
| AC-4 | Critical | `hareket_rpc_isle` slot kontrolü | main |
| AC-5 | Critical | `ayristir`, `hareketleri_yukle_metin` | unit + main |
| AC-6 | High | `hareket_iptal_peer` | main |
| AC-7 | High | `dojo_cizim_kaydet` (`erisim_sinirla` %20 tavanı) | unit + main |
| AC-8 | High | `canli_cizim_aktif` varsayılan false; `kesim_iste` yolu kapalı | main |
| AC-9 | High | `kesisim_penceresinde`, `kombo_bastir` | unit |
| AC-10 | High | `_zemin_noktasi`, `sapma_cm`, `yerel_koordinat` | unit + vision-test / E2E (headless ölçülemez) |
| AC-11 | High | `surum_uyumlu`, `surum_uyusmazlik_logu` | unit |
| AC-12 | Medium | `slot_onar` | unit |
| AC-13 | Medium | `cooldown_hazir` (0,8 sn) + 80 ms istek sınırı (`_kesim_hiz_dogrula` mantığı) | unit + main |
| AC-14 | Medium | `hareket_rpc_isle` varsayılan yükleme | main |
| AC-15 | Medium | `rollback_bayragi_uygula` | main |

## Referans uyarlamaları (gerçek dosya yolları)

Tüm uyarlamalara `# Uyarlandı: <repo>/<dosya> (MIT)` notu eklenecek.

- Yeniden örnekleme / $1 mantığı → `artifacts/dojo-3-tus/referans/repolar/q-dollar-gesture-godot/q-dollar-try/q_recognizer/gesture.gd` (resample, normalize fonksiyonları), `q_point_cloud_recognizer.gd` (nokta bulutu). Yedek: `artifacts/dojo-3-tus/referans/repolar/onedollar-unistroke-coffee/lib/onedollar.js` (JS, yalnız algoritma referansı; kod kopyalanmaz, GDScript'e çevrilir).
- Erişim sınırı / IK düzeltme → `artifacts/dojo-3-tus/referans/repolar/GodotIK/godot_project/addons/libik/script/max_rotation_bone_constraint.gd` (açı sınırı), `.../pole_bone_constraint.gd`, `artifacts/dojo-3-tus/referans/repolar/GodotIK/godot_project/godot_ik.gd` (IK çözücü giriş/çıkış).
- Omuz ±80° sınırı → `max_rotation_bone_constraint.gd`.
- Kayıt JSON serileştirme / şema sürümü → `artifacts/dojo-3-tus/referans/repolar/godot-savekit/addons/savekit/json_serializer.gd`, `json_deserializer.gd`, `save_manager.gd` (user:// yazım), `save_game_file.gd` (sürüm alanı).
- Host yetkili RPC ve bağlantı kopması → `artifacts/dojo-3-tus/referans/repolar/godot-demo-projects/networking/multiplayer_bomber/gamestate.gd` (peer_disconnected yönetimi), `lobby.gd` (bağlantı akışı).
- Çizim düzlemi / ray→düzlem → kendi kodumuz (`_zemin_noktasi` yerine); referans yok, `# Uyarlandı: YOK` notu.

## Riskler

- Kamera 45° + FOV değişimi: çizim düzlemi yansıtması kenarlarda >5 cm sapma; headless ölçülemez, vision-test ile doğrulanır.
- %20 IK düzeltme tavanı: kullanıcı hayal kırıklığı; reddetme nedeni açık metinle gösterilmeli.
- Host zamanı: 0,4 sn kombo ve 0,8 sn cooldown sunucu saati (`Time.get_ticks_msec`) ile hesaplanmalı; istemci zamanına güvenilmez.
- Yüksek ping + 80 ms istek sınırı yanlış sıklık reddi yapabilir.
- Mevcut `kesim_iste` RPC'si adı kullanılıyor; yük değişince eski istemci uyumsuzluğu → AC-11 ile reddedilir (kasıtlı).
- `main.gd` 1224 satır; değişiklikler büyük. Canlı çizim kodu silinmediği için diff gürültülü olabilir.
- Dojo sahnesi `.tscn` yok; `main.gd` içinde dojo modu varsayımı (atdd.md "varsayım" maddesi).
- Test runner'da yeni suite `hareket` (37 vaka) — mevcut 57 vaka sayısı ve sırası değişmez.
- Headless testler `main.gd` örneğini `test_modu=true` ile oluşturur; `_ready` erken döner, sahne bağımlılığı yok. Yeni API'ler bu moda uyumlu olmalı.
