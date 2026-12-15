Proje: Çizgi Kılıç (Godot 4.8 GDScript + Blender 5.3). Önce DURUM.md oku.
WEB_TARAMA: artifacts/yaratik-dovus/tarama-harita.md

Görev T1: Tripo'dan üretilen yaratık modelini (tek mesh, iskeletsiz) oyuncu modelinin eklem yapısına uydurup yaratık görseli olarak bağla. Ayrıntı: artifacts/tripo-yaratik/arastirma.md.

Girdi: blender/tripo/samuray_yaratik.glb — tek MESH, 7.962 üçgen, boy 1.8 m (Blender Z yukarı), pivot ayak ortası (z=0), A-poz (kollar gövdeden ~40° açık), yüzü Blender -Y yönüne bakıyor.
Hedef yapı (godot/assets/oyuncu.glb, blender/varliklar.py ile üretilir): kök EMPTY "Oyuncu"; EMPTY eklemler Omuz_L/Omuz_R (→ Dirsek_L/R → El_L/R), Kalca_L/Kalca_R; oyuncu yüzü Blender +Y'ye bakar. Godot kodu bu eklem düğümlerini adla bulup döndürerek canlandırıyor (kollar dinlenmede AŞAĞI sarkık).

1. Yeni Blender betiği `blender/tripo_iskelet.py` (blender -b --python ... -- <girdi.glb> <cikti.glb>):
   a. Modeli Z etrafında 180° döndür (yüz +Y).
   b. Eklem konumlarını modelin kendi geometrisinden tahmin et (boy oranlarıyla başla: omuz ≈ 0.79H, yanal ≈ omuz genişliği; kalça ≈ 0.50H, yanal ±0.06H; dirsek kol boyunun ortası; el bileği kol ucuna yakın) ve parametre olarak üstte adlandırılmış sabitler bırak.
   c. Mesh'i köşe konumuna göre parçalara ayır (bmesh, yüz bazlı; her yüz ağırlık merkezine göre en uygun bölgeye): Govde (gövde+baş), UstKol_L/R, OnKol_L/R, Avuc_L/R, Bacak_L/R (+ayak). Ayrım sınırlarında küçük dikiş açıklığı olabilir; kabul.
   d. Kol parçalarını A-pozdan aşağı sarkık dinlenme pozuna çevir: kol parçalarını omuz ekseni etrafında (Y ekseni) kol yönü dikey olana kadar döndür (sol/sağ ayrı açı, geometriden ölç).
   e. Oyuncu ile AYNI adlarla EMPTY hiyerarşisi kur: Oyuncu > (Govde mesh), Omuz_L > (UstKol_L, Dirsek_L > (OnKol_L, El_L > Avuc_L)), aynısı R; Kalca_L > Bacak_L, Kalca_R > Bacak_R. Her parçanın pivotu eklemde olsun (parça ebeveyn eklemin altında, dünya konumu korunarak).
   f. Tek malzeme ve doku korunur. GLB olarak `godot/assets/yaratik_samuray.glb`'ye dışa aktar. Konsola eklem konumları + parça üçgen sayılarını yaz.
2. Godot: F2.22'de yaratık görseli oyuncu.glb'den (_yaratik_oyuncu_ornekle) üretiliyor. `yaratik_samuray.glb` varsa yaratıklar onu kullansın (yoksa mevcut oyuncu.glb yolu — geri dönüş korunur). Cel malzeme + can_parlaklik/can_doygunluk aynı şekilde uygulansın (yeni mesh adları: Govde, UstKol_*, OnKol_*, Avuc_*, Bacak_* — _boya/cel uygulamasının bunları kapsadığını kontrol et; dokunun yerini cel malzeme alır, gerekirse doku albedo olarak cel'e aktarılır ama soluk palet bozulmasın). Tip başına renk tonu/ölçek farkı korunur. Eklem animasyonu (_animasyon) yaratıkta da aynı adlarla çalışsın.
3. Testler (yeni suite "t1"): (a) yaratik_samuray.glb yoksa eski yol; (b) varsa yaratık düğümü bu sahneden, Omuz_L/R, Dirsek_L/R, El_L/R, Kalca_L/R düğümleri bulunur; (c) cel malzeme ve can parametreleri tüm mesh parçalarında; (d) F2.22 testleri gevşetilmeden geçer.
Kurallar: main.gd ve calistir.gd CRLF. Silme yok. Variant'a `:=` yok. Yeni fonksiyona "# Uyarlandı: YOK — glue: ..." notu. Blender'ı ve Godot'u ÇALIŞTIRMA (Claude koşacak); betik söz dizimini dikkatle yaz. Commit yapma. DURUM.md T1 satırını güncelle + Günlük tek satır. Rapor en çok 5 satır.
