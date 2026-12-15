Proje: Çizgi Kılıç (Godot 4.8, GDScript, host-otoriteli ENet co-op). Önce DURUM.md oku.
WEB_TARAMA: artifacts/oyuncu-senkron/tarama-a2-senkron.md

Görev A2: Oyuncu konumları istemcilere gitmiyor; istemciler diğer oyuncuları donmuş görüyor. Tarama dosyasını oku.
Yap:
1. Sunucu, kabul edilmiş (G1 denetiminden geçmiş) tüm oyuncuların (host'un kendisi dahil) id, konum ve yön (rotation.y) bilgisini her sunucu adımında istemcilere yaysın. Tercih: mevcut durum() paketine oyuncu dizileri ekle (ya da ayrı unreliable RPC — gerekçeni rapora yaz).
2. İstemci gelen pakette KENDİ id'sini uygulamasın; diğer oyuncuların düğüm konumunu yumuşatarak (lerp, ~15/sn) güncellesin, yönünü ata. Yeni bağlanan oyuncu için düğüm yoksa mevcut _oyuncu_ekle yolunu kullan.
3. G1 düzeltme yolu (konum_duzelt) ve host denetimi aynen kalsın.
4. Testler (test koşucusu betiği, yeni suite "a2", vaka_sayilari + _alt_kosucu match'ine ekle): (a) yayın paketi tüm oyuncuların id+konum+yönünü içerir; (b) istemci kendi id'sini uygulamaz; (c) istemci diğer oyuncunun düğümünü paket konumuna doğru günceller; (d) host oyuncusu (id 1) pakette var; (e) bilinmeyen id gelince çökmez. Mevcut testleri silme/gevşetme; durum() imzası değiştiyse eski çağrıları güncelle.
Kurallar: ana betik ve test koşucusu CRLF — satır sonlarını koru. Silme yok. Tipi çıkarılamayan ifadeye `:=` yazma. Her yeni fonksiyonun üstüne "# Uyarlandı: YOK — glue: ..." notu. Godot ÇALIŞTIRMA (testleri Claude koşar). Commit yok. DURUM.md (CRLF) Günlük'e "## 6. Günlük"ten sonraki ilk ayırıcı satırın hemen altına tek satır ekle.
Sonunda kısa rapor: değişen dosyalar/fonksiyonlar, seçilen yol, eklenen testler.
