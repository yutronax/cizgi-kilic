Proje: Çizgi Kılıç (Godot 4.8, GDScript, host-otoriteli ENet co-op). Önce DURUM.md oku.
WEB_TARAMA: artifacts/yaratik-hasar/tarama-f220.md

Görev F2.20: Yaratıklar oyuncuya hasar veremiyor. Tarama dosyasını oku.
Kök neden: godot/ai/yaratik_ajan.gd DURMA_MESAFESI 1.2 m ama godot/main.gd _sunucu_adim hasarı yalnız < 0.7 m'de uyguluyor; saldiri_planini_kuyrukla main.gd'de hiç çağrılmıyor.
Yap:
1. DURMA_MESAFESI'ne DOKUNMA. main.gd'de saldırı menzilini DURMA_MESAFESI + küçük pay (ör. 0.15) yap; sabiti ajandan oku ya da adlandırılmış sabit olarak tanımla (sihirli sayı yok).
2. Yalnız host (_sunucu_adim): yaratık menzile girince saldiri_planini_kuyrukla çağır; dönen telegraph_seconds kadar telegraf bekle, süre dolunca hedef hâlâ menzilde ise _darbe_uygula. Menzilden çıkarsa saldırı iptal. Aynı yaratık telegraf sırasında yeniden kuyruklamasın. Mevcut sunucu_dusman.erase(did) davranışını (vuruşta yaratığın gitmesi) KORU, yalnız darbe anına taşı.
3. saldiri_planini_kuyrukla imzası/dönüş anahtarları ve _darbe_uygula / Dovus.blok_darbesi akışı değişmesin.
4. Testler (godot/tests/calistir.gd, yeni suite "f220", vaka_sayilari + _alt_kosucu match'ine ekle): (a) 1.2 m'de duran yaratık telegraf sonunda takim_can düşürür; (b) telegraf bitmeden hasar yok; (c) telegraf sırasında menzilden çıkan yaratık vurmaz; (d) istemci (host değil) hasar uygulamaz; (e) menzil > DURMA_MESAFESI. Mevcut testleri silme/gevşetme.
Kurallar: main.gd ve calistir.gd CRLF — satır sonlarını koru. Silme yok. Tipi çıkarılamayan ifadeye `:=` yazma. Her yeni fonksiyonun üstüne "# Uyarlandı: YOK — glue: ..." notu. Godot çalıştırma, commit yapma. DURUM.md Günlük'e bir satır ekle.
