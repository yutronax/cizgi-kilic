WEB_TARAMA: artifacts/yaratik-dovus/tarama-harita.md
REFERANS: YOK - köprü erişim testi, kod yazılmayacak

# Köprü testi
Dosya değiştirme. Sırayla şu 4 komutu çalıştır ve her birinin süresini ölç:
`python -I araclar/yz-kopru/sor.py <site> -m "Merhaba, 3+4 kaç? Yalnız sayıyı yaz." --sure 150` — site: chatgpt, gemini, aistudio, deepseek.
Rapor yalnız 4 satır: `<site>: <sn> sn | <CEVAP dosyasındaki ilk 20 karakter ya da HATA mesajı>`.
