G2 vaka 7 için cel malzeme güvenliği düzeltildi.

- Shader null ise cel uygulanmıyor, mevcut malzeme korunuyor.
- Yüzey override erişimleri gerçek slot sayısıyla sınırlandı.
- Oyuncu, GLB ve direk yollarında yalnız shader’ı geçerli malzemeler kullanılıyor.
- G2 testleri slot ve shader doğrulamasıyla güçlendirildi; beklentiler gevşetilmedi.
- CRLF korundu, `DURUM.md` güncellendi.
- Godot çalıştırılmadı, commit yapılmadı.

Değişen kodlar: [main.gd](</C:/Users/kuyus/OneDrive/Belgeler/Masaüstü/fortnite/godot/main.gd:402>), [calistir.gd](</C:/Users/kuyus/OneDrive/Belgeler/Masaüstü/fortnite/godot/tests/calistir.gd:1590>).