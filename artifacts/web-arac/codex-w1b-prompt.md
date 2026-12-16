WEB_TARAMA: artifacts/yaratik-dovus/tarama-harita.md

# W1b: `web_inceleme.py calistir` düzeltmesi

Durum: yeni Edge profilinde girişler yapıldı. `python -I araclar/web_inceleme.py calistir --gorev artifacts/video-kontrol --site chatgpt --istem artifacts/video-kontrol/codex-f230-prompt.md` artık gönderiyor ama şu hatayla bitiyor:
`HATA: cevap zorunlu ENGEL: VAR|YOK ve KARAR: ONAY|RED satırlarını içermiyor`

Yap:
1. Hata durumunda da ham cevabı `artifacts/<g>/inceleme-ham-<n>.txt` dosyasına yaz ve yolunu hata satırında ver (teşhis için).
2. Gönderilen metnin sonunda cevap biçimi açıkça istensin (bulgular [CİDDİ]/[ORTA]/[KÜÇÜK] + son iki satır `ENGEL: VAR|YOK`, `KARAR: ONAY|RED`). `hazirla`'nın ürettiği paket bunu zaten içeriyorsa, sorun cevabın erken/eksik okunmasıdır: cevap bitişini (durdur düğmesi kaybolması + metin sabitliği) bekle, son asistan mesajının TAMAMINI oku.
3. Satırlar markdown içinde (**ENGEL:** gibi, kod bloğu, Türkçe büyük harf) gelirse de tanı.
4. Kendin dene: aynı komutu chatgpt ile koştur; 3 satır çıktısı alınana kadar düzelt. Ham cevabı rapora yapıştırma; yalnız değişen dosyalar + son komut çıktısının 3 satırı.
