Proje: Çizgi Kılıç (Godot 4.8). Önce `DURUM.md` oku.

GÖREV F2.8: Yaratık düşünce yazıları (Label3D, kafa üstünde) çok büyük ve yaratıklar toplanınca üst üste binip okunmuyor. Kanıt kare: `artifacts/yaratik-zihni/kanit/host_son.png` (5 "yaklas" yazısı üst üste).
Mevcut ayar (F2.5 düzeltmesi): billboard, no_depth_test, font_size 64, pixel_size 0.01, outline 10, y=2.2. Yer: `grep -n "Label3D\|dusunce_goster\|_dusunce" godot/main.gd`.

İSTENEN:
1. Boyut: font_size 32, pixel_size 0.006, outline_size 6 (ekranda yaratık gövdesi genişliğini çok aşmasın). y offset 1.9.
2. Kalıcı değil, değişince göster: düşünce kodu DEĞİŞTİĞİNDE yazı 2.5 sn görünür, son 0.5 sn'de saydamlaşarak kaybolur. Aynı kod tekrar gelirse yeniden gösterme (her karede yayınlansa bile).
3. Yığılma: aynı düşünce kodunu gösteren ve birbirine 2.5 m'den yakın yaratıklardan yalnız BİRİ yazıyı gösterir, yazının sonuna ` ×N` eklenir (N = o kümedeki yaratık sayısı). Farklı kodlar ayrı kalır ama dikeyde 0.35 m kaydırılarak üst üste binmesi önlenir.
4. Görünüm metni: kodu oyuncuya okunur Türkçe kısa etikete çevir (sabit sözlük): yaklas→"Yaklaş", takimi_ayir→"Ayır", tuket→"Yor", ritmi_boz→"Ritmi boz", hayatta_kal→"Geri çekil", gozle→"Gözle"; bilinmeyen kod olduğu gibi. Log ve ağ verisi (`dusunce_kodu`) DEĞİŞMEZ, yalnız ekrandaki metin.
5. Host ve istemci aynı kuralı uygular (istemci karar üretmez, yalnız gösterimi kümeler).

TESTLER (`godot/tests/calistir.gd`, `_f28_testleri` + `vaka_sayilari["f28"]`): etiket boyut ayarları; kod değişince görünür / aynı kod tekrarında yeniden tetiklenmez / 2.5 sn sonra gizli; 3 yakın aynı kodlu yaratık → tek görünür etiket "Yaklaş ×3"; uzak olanlar ayrı; sözlük eşlemesi; dusunce_kodu ağ verisi değişmedi. Mevcut F2.5/düzeltme turu testlerindeki boyut beklentileri değişirse silme, güncelle ve `# F2.8:` yorumu koy.

KURALLAR: Değiştirebileceğin: `godot/main.gd`, `godot/tests/calistir.gd`, `DURUM.md`. Silme yok; `godot/main.gd` ≥ 1968 satır; satır sonlarını değiştirme; `var x := <tipsiz değer>` KULLANMA (parse hatası; açık tip yaz); yeni fonksiyona `# Uyarlandı: YOK — glue: <neden>`. Godot'yu ÇALIŞTIRMA. Commit YAPMA. DURUM.md: F2.8 "🟡 Codex yazdı, Claude doğrulayacak"; Günlük'e Codex satırı.
Kısa rapor: değişen dosya:fonksiyon, eklenen/güncellenen testler.
