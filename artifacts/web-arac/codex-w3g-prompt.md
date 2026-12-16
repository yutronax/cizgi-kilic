WEB_TARAMA: artifacts/yaratik-dovus/tarama-harita.md

# W3g: yz-kopru — soru gidiyor, cevap geliyor ama yerele DÖNMÜYOR
Gözlem (kullanıcı): DeepSeek/Gemini/ChatGPT'de soru (ekli) gönderiliyor, model cevaplıyor; ama sunucuya `/cevap` hiç gelmiyor (artifacts/web-cevap'e yeni dosya yok, sor.py 90 sn zaman aşımı). W3d (yeni sohbet + sayfa yeniden yüklenince bekleyen işi sürdürme) ve W3e/W3f (ek) sonrası başladı; W3d öncesi metin akışı cevabı döndürüyordu.
Az önce ortak.js'de `chrome.storage.session` → `chrome.storage.local` yapıldı (içerik betiğinde session erişimi hata veriyordu).
Muhtemel nedenler: yeni sohbet için sayfa yeniden yüklenince gönderim sonrası "cevabı izle + /cevap gönder" adımı yeni sayfada başlatılmıyor; ya da "işlendi" kimliği gönderimden önce yazılıp izleme atlanıyor; ya da bitiş koşulu hiç sağlanmıyor.
Yap: akışı tek durum makinesine bağla — iş durumu storage.local'da {id, asama: 'gonderilecek'|'gonderildi'|'bitti'}; sayfa her yüklendiğinde içerik betiği aşamaya göre devam etsin ('gonderildi' ise yalnız cevabı izleyip /cevap yollasın). Bitiş: durdur düğmesi yok + son asistan mesajı 3 sn sabit; en çok 180 sn, dolunca eldeki metni durum='zaman-asimi' ile yine de yolla. Her adımda console.info('[yz-kopru]', adim, id). Testleri güncelle. Kısa rapor.
