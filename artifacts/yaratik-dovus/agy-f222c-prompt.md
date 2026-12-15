Proje: Çizgi Kılıç (Godot 4.8, GDScript).
WEB_TARAMA: artifacts/yaratik-dovus/tarama-harita.md

F2.22 3. tur. Senin değişikliğinden sonra ESKİ bir vaka kırıldı:
FAIL yaratik_zihni_vaka_5: F213_HEDEF_YOK_SEARCH_POSITION_HAREKETI: beklenen=[true, true] gercek=[false, false]
Kök nedeni bul (kodu oku, akışı izle; `git diff` ile kendi değişikliğine bak): hedef yokken yaratık search_position'a doğru neden hareket etmiyor? Olası: geri çekilme yenilenmesi/plan kontrolü hareketi engelliyor, yaratık düğümü değişti (oyuncu modeli) ve konum okunan düğüm farklı, durum() can alanı paketin sırasını kaydırdı, yeni kod sunucu_dusman sözlüğüne beklenmeyen alan koydu.
Oyun hatasıysa en küçük düzeltme; vakayı gevşetme, silme.
Rapor ilk satır "KÖK NEDEN: <tek cümle>", en çok 3 madde. CRLF koru.
