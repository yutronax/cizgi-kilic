Proje: Çizgi Kılıç (Godot 4.8, GDScript). Önce DURUM.md oku.
WEB_TARAMA: artifacts/oyuncu-senkron/tarama-a2-senkron.md

A2 ikinci tur — ChatGPT web incelemesi RED (artifacts/oyuncu-senkron/inceleme-cevap1.txt). Claude testleri koştu: 269/0, iki kişilik koşuda hata yok. Düzelt:
1. [CİDDİ] Host otoritesi: durum() call_local olduğu için oyuncu paketinin uygulanması host'ta da çalışıyor. Oyuncu paketini YALNIZ istemcide (multiplayer.is_server() değilse) işle; host kendi kabul ettiği konumlara dokunmasın.
2. [CİDDİ] Kesintisiz yumuşatma: durum() gelince uzak oyuncuların hedef konum ve yönünü bir sözlükte sakla (bilinmeyen id için mevcut _oyuncu_ekle yolu kalır); istemcinin her karesinde (_process(delta) içinde, sunucu değilse) uzak oyuncu düğümlerini hedefe 15/sn oranla lerp et, yönü ata. Kendi id'sini asla uygulama. Oyuncu ayrılınca hedef kaydı temizlensin.
3. [ORTA] Testler: mevcut 5 A2 vakasını koru (gerekirse yeni yapıya göre çağrıyı güncelle ama beklentiyi gevşetme) ve ekle: (a) host modunda paket uygulanmaz (sunucuda oyuncu konumu değişmez); (b) istemcide durum() çağrısı oyuncu dizileriyle hedef kaydeder ve birkaç süreç adımında düğüm hedefe yaklaşır (entegrasyon); (c) kendi id'si hedef kaydına girmez. vaka_sayilari["a2"] güncelle.
4. [KÜÇÜK] DURUM.md görev panosunda A2 satırını "🟡 doğrulanıyor" yap.
Kurallar: ana betik ve test koşucusu CRLF — koru. Silme yok (gereksiz kalan yardımcı fonksiyon kalabilir ya da yeniden kullan). Tipsiz `:=` yok. Yeni fonksiyona "# Uyarlandı: YOK — glue: ..." notu. Godot çalıştırma. Commit yok. Kısa rapor.
