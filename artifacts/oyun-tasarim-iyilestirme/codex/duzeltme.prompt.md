ROLÜN: pipeline'ın `code-copilot` düzeltme turu. Önkoşullar mevcut: artifacts/oyun-tasarim-iyilestirme/atdd.md, plan.md, test_diff.md, code_diff.md ve red-team incelemesi artifacts/oyun-tasarim-iyilestirme/codex/inceleme.out.md. İncelemeyi oku.

Kullanıcı kararı: "Önce mekaniği halledelim." Bu turda YALNIZ mekanik/doğruluk/güvenilirlik bulgularını düzelt; renk paleti, ışık, zemin rengi, model görünümü (AC-14/15 görsel kalite) bu turun KAPSAMI DIŞI — onlara dokunma.

Düzeltilecek bulgular (inceleme.out.md'deki):
1. [high] Görsel RPC'lerde yetkisiz çağrı reddi ve VISUAL_RPC_REJECT kaydı gerçek RPC yollarında uygulanmalı; _gorsel_rpc_dogrula ölü kod kalmasın.
2. [high] Köşe/kenar tepe görünümünde yerel oyuncu kadrajın ortasına yakın kalmalı (alt kenara kaymamalı). Tepe açısında kamera odak noktası oyuncunun üstünde olsun; AC-3/AC-5 kadraj şartını gerçek kamera projeksiyonuyla doğrulayan bir test ekle (Camera3D.unproject_position ile oyuncunun ekran konumu orta %60 içinde).
3. [medium] kesim_iste: güvenilmeyen PackedVector3Array için nokta sayısı üst sınırı ve oyuncu başına istek sıklığı sınırı.
4. [medium] Görüş konisi görseli arena sınırının dışına taşmasın (koni arena sekizgeniyle kırpılsın ya da yarıçap kenara kadar sınırlansın). Görünürlük kuralı aynı kalsın.
5. [medium] Asset partial-success sayacı gerçek yükleme sonucunu saysın (load başarısız / PackedScene değil → fallback sayılır); varlik_secimi.gd yardımcısı main.gd'de gerçekten kullanılsın.
6. [medium] Dedup tüm kalıcı görsel olaylarda (isabet, kombo dahil; kombo'ya event_id) ve uygulanan_eventler sınırlı/temizlenen yapıda olsun.
7. [medium] Atomik iki parçalı ölüm efekti efekt_butcesi.gd'deki atomik kararı üretimde kullansın (kapasite sınırında yarım ölüm efekti olmasın).
8. [medium] --quit-after / pencere kapanışında temiz çıkış: ENet peer kapatma, tween'ler ve havuz düğümlerinin serbest bırakılması (_exit_tree / NOTIFICATION_WM_CLOSE_REQUEST). Hedef: çıkışta "leaked at exit" hatası kalmasın.
9. [low] Köşe bilgisi kamera modu kararında kullanılsın ya da kaldırılsın (gereksiz hesap kalmasın).

Kurallar:
- Önce her düzeltme için başarısız bir test ekle/güncelle (godot/tests/calistir.gd), sonra kodu düzelt. Mevcut 42 testin hepsi geçmeye devam etmeli.
- Mevcut çalışan özellikleri bozma (kol IK, eklem sınırları, atılma, görüş kuralı, X kombo, host otoritesi, --host/--join/--demo/--demo-kose).
- Godot'u çalıştıramazsan (sandbox "Erişim engellendi" verebilir) bunu yaz; testleri ben koşacağım.
- yedek/ klasörüne dokunma. code_diff.md ve test_diff.md'ye bu turun notunu ekle.
Bitince: bulgu → değişiklik → test eşlemesini kısa listele.
