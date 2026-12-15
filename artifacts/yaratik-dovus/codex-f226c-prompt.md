Proje: Çizgi Kılıç (Godot 4.8, GDScript).
WEB_TARAMA: artifacts/yaratik-dovus/tarama-harita.md

F2.26 3. tur — kullanıcı ekran görüntüsüyle bildirdi: oyuncunun önünde yerde çizilen görüş göstergesi HÂLÂ KONİ (açık renkli yelpaze, ~120°, ~10 m). F2.26'da hesap (gorus_bolgesinde) blok şekline geçti ama gösterge mesh'i eski koni sabitleriyle (GORUS_ACI/GORUS_MESAFE) çiziliyor.
Yap: önce göstergenin oluşturulduğu yeri bul (yelpaze/koni mesh, ImmediateMesh/ArrayMesh/CSG/Polygon, GORUS_ACI kullanan çizim). Göstergeyi blok şekliyle değiştir: aynı sabitlerden (GORUS_ON_GENISLIK/DERINLIK, ARKA, YAN, GORUS_BLOK_M) üç dikdörtgen (ön 4×3, arka 2×3, sağ+sol 2'şer blok bant) — tek mesh ya da birleşik; aynı renk/saydamlık; oyuncuyla döner. İsteğe bağlı: blok sınırlarında ince ızgara çizgileri (1 m). Koni çizimi kalmasın (kodu silme yerine blok çizimiyle değiştir).
Test (f226'ya ekle): gösterge mesh'inin XZ sınırları blok şekline eşit (ön uç +3 m, arka uç -3 m, ön yanal ±2 m, arka yanal ±1 m, yan ±2 m) ve koni köşesi (10 m) yok.
CRLF koru. Variant'a `:=` yok. Godot çalıştırma, commit yapma. Rapor en çok 3 satır.
