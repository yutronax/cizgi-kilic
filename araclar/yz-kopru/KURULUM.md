# YZ Köprü kurulumu

Köprü sunucusu `127.0.0.1:8766` adresini kullanır.

1. Edge'de `edge://extensions` adresini açın ve **Geliştirici modu**nu etkinleştirin.
2. **Paketlenmemiş yükle** ile `araclar/yz-kopru/uzanti` klasörünü seçin.
3. Bir kez `python araclar/yz-kopru/sor.py chatgpt -m "test" --sure 1` çalıştırın; bu, sunucuyu ve `~/.yz-kopru-anahtar` dosyasını oluşturur.
4. Uzantının **Ayrıntılar → Uzantı seçenekleri** sayfasına dosyadaki anahtarı girip **Kaydet ve sına**ya basın.
5. Kullanacağınız sitelerde oturum açılmış birer sekme bırakın.

AI Studio gönderiminde son çare olarak hata ayıklama API'si kullanılır; Edge bu sırada kısa süreli "hata ayıklanıyor" çubuğu gösterebilir.

Test:

```powershell
python araclar/yz-kopru/sor.py chatgpt -m "Yalnız KOPRU-TAMAM yaz." --sure 600
```

Başarılı çalışmada stdout yalnız `CEVAP=<yol>` verir. Bot kontrolü veya oturum açma gerekirse kullanıcı bunu ilgili sekmede kendisi tamamlar.
