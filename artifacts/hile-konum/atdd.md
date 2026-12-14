# ATDD — G1 Host konum/hız denetimi (kısa)

Persona: host oyuncu. Amaç: istemcinin gönderdiği konum host tarafından denetlensin; ışınlanma / hız hilesi kabul edilmesin, normal oyunda yanlış alarm olmasın.

## Kabul kriterleri
- AC-1 [Critical] İstemci `konum(p, yon)` gönderir; host son kabul edilen konumdan uzaklığı izinli mesafeyle karşılaştırır. İzinli = `KOSMA_HIZ * 1.3 * dt + 0.5` (dt = son kabul edilen konumdan bu yana gerçek süre, en çok 0.5 sn ile sınırlı). Uygunsa kabul.
- AC-2 [Critical] Atılma: peer'ın atılma beklemesi (`ATILMA_BEKLEME`) dolmuşsa o pencerede ek `ATILMA_HIZ * ATILMA_SURE * 1.2` izin; kullanılınca host o peer için atılma beklemesini başlatır.
- AC-3 [Critical] İzinli mesafeyi aşan konum REDDEDİLİR: host son geçerli konumu korur, yalnız o istemciye düzeltme gönderir (`konum_duzelt` RPC, reliable, authority) ve istemci kendi oyuncusunu oraya alır. Log: `HILE_KONUM peer=<id> mesafe=<m> izin=<m>` (peer başına en çok saniyede 1).
- AC-4 [High] 10 sn içinde ≥5 red → `HILE_SUPHESI peer=<id>` bir kez loglanır (atma YOK).
- AC-5 [Critical] NaN/Inf konum, NaN yön veya arena sınırı dışı konum reddedilir (`HILE_KONUM ... neden=gecersiz|sinir_disi`).
- AC-6 [Critical] Konum, RPC'yi gönderen peer'ın (`multiplayer.get_remote_sender_id()`) oyuncusuna yazılır; başka peer'ın oyuncusu taşınamaz.
- AC-7 [High] Host'un kendi oyuncusu denetlenmez (yerel). Normal 2 kişilik demo koşusunda `HILE_KONUM` = 0 (yanlış alarm yok).
- AC-8 [High] Demo kanıtı: istemci `--demo --hile-isinla` bayrağıyla 10. saniyede bir kez 30 m ışınlanmayı dener → host'ta `HILE_KONUM` ≥1, istemci düzeltilir, oyun sürer.

## Davranış sözleşmesi
| Durum | Sonuç | Log |
|---|---|---|
| Normal yürüme/koşu | kabul | — |
| Atılma (bekleme dolu) | kabul, bekleme başlar | — |
| Işınlanma / hız aşımı | red + düzeltme | HILE_KONUM |
| NaN/sınır dışı | red + düzeltme | HILE_KONUM neden=... |
| 10 sn'de ≥5 red | şüphe | HILE_SUPHESI |
