Proje: Çizgi Kılıç (Godot 4.8). Önce `DURUM.md` oku. F2.13 düzeltme turu (önceki turun değişiklikleri çalışma ağacında, commit edilmedi).

SORUN: Önceki turda hedef yokken plan `["gozle", "yaklas"]` yapıldı ve `godot/tests/calistir.gd` içindeki eski beklenti `"plan": ["gozle", "mesafe_koru"]` değiştirildi. Bu ATDD'ye aykırı: `artifacts/yaratik-zihni/atdd.md` davranış tablosu satır 3: `{"ok":true,"code":"AI_TARGET_UNAVAILABLE","plan":["gozle","mesafe_koru"]}`. Kullanıcı kararı: ATDD'ye geri dön.

YAP:
1. `godot/ai/yaratik_ajan.gd` `karar_ver`: hedef yokken plan TAM OLARAK `["gozle", "mesafe_koru"]` olsun. `search_position` (arena merkezi) alanı ve düşünce kodu `gozle` KALSIN.
2. Arama hareketi plan adından değil `search_position`'dan yürüsün: `godot/main.gd` hareket kodu hedef yokken `search_position`'a doğru yavaş (normal hızın ~%50'si) hareket ettirsin. Böylece sözleşme korunur, yaratık donmaz.
3. `godot/tests/calistir.gd`: AI_TARGET_UNAVAILABLE beklentisinde plan yine `["gozle", "mesafe_koru"]` olsun (diğer eklenen alanlar kalabilir). Hedefsiz yaratığın hareket ettiğini doğrulayan test `search_position`'a doğru konum değişimini kontrol etsin.
4. Başka hiçbir davranışı değiştirme. Spawn düzeltmesi (`_spawn_konumu_algilanabilir_yap`) kalsın.

KURALLAR: Silme yok; `godot/main.gd` ≥ 1811 satır; satır sonlarını değiştirme; Godot'yu ÇALIŞTIRMA; commit YAPMA. `DURUM.md` F2.13 satırına "plan ATDD'ye döndü (gozle, mesafe_koru), arama search_position ile" notu ekle.
Kısa rapor: değişen dosya:fonksiyon.
