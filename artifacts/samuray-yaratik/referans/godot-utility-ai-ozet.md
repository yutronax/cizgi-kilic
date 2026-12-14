# Godot Utility AI – Kod İncelemesi

Aşağıdaki tüm iddialar yalnızca verilen GDScript dosyalarına dayanmaktadır. `.tscn`/`.tres` sahneler verilmediği için timer süresi gibi bazı değerler **kodda yok**.

## 1) Utility AI Nasıl Çalışıyor

### a. Girdi (Consideration)
- `addons/utility_ai/core/utility_ai_consideration.gd` → `UtilityAIConsideration`
  - `@export var input_key: String` – context'te okunacak özelliğin adı.
  - `@export var invert: bool` – `evaluate()` içinde `x = 1 - x` ile değer terslenir.
  - `evaluate(context)` → `context.get(input_key)` çağırır, `invert` uygular, sonra `response_curve.evaluate(x)` döner.
- Context **herhangi bir `get()` metodu olan** bir şey olabilir (yorumda belirtiliyor: `Resource`, `Dictionary` vb.). Örnek: `examples/utility_context.gd` → `UtilityContext._get/_set`, `examples/agents/agent_needs.gd` → `AgentNeeds` (doğrudan context olarak kullanılıyor, `_options` içinde).

### b. Eğri (Curve)
- `addons/utility_ai/core/utility_ai_response_curve.gd` → `UtilityAIResponseCurve extends Curve`
  - `enum CurveType { BINARY, LINEAR, EXPONENTIAL, LOGISTIC, CUSTOM }`.
  - `evaluate(x)` → `super.sample(x)` (kodda açık: `sample()` yerine kendi `evaluate()` kullanılması öneriliyor, gelecekte farklılaşabileceği not düşülmüş).
  - `_update_points()` her tür için noktaları yeniden üretir (`BINARY` eşik, `LINEAR/EXPONENTIAL/LOGISTIC` formüller).
  - Statik yardımcı örnekleyiciler: `addons/utility_ai/core/utility_ai.gd` → `UtilityAI.sample_binary()`, `sample_linear()`, `sample_exponential()`, `sample_logistic()`.

### c. Puan Birleştirme
- `addons/utility_ai/core/utility_ai_behavior.gd` → `UtilityAIBehavior`
  - `@export var considerations: Array[UtilityAIConsideration]`
  - `enum AggregationType { PRODUCT, AVERAGE, MAXIMUM, MINIMUM }`
  - `evaluate(context)` tüm consideration'ları döngüde puanlar, `_aggregate(scores)`'a verir.
  - `_aggregate(scores)`:
    - `PRODUCT` → çarpım (`reduce(accum * x)`)
    - `AVERAGE` → toplam / adet
    - `MAXIMUM` → `max()`
    - `MINIMUM` → `min()`
  - Örnek doğrulama: `tests/test_aggregation.gd` → `test_aggregation()` (`hp=0.5`, `mp=0.5`, exp+linear, PRODUCT ile `0.5² * 0.5` beklenir).

### d. Karar Seçimi
- `addons/utility_ai/core/utility_ai_option.gd` → `UtilityAIOption`
  - `behavior`, `context` (Variant), `action` (opsiyonel, plugin tarafından kullanılmıyor – yorum).
  - `evaluate()` → `behavior.evaluate(context)`.
- `addons/utility_ai/core/utility_ai.gd` → `UtilityAI`
  - `choose_highest(options, tolerance = 0.0)`:
    - Tüm option'ları puanlar → sözlüğe alır.
    - `sort_custom` ile sıralar.
    - En yüksek puanın `tolerance` içindeki tüm option'ları filtreler ve `pick_random()` ile rastgele seçer.
  - `choose_random(options)`:
    - Utility ağırlıklı rastgele seçim; **ancak kod `option.score` okuyor** — `UtilityAIOption`'da `score` alanı **yok** (yalnızca `evaluate()` var). Yani bu fonksiyon verilen kodla tutarsız; kullanılacaksa `evaluate()` çağrılarak skor önceden hesaplanmalı (kodda bu düzeltme yok).
  - Seçim doğrulaması: `tests/test_selection.gd` → `test_selection()` (hp=0.1, mp=1.0; `heal.tres` vs `escape.tres` → `heal` seçilmeli).

