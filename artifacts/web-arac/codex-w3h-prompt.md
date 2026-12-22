WEB_TARAMA: artifacts/yaratik-dovus/tarama-harita.md
REFERANS: https://developer.chrome.com/docs/extensions/reference/api/tabs

# W3h: yz-kopru uzantısı sekmeleri kendisi açsın/yenilesin (Playwright yok)
Sorun: içerik betiği bir süre sonra yoklamayı bırakıyor; kullanıcı sekmeyi F5'lemeden soru gitmiyor. Sekme kapalıysa da hiç gitmiyor.
Yap (araclar/yz-kopru/uzanti/background.js + manifest + sunucu.py):
1. İçerik betiği her yoklamada background'a "nabız" (site, tabId, zaman) yollasın.
2. Background `chrome.alarms` ile (MV3 uyusa da uyanır) her 20 sn: sunucudan `/bekleyen` (site başına kuyruk uzunluğu; sunucuya ekle, anahtarlı) sorgula. Kuyrukta iş olan site için: o sitenin sekmesi yoksa `chrome.tabs.create({url, active:false})` (site başına tek sekme; pencereyi öne alma); sekme var ama son nabız > 30 sn önceyse `chrome.tabs.reload(tabId)`. Aynı sekmeyi 60 sn içinde iki kez yenileme.
3. Manifest izinleri: "tabs", "alarms" (dar tut). KURULUM.md'ye not.
4. sor.py zaman aşımını değiştirme.
Testler (araclar/yz-kopru/tests): bekleyen iş + nabız yok → yenile; sekme yok → aç; 60 sn kuralı. `python -m unittest discover -s araclar/yz-kopru/tests` geçsin.
Bitince: kendin dene — sunucu açık değilse `python -I araclar/yz-kopru/sunucu.py` arka planda başlat; `python -I araclar/yz-kopru/sor.py deepseek -m "2+2? yalnız sayı" --sure 150` (kullanıcı uzantıyı yenileyene kadar eski kod çalışır; sonucu yine raporla). Commit etme (Claude kullanıcı onayıyla yapar). Rapor: dosyalar + test satırı + deneme sonucu.
