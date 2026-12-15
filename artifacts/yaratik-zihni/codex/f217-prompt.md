Proje: Çizgi Kılıç (Godot 4.8). Önce `DURUM.md` oku.
WEB_TARAMA: artifacts/yaratik-zihni/tarama-f217.md

GÖREV F2.17 (Gemini incelemesi `artifacts/yaratik-zihni/inceleme-af48fa7b89e1.md` ve web taraması yukarıda): düşünce etiketi kümelemesi.
Web taramasındaki yerleri ve mimari tercihi uygula (`godot/main.gd` `_dusunce_gosterimleri_guncelle`):
1. Temsilci `kume.min()` KALSIN (yazı zıplamasın). Kümenin başlangıç zamanı = üyelerin en büyük (en yeni) `baslangic`'i; yaş/solma bununla hesaplansın.
2. Küme etkinken üyelerin bireysel kaydı süre dolduğu için erken silinip kümeden düşmesin: bir üye, kümesinin başlangıcına göre hâlâ etkinse kalır. Küme tamamen süresi dolunca kayıtlar temizlenir (F2.8 bellek kuralı korunur). Küme ayrıldığında eski üyeler yeniden BELİRMESİN (kendi süresi dolmuşsa gizli kalsın).
3. Farklı kodlu kümelerin dikey katman çakışması: iki kümenin herhangi iki üyesi arasındaki en kısa mesafe < DUSUNCE_KUME_MESAFESI ise katman += 1.
TESTLER (`_f28_testleri`'ne ekle, `vaka_sayilari["f28"]` güncelle): 3 yaratık, ikisi 2.4 sn önce, biri şimdi aynı koda geçti → tek etiket "Yaklaş ×3" GÖRÜNÜR ve solmuyor; 2.5 sn daha sonra gizli ve kayıtlar temiz; temsilcileri uzak ama üyeleri yakın iki farklı kodlu küme → farklı katman; küme dağılınca süresi dolmuş eski üye yeniden görünmez. Mevcut F2.8 testlerini silme/gevşetme.
KURALLAR: Yalnız `godot/main.gd`, `godot/tests/calistir.gd`, `DURUM.md`. Silme yok; `main.gd` ≥ 2064; satır sonları aynı; `var x := <tipsiz>` kullanma; yeni fonksiyona `# Uyarlandı: YOK — glue: <neden>`; Godot çalıştırma; commit yapma. DURUM.md F2.17 "🟡 Codex yazdı, Claude doğrulayacak"; Günlük'e Codex.
Kısa rapor.
