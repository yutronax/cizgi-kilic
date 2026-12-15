Proje: Çizgi Kılıç (Godot 4.8, GDScript).
WEB_TARAMA: artifacts/yaratik-dovus/tarama-harita.md

F2.24 3. tur. Görüş puanı eklendikten sonra 3 eski vaka kırıldı:
1. yaratik_zihni_vaka_0: beklenen sözlükte yeni alanlar yok; gercek'te "gorus_icinde": true, "gorus_aci": 0.0 ek. → Beklentiye gerçek yeni alanları ekle (tam eşitlik kalsın).
2. f219_vaka_21 (görünmez oyuncu takimi_ayir): beklenen=[true,false,true,true,true,false] gercek=[true,false,false,true,false,false].
3. f222_vaka_6 (geri çekilmede yenilenme tavanı): beklenen=[true,true] gercek=[false,true].
2 ve 3 için kök nedeni bul (kodu ve kendi `git diff`ini oku): görüş girdisi (gorus_icinde / yaklas ×1.4 / hayatta_kal +0.3 / ritmi_boz +0.15) bu senaryolarda seçilen planı mı değiştirdi? Vakaların AMACINI koru: senaryoda oyuncunun bakış yönünü (rotation.y) açıkça ayarlayarak eski planın seçildiği koşulu kur ve planı assert et; ya da görüş kodunda gerçek hata varsa (ör. yön işareti ters, açı hesaplanırken y ekseni) en küçük düzeltme. Beklentiyi gevşetme.
Rapor: her vaka için "KÖK NEDEN: <tek cümle>", toplam en çok 4 satır. CRLF koru. `:=` Variant'a yok.
