WEB_TARAMA: artifacts/yaratik-dovus/tarama-harita.md
REFERANS: https://developer.chrome.com/docs/extensions/reference/api/tabs#method-update

# W3i: AI Studio arka plan sekmesinde cevabı yazmıyor
Gözlem (kullanıcı): AI Studio sekmesine en az bir kez girilmezse (sekme etkin değilken) cevap sayfada oluşmuyor/çizilmiyor; bu yüzden köprü boş ya da yarım cevap alıyor (2 bayt, 11 satır).
Yap (araclar/yz-kopru/uzanti/):
1. AI Studio işi başlarken background, o sekmeyi KENDİ penceresi içinde etkin yapsın: `chrome.tabs.update(tabId, {active: true})` — pencereyi öne ALMA (`chrome.windows.update` focused kullanma), kullanıcının diğer penceresine dokunma. İş bitince (cevap yollandıktan sonra) o penceredeki önceki etkin sekmeye geri dön.
2. Cevap bekleme sırasında sekme etkin kalsın; başka bir site işi aynı pencerede sekme değiştirmek isterse sıraya girsin (aynı anda tek "etkinleştirme" sahibi).
3. Diğer siteler (chatgpt/gemini/deepseek) için gerekmiyorsa etkinleştirme yapma.
4. AI Studio cevap bitiş algılaması: durdur/Stop düğmesi kayboldu + son model mesajı 3 sn sabit + metin boş değil; boşsa bekle (en çok süre sınırına kadar).
Testler (araclar/yz-kopru/tests): aistudio işi → tabs.update active çağrıldı, windows.update focused çağrılmadı, bitince önceki sekmeye dönüldü; boş metinle bitiş sayılmaz. `python -m unittest discover -s araclar/yz-kopru/tests` OK.
Dene: `python -I araclar/yz-kopru/sor.py aistudio -m "1+2? yalnız sayı" --sure 150` (kullanıcı uzantıyı yenileyene kadar eski kod; sonucu yine yaz).
Commit ETME. Rapor yalnız: `TEST:`, `DENEME:`.
