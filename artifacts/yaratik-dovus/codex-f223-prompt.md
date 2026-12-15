Proje: Çizgi Kılıç (Godot 4.8, GDScript, host-otoriteli). Önce DURUM.md oku.
WEB_TARAMA: artifacts/yaratik-dovus/tarama-harita.md

Görev F2.23: Yaratık oyuncuya vurunca yok oluyor (kullanıcı şikâyeti). Tarama dosyasının A bölümünü oku (main.gd _yaratik_saldiri_adim ~1219-1245, erase ~1233).
Yap:
1. Darbe anında sunucu_dusman.erase(did) KALDIR; yaratık yaşamaya devam eder, yalnız can <= 0 iken mevcut _dusman_olduur yolu ile ölür.
2. Tekrarlı saldırı: darbeden sonra yaratık başına YARATIK_SALDIRI_BEKLEME_SN (1.2 sn) bekleme; bekleme bitince menzildeyse yeniden telegraf → darbe. Bekleme sırasında yeniden kuyruklama yok. Host-only korunur.
3. Darbe sonrası kısa geri sekme (YARATIK_GERI_SEKME_M 0.6 m, hedeften uzağa) — iç içe geçmesin.
4. Testler: f220 beklentilerini (darbe anında silme) yeni davranışa göre güncelle (gevşetme yok); yeni suite "f223": (a) darbe sonrası yaratık sunucu_dusman'da kalır; (b) bekleme bitmeden ikinci darbe yok; (c) bekleme sonrası menzildeyse ikinci darbe olur, takim_can iki kez düşer; (d) can 0 olunca ölür (_dusman_olduur); (e) istemci darbe uygulamaz; (f) geri sekme mesafesi.
Kurallar: CRLF koru. Silme yok (erase satırı dışında). `:=` tipi çıkarılamayana yok. Yeni fonksiyona "# Uyarlandı: YOK — glue: ..." notu. Godot çalıştırma, commit yapma. DURUM.md F2.23 satırını 🟡 yap + Günlük'e bir satır. Rapor en çok 5 satır.
