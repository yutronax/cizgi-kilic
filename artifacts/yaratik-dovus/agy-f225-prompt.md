Proje: Çizgi Kılıç (Godot 4.8, GDScript, host-otoriteli). Önce DURUM.md oku.
WEB_TARAMA: artifacts/yaratik-dovus/tarama-harita.md

Görev F2.25: Yardımlaşma (kullanıcı: "canı azalanı korumak için diğerleri bir anda onun önüne gelsin"). Tarama D bölümünü oku (yaratik_zihni_adim ~1605; karar_ver; utility_hedef_secici HEDEF_SIRASI; goap_planlayici EYLEMLER/HEDEFLER; hareket_hesapla).
Yap:
1. yaratik_zihni_adim host'ta her yaratık için en yakın YARALI dost (can_orani <= 0.35, KORUMA_MENZILI 8 m içinde, kendisi değil) ve onu tehdit eden oyuncu konumunu bulsun; karar_ver girdisine `yarali_dost` {id, pos, tehdit_pos} eklensin (yoksa boş).
2. Yeni hedef "koru" (utility + GOAP eylemi): yarali_dost varken ve kendisi yaralı değilken skor yüksek (KORU_TABAN 1.5 × strateji ağırlığı, yoksa 1.0); F2.21 soğuma/zorunlu yaklas kuralını bozma. Bir yaralıyı en çok KORUYUCU_AZAMI (2) yaratık korusun (host tarafında sayaç; fazlası normal davranır).
3. hareket_hesapla `plan.has("koru")`: yaralı dost ile tehdit eden oyuncu arasındaki noktaya (yaralıdan oyuncuya doğru 1.5 m) hızlı git: KORU_HIZ_CARPANI 1.6 ("bir anda" hissi); arena sınırı korunur.
4. Düşünce yazısı: "Koru!" ; yaralı yaratık o sırada geri çekilir (F2.21 akışı).
5. Testler (yeni suite "f225"): (a) yaralı dost yoksa koru seçilmez; (b) yaralı dost + menzilde → koru seçilir, hedef nokta yaralı-oyuncu arasında; (c) koruyucu 1.6× hızla hareket eder; (d) en çok 2 koruyucu; (e) kendisi yaralıysa korumaz (geri çekilir); (f) soğuma kuralı korunur; (g) istemcide hesaplanmaz. Mevcut testleri gevşetme; HEDEF_SIRASI/skor tam eşitliği bekleyenleri gerçek yeni alanla güncelle.
Kurallar: CRLF koru. Silme yok. Variant'a `:=` yok. Yeni fonksiyona "# Uyarlandı: YOK — glue: ..." notu. Godot çalıştırma, commit yapma. DURUM.md F2.25 🟡 + Günlük tek satır. Rapor en çok 5 satır.
