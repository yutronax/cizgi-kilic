WEB_TARAMA: artifacts/yz-global/tarama-parcali.md
REFERANS: https://github.com/qodo-ai/pr-agent (parçalı inceleme fikri; kod kopyalama)

# G4b: Parçalı inceleme düzeltmeleri
Kapsam: yalnız `araclar/yz-global/web_inceleme.py`, `araclar/yz-global/hooks/pre-commit`, `araclar/yz-global/tests/`. `godot/`, DURUM.md, belgeler ve global `~/.yz-araclar` kopyasına dokunma. Commit etme, gerçek web isteği atma.

1. `calistir`: iki denemede de cevapsız kalan ya da `cevap_karari` = EKSIK olan parça önbelleğe YAZILMASIN. Şu an `BELİRSİZ: hata` önbelleğe giriyor ve sonraki koşu onu bir daha sormuyor. Eski önbellekteki EKSIK kayıt da yok sayılıp yeniden sorulsun.
2. Önbellek anahtarı gönderilen istemin tam içeriğinin özetini de içersin (sınır, --tam, istem dosyası değişince eski cevap kullanılmasın).
3. RED ve EKSIK sonuç da görev klasörüne yazılsın, bulgular kaybolmasın: RED → `inceleme-<ağaç>.md` (KARAR: RED, ENGEL: VAR); EKSIK → `inceleme-eksik-<ağaç>.md`, `PARCA: <tamamlanan>/<toplam>` gerçek sayıyla, KARAR: EKSIK, ENGEL: VAR. Çıkış kodu 2 kalsın. ONAY gelince aynı ağacın eksik dosyası geçersiz sayılmalı. `_goz_al` yalnız ONAY'da çalışsın.
4. pre-commit: parça gövdelerindeki `ENGEL: YOK` satırı RED dosyayı geçirmesin. Karar yalnız dosyanın SON `KARAR:` ve SON `ENGEL:` satırından okunsun. `KULLANICI_KARARI:` davranışı aynı kalsın.
5. `TUR_SINIRI` kullanılmıyor: aynı görevde ONAY/RED ile biten tur sayısı 3'e ulaşınca `calistir` açık hata versin, `--zorla` ile geçilsin. EKSIK dosyalar tur sayılmasın.
6. "BELİRSİZ" metni bulgu açıklamasında geçince tüm parça EKSIK olmasın; yalnız KARAR/ENGEL satırı yoksa ya da satır başında `BELİRSİZ:` varsa EKSIK. İstem metni bununla uyumlu olsun.

Her madde için, düzeltme olmasa düşecek test yaz. Test: `python -m unittest discover -s araclar/yz-global/tests`.
Rapor 2-3 satır.
