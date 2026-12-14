# Analiz: Third-Person-Controller---Godot-Souls-like

Kod yalnızca iki dosyadan oluşuyor: `scripts/PlayerTemplate.gd` ve `scripts/CameraTemplate.gd`. Aşağıda her soruya kodda **gerçekten ne varsa** onu yazdım; olmayan şeyler için "kodda yok" dedim.

---

## 1) Saldırı / Blok / Parry / Dodge / Stamina

### Normal saldırı
- **Dosya:** `scripts/PlayerTemplate.gd`, fonksiyon: `attack1()`
- Koşul: `idle` veya `walk` animasyonunda + yerde (`is_on_floor()`) + `"attack"` aksiyonu bu frame'de basılmış (`Input.is_action_just_pressed("attack")`) + `is_attacking == false` ise `playback.travel(attack1_node_name)` çağrılır.
- Sayısal hasar değeri: **kodda yok.**

### Combo (attack2)
- **Fonksiyon:** `attack2()`
- Koşul: Şu an oynayan animasyonda `attack1` geçiyorsa ve `"attack"`a basıldıysa `playback.travel(attack2_node_name)`.
- Yani combo penceresi, "attack1 animasyonunun oynadığı süre" ile sınırlı; ayrı bir zaman sayacı yok.

### Combo (attack3) — iskelet
- **Fonksiyon:** `attack3()`
- Kodda `pass` var, sadece `attack1` kontrolü yazılmış (muhtemelen şablon hatası). Gerçek bir attack3 yok.

### Ağır saldırı (BigAttack)
İki farklı yerden tetiklenebiliyor:
- `bigattack()`: `run` animasyonundayken `attack` basılırsa → `horizontal_velocity = direction * dash_power` + `playback.travel(bigattack_node_name)`.
- `rollattack()`: `roll` animasyonundayken `attack` basılırsa → `playback.travel(bigattack_node_name)` (burada dash uygulanmıyor).

