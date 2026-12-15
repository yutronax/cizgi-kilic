Proje: Çizgi Kılıç (Godot 4.8, GDScript).
WEB_TARAMA: artifacts/yaratik-dovus/tarama-harita.md

T1.1 2. tur. Değişikliğinden sonra eski vakalar kırıldı:
FAIL f222_vaka_1: F222_ISTEMCI_MALZEME_PARAMETRESI: beklenen=true gercek=false
FAIL f222_vaka_2: F222_CAN_DUSUS_VE_YUKSELIS_PARILTISI: beklenen=true gercek=false
Kök nedeni bul: "tek malzeme override" sonrası can parametreleri (can_parlaklik/can_doygunluk) yazılan malzeme ile testlerin/oyunun okuduğu malzeme ayrıştı mı (surface override vs material_override), ya da oyuncu.glb geri dönüş yolunda (çok parçalı mesh) malzeme artık atanmıyor mu? Oyun hatasıysa düzelt: can parametreleri hem kemikli model hem oyuncu.glb geri dönüş yolunda görünen malzemeye yazılmalı. Test yalnız eski yerden okuyorsa, okunan yeri gerçek görünen malzemeye çevir (beklentiyi gevşetme). Rapor: "KÖK NEDEN: <tek cümle>" + en çok 2 satır. CRLF koru. Variant'a `:=` yok.
