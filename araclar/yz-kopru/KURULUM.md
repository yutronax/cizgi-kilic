# YZ Köprü kurulumu

Köprü sunucusu `127.0.0.1:8766` adresini kullanır.

1. Edge'de `edge://extensions` adresini açın ve **Geliştirici modu**nu etkinleştirin.
2. **Paketlenmemiş yükle** ile `araclar/yz-kopru/uzanti` klasörünü seçin.
3. Bir kez `python araclar/yz-kopru/sor.py chatgpt -m "test" --sure 1` çalıştırın; bu, sunucuyu ve `~/.yz-kopru-anahtar` dosyasını oluşturur.
4. Uzantının **Ayrıntılar → Uzantı seçenekleri** sayfasına dosyadaki anahtarı girip **Kaydet ve sına**ya basın.
5. Uzantıyı kod güncellemelerinden sonra yeniden yükleyin. Bekleyen iş geldiğinde uzantı ilgili siteyi arka planda kendisi açar; yanıt vermeyen açık sekmeyi en fazla dakikada bir yeniler.

Uzantı bekleyen işleri `chrome.alarms` ile 20 saniyede bir denetler; bunun için `tabs` ve `alarms` izinleri kullanılır. Açılan sekmeler etkin yapılmaz ve pencere öne getirilmez.

AI Studio gönderiminde son çare olarak hata ayıklama API'si kullanılır; Edge bu sırada kısa süreli "hata ayıklanıyor" çubuğu gösterebilir.

Test:

```powershell
python araclar/yz-kopru/sor.py chatgpt -m "Yalnız KOPRU-TAMAM yaz." --sure 600
```

Başarılı çalışmada stdout yalnız `CEVAP=<yol>` verir. Bot kontrolü veya oturum açma gerekirse kullanıcı bunu ilgili sekmede kendisi tamamlar.

Sağlayıcılar: `chatgpt`, `gemini`, `aistudio`, `deepseek`, `perplexity`, `grok`, `manus`. DeepSeek, Perplexity, Grok ve Manus yalnız metin içindir. Çıktı dosyası `artifacts/` altında olmalıdır. Desteklenen eklerin toplam sınırı 5 MiB'dir. `AUTH_REQUIRED`, `SELECTOR_CHANGED`, `RESPONSE_NOT_STARTED`, `RESPONSE_INCOMPLETE`, `ATTACHMENT_UNSUPPORTED` ve `NO_OPERATION` terminal hataları `.hata.txt` dosyasına gider; CLI kod 2 döndürür. Normal yanıt izleme sınırı 120 saniyedir.
