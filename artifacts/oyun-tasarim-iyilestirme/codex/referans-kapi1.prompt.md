referans-kod kapısı BAŞARISIZ (kontrol.py çıktısı):
Değişen/yeni fonksiyon: 5 | referanslı: 3 | glue: 0 | notsuz: 2
NOTSUZ   godot/main.gd:627 _process()
NOTSUZ   godot/main.gd:1155 _kaynaklari_temizle()

Kural: değiştirdiğin HER fonksiyonun hemen üstünde şu formatta not olmalı:
# Uyarlandı: <repo-klasör-adı>/<repo içindeki dosya yolu> (<lisans>) — <neyi aldın>
Referansta karşılığı olmayan yapıştırıcı kod için: # Uyarlandı: YOK — glue: <neden referans yok>
Not dosya yolu artifacts/oyun-tasarim-iyilestirme/referans/repolar/ altında gerçekten var olmalı.

Yap: Bu iki fonksiyondaki değişiklik için repolar/ altında karşılığı varsa (ör. kapanış/temizlik kalıbı) onu bul, gerekirse kodu ona göre uyarla ve not ekle; gerçekten referans yoksa dürüstçe "YOK — glue" notu koy. Başka fonksiyonu değiştirme. Testleri bozma. Bitince hangi notu neden koyduğunu yaz.
