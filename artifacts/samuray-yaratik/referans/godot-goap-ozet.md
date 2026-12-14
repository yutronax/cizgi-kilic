## 1) GOAP planlayıcı nasıl çalışıyor

### Dünya durumu (state)
- Dosya: `world/world_state.gd` — `WorldState extends Node`, sahnede autoload olarak çağrılıyor (`WorldState.xxx` referansları).
- `_state: Dictionary` içinde anahtar/değer olarak tutuluyor.
- Fonksiyonlar: `get_state(state_name, default=null)`, `set_state(state_name, value)`, `clear_state()`.
- Nesne/pozisyon bilgisi `_state`'te tutulmuyor; `get_elements(group_name)` (Godot grupları üzerinden `get_tree().get_nodes_in_group`) ve `get_closest_element(group_name, reference)` (mesafe karşılaştırması) ile sahneden canlı okunuyor.
- `console_message(object)` debug için.

### Hedef (goal) nasıl tanımlanıyor
- Dosya: `goap/goal.gd` — `GoapGoal extends Node`.
- Sözleşme fonksiyonları: `is_valid() -> bool` (varsayılan `true`), `priority() -> int` (varsayılan `1`), `get_desired_state() -> Dictionary` (varsayılan `{}`).
- `get_desired_state()` bir sözlük döndürür: `{state_key: değer}`. Yorum notunda belirtildiği gibi bu, ham dünya durumuyla birebir eşleşmek zorunda değil (ör. ham `hunger` sayısı, hedefte `is_hungry` gibi boolean'a çevrilebilir).

### Eylem (action) nasıl tanımlanıyor
- Dosya: `goap/action.gd` — `GoapAction extends Node`.
- Sözleşme fonksiyonları:
  - `is_valid() -> bool` (varsayılan `true`) — sadece planlama sırasında kullanılıyor (yorumda belirtilmiş; yürütme sırasında kontrol edildiği gösterilmemiş).
  - `get_cost(blackboard) -> int` (varsayılan `1000`).
  - `get_preconditions() -> Dictionary` — eylem öncesi sağlanması gereken state'ler.
  - `get_effects() -> Dictionary` — eylem tamamlanınca sağlanan state'ler.
  - `perform(actor, delta) -> bool` — her frame çağrılıyor; `true` dönerse adım tamam.

### Öncelik ve maliyet
- Goal önceliği: `goap/agent.gd:_get_best_goal` içinde `goal.is_valid()` geçen hedefler arasından en yüksek `priority()` seçiliyor.
- Eylem maliyeti: `get_cost(blackboard)` ile durumsal hesaplanabiliyor. Örnek: `goap/actions/chop_tree.gd:get_cost` → `int(closest_tree.position.distance_to(blackboard.position) / 7)`; `goap/actions/collect_from_wood_stock.gd:get_cost` → mesafe/5.
- Blackboard `goap/agent.gd:_process` içinde kuruluyor:
  - `"position": _actor.position`
  - `WorldState._state`'in tüm anahtarları.
- Planlama sırasında blackboard `goap/action_planner.gd:_find_best_plan` ve `_build_plans` boyunca `duplicate()` ile taşınıyor.

### Plan nasıl bulunuyor (algoritma)
Dosya: `goap/action_planner.gd` — `GoapActionPlanner extends Node`.

Akış (`get_plan(goal, blackboard)`):
1. `goal.get_desired_state().duplicate()` alınır; boşsa `[]` döner.
2. `_find_best_plan(goal, desired_state, blackboard)` çağrılır.
3. `_find_best_plan` bir kök düğüm oluşturur: `{"action": goal, "state": desired_state, "children": []}`.
4. `_build_plans(root, blackboard.duplicate())` **özyinelemeli** olarak plan ağacını kurar. Kök, hedefin kendisi; alt düğümler "desired state'i sağlayan eylemler"; onların altındaki düğümler "bu eylemin preconditions'larını sağlayan eylemler" — yani **geriye doğru zincirleme (backward chaining)** eşleşme.
   - Başlangıçta blackboard'da zaten sağlanmış state'ler `state.erase(s)` ile budanır.
   - `_actions` listesindeki her geçerli eylem için: `effects` içinde desired state'ten en az bir anahtar karşılıyorsa kullanılır; o anahtarlar `desired_state`'ten silinir, ardından `preconditions` desired state'e eklenir.
   - Desired state boş kalırsa yaprak; değilse `_build_plans` tekrar çağrılarak preconditions'ı sağlayacak eylem aranır; bulunamazsa bu eylem ağaca eklenmez.
   - **Kodda uyarı var** (yorumda): "current implementation is not protected from circular dependencies." Derinlik sınırı yok.
5. `_transform_tree_into_array(root, blackboard)` ağacı düz plan listesine çevirir ve maliyetleri toplar. Post-order olduğu için en derin (en erken gereken) eylemler önce gelir. Kök `goal` nesnesinde `get_cost` metodunun olmaması, kökün maliyete ve plan listesine dahil edilmemesini sağlıyor (`if p.action.has_method("get_cost")`).
6. `_get_cheapest_plan(plans)` toplam maliyeti en düşük planı seçer ve `actions` dizisini döner.
- `_print_plan(plan)` sadece debug.

### Plan ne zaman yeniden kuruluyor
- Dosya: `goap/agent.gd:_process`.
- Koşul **sadece** şu: `_current_goal == null or goal != _current_goal`.
- Yani hedef değiştiğinde (dünya durumu değişip yeni en yüksek öncelikli hedef çıktığında) yeniden plan kuruluyor.
- Plan listesi tükendiğinde otomatik yeniden plan yok; `_follow_plan` son adımda `perform` çağırmaya devam ediyor (`if is_step_complete and _current_plan_step < plan.size() - 1` yüzünden).
- Eylem `is_valid()` yürütme sırasında kontrol edilmiyor (yorum bunu açıkça söylüyor: "could also be used during execution to abort the plan ... currently not").
- `_current_plan` boş dönerse `_follow_plan` erken çıkar (`plan.size() == 0`); yeni plan için hedef değişene kadar beklenir.

---

## 2) Ajan döngüsü (algı → durum → plan → eylem)

- **Algı**: Kodda merkezi bir algı sistemi **yok**. Örnek olarak `scenes/satyr.gd:_on_detection_radius_body_entered` sinyali troll tespit edince doğrudan `WorldState.set_state("is_frightened", true)` çağırıyor. Yani algı, NPC'nin kendi script'indeki Godot sinyalleri üzerinden `WorldState`'e yazılıyor.
- **Durum güncelleme**: `WorldState.set_state` çağrıları:
  - `scenes/satyr.gd:_on_detection_radius_body_entered`, `_on_calm_down_timer_timeout`.
  - `scenes/main.gd:_on_hanger_timer_timeout` (hunger'ı 2 artırıyor).
  - Eylemlerin `perform`'ları (ör. `build_firepit.gd`, `chop_tree.gd`, `find_food.gd`).
- **Plan**: `goap/agent.gd:_process` → `_get_best_goal()` + `Goap.get_action_planner().get_plan(_current_goal, blackboard)`.
- **Eylem yürütme**: `goap/agent.gd:_follow_plan` → `plan[_current_plan_step].perform(_actor, delta)`; adım tamamlanınca `_current_plan_step += 1`.
- Planner autoload: `goap/goap.gd:_ready` içinde tüm eylemler `set_actions([...])` ile tek bir planner'a kayıtlı.

---

## 3) Örnek hedef/eylemler

**Hedefler**
- `goap/goals/calm_down.gd` — `CalmDownGoal`: `is_valid()` `is_frightened` true ise; `priority()=10`; desired: `{is_frightened: false}`.
- `goap/goals/has_firepit.gd` — sınıf adı `KeepFirepitBurningGoal` (**dosya adı ile class_name farklı**); `is_valid()` firepit yoksa; `priority()=1`; desired: `{has_firepit: true}`.
- `goap/goals/keep_fed.gd` — `KeepFedGoal`: `hunger > 50` ve food elemanı var ise geçerli; dinamik `priority()` (`< 75` ise 1, değilse 2); desired: `{is_hungry: false}`.
- `goap/goals/relax.gd` — `RelaxGoal`: her zaman geçerli; `priority()=0`; desired: `{}` (boş — plan üretmez).

**Eylemler** (`goap/goap.gd:_ready` ile kayıtlı)
- `goap/actions/build_firepit.gd` — `BuildFirepitAction`; precondition `{has_wood: true}`, effect `{has_firepit: true}`; cost 1; `firepit_spot` grubundan en yakına gidip sahnede `Firepit` instanceliyor ve `has_wood=false` yapıyor.
- `goap/actions/calm_down.gd` — `CalmDownAction`; precondition `{protected: true}`, effect `{is_frightened: false}`; `actor.calm_down()`.
- `goap/actions/chop_tree.gd` — `ChopTreeAction`; `is_valid()` ağaç varsa; durumsal `get_cost` (mesafe/7); effect `{has_wood: true}`; `actor.chop_tree()`.
- `goap/actions/collect_from_wood_stock.gd` — `CollectFromWoodStockAction`; `is_valid()` wood_stock varsa; durumsal `get_cost` (mesafe/5); effect `{has_wood: true}`; `queue_free` edip `has_wood=true` yapıyor.
- `goap/actions/find_cover.gd` — `FindCoverAction`; effect `{protected: true}`; `cover` grubundan en yakına `< 1` mesafede true.
- `goap/actions/find_food.gd` — `FindFoodAction`; effect `{is_hungry: false}`; `food` elemanına `< 5` mesafede `hunger -= food.nutrition` ve `queue_free`.

---

## Uyarlama için alınacaklar

Aşağıdakiler kodda bunu yaptığınızda **çalışır/referans alınabilir** ama kodda sizin oyununuza özel bir kısım (host-authority, ENet, samuray/lanetli yaratık, A\*) **yoktur** — uydurmuyorum, "kodda yok" olarak işaretliyorum.

### Alınacak dosyalar ve fonksiyonlar
- **State katmanı**
  - `world/world_state.gd`
  - `get_state`, `set_state`, `clear_state`, `get_elements`, `get_closest_element`
  - Not: Bu dosya global singleton gibi davranıyor; ENet co-op'ta replikasyon **kodda yok**.
- **Sözleşmeler**
  - `goap/goal.gd`: `is_valid`, `priority`, `get_desired_state`
  - `goap/action.gd`: `is_valid`, `get_cost`, `get_preconditions`, `get_effects`, `perform`
- **Planlayıcı**
  - `goap/action_planner.gd`
  - `set_actions`, `get_plan`, `_find_best_plan`, `_build_plans`, `_transform_tree_into_array`, `_get_cheapest_plan`
  - Uyarı: özyinelemeli, döngü koruması ve derinlik sınırı **kodda yok**.
- **Ajan**
  - `goap/agent.gd`
  - `init`, `_process`, `_get_best_goal`, `_follow_plan`
  - Yeniden plan koşulu sadece hedef değişimi; plan bitince / eylem başarısız olunca yeniden plan **kodda yok**.
- **Autoload / eylem kaydı**
  - `goap/goap.gd`: `_ready`, `get_action_planner`, `set_actions`
- **Örnek eylemler (pattern olarak)**
  - `goap/actions/chop_tree.gd` (durumsal maliyet), `goap/actions/find_cover.gd` (sığınma), `goap/actions/calm_down.gd` (panik sonlandırma), `goap/actions/find_food.gd` (tüketilebilir kaynak)
- **Örnek algı / durum yazımı**
  - `scenes/satyr.gd:_on_detection_radius_body_entered`, `_on_calm_down_timer_timeout`
  - `scenes/main.gd:_on_hanger_timer_timeout`

### Godot 4.8 notları
- `warning-ignore:return_value_discarded` (`scenes/main.gd`, `scenes/satyr.gd`, `scenes/troll.gd`) Godot 3 sözdizimi — Godot 4'te yorum; zararsız ama işlevsiz.
- `mushroom.gd` içinde `@export` (Godot 4 stili) ve `class_name` — uyumlu.
- `move_and_collide`, `flip_h`, `get_tree().reload_current_scene()` Godot 4'te de mevcut — örnek kod bu açıdan taşınabilir.
- Blackboard `_actor.position` kullanıyor; `CharacterBody2D` Godot 4'te `position` sağlar, uyumlu.
- Kodun hiçbir yerinde `MultiplayerSpawner`, `MultiplayerSynchronizer`, `rpc`, `multiplayer` **yok**.

### ENet co-op host otoriter uyarlaması
Aşağıdakiler kodda **yok**; sizin oyununuza eklerken dikkat noktaları:
- `WorldState` **tek otorite** olmalı; host'ta tutulup client'a replike edilmeli. Şu anda state, `perform` içinden (ör. `build_firepit.gd:perform`, `chop_tree.gd:perform`, `find_food.gd:perform`) ve algı sinyallerinden doğrudan yazılıyor — client'ta da tetiklenirse iki farklı state oluşur. Kodda replikasyon/otorite filtresi **yok**.
- `perform` içindeki mutasyonlar:
  - `actor.get_parent().add_child(firepit)` (`build_firepit.gd`)
  - `closest_stock.queue_free()` (`collect_from_wood_stock.gd`)
  - `closest_food.queue_free()` (`find_food.gd`)
  - `actor.move_to(...)`
  Bunlar host otoriter olarak yürütülmeli (client sadece simüle ediyor gibi davranmalı); mevcut kodda ayrım **yok**.
- `GoapAgent._process` her peer'ta çalışırsa plan ve eylem determinizmi farklı olabilir. Ajan da host'ta çalıştırılıp sonuç client'a replike edilmeli (kodda bu ayrım **yok**).

### Samuray vs lanetli yaratıklar için genişletme
- **State (kodda yok)**: `health`, `threat_level`, `target_id`, `morale`, `in_combat`, `cursed_active` gibi anahtarlar `WorldState._state`'e eklenebilir.
- **Hedefler (kodda yok)**: mevcut goal kontratı `goap/goal.gd` kullanılarak ör. `AttackGoal`, `DefendGoal`, `HealGoal`, `RetreatGoal` yazılabilir — `keep_fed.gd` dinamik `priority()` örneğidir.
- **Eylemler (kodda yok)**: `goap/action.gd` kontratı ile. `find_cover.gd`'deki "en yakın noktaya git → yakınsa başarılı" pattern'i sığınma/siper için; `chop_tree.gd`'deki `actor.chop_tree(tree)` gibi actor-side logic pattern'i saldırı için; `calm_down.gd` "süre sonunda state yaz" pattern'i büyü/panik için birebir uyarlanabilir.
- **Algı**: `scenes/satyr.gd:_on_detection_radius_body_entered` sinyalini samuray → lanetli yaratık tespiti için örnek alabilirsiniz; kodda sadece `troll` grubu kontrolü var.
- **Farklı planner'lar**: `goap/goap.gd` yorumunda "In your game, you might want to have different planners for different enemy/npc types" deniyor — kodda tek planner var; samuray ve yaratık için ayrı `set_actions([...])` yaratıcılar gerekli.
- **Sınıf/dosya ismi tutarsızlığı**: `goap/goals/has_firepit.gd` içindeki `class_name KeepFirepitBurningGoal` — kopyalarken dosya ve sınıf adını senkronize edin.
- **`get_clazz()`**: tüm goal/action'larda debug amaçlı kullanılıyor (`goap/goal.gd`'de tanım yok — alt sınıflarda var); yeni eylem/hedeflerde eklemeyi unutmayın, `_print_plan` bunu kullanıyor.
