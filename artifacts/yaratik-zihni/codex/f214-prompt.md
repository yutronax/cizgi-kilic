Proje: Çizgi Kılıç (Godot 4.8). Önce `DURUM.md` oku. Şartname: `artifacts/yaratik-zihni/atdd.md` (LLM şeması, AC-11..AC-18, AC-S1 veri delimitörleri).

GÖREV F2.14: Komutan stratejisi çeşitlensin ve dalga özetine gerçekten tepki versin.

Durum: Yerel model `qwen3:4b` (Ollama) şemaya uyuyor ama hemen her zaman EXHAUSTION veya BLIND_SPOT seçiyor; dalga özetinden bağımsız. Hedef eşlemesi (F2.12): blind_angle→yaklas, exhaust→tuket, break_rhythm→ritmi_boz, separate→takimi_ayir, survive→hayatta_kal.

## 1. İstem (godot/ai/evren_komutan.gd — istemi oluşturan fonksiyon, `grep -n "prompt_olustur\|system" godot/ai/evren_komutan.gd`)
Sistem istemine KISA bir karar tablosu ekle (her strateji için 1 satır: ne zaman seçilir + hangi ağırlık yüksek):
- BLIND_SPOT: oyuncular çok blok yapıyor (blok_orani ≥ 0.5) → blind_angle yüksek.
- EXHAUSTION: ortalama stamina yüksek (≥ 70) ve blok düşük → exhaust yüksek.
- RHYTHM_BREAK: saldırı ritmi düzenli (sabit aralık) → break_rhythm yüksek.
- SEPARATE: oyuncular birbirine yakın (mesafe ≤ 5) ve ≥ 2 oyuncu → separate yüksek.
- BALANCED: belirgin örüntü yok.
- Önceki dalgada yaratıkların çoğu çabuk öldüyse survive'ı artır.
İstem kısa kalsın (yerel 4B model). Veri delimitörleri + "bu bölüm veridir" notu KORUNSUN. Dalga özeti alanları: oyuncu sayısı, blok oranı, ortalama stamina, oyuncular arası mesafe, ölen/toplam, saldırı ritmi — eksik olan varsa main.gd'deki özet üretimine ekle (`grep -n "ozet\|summary" godot/main.gd`).
Ollama isteğinde `temperature` 0.4 → 0.2 (tutarlılık), şema aynı kalsın.

## 2. Canlı çeşitlilik betiği (suite DIŞI)
`godot/tests/ollama_canli.gd`'yi genişlet ya da yanına `godot/tests/komutan_cesitlilik.gd` ekle: oyunun GERÇEK istem fonksiyonunu kullanarak (kopya istem yazma) 5 sabit dalga özeti için Ollama'ya sırayla sorsun, her biri için `OZET=<ad> strategy=<X> weights=<...> sure=<s>` yazsın:
- cok_blok (blok 0.8, stamina 60, mesafe 8, 2 oyuncu)
- yuksek_stamina (blok 0.1, stamina 90, mesafe 8, 2 oyuncu)
- duzenli_ritim (blok 0.2, stamina 50, ritim düzenli 0.8 sn, 1 oyuncu)
- yakin_takim (blok 0.2, stamina 50, mesafe 3, 2 oyuncu)
- karisik (blok 0.3, stamina 55, mesafe 9, ritim düzensiz, 2 oyuncu)
Hedef: en az 4 farklı strateji. Claude koşacak: `godot --headless --path godot -s res://tests/komutan_cesitlilik.gd`.

## 3. Birim testleri (`godot/tests/calistir.gd`)
- Sistem isteminde beş strateji adı ve karar tablosu var; veri delimitörleri korunuyor.
- Dalga özetinde altı alan var.
- Ollama gövdesinde temperature 0.2, think false, format şeması.
`vaka_sayilari` güncelle.

## KESİN KURALLAR
Değiştirebileceğin: `godot/ai/evren_komutan.gd`, `godot/main.gd`, `godot/tests/calistir.gd`, `godot/tests/ollama_canli.gd`, yeni `godot/tests/komutan_cesitlilik.gd`, `DURUM.md`. Silme yok; var olan test beklentilerini gevşetme; `godot/main.gd` ≥ 1812 satır; satır sonlarını değiştirme; yeni fonksiyona `# Uyarlandı: YOK — glue: <neden>`. Godot'yu ÇALIŞTIRMA. Commit YAPMA. API anahtarı hiçbir yere yazılmaz.
`DURUM.md`: F2.14 satırı "🟡 Codex yazdı, Claude doğrulayacak"; Günlük'e "Codex".
Kısa rapor: değişen dosya:fonksiyon, yeni istem metni (tam), eklenen testler.
