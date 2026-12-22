WEB_INCELEME: chatgpt
AGAC: da39a3ee5e6b
TARIH: 2026-12-22 15:23

[ORTA] godot/ses.gd:62-63, 94-95 — Başsız modda mantiksal_etkin doğal ses bitiminde sıfırlanmıyor. Havuzdaki oynatıcılar ses süresi dolmasına rağmen etkin kalıyor; testler gerçek oynatıcı yaşam döngüsünü doğrulamıyor — Mantıksal ses süresi takibi eklenmeli.
[ORTA] godot/ses.gd:128-152 — _exit_tree() sırasında temizlendi kalıcı olarak true yapılıyor ve ses kaynakları temizleniyor. Aynı düğüm ağaçtan çıkarılıp yeniden eklenirse ses sistemi yeniden başlatılamaz ve sonraki temizlik atlanır — Yeniden giriş desteklenmeli veya düğümün tek kullanımlık yaşam döngüsü garanti edilmeli.İnceleme yalnız son tur diff'iyle sınırlıdır. main.gd bağlantıları ve testler paylaşılmadığından host/istemci çift çalma, ölüm tekrarları ve 412/0 test sonucu bağımsız doğrulanamadı. Başsız ortam sesinin başlatılması engellenmiş ve kapanışta stream referanslarının temizlenmesi eklenmiş.
ENGEL: YOK
KARAR: ONAY

ENGEL: YOK
KARAR: ONAY

ENGEL: YOK
