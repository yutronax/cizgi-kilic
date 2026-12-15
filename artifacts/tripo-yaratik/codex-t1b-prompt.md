Proje: Çizgi Kılıç (Godot 4.8, GDScript, host-otoriteli). Önce DURUM.md oku.
WEB_TARAMA: artifacts/yaratik-dovus/tarama-harita.md

Görev T1: Kemikli + animasyonlu yaratık modelini oyuna bağla. Model: godot/assets/yaratik_samuray.glb (Claude koydu). İçerik: Skeleton3D (Mixamo kemikleri "mixamorig:*"), tek skinned MeshInstance3D (7.962 üçgen, tek malzeme+doku), AnimationPlayer animasyonları: "idle" (döngü), "yuru" (yerinde yürüme, döngü), "saldir", "darbe" (vurulma), "olum". Modelin boyu 1.0 m; yüz yönünü oyunda doğrula (gerekirse 180° döndür).
Bağlam: F2.22'de yaratık görseli oyuncu.glb'den üretiliyor (_yaratik_oyuncu_ornekle; eklem düğümlerini döndüren _animasyon; cel malzeme + can_parlaklik/can_doygunluk; tip başına renk/ölçek). Tarama B bölümüne bak.
Yap:
1. yaratik_samuray.glb varsa yaratıklar onu kullansın; yoksa mevcut oyuncu.glb yolu aynen (geri dönüş). Ölçek: 1.8 m boy (tip başına ölçek farkı bunun üstüne çarpılır).
2. Animasyon durumu (istemci ve host'ta görsel; host otoritesi değişmez, yeni ağ alanı gerekiyorsa durum() paketine küçük bir anim kodu ekle): hareket ediyorsa "yuru" (hıza göre oynatma hızı), duruyorsa "idle", saldırı telegrafı/darbe anında "saldir" (bir kez), yaratık hasar alınca "darbe" (bir kez, sonra önceki döngüye dön), ölünce "olum" (bir kez, son karede kal; mevcut ölüm/silme akışı bekletilmeden çalışır — silme gecikmesi gerekiyorsa en çok olum süresi kadar, host mantığını değiştirme). Geçişlerde kısa karışım (blend ~0.15 sn).
3. Cel malzeme + can_parlaklik/can_doygunluk skinned mesh'e uygulansın (doku albedo olarak korunabilir ama soluk palet ve cel bantları bozulmasın). Mürekkep dış çizgisi çalışsın. Tip başına renk tonu korunur.
4. Eski eklem animasyonu (_animasyon: Omuz/Dirsek/El/Kalca) bu modelde çalıştırılmasın (düğümler yok; hata/uyarı üretmesin).
5. Testler (yeni suite "t1"): (a) glb yoksa eski yol; (b) varsa yaratık düğümünde AnimationPlayer + 5 animasyon; (c) hareket→yuru, durma→idle; (d) saldırı/darbe/ölüm tetikleri doğru animasyonu başlatır; (e) cel malzeme ve can parametreleri skinned mesh'te; (f) boy ~1.8 m; (g) F2.22/F2.23/F2.25 testleri gevşetilmeden geçer.
Kurallar: main.gd ve calistir.gd CRLF. Silme yok. Variant'a `:=` yok. Yeni fonksiyona "# Uyarlandı: YOK — glue: ..." notu. Godot çalıştırma, commit yapma. DURUM.md T1 satırını güncelle + Günlük tek satır. Rapor en çok 5 satır.