## 2) Ajan Döngüsü ve Karar Sıklığı

- `examples/agents/agent.gd` → `Agent` (`class_name Agent extends Node2D`)
  - `var _time_until_next_decision: int = 1` – başlangıç değeri.
  - `_on_timer_timeout()`:
    1. Aktif duruma göre `needs` değerleri ±0.05 veya ±0.025 değiştirilir.
    2. Erken bitirme: `EATING` ve `food == 1` ya da `SLEEPING` ve `energy == 1` ise `_time_until_next_decision = 0`.
    3. `_time_until_next_decision > 0` ise azaltılıp `return` (karar verilmez).
    4. Aksi hâlde: `UtilityAI.choose_highest(_options)` ve `decision.action.call()`.
  - Eylemler kendi sürelerini yazar: `eat()` → 5, `sleep()` → 10, `watch_tv()` → 1 (`state_changed.emit(state)` burada).
- **Karar sıklığı**: Timer'ın modeli/interval'i (`Timer` node'u, `wait_time`) bir `.tscn` içinde; **bu kodda yok**. Yalnızca her timer tick'inde sayaç 1 azalıyor ve 0'a inince karar veriliyor. Kodda `wait_time` veya bir saniye ifadesi bulunmuyor.

## 3) Örnek Kararlar

- `examples/agents/agent.gd` → `Agent._options`
  - `eat.tres` → `eat()` eylemi (State.EATING, süre 5)
  - `sleep.tres` → `sleep()` (State.SLEEPING, süre 10)
  - `watch_tv.tres` → `watch_tv()` (State.WATCHING_TV, süre 1)
- `tests/test_selection.gd` → `test_selection()`: `res://tests/behaviors/heal.tres` vs `res://tests/behaviors/escape.tres` (içerikleri kodda yok, sadece yol veriliyor).
- `tests/test_aggregation.gd` → `test_aggregation()`: "heal" adında bir `UtilityAIBehavior` (Product) oluşturuluyor, `hp`/`mp` üzerinden.

---

# Uyarlama İçin Alınacaklar

## Dosya + Fonksiyon Listesi
- `addons/utility_ai/core/utility_ai_consideration.gd` → `UtilityAIConsideration._init()`, `evaluate()`
- `addons/utility_ai/core/utility_ai_response_curve.gd` → `UtilityAIResponseCurve._init()`, `_set_curve_type()`, `_update_points()`, `evaluate()`
- `addons/utility_ai/core/utility_ai_behavior.gd` → `UtilityAIBehavior._init()`, `_aggregate()`, `evaluate()`
- `addons/utility_ai/core/utility_ai_option.gd` → `UtilityAIOption._init()`, `evaluate()` (+ `_set/_get/_get_property_list` Inspector hack'i — yeniden kullanılacaksa `action_type` işi sadeleştirilebilir)
- `addons/utility_ai/core/utility_ai.gd` → `UtilityAI.choose_highest()` (kullanılacak), `choose_random()` (dikkat: `option.score` yok → önce skorları `option.evaluate()` ile hesaplayan bir yardımcı yazılmalı), `sample_*`
- `examples/utility_context.gd` → `UtilityContext._get/_set`
- `examples/agents/agent_needs.gd` → `AgentNeeds` setter'ları (signal pattern'i)
- `examples/agents/agent.gd` → `_on_timer_timeout()`, `eat/sleep/watch_tv()` (döngü iskeleti olarak)
- `addons/utility_ai/editor/response_curve_inspector.gd` + `addons/utility_ai/plugin.gd` → Editör introspection; Godot 4.8'de davranış değiştirmeden kullanılabilir, editorü yeniden yüklemede `add_inspector_plugin/remove_inspector_plugin` doğru.

## Bizim Oyuna Uyarlama (Godot 4.8, ENet co-op, host otoriter, samuray vs lanetli yaratıklar)

Kod tabanı **tamamen yerel ve ağdan bağımsız**; networking yok. Bu yüzden öneriler, **verilen kodu bozmadan üstüne ekleme** yönündedir:

1. **Kararlar host'ta tek yerden**: `UtilityAI.choose_highest` çağrısını yalnızca host'ta çalıştırın (`UtilityAI.choose_highest` kodda saf mantık, RPC içermez). Karar sonrası seçilen `UtilityAIOption.action` bilgisini `rpc()` ile istemcilere gönderip aynı `action`'ı istemcide tetikleyin. Kodda hazır bir RPC/authority katmanı yok.

2. **Context = anlık savaş durumu**: `UtilityContext` (`examples/utility_context.gd`) Dictionary tabanlı wrapper'ı host tarafında doldurarak her yaratık için birer context tutabilirsiniz. Örnek anahtarlar (bunlar kodda yok, sizin yeni tasarımınız):
   - `distance_to_nearest_samurai`, `health_ratio`, `enemy_count_in_radius`, `ally_count`, `target_isolated_ratio`, `player_threat_score`, `stamina_ratio`, `corruption_level`. Bunları `UtilityAIConsideration.input_key` olarak kullanacaksınız; var olan `evaluate()` zaten `context.get(input_key)` çağırıyor.

3. **Davranışlar = "lanetli yaratık" eylemleri**: Her eylem bir `UtilityAIBehavior` kaynağı; `UtilityAIOption.action` alanına oyundaki `Callable`'ı koyabilirsiniz (kod `action.call()` beklentisinde — `examples/agents/agent.gd:_on_timer_timeout()`).

4. **Samuray tarafı**: Aynı şemayı NPC samuraylar için de kullanabilirsiniz; consideration'ları farklı `input_key`/`response_curve` kombinasyonlarıyla kurun. Kod burada eylem seçimini **toleransa dayalı rastgelelik** (`choose_highest(tolerance)`), yani aynı skorlu eylemler arasında çeşitlilik sağlıyor — yaratık AI'ında tek düze davranıştan kaçınmak için `tolerance` > 0 verilebilir (kodda `tolerance = 0.0` varsayılan).

5. **Decision cadence**: Örnekte karar, `Timer.timeout` → `_time_until_next_decision` sayacı üzerinden veriliyor; zaman birimi `.tscn`'de, **kodda yok**. Oyunda host otoriter olduğu için timer'ı da sadece host'ta çalıştırın; istemciler yalnızca RPC'den gelen aksiyon değişimini uygulayan `state_changed` benzeri bir sinyale bağlansın (`examples/agents/agent.gd`'deki `signal state_changed(state)` pattern'i buna uygun).

6. **`choose_random()` uyarısı**: Yukarıda not edildi — `UtilityAI.choose_random` `option.score` okuyor, `UtilityAIOption` ise `score` alanı tanımlamıyor. Oyunda weighted-random seçim isterseniz **önce ön skorları hesaplayan küçük bir yardımcı** yazmanız gerekir; bu düzeltme kodda yok. Alternatif: `choose_highest` + `tolerance` kullanın.

7. **Yeni consideration türleri**: `UtilityAIConsideration.evaluate()` çok basit (get + invert + curve); mesafe, LOS, kalabalık yoğunluğu gibi şeyleri yeni bir `UtilityAIConsideration` alt sınıfıyla ya da `input_key`'i context'te **önceden hesaplanmış** değere bağlayarak yapabilirsiniz. Kodda özel bir consideration alt sınıfı veya LOS/mesafe mantığı yok.

8. **Editör tarafı**: `addons/utility_ai/plugin.gd` ve `editor/response_curve_inspector.gd` doğrudan taşınabilir; `@tool` ve `EditorInspectorPlugin` API'leri bu haliyle Godot 4.x uyumlu görünüyor, Godot 4.8'e özel bir uyumsuzluk kodda görünmüyor.

## Kodda Olmayanlar (bilinçli olarak "kodda yok")
- Ağ/RPC/authority sistemi, ENet, host/peer ayrımı: **kodda yok**.
- Timer `wait_time` ve gerçek karar saniye cinsinden periyodu: **kodda yok** (yalnızca sayaç mantığı var; 5/10/1 değerleri eylem süreleri olarak yazılıyor).
- Mesafe, LOS, tehdit skoru, samuray/yaratık spesifik consideration'ları: **kodda yok**.
- `UtilityContext._init` çağrısı `p_data = null` iken `data = null` yapar (varsayılan `{}` üzerine yazar); dikkat edilmesi gereken küçük bir tuzak — **kodun mevcut davranışı budur, düzeltilmiş hâli kodda yok**.
- `choose_random`'daki `option.score` referansı: **kodda böyle**, doğru çalışan bir sürüm **kodda yok**.
