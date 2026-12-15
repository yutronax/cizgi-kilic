KÖK NEDEN: `yaratik_zihni_adim` içinde `AI_TARGET_UNAVAILABLE` planı `mesafe_koru` içerdiği için can yenilenmesi `if` dalına girip `elif String(karar.get("code", "")) == "AI_TARGET_UNAVAILABLE"` hareket dalını atlıyordu.

- [main.gd](file:///C:/Users/kuyus/OneDrive/Belgeler/Masaüstü/fortnite/godot/main.gd#L1656-L1658): `AI_TARGET_UNAVAILABLE` arama hareketi dalı `elif` yerine bağımsız `if` yapılarak `mesafe_koru` yenilenmesinin hareketi engellemesi giderildi (yaratik_zihni: 15 vaka).
- [DURUM.md](file:///C:/Users/kuyus/OneDrive/Belgeler/Masaüstü/fortnite/DURUM.md#L84): F2.22 3. tur kök neden düzeltmesi günlüğe işlendi.
