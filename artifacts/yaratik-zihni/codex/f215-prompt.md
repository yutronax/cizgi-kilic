Proje: Çizgi Kılıç (Godot 4.8). Önce `DURUM.md` oku. Şartname: `artifacts/yaratik-zihni/atdd.md` (strateji anlamları; AC-11 altındaki 2026-12-15 karar notu: ağırlıklar strateji tablosundan).

İKİ BAĞIMSIZ İŞ. İkisini de yap.

## F2.15 — Strateji uygulanıyor ama hedef değişmiyor
Kanıt `artifacts/yaratik-zihni/kanit/f214_host_2oyuncu.log` (2 oyunculu gerçek koşu, SEPARATE tablo ağırlığı uygulandı):
`UTILITY ... strateji=SEPARATE secilen=yaklas skorlar=hayatta_kal:0.240,ritmi_boz:0.240,takimi_ayir:0.400,tuket:0.180,yaklas:0.900` (ve yaklas:1.350). Hiçbir strateji altında yaklas dışında hedef seçilmedi.
Ağırlık tablosu: seçili stratejinin ağırlığı 2.0, diğerleri 0.6 (BALANCED hepsi 1.0). Yani taban skorlar: takimi_ayir ≈ 0.2, yaklas ≈ 1.5–2.25 → 2.0 ağırlık bile yetmiyor.

Dosya: `godot/ai/utility_hedef_secici.gd` (taban skorlar), gerekirse `godot/ai/yaratik_ajan.gd` (dünya durumundan gelen girdiler: oyuncular arası mesafe/açıklık, blok, stamina, ritim).
YAP:
1. Her hedefin taban skorunu ATDD'deki strateji koşuluna bağla ve aynı ölçeğe (0–1.5 civarı) getir:
   - takimi_ayir: ≥2 oyuncu VE oyuncular birbirine YAKIN (≤5 m) iken yüksek (ATDD: SEPARATE oyuncular yakınken). Şu anki uygulama açıklık/uzaklığa bağlıysa yönü düzelt.
   - yaklas (blind_angle): hedef blok yaparken / görüş dışı açı varken yüksek; aksi hâlde orta (hep en yüksek olmasın).
   - tuket (exhaust): hedef staminası yüksekken yüksek.
   - ritmi_boz: hedef saldırı ritmi düzenliyken yüksek.
   - hayatta_kal: yaratık canı düşükken / ölüm yoğunluğu yüksekken yüksek.
2. Kural (test edilecek): koşulu sağlanan bir hedef, kendi stratejisinin 2.0 ağırlığı altında diğer hedefleri (0.6 ağırlıkla) GEÇMELİ. BALANCED altında koşulu en güçlü olan hedef seçilir.
3. Mevcut F2.12 / F2.14 testlerindeki sayısal skor beklentileri değişirse: beklentiyi SİLME, yeni ölçeğe göre güncelle ve yanına `# F2.15: taban skor ölçeği yeniden dengelendi` yorumu koy. Davranış beklentileri (BALANCED→yaklas gibi) senaryoya göre hâlâ anlamlıysa koru.
Testler: her strateji için koşulunu sağlayan bir senaryoda kendi hedefi seçilir (5 vaka); 2 oyuncu yakınken SEPARATE→takimi_ayir, uzakken SEPARATE→takimi_ayir seçilmez; AC-4 determinizm korunur.

## F2.16 — Godot→Ollama isteği ~34 sn, Ollama'nın kendi süresi ~3.6 sn
Kanıt: `godot/tests/komutan_cesitlilik.gd` çıktısı: `sure=33.5 load_duration=0.019 total_duration=3.386` (her istekte ~30 sn fark).
Dosya: `godot/ai/evren_komutan.gd` (`_gonder`, HTTPRequest kurulumu, sonuç işleme, süre denetimi).
Olası nedenler (kontrol et): HTTPRequest bağlantının kapanmasını bekliyor (Ollama keep-alive; `Connection: close` başlığı ekle), `use_threads`, gövde akışı (`stream:false` gerçekten gidiyor mu), süre/poll mantığında 30 sn'lik bir bekleme ya da `request_completed` sinyalinin geç bağlanması, bir zamanlayıcı/aralık sabiti.
YAP: kök nedeni bul, düzelt. Hedef: `komutan_cesitlilik.gd` `sure` değeri ≤ 8 sn (total_duration + birkaç sn). EVREN yolunu bozma.
Test: istek başlıklarında `Connection: close` (ya da bulduğun düzeltmenin birim testi).

## KURALLAR
Değiştirebileceğin: `godot/ai/utility_hedef_secici.gd`, `godot/ai/yaratik_ajan.gd`, `godot/ai/evren_komutan.gd`, `godot/main.gd`, `godot/tests/calistir.gd`, `godot/tests/komutan_cesitlilik.gd`, `DURUM.md`. Silme yok; `godot/main.gd` ≥ 1861 satır; satır sonlarını değiştirme; yeni fonksiyona `# Uyarlandı: YOK — glue: <neden>`. Godot'yu ÇALIŞTIRMA. Commit YAPMA. API anahtarı hiçbir yere yazılmaz.
DURUM.md: F2.15 ve F2.16 satırları "🟡 Codex yazdı, Claude doğrulayacak" + kök neden (1'er cümle); Günlük'e Codex satırı.
Kısa rapor: her iş için kök neden, değişen dosya:fonksiyon, yeni taban skor formülleri (kısa), güncellenen eski test beklentileri (adlarıyla), eklenen testler.
