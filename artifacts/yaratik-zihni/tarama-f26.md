WEB_TARAMA: gemini
TARIH: 2026-12-15 12:53

- godot/main.gd:1877 — durum() — `_asset_ornekle(dusman_sahneleri[tipler[i]], "Dusman")` istemcide geçerli/görünür düğüm döndürüyor mu, `dusman_sahneleri` istemcide yüklü mü doğrulanmalı. Risk: yüklü değilse fallback boş Node3D → ağaçta var, mesh yok, görünmez.
- godot/main.gd:1861-1884 — durum() — istemcide ids.size(), konumlar.size(), dusmanlar.size() ve ilk düğümün is_inside_tree, visible, global_position, get_child_count, scale değerlerini yazan HIZ SINIRLI teşhis logu ekle.
- godot/main.gd:997-1007 — host yayın döngüsü — durum.rpc öncesi ids.size() == sunucu_dusman.size() logu (düşük risk).
- godot/main.gd:1859-1861 — @rpc authority/reliable/call_local: HUD güncellendiğine göre RPC ulaşıyor; ancak istemci sahne hazır olmadan gelen ilk paketlerde dusmanlar[did]'e boş/hatalı düğüm kaydedilirse `not dusmanlar.has(did)` yüzünden bir daha oluşturulmaz (belirsiz — _ready ve bağlantı akışı görülmedi).
- godot/main.gd:1885-1889 — gorulen kümesi yanlış dolarsa istemci düğümü aynı fonksiyonda queue_free eder (host'ta görünür olduğu için düşük olasılık).
Öncelik: istemci tarafında (not multiplayer.is_server()) tek seferlik / ids>0 iken: ids.size, konumlar[0], n.get_child_count, n.visible, n.global_position, n.scale, n.is_inside_tree, dusman_sahneleri.size ve null kontrolü.
