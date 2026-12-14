ROLÜN: code-copilot düzeltme turu 3. Claude testleri hem headless hem pencereli modda koştu; ikisinde de sonuç aynı: "PASS 29 / FAIL 27", çıkış 1 (koşucunun artık dürüst olması iyi).

Tekrarlanan hatalar (her main_vaka_N alt sürecinde aynı iki satır geliyor):
     27 FAIL main_kose_kamera_api_1280: API cagrisi tamamlanmadi veya null dondu: _kamera_guncelle
     27 FAIL main_kose_kamera_api_1920: API cagrisi tamamlanmadi veya null dondu: _kamera_guncelle
      1 FAIL main_vaka_0: child exit=1 script_error=false
      1 FAIL main_vaka_10: child exit=1 script_error=false
      1 FAIL main_vaka_11: child exit=1 script_error=false
      1 FAIL main_vaka_12: child exit=1 script_error=false
      1 FAIL main_vaka_13: child exit=1 script_error=false
      1 FAIL main_vaka_14: child exit=1 script_error=false

Bir alt sürecin tam çıktısından örnek (ilk 40 satır):
FAIL main_vaka_0: child exit=1 script_error=false
Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org
PASS main_entegrasyonu_yuklenir
PASS kesim_iki_gecerli_kabul
VISUAL_RPC_REJECT event=death sender=0 reason=non_authority
VISUAL_RPC_REJECT event=hit sender=0 reason=non_authority
VISUAL_RPC_REJECT event=combo sender=0 reason=non_authority
FAIL main_kose_kamera_api_1280: API cagrisi tamamlanmadi veya null dondu: _kamera_guncelle
FAIL main_kose_kamera_api_1920: API cagrisi tamamlanmadi veya null dondu: _kamera_guncelle
FX_BUDGET_DROP type=death_piece active=5 limit=6
FAIL main_vaka_0: child exit=1 script_error=false
Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org
PASS main_entegrasyonu_yuklenir
PASS kesim_iki_gecerli_kabul
VISUAL_RPC_REJECT event=death sender=0 reason=non_authority
VISUAL_RPC_REJECT event=hit sender=0 reason=non_authority
VISUAL_RPC_REJECT event=combo sender=0 reason=non_authority
FAIL main_kose_kamera_api_1280: API cagrisi tamamlanmadi veya null dondu: _kamera_guncelle
FAIL main_kose_kamera_api_1920: API cagrisi tamamlanmadi veya null dondu: _kamera_guncelle
FX_BUDGET_DROP type=death_piece active=5 limit=6
FAIL main_vaka_1: child exit=1 script_error=false
Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org
PASS main_entegrasyonu_yuklenir
PASS kesim_ikiden_az_ret
VISUAL_RPC_REJECT event=death sender=0 reason=non_authority
VISUAL_RPC_REJECT event=hit sender=0 reason=non_authority
VISUAL_RPC_REJECT event=combo sender=0 reason=non_authority
FAIL main_kose_kamera_api_1280: API cagrisi tamamlanmadi veya null dondu: _kamera_guncelle
FAIL main_kose_kamera_api_1920: API cagrisi tamamlanmadi veya null dondu: _kamera_guncelle
FX_BUDGET_DROP type=death_piece active=5 limit=6
FAIL main_vaka_2: child exit=1 script_error=false
Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org
PASS main_entegrasyonu_yuklenir
PASS kesim_nokta_ust_siniri
VISUAL_RPC_REJECT event=death sender=0 reason=non_authority
VISUAL_RPC_REJECT event=hit sender=0 reason=non_authority
VISUAL_RPC_REJECT event=combo sender=0 reason=non_authority
FAIL main_kose_kamera_api_1280: API cagrisi tamamlanmadi veya null dondu: _kamera_guncelle
FAIL main_kose_kamera_api_1920: API cagrisi tamamlanmadi veya null dondu: _kamera_guncelle
FX_BUDGET_DROP type=death_piece active=5 limit=6
FAIL main_vaka_3: child exit=1 script_error=false
Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org
PASS main_entegrasyonu_yuklenir
PASS kesim_rate_limit_yan_etkisiz
VISUAL_RPC_REJECT event=death sender=0 reason=non_authority

Yapılacaklar:
1. main_kose_kamera_api_1280/1920: _kamera_guncelle null dönüyor/tamamlanmıyor. Test ile kod arasındaki dönüş sözleşmesini düzelt (kamera durumu/ekran konumu döndürsün ya da test sonucu kameranın kendisinden okusun). Köşede oyuncunun orta %60'ta kaldığı gerçek kamera ile doğrulanmalı — testi zayıflatma.
2. Köşe kamera testleri her main_vaka_N alt sürecinde tekrar çalışmasın; her vaka yalnız kendi testini koşsun.
3. main_vaka_N "child exit=1 script_error=false" — vaka kendi testinin başarısızlığını mı yoksa köşe testinin başarısızlığını mı yansıtıyor ayır; her vakanın çıktısında hangi testin düştüğü yazsın.
Godot'u çalıştıramıyorsan söyle. Bitince ne değiştiğini kısa listele.
