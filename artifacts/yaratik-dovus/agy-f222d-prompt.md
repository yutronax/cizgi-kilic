Proje: Çizgi Kılıç (Godot 4.8, GDScript).
WEB_TARAMA: artifacts/yaratik-dovus/tarama-harita.md

F2.22 web inceleme RED (artifacts/yaratik-dovus/inceleme-2f6e4b21e70e.md). Hepsini düzelt:
1. [CİDDİ] main.gd ~2185: _yaratik_can_gorunum_guncelle() dt=0.0 ile çağrılıyor. Görünüm güncellemesini _process(delta) içine bağla: her karede mevcut yaratıklar için hedef can oranına yumuşak geçiş + parıltı sönümü. durum() yalnız hedef değeri yazsın.
2. [CİDDİ] main.gd ~2229: _dusunce_gosterimleri_guncelle() çağrısı yanlışlıkla özyinelemeli malzeme fonksiyonunun içine girmiş; durum() fonksiyonunun sonuna (eski yerine) geri taşı. `git diff` ile eski konumu kontrol et.
3. [CİDDİ] f222 can geçişi testi: güncelleme fonksiyonunu elle çağırma; _process(delta) ile birkaç kare ilerlet ve shader parametresini (can_parlaklik) malzemeden oku, düştüğünü/yükseldiğini doğrula.
4. [CİDDİ] Yenilenme testlerini ayır: (a) istemcide can yenilenmez; (b) saldırı/yaklas planında can artmaz; (c) geri çekilmede DUSMAN_CAN'ı aşmaz.
5. [ORTA] DURUM.md'de F2.22 için eklenen günlük satırlarını tek satırda birleştir.
Gevşetme yok. `:=` tipi çıkarılamayana yok. CRLF koru. Godot çalıştırma. Rapor en çok 5 satır.
