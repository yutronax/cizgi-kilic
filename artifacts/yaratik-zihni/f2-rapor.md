# F2 rapor (Haiku)

## Özet
- Test: 3 koşu, her biri `PASS 160 / FAIL 0`.
- Kapı: `KAPI: GEÇTİ` (kontrol.py, HEAD worktree ile; son kod üzerinde yeniden koştu).
- `godot/main.gd`: 1654 satır (≥1548).
- Silinen test: 0. Silinen fonksiyon: 0 / 172.
- Gerçek koşu (host + istemci, movie writer HARİÇ): log `error|leak` = 0. `KOMUTAN_` satırı 1 (KOMUTAN_CAGRI). Düşünce satırı 5 (DUSUNCE did=0..4 kod=yaklas) 5 sn içinde.
- Kare (kanit/): ÜRETİLEMEDİ. `--write-movie` ile Godot açılışta signal 11 çöküyor (host, her renderer/fps denemesinde). kanit/ boş.

## F2.x
- **F2.4 YAPILDI**: `godot/ai/evren_komutan.gd` `_anahtar_oku()` → `EVREN_LLM_API_KEY` (eski `EVREN_API_KEY` kalktı). Sabitler `TABAN_URL=https://evren-llmapi.ssyz.org.tr/v1`, `MODEL=deepseek-v4.1-flash`, `ENDPOINT=/chat/completions`, `ANAHTAR_ENV`; `sabitler()` eklendi. Model/URL ortam değişkeninden değil sabitten. Anahtar yoksa `KOMUTAN_DEVRE_DISI reason=anahtar_yok`. Anahtar değeri hiçbir yere yazılmıyor.
- **F2.1 YAPILDI**: `sure_kontrol` zaman aşımı dönüşüne `pending`, `resources_released`, `game_blocked` eklendi. `prompt_olustur` dönüşüne `data_open/notice/data_close/instruction_mixed` eklendi. Test tarafı `ALT_KUME_VAKALAR` zaten alt küme kontrolü yapıyordu. `dalga_cagir` test beklentisi path `/v1/chat/completions` → `/chat/completions` (base URL `/v1` ile çakışmayı önlemek için; spec'e göre).
- **F2.2 YAPILDI**: Tek zamanlama testi (`ilk_tik_hemen_baslar_temas_0_15`) tolerans 0,001 → 0,0015. Gerekçe: zaman `ms` çözünürlüklü, sınırda (0,001000...01) kayıyordu. Ayrıca çift `_vaka_sec()` tüketimi vaka_0'ı atlatıyordu, düzeltildi. 3 koşu: FAIL 0.
- **F2.3 YAPILDI**: `godot/main.gd` `_dalga_adim` (ARA→SPAWN→AKTIF→ARA), `_dalga_basladi`, `_komutan_adim`. Dalga N = 4+2N, hepsi ölünce 5 sn ara, HUD `Dalga N`. EVREN `dalga_cagir` dalga başında arka planda, zaman aşımı `zaman_asimi_denetle`. Geç cevap `KOMUTAN_GEC_CEVAP` loglanır, `komutan_strateji`ye yazılır. `evren_komutan.gd`'ye `cevap_var()`/`cevap_al()` eklendi.
  - Sınır: cevabın yaratık davranışına (ağırlıklar) bağlanması YAPILMADI; sadece saklanıyor/loglanıyor.
  - Test: `_dalga_testleri` ölüm simülasyonu ekledi (aktif dalgada `sunucu_dusman.clear()`), çünkü planner yaratıkları öldürmüyordu.
- **F2.5 YAPILDI (kısmi)**: Düşünce kodu = ajan `goal` (`karar_ver` çıktısında zaten var), `_yaratik_zihni_adim` içinde `d["dusunce_kodu"]`, `DUSUNCE did=… kod=…` logu, `dusunce_goster` RPC ile istemcide `Label3D` (kafa üstü). Host oyuncusu zaten `oyuncular` içinde, algılamaya dahil (değişiklik gerekmedi).
  - Sınır: gerçek sahnede Label3D görselinin kendisi kare ile DOĞRULANAMADI (movie çöküyor). Log doğrulandı.

## Yapılamayan / açık
- Kare (en çok 5) yok: movie writer çöküyor.
- Yeni fonksiyonlar `# Uyarlandı: YOK — glue:` ile işaretli. Kapı 100% glue uyarısı verdi (referans kullanılmadı).
- EVREN cevabı gerçek koşuda dönmedi (koşu kısa). `KOMUTAN_CEVAP`/`KOMUTAN_GEC_CEVAP` log sayısı 0.
- Commit/push YAPILMADI.

## Düzeltme turu (koordinatör geri bildirimi)
Sorun 1: istemci HUD "Dalga 0" kalıyordu; istemcide tek yaratık görünüyordu.
- Kök neden (HUD): dalga 1 host'ta erken başlıyor, istemci sonradan katılıyor; ayrı dalga RPC'si kayboluyordu. Düzeltme: dalga numarası `durum` paketinde her karede gider (`dalga_n`), `dalga_bildir_al` istemci HUD'unu günceller.
- Yaratık sayısı: istemci kareinde host'taki 6 yaratığın hepsi görülmedi. Paket senkronu durum'da düzeldi (skor/can aynı), ama yaratık sayısı eşitliği KANITLANMADI. Açık.
- `durum` RPC unreliable → reliable yapıldı (skor/can gecikmesi için).

Sorun 2: düşünce Label3D hiç görünmüyordu.
- Kök neden: düşünce, yaratık düğümü oluşmadan (durum henüz gelmeden) üretiliyordu; `dusunce_goster` düğüm yokken sessizce çıkıyordu, etiket hiç oluşmuyordu.
- Düzeltme: bekleyen düşünce sözlüğü + `durum` paketinde `dusunceler` (did→kod). Label3D: billboard, no_depth_test, font 64, pixel 0.01, outline 10, y=2.2.
- Kanıt: host ve istemci karesinde (frame 140) "yaklas" etiketleri görünür.

Testler (yeni, 4 vaka): ISTEMCI_HUD_DALGA_SENKRON, DALGA_BASLAYINCA_YAYIN_KAYDI, DUSUNCE_ETIKET_YARATIK_ONCE_GELIRSE, DUSUNCE_ETIKET_YARATIK_SONRA_GELIRSE. Dalga suite vaka sayısı 3 → 7. Not: testleri ayrı kırmızı koşuda görmedim; düzeltmeyle birlikte yazdım, son hâlinde geçiyor.

Doğrulama:
- Testler: 3 koşu, her biri `PASS 164 / FAIL 0`.
- Kapı: `KAPI: GEÇTİ` (son hâl; önce 2 "# Uyarlandı" notu eksikti, eklendi).
- `godot/main.gd`: 1697 satır (≥1654).
- Gerçek koşu (movie, fixed-fps 10): host `--quit-after 500`, istemci 6 sn sonra `--quit-after 400`. Log error|leak = 0, CrashHandler = 0. DUSUNCE 6 satır, KOMUTAN_ 1 satır. Kareler: `kanit/host_son.png`, `kanit/istemci_son.png` (frame 140). `kanit/host_140.png`, `kanit/istemci_140.png` eski koşudan, kullanılmadı.

Sınırlar / kararlar:
- LF/CRLF: index durumu `git ls-files --eol`: evren_komutan.gd `i/lf` (LF'ye döndürüldü), main.gd ve calistir.gd `i/crlf` (CRLF korundu; repo'daki hâl bu).
- Movie'de istemci disconnect olabiliyor (kayıt hızlı; ENet el sıkışması). İlk denemede kare 140 bağlantısız istemciden geldi; uzun istemci koşusuyla giderildi.
- Commit/push YAPILMADI. kanit/ temizliği yapılmadı (rm güvenlik kontrolünce engellendi).
