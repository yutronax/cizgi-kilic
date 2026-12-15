WEB_TARAMA: aistudio
TARIH: 2026-12-15 20:08

AI Studio taraması (2026-12-15) + canlı log kanıtı (kullanıcının tek oyunculu oyunu, artifacts/yaratik-hasar/kanit/oyun_host.log): 5180 UTILITY kararının 3390'ı strateji=SEPARATE secilen=hayatta_kal (skor 0.720 sabit).
- Kök neden: ai/utility_hedef_secici.gd:29,34 — can_orani <= 0.35 or olum_yogunlugu >= 0.5 ise hayatta_kal_tetikli=true, taban 0.15 yerine 1.2. ai/evren_komutan.gd:16 STRATEJI_AGIRLIKLARI SEPARATE survive 0.6 → 0.72 (tetiksiz 0.09). Histerezis/süre/soğuma yok → koşul sürdükçe sonsuz geri çekilme.
- ai/yaratik_ajan.gd:144-146 hareket_hesapla: mesafe_koru 6 m'ye çekilip durur, başka dala geçmez → yaratık 6 m'de bekler.
- Tek oyuncu: utility_hedef_secici.gd:27,30,36 ayirma_tetikli oyuncu_sayisi >= 2 ister; takimi_ayir asla tetiklenmez ama evren_komutan SEPARATE'i tek oyuncuda da uyguluyor (filtre yok) → diğer hedefler bastırılıyor.
- Düşünce yazısı nedeni göstermiyor: main.gd:74-76 DUSUNCE_ETIKETLERI, 1437-1440 _dusunce_yayinla, 1479-1480 _dusunce_gorunum_metni.
- Düzeltme önerisi: (a) yaratık başına geri çekilme azami süresi + soğuma (karar_ver/ajan durumu; hareket_hesapla imzası korunur), süre dolunca hayatta_kal tetiği kapanır → yaklas; (b) karar sözlüğüne neden alanı (can_az / cok_kayip); (c) oyuncu_sayisi < 2 iken SEPARATE → BALANCED; (d) düşünce metni "Geri çekil: canım az" / "Geri çekil: çok kayıp".
- Riskler: tam sözlük eşitliği bekleyen testler tests/calistir.gd:934,953, 1353+ (_f212), 932-955 determinizm (F213), 2288 (F2.19), 1388,1412 (F214 SEPARATE testleri oyuncu_sayisi vermiyorsa), 2269; main.gd:1493 kümeleme kod eşitliği.
- Belirsiz: can_orani ve olum_yogunlugu hesaplanışı; hangisinin canlıda tetiklediği.
