WEB_TARAMA: artifacts/yaratik-dovus/tarama-harita.md

Görev F2.29 (Çizgi Kılıç, Godot 4.8). Yaratık saldırısı 'saldir' animasyonuna bağlansın (kullanıcı kararı):
- Saldırı başlayınca yaratık 'saldir' animasyonunu baştan oynatır (süresi ~4.67 sn; animasyon uzunluğunu AnimationPlayer'dan oku, sabit yazma).
- VURUŞ ANI = animasyonun 1.47. saniyesi (YARATIK_VURUS_ANI_SN = 1.47). O anda yaratık ile oyuncu arası yatay mesafe ≤ 1.5 m (YARATIK_VURUS_MENZIL_M = 1.5) ise hasar verilir; değilse hasar YOK (oyuncu kaçabilir).
- Tek vuruş: bir animasyonda en çok bir kez hasar.
- Animasyon bitene kadar yaratık yerinde kalır (hareket etmez, oyuncuya döner), sonra normal davranışa döner; mevcut YARATIK_SALDIRI_BEKLEME_SN mantığıyla çelişirse bu kural geçerli.
- Mevcut telegraf (saldırı uyarısı) varsa animasyon başlangıcıyla birleşsin; eski anında hasar yolu kaldırılsın.
- Hasar yalnız host'ta hesaplanır; istemci animasyonu görür, hasar uygulamaz.
- Yaratık saldırı sırasında ölürse/darbe alırsa vuruş iptal.

Testler: vuruş anından önce hasar yok; 1.47 sn'de ≤1.5 m ise hasar; >1.5 m ise hasar yok; tek vuruş; animasyon süresince yerinde kalma; istemcide hasar yok; ölünce iptal. Eski F2.20/F2.23 saldırı testlerini yeni kurala uyarla, gevşetme.
GDScript: Variant ifadelerde `:=` kullanma.
Rapor en çok 5 satır.


DURUM: Codex bu görevi yarıda bıraktı (kota). main.gd ve tests/calistir.gd kısmen değişti; şu an parse hatası var: tests/calistir.gd:2564 "Expected statement, found Indent". Mevcut değişiklikleri incele, hatayı düzelt ve görevi tamamla. Doğrula: godot --headless --path godot -s res://tests/calistir.gd → FAIL 0.
