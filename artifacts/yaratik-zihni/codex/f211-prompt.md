Proje: Çizgi Kılıç (Godot 4.8, GDScript). Önce `DURUM.md` dosyasını oku.

GÖREV F2.11: Demo için `--dalga-hizli` komut satırı bayrağı ekle.

Amaç: Gerçek koşuda komutan stratejisinin sonraki dalgada uygulandığını görebilmek. Şu an `--host --demo` koşusunda dalga 2'ye hiç ulaşılmıyor.

İstenen davranış (yalnız `--demo` VE `--dalga-hizli` birlikte verildiğinde; bayrak yoksa oyun AYNEN eskisi gibi):
1. Dalga 1 en geç 20 saniye (gerçek süre) sonra biter: kalan yaratıklar o anda temizlenir ya da ölü sayılır, normal "hepsi öldü" yolu tetiklenir.
2. Dalga arası 5 sn yerine 2 sn.
3. Böylece dalga 2 en geç ~25 sn'de başlar. Dalga 3 de aynı kuralla.
4. Log satırları: başlangıçta `DALGA_HIZLI aktif=true`, her erken bitişte `DALGA_HIZLI_BITIR wave=<n>`.
5. Süre ölçümü gerçek saniye ile (`Time.get_ticks_msec`) olsun; `--fixed-fps` ile oyun zamanı hızlansa bile gerçek süreye göre çalışsın (komutan cevabı gerçek sürede geliyor).

Bayrak okuma: `godot/main.gd` içinde mevcut `--demo` / `--host` argümanlarının okunduğu yeri `grep -n "\-\-demo" godot/main.gd` ile bul ve aynı yöntemle ekle. Dalga mantığı: `grep -n "_dalga_adim\|DALGA_ARA\|dalga_durum" godot/main.gd`.

Test: `godot/tests/calistir.gd` içinde dalga testlerinin olduğu yere (`grep -n "_dalga_testleri" godot/tests/calistir.gd`) yeni vakalar ekle:
- bayrak yokken dalga 20 sn sonra erken BİTMEZ,
- bayrak varken 20 sn dolunca dalga biter ve ara 2 sn olur,
- `--demo` olmadan `--dalga-hizli` tek başına etkisizdir.
Mevcut test yardımcılarını ve vaka biçimini kullan; zamanı test edebilmek için süre kaynağını enjekte edilebilir yap (mevcut `_simdi()` benzeri bir yöntem varsa onu kullan).

KESİN KURALLAR:
- Yalnız şu dosyaları değiştir: `godot/main.gd`, `godot/tests/calistir.gd`, `DURUM.md`.
- HİÇBİR fonksiyonu, testi veya satır bloğunu SİLME. `godot/main.gd` şu an 1727 satır; sonuç ≥ 1727 olmalı. Var olan kodu yeniden yazma, yalnız ekle / küçük değişiklik yap.
- Satır sonlarını değiştirme (dosya CRLF ise CRLF kalsın).
- Yeni her fonksiyonun üstüne: `# Uyarlandı: YOK — glue: <kısa neden>`.
- Godot'yu ÇALIŞTIRMA (bu ortamda çalışmaz). Testleri Claude koşacak.
- Git commit YAPMA.
- `DURUM.md` → Görev panosunda F2.11 satırını "🟡 Codex yazdı, Claude doğrulayacak" yap; Günlük tablosunun en üstüne "Codex" satırı ekle.

Bitince kısa rapor yaz: değişen dosya:fonksiyon listesi, eklenen test adları, varsayımların.