### Dodge / Roll
- **Fonksiyon:** `roll()`
- Koşul: `Input.is_action_just_pressed("roll")` + mevcut animasyonda `roll`/`jump`/`bigattack` geçmiyorsa → `playback.start(roll_node_name)` ve `horizontal_velocity = direction * dash_power`.
- `export var dash_power = 12` → kaçış/dash hızı = **12 birim/sn** (bu değer bigattack dash'i için de kullanılıyor).
- Roll sırasında ivme düşürülür: `acceleration = 2`, `angular_acceleration = 2` (`_physics_process` içinde).

### Blok / Parry
- **Kodda yok.** `PlayerTemplate.gd`'de ne "block", ne "parry" ne de ilgili input aksiyonu tanımlı.

### Stamina
- **Kodda yok.** Hiçbir stamina değişkeni, harcama veya dolma mekanizması yok. Saldırı/roll/jump hiçbir kaynak tüketmiyor.

### Jump (referans olsun diye)
- `_physics_process` içinde `Input.is_action_just_pressed("jump")` ve `is_attacking != true && is_rolling != true && is_on_floor()` ise `vertical_velocity = Vector3.UP * jump_force` — `jump_force = 9`.

### Sayısal değerler (özet)
| Değişken | Değer | Dosya |
|---|---|---|
| `gravity` | 9.8 (yerçekiminde `*2` ile kullanılıyor) | `PlayerTemplate.gd` |
| `jump_force` | 9 | `PlayerTemplate.gd` |
| `walk_speed` | 1.3 | `PlayerTemplate.gd` |
| `run_speed` | 5.5 | `PlayerTemplate.gd` |
| `dash_power` | 12 (roll + bigattack dash) | `PlayerTemplate.gd` |
| `acceleration` | 15 (normal) / 3 (bigattack) / 2 (roll) | `PlayerTemplate.gd` |
| `angular_acceleration` | 10 (normal) / 2 (roll) | `PlayerTemplate.gd` |

---

## 2) Animasyon / Durum Makinesi ve Girdi Zamanlaması

- Animasyon sistemi `AnimationTree` üzerinden: `animation_tree = get_node(PlayerAnimationTree)` ve `playback = animation_tree.get("parameters/playback")` (`PlayerTemplate.gd`, `_ready()` üstü).
- `_physics_process` sonunda boolean "condition" parametreleri set edilir:
  - `parameters/conditions/IsOnFloor`, `IsInAir`, `IsWalking`, `IsNotWalking`, `IsRunning`, `IsNotRunning`.
- Saldırı ve roll **bu boolean'ları kullanmıyor**; `playback.travel(...)` (normal geçiş) veya `playback.start(...)` (ani/teleport geçiş, roll için) ile bir kerelik oynatılıyor. Bu bilgi kodda yorum olarak da mevcut.
- Node isimleri `PlayerTemplate.gd` içinde sabit string: `Roll`, `Idle`, `Walk`, `Run`, `Jump`, `Attack1`, `Attack2`, `BigAttack`.

### Girdi zamanlaması (combo penceresi)
- **Çift tıklama yok.** "Just pressed" olayları ve mevcut animasyon durumu üzerinden yürüyor:
  - `attack2()` pencere = `attack1_node_name in playback.get_current_node()` olduğu süre.
  - `rollattack()` pencere = `roll_node_name in playback.get_current_node()`.
  - `bigattack()` pencere = `run_node_name in playback.get_current_node()`.
- Yani **açık bir zaman sayacı / pencere süresi kodda yok**; pencere tamamen animasyonun kendi oynama süresine bağlı.

### Kamera (girdi tarafı)
- `scripts/CameraTemplate.gd`: fare hareketi `_input(event)` içinde `camrot_h/v` günceller; `control_stay_delay` adlı Timer fare duraksadığında follow-kamera moduna döner. Sayısal hassasiyetler: `h_sensitivity = .1`, `v_sensitivity = .1`, `joystick_sensitivity = 20`, `cam_v_max = 75`, `cam_v_min = -55`.

---

## 3) Hasar Alma / Blokta Hasar Azaltma

- **Kodda yok.**
- `PlayerTemplate.gd` içinde ne `take_damage`, ne `health`, ne `hitbox`, ne `Hurtbox` (Area), ne de `block_damage_reduction` gibi hiçbir yapı yok.
- Çarpışma sadece `KinematicBody.move_and_slide(movement, Vector3.UP)` ile hareket amaçlı; hasar tespiti yok.
- Kamera tarafında `$h/v/Camera.add_exception(get_parent())` (`CameraTemplate.gd`, `_ready()`) — yalnızca kamera ile karakter arasındaki ışın engellemesini kaldırır, hasarla ilgisi yok.
- Düşman / AI / silah kodu repo'ya dahil edilmemiş (Repomix yalnızca `**/*.gd` ve repo zaten iki dosya görünüyor).

Kısaca: hasar sistemi bu iki dosyada tanımlı **değildir**.

---

## Uyarlama için alınacaklar

Hedef: Godot 4.8, ENet co-op, host-otoriter, samuray vs lanetli yaratıklar. Aşağıda **kodda olan** ve **taşınabilecek** parçaları, hangi dosya/fonksiyondan aldığımızı ve nasıl uyarlanacağını yazıyorum. Kodda olmayan şeyleri "yeni yazılacak" olarak işaretledim.

### A. `scripts/PlayerTemplate.gd`

| Fonksiyon | Ne yapıyor | Uyarlama |
|---|---|---|
| `_physics_process(delta)` | Hareket + yerçekimi + state boolean'ları + attack/roll çağrıları | Godot 4.8'de `KinematicBody` → `CharacterBody3D`, `move_and_slide(movement, Vector3.UP)` → `velocity = movement; move_and_slide()`. `is_on_floor()` aynı. Host-otoriter: bu blok **sadece host** üzerinde çalışacak; client input gönderecek. |
| `roll()` | Dash roll (`dash_power = 12`) | Stamina eklenecek (yeni yazılacak). `Input.is_action_just_pressed` yerine RPC ile gelen input queue'ya bakılmalı. Host'ta çalıştırılıp `state` replike edilmeli. |
| `attack1()`, `attack2()`, `bigattack()`, `rollattack()`, `attack3()` | Animasyon geçişleri | Combo penceresi sadece "animasyon oynuyor mu" kontrolüne dayanıyor; samuray için animasyon sonuna yakın bir "combo buffer" eklemek istersen **yeni yazılacak**. Animasyon geçişi host'ta onaylanıp replike edilmeli. |
| `_input(event)` | Aim/strafe için `direction` ataması | Aim mantığı korunabilir; ancak input host'a gitmeli (RPC), client sadece tahmin. |
| `attack3()` | Şablon, `pass` | Sil veya gerçekten yaz. |

**Uyarlama notları (PlayerTemplate.gd):**
- `export onready var animation_tree` Godot 4.8'de `@onready var animation_tree: AnimationTree` olacak.
- `linear_interpolate` → `lerp` (Godot 4'te kaldırıldı).
- `Vector3.BACK`, `Vector3.UP` aynı.
- Host-otoriter akış için `perform_roll`, `perform_attack1` vb. fonksiyonları `@rpc("any_peer")` input alıcıdan ayırıp `@rpc("authority")` state yayını eklemek gerekir — bu **yeni yazılacak**, mevcut kodda RPC yok.
- Mevcut kodda **stamina, blok, parry, hasar yok** — samuray vs lanetli yaratıklar için:
  - Stamina: yeni `var stamina: float` + harcama/dolum eğrisi, her `attack*`, `roll`, `jump` başında kontrol (kodda yok).
  - Blok / parry: yeni `Input` aksiyonu + `blocking` state + azaltılmış hareket; bunun için `_physics_process`'teki roll/attack state kontrolü örnek alınabilir ama mantık **yeni yazılacak**.
  - Hasar alma: yeni `Area3D` hurtbox + `take_damage(amount, source_id)` (`kodda yok`); host tarafında hasar uygulanıp `health` senkronize edilmeli.

### B. `scripts/CameraTemplate.gd`

| Fonksiyon | Ne yapıyor | Uyarlama |
|---|---|---|
| `_ready()` | Mouse capture + kamera çarpışma istisnası | Godot 4.8'de `Spatial` → `Node3D`. Co-op'ta sadece local oyuncu için fare kilidi. |
| `_input(event)` | Fare ile `camrot_h/v` güncelleme | Kamera input'u **local** kalmalı (host-otoriter pozisyon için değil, sadece görsel). |
| `_joystick_input()` | Gamepad ile kamera | Aynen taşınabilir. |
| `_physics_process(delta)` | Auto-follow + mouse follow karışımı; `$control_stay_delay` Timer | Godot 4.8'de `lerp_angle`/`lerp` aynı; `get_parent().horizontal_velocity` referansı PlayerTemplate'e bağımlı, co-op'ta her kamera kendi karakterini referans almalı. |

**Kamera notları:** `h_sensitivity = .1`, `v_sensitivity = .1`, `cam_v_max = 75`, `cam_v_min = -55`, `rot_speed_multiplier = .15`, `joystick_sensitivity = 20` — bu değerler doğrudan taşınabilir. `$control_stay_delay` Timer'ı sahne ağacında tanımlı olmalı (kod bunu varsayıyor, tanımı repoda yok). Co-op'ta her oyuncu için bir kamera instance'ı gerekir.

### C. Genel uyarlama sırası (öneri)
1. `PlayerTemplate.gd` → `CharacterBody3D`'ye port (Godot 4.8 sözdizimi).
2. Host-otoriter RPC katmanı yeni yazılacak: client input → host doğrulama → state yayını.
3. Stamina + blok/parry + hasar sistemi **yeni yazılacak** (mevcut kodda yok).
4. Animasyon ağacındaki `parameters/conditions/*` isimleri korunacaksa da host'ta tek `AnimationTree` yerine her peer'da aynı isimle replike edilecek; `travel`/`start` çağrılarının deterministik olduğundan emin olmak için animasyon state'ini de RPC ile göndermek gerekebilir (**kodda böyle bir mekanizma yok**).
5. `CameraTemplate.gd` sadece local oyuncuya bağlanacak; co-op'ta her peer kendi kamerasını çalıştıracak.

### Özet: Kodda olan vs. olmayan
- **Var:** hareket, yerçekimi, roll dash, attack1/2/bigattack/rollattack animasyon geçişleri, kamera kontrolü, hareket/saldırı/roll state boolean'ları.
- **Yok:** stamina, blok, parry, hasar alma, hasar azaltma, sağlık, düşman, AI, RPC/ağ, combo zaman sayacı, çift tıklama.

Bu iki dosyaya dayanarak yukarıdakiler dışında hiçbir iddia doğrulanamaz; özellikle **stamina ve hasar için var olan kod yoktur**, sıfırdan yazılmalıdır.
