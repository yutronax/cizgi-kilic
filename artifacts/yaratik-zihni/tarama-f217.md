WEB_TARAMA: gemini
TARIH: 2026-12-15 12:35

- godot/main.gd:1250-1274 — _dusunce_gosterimleri_guncelle() — üyeler bireysel süre dolumuyla erken elenip silinmemeli; küme bazlı süre kontrolü gerekebilir (satırlar snippet'te tam görünmüyor: belirsiz).
- godot/main.gd:1277-1283 — _dusunce_gosterimleri_guncelle() — temsilciyi kume.min() olarak KORU (kararlı konum, yazı zıplamaz); kümenin başlangıcını en yeni üyenin baslangic'i olarak ayrı sözlükte tut: kume_baslangiclari[temsilci] = max(baslangic); kume_uyeleri[temsilci] = kume sakla.
- godot/main.gd:1291-1296 — katman çakışması: temsilciler arası tek mesafe yerine iki kümenin herhangi iki üyesi arası en kısa mesafe < DUSUNCE_KUME_MESAFESI ise katman += 1 (O(N^2), düşman sayısı düşük; uzun zincirlerde katman fazla yükselebilir).
- godot/main.gd:1297-1305 — yaş/solma hesabında temsilci_kayit.baslangic yerine kume_baslangiclari[temsilci] — risk: eski üyelerin kaydı küme dağılana kadar yaşar, küme ayrılınca eski üyeler tekrar belirebilir.
- godot/tests/calistir.gd:1815-1865 — yeni katılan üyenin küme ömrünü uzatması ve üyeler üzerinden dikey katman senaryoları için test; kume.min() varsayımlı testler kırılabilir.
Mimari tercih: temsilci kume.min() (deterministik) kalsın, ömür/solma en yeni üyenin baslangic'ine (max) bağlansın; en güncel üyeyi temsilci yapmak yazının yaratıklar arasında zıplamasına yol açar.
