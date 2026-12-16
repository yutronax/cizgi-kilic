WEB_TARAMA: artifacts/yaratik-dovus/tarama-harita.md

# W3e: yz-kopru — istemi dosya eki olarak yükleme
Amaç: uzun içerik (diff, tam dosyalar) metin kutusuna yapıştırılmak yerine DOSYA olarak eklensin; kutuya yalnız kısa talimat yazılsın.
- `sor.py`: `--ek <dosya>` (birden çok olabilir). Sunucu kuyruğa {ad, mime, icerik(base64)} ekler (boyut sınırı ör. 5 MB/dosya).
- Uzantı: her site uyarlayıcısında ekleme — sayfadaki `input[type=file]`'a `DataTransfer` ile `File` koy + `change` olayı; input yoksa editöre `drop`/`paste` olayıyla `DataTransfer` (files) gönder. Yükleme bitene kadar bekle (ek önizlemesi/çip görünür, yükleniyor göstergesi kaybolur), sonra gönder.
- Siteler: chatgpt, gemini, aistudio, deepseek. Bir site eki desteklemezse metne geri düş ve `durum` alanına "ek-desteklenmedi" yaz.
- `web_inceleme.py calistir`: paket 15k karakteri geçerse paketi `.txt` ek olarak gönder, kutuya kısa talimat + biçim kuralı (ENGEL/KARAR satırları) yaz.
Testleri güncelle. Kısa rapor. Gerçek denemeyi Claude yapacak.
