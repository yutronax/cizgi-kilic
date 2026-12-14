ROLÜN: code-copilot düzeltme turu 2. Önceki turda (duzeltme.prompt.md) yaptığın değişiklikleri Claude headless koştu. Sonuç: 46 PASS, sonra şu hatalarla koşu yarıda kaldı ve geri kalan testler hiç çalışmadı; buna rağmen çıkış kodu 0 döndü:

Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org


Yapılacaklar:
1. gorsel_rpc_iste: multiplayer (veya get_tree()) null iken (test bağlamında node ağaçta değil) çökmesin; testte düğüm ağaca eklenmeli ya da gönderen kimliği enjekte edilebilir olmalı. Gerçek ağ yolundaki authority reddi davranışı korunmalı.
2. calistir.gd:274 — Dictionary'de 'durum' anahtarı yok; dönüş sözleşmesini düzelt (test ile kod aynı anahtarı kullansın).
3. Test koşucusu: herhangi bir SCRIPT ERROR / bir testin tamamlanamaması FAIL sayılmalı ve süreç quit(1) ile bitmeli. Her test bağımsız çalışmalı; biri çökünce diğerleri yine koşmalı ve sonunda toplam "PASS n / FAIL m" basılmalı.
4. Çıkıştaki "1 ObjectDB instance was leaked" uyarısını test koşucusunun kendi oluşturduğu düğümleri serbest bırakarak gider.
Godot'u çalıştıramıyorsan söyle; ben koşacağım. Bitince ne değiştiğini kısa listele.
