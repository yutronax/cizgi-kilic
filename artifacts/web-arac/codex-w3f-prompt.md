WEB_TARAMA: artifacts/yaratik-dovus/tarama-harita.md

# W3f: yz-kopru — ek yüklendikten sonra gönderilmiyor
Gözlem (kullanıcı, DeepSeek; Gemini/AI Studio'da da aynı şekilde 120 sn cevap yok): dosya eki sohbete yükleniyor (çip görünüyor) ama gönder düğmesine basılmıyor; iş takılıyor.
Muhtemel neden: uzantı "yükleme bitti" koşulunu hiç sağlanmış görmüyor (yanlış gösterge seçicisi / sonsuz bekleme) ya da yüklemeden sonra metin/gönder adımı çağrılmıyor.
Yap (araclar/yz-kopru/uzanti/ — ortak.js ve site dosyaları):
- Yükleme bekleme: en çok 30 sn; bitti sayılacak koşullar — gönder düğmesi etkin (disabled/aria-disabled değil) VE sayfada yükleniyor göstergesi (progress, spinner, "uploading") yok. Süre dolunca yine de gönder dene, durum'a "ek-bekleme-zaman-asimi" yaz.
- Yüklemeden sonra metni (talimatı) yaz ve sitenin normal gönder akışını çalıştır (metin-only yolla aynı fonksiyon; AI Studio'da Run düğmesi seçicisi `.run-button-label` metni 'Run' olan buton).
- Her adımda `console.debug('[yz-kopru]', adim)` kaydı bırak (teşhis için).
Testleri güncelle. Kısa rapor.
