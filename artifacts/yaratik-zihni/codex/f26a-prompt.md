Proje: Çizgi Kılıç (Godot 4.8). Önce `DURUM.md` oku.
WEB_TARAMA: artifacts/yaratik-zihni/tarama-f26.md

GÖREV F2.6 — ADIM 1 YALNIZ TEŞHİS LOGU (davranış DEĞİŞMEYECEK).
Belirti (Claude gerçek koşu): host ekranında 5-6 yaratık, istemci ekranında HİÇ yaratık yok; istemci HUD'u (dalga, skor, oyuncu) doğru güncelleniyor. Kareler: `artifacts/yaratik-zihni/kanit/f26_host_once.png`, `f26_istemci_once.png`.
Web taramasındaki (yukarıdaki dosya) öncelikli teşhis noktalarını uygula:
1. `godot/main.gd` `durum()` içinde, YALNIZ istemcide (`not multiplayer.is_server()`), en çok saniyede 1 kez:
   `ISTEMCI_DURUM ids=<n> konum0=<v> dusmanlar=<n> sahneler=<dusman_sahneleri.size()> sahne_null=<tip başına null mı> ilk_dugum=<did> agacta=<bool> gorunur=<bool> cocuk=<child_count> poz=<global_position> olcek=<scale>`.
2. Host yayın döngüsünde (`durum.rpc` çağrısından hemen önce) en çok saniyede 1: `HOST_DURUM_YAYIN ids=<n> sunucu_dusman=<n>`.
3. `_asset_ornekle` boş/fallback düğüm döndürdüğünde bir kez: `ASSET_FALLBACK ad=<ad>` (zaten varsa dokunma).
KURALLAR: Yalnız `godot/main.gd` (ve gerekirse `DURUM.md` günlük satırı). Mevcut davranışı DEĞİŞTİRME, yalnız log ekle. Silme yok; satır sonları aynı; `var x := <tipsiz>` yok; yeni fonksiyona `# Uyarlandı: YOK — glue: teşhis logu`; Godot çalıştırma; commit yok. Kısa rapor.
