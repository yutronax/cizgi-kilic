WEB_TARAMA: artifacts/yz-global/tarama-parcali.md
REFERANS: https://github.com/qodo-ai/pr-agent (büyük PR'ı token sınırına göre dosya/hunk parçalarına bölme ve atlanan dosyayı bildirme fikri; kod kopyalama)

# G4: Web incelemesi büyük diff'i kesiyor → parçalı inceleme
Kaynak: `araclar/yz-global/web_inceleme.py` (+ gerekirse `yz-kopru`, iki kopya aynı kalsın).
Kanıt: `SINIR = 30000` diff'i sessizce kesiyor; 18 Aralık incelemesi yalnız "paket kırpılmış" diye RED. Bugün AI Studio ~32 sn sonra RESPONSE_NOT_STARTED, ChatGPT büyük istekte ATTACHMENT_UNSUPPORTED (ek yükleme zaman aşımı); kısa istekler ikisinde de çalışıyor.
Yap (`calistir`):
1. Diff `--ignore-cr-at-eol` ile üretilsin (calistir.gd'deki ~7.800 satırlık fark satır sonu kaynaklı olabilir; ölç, raporla). Yalnız satır sonu değişen dosyayı açıkça listele.
2. Diff'i dosya, gerekirse hunk sınırından böl; tek hunk sığmazsa satırdan böl. Hiçbir satır kaybolmasın. İzlenmeyen yeni metin dosyaları dahil. İkili dosyaları içerik yerine ad+boyut olarak listele. Parça boyu ayarlanabilir (varsayılan ChatGPT'nin ek dosyaya çevirmeyeceği güvenli boy; gerekçele).
3. Her parça: görev özeti, `PARÇA i/n`, tüm değişen dosyaların listesi. Modele "başka parçada olan eksik bağlam CİDDİ sayılmaz, BELİRSİZ yaz" de.
4. Her parça ayrı istek, sırayla. RESPONSE_NOT_STARTED/zaman aşımında parça başına bir yeniden deneme. Biten parçalar ağaç özeti + parça özeti + site ile önbelleğe alınsın; yeniden çalıştırma kaldığı yerden sürsün. Ağaç değişirse önbellek geçersiz.
5. Birleşik karar: bir parça RED/ENGEL: VAR → RED. Eksik, hatalı, kararsız parça → `EKSIK`; inceleme dosyasına ONAY yazılmaz, çıkış ≠ 0. Tümü ONAY → tek `inceleme-<ozet>.md`, `PARCA: n/n` satırıyla. pre-commit bu dosyayı mevcut biçimde kabul etsin; `PARCA` varsa ve n/n değilse reddetsin. İnceleme boyunca ağaç değiştiyse kaydetme.
6. Eski yol (`hazirla`/`kaydet`) sessiz kesme yapmasın: sığmıyorsa hata versin, parçalı komutu önersin. `son tur` kipi de parçalansın. Tur sayısı parçaları değil incelemeyi saysın.
7. `calistir --kuru`: istek göndermeden parça sayısı, boyları ve dosya listesini yazsın.
8. Testler: kayıpsız birleşme, uzun tek hunk, CRLF, Türkçe dosya adı (git tırnaklaması `core.quotepath`; agac_ozeti.py'de de düzelt: tırnaklı yol "silindi" sayılıyor), ikili dosya, bir parça RED/eksik/hatalı, önbellekten sürdürme, ağaç değişimi, kanca PARCA denetimi.
Sınır: `godot/` altına DOKUNMA. `~/.yz-araclar`a yazma, kur.sh çalıştırma, süreç sonlandırma, gerçek web isteği gönderme (testte sahte gönderici). DURUM.md/belgelere dokunma. Commit ETME.
Rapor: `DOSYALAR:`, `TEST:`, `OLCUM:` (kuru çalıştırma: parça sayısı, CRLF sonrası satır), `NOT:`.
