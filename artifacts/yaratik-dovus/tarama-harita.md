WEB_TARAMA: agy
TARIH: 2026-12-15 20:57

Dosya değiştirilmedi (salt-okuma tarama).

### A) Darbe Anında Yok Olma, Can/Ölüm ve Tekrarlı Saldırı (F2.23)
1. [main.gd:1233-1236](file:///C:/Users/kuyus/OneDrive/Belgeler/Masaüstü/fortnite/godot/main.gd#L1233-L1236) (`_yaratik_saldiri_adim`): Telegraf sayacı (`saldiri_telegraf_kalan`) sıfırlanınca `sunucu_dusman.erase(did)` çağrılıp yaratık siliniyor ve `_darbe_uygula` çalıştırılıyor.
2. [main.gd:2153-2156](file:///C:/Users/kuyus/OneDrive/Belgeler/Masaüstü/fortnite/godot/main.gd#L2153-L2156) (`durum`): Silinen `did` paketten düştüğü için istemci/host görsel düğümü `dusmanlar[did].queue_free()` ile yok ediliyor.
3. [main.gd:1219-1245](file:///C:/Users/kuyus/OneDrive/Belgeler/Masaüstü/fortnite/godot/main.gd#L1219-L1245) (`_yaratik_saldiri_adim`): F2.20 telegrafı (`TELEGRAF_SURE = 0.5`, menzil `YARATIK_SALDIRI_MENZILI`) burada yönetiliyor; `erase` kaldırılıp tekrarlı saldırı için bekleme süresi (cooldown, örn. `saldiri_bekleme_kalan`) buraya eklenecek.
4. [yaratik_ajan.gd:9,135-154](file:///C:/Users/kuyus/OneDrive/Belgeler/Masaüstü/fortnite/godot/ai/yaratik_ajan.gd#L9-L154) (`saldiri_planini_kuyrukla`): Telegraf (`TELEGRAF_SURE`) ve tepki (`TEPKI_SURE`) sabitleri ile saldırı kuyruğu burada.
5. [main.gd:1280](file:///C:/Users/kuyus/OneDrive/Belgeler/Masaüstü/fortnite/godot/main.gd#L1280) (`_dalga_adim`), [main.gd:1931-1938](file:///C:/Users/kuyus/OneDrive/Belgeler/Masaüstü/fortnite/godot/main.gd#L1931-L1938) (`_dovus_vuruslari_uygula`), [main.gd:2076-2083](file:///C:/Users/kuyus/OneDrive/Belgeler/Masaüstü/fortnite/godot/main.gd#L2076-L2083) (`_dusman_olduur`): Yaratık canı (`DUSMAN_CAN = 50`) spawn'da atanır; `can <= 0` olunca `_dusman_olduur` ile silinip `_olum_yayinla` yapılır.

### B) Görsel Model, Cel Shader, Can Senkronu ve Yenilenme (F2.22)
6. [main.gd:273-282,370-376](file:///C:/Users/kuyus/OneDrive/Belgeler/Masaüstü/fortnite/godot/main.gd#L273-L282) (`_varliklari_yukle`, `_fallback_dusman`): Yaratık sahneleri `dusman_kup.glb` / `dusman_piramit.glb` (veya `BoxMesh`/`PrismMesh` fallback) olarak yüklenir.
7. [main.gd:2140-2147,316-326,465-513](file:///C:/Users/kuyus/OneDrive/Belgeler/Masaüstü/fortnite/godot/main.gd#L2140-L2147) (`durum`, `_asset_ornekle`, `_asset_cel_uygula`): Yaratık düğümü `durum()` içinde `_asset_ornekle` ile oluşturulur; `_asset_cel_uygula` içinde `ArrayMesh` kopyalanıp `_cel_malzeme` (`ShaderMaterial`) atanır.
8. [main.gd:275,696-716,734-746](file:///C:/Users/kuyus/OneDrive/Belgeler/Masaüstü/fortnite/godot/main.gd#L275) (`_varliklari_yukle`, `_oyuncu_ekle`, `_boya`): Oyuncu modeli `oyuncu.glb` (`oyuncu_sahne`) olarak yüklenir; `_oyuncu_ekle` içinde örneklenir ve `_boya()` ile `Govde`/`OmuzTop`/`UstKol` meshlerine `_cel_malzeme` uygulanır.
9. [main.gd:1204-1215,2123-2160](file:///C:/Users/kuyus/OneDrive/Belgeler/Masaüstü/fortnite/godot/main.gd#L1204-L1215) (`_sunucu_adim`, `durum`): `durum()` paketi şu an yaratık `can` verisi taşımıyor; can oranı senkronu `_sunucu_adim` paketine ve `durum()` imzasına/döngüsüne eklenecek.
10. [cel-shader-base.gdshader:7-22](file:///C:/Users/kuyus/OneDrive/Belgeler/Masaüstü/fortnite/godot/shaders/cel-shader-base.gdshader#L7-L22) (`fragment`) & [main.gd:405-418](file:///C:/Users/kuyus/OneDrive/Belgeler/Masaüstü/fortnite/godot/main.gd#L405-L418) (`_cel_malzeme`): Can→parlaklık/kontrast için shader uniform'u `cel-shader-base.gdshader` `fragment()` içine ve `durum()` içinde malzeme parametre güncellemesi olarak eklenecek.
11. [main.gd:1177-1188,1605-1641](file:///C:/Users/kuyus/OneDrive/Belgeler/Masaüstü/fortnite/godot/main.gd#L1177-L1188) (`_sunucu_adim`, `yaratik_zihni_adim`): Geri çekilirken can yenilenmesi şu an yok; `hayatta_kal` / `mesafe_koru` sırasında `d.can` artışı host tarafında buraya eklenecek.

### C) Utility Girdileri ve Görüş Alanı / Koni (F2.24)
12. [utility_hedef_secici.gd:20-52](file:///C:/Users/kuyus/OneDrive/Belgeler/Masaüstü/fortnite/godot/ai/utility_hedef_secici.gd#L20-L52) (`hedef_sec`): Girdiler `stamina_band`, `blocking`, `gorus_disi_aci`, `ritim_duzenli`, `can_orani`, `olum_yogunlugu`, `oyuncu_sayisi`, `takim_mesafesi`, `hayatta_kal_izinli`, `geri_cekilme_zorunlu_yaklas`, `target_id`.
13. [main.gd:1157-1166](file:///C:/Users/kuyus/OneDrive/Belgeler/Masaüstü/fortnite/godot/main.gd#L1157-L1166) (`_gorus_uygula`) & [dovus.gd:45-47,125-133](file:///C:/Users/kuyus/OneDrive/Belgeler/Masaüstü/fortnite/godot/dovus.gd#L45-L47) (`blok_darbesi`, `blok_acisi_gecerli`, `yay_acisi_gecerli`): Yerel görüş konisi `GORUS_MESAFE` (10.0) / `GORUS_ACI` (120.0) ile `_gorus_uygula`'da; `koni_disi` sonucu `blok_darbesi` (`yay_acisi_gecerli`) içinde hesaplanır.
14. [main.gd:1610-1616](file:///C:/Users/kuyus/OneDrive/Belgeler/Masaüstü/fortnite/godot/main.gd#L1610-L1616) (`yaratik_zihni_adim`) & [yaratik_ajan.gd:58-65](file:///C:/Users/kuyus/OneDrive/Belgeler/Masaüstü/fortnite/godot/ai/yaratik_ajan.gd#L58-L65) (`karar_ver`): `gorus_disi_aci` şu an `karar_ver`'de okunuyor ama `yaratik_zihni_adim`'dan gönderilmiyor; "yaratık oyuncunun görüş alanında mı" hesabı `yaratik_zihni_adim`'da yapılıp `karar_ver` → `hedef_sec` (`yaklas` ve `hayatta_kal` puanları) içine bağlanacak.

### D) Yaratıklar Arası Koordinasyon ve "Koru" Hedefi (F2.25)
15. [main.gd:1605-1616](file:///C:/Users/kuyus/OneDrive/Belgeler/Masaüstü/fortnite/godot/main.gd#L1605-L1616) (`yaratik_zihni_adim`) & [yaratik_ajan.gd:29-96](file:///C:/Users/kuyus/OneDrive/Belgeler/Masaüstü/fortnite/godot/ai/yaratik_ajan.gd#L29-L96) (`karar_ver`): Yaratıklar arası karar koordinasyonu yok; her ajan yalnız `algilananlar` ve kendi canını görür. Yaralı dost yaratık bilgisi (`sunucu_dusman` taraması) burada toplanıp `karar_ver` girdisine eklenecek.
16. [utility_hedef_secici.gd:9-16,36-42](file:///C:/Users/kuyus/OneDrive/Belgeler/Masaüstü/fortnite/godot/ai/utility_hedef_secici.gd#L9-L16) (`HEDEF_SIRASI`, `hedef_sec`) & [goap_planlayici.gd:5-20](file:///C:/Users/kuyus/OneDrive/Belgeler/Masaüstü/fortnite/godot/ai/goap_planlayici.gd#L5-L20) (`EYLEMLER`, `HEDEFLER`): Yeni `koru` hedefi ve GOAP eylemi tanımlanacak.
17. [yaratik_ajan.gd:158-180](file:///C:/Users/kuyus/OneDrive/Belgeler/Masaüstü/fortnite/godot/ai/yaratik_ajan.gd#L158-L180) (`hareket_hesapla`): `plan.has("koru")` dalı eklenerek yaratık, canı azalan müttefik ile oyuncu arasına (`korunan_pos`–`hedef` arası) yönlendirilecek.

---

### Riskler ve Etkilenecek Testler
- **Riskler**:
  1. `f220` testleri darbe anında `sunucu_dusman` içinden yaratığın silinmesini bekliyor olabilir; silme kaldırılınca bu beklentiler güncellenmeli.
  2. `durum()` RPC imzasına yaratık canı eklenmesi tüm test/çağrı noktalarında varsayılan parametre gerektirir.
  3. Oyuncu `oyuncu.glb` modelinin eklem adları (`Omuz_R`, `Dirsek_R`, `El_R`, `Kalca_R` vb.) `_oyuncu_ekle`/`_animasyon` ile bağlı; yaratıklarda kullanılırsa eklem/ölçek çakışması veya `_boya` alt mesh filtreleri (`Govde`, `OmuzTop`, `UstKol`) dikkat ister.
  4. `utility_hedef_secici.gd` puan değişimleri mevcut F2.12/F2.15/F2.21 deterministik skor/tie-break senaryolarını kaydırabilir.
- **Etkilenecek `tests/calistir.gd` suite'leri** ([calistir.gd:45](file:///C:/Users/kuyus/OneDrive/Belgeler/Masaüstü/fortnite/godot/tests/calistir.gd#L45)):
  - **A**: `f220`, `main`, `dalga`, `dovus`
  - **B**: `g2`, `varlik`, `a2`, `main`, `f221`
  - **C**: `yaratik_zihni`, `f212`, `f215`, `f221`, `dovus`
  - **D**: `yaratik_zihni`, `f219`, `f215`, `f221`
