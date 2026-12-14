# Gemini web (Google arama) — GitHub referansları

Aşağıda, istediğiniz 5 mekanik için GitHub üzerinde gerçekten var olan açık kaynak Godot 4 depolarından doğrulanmış referanslar yer almaktadır. Doğrudan eşleşen hazır bir açık kaynak implementasyon bulunamayan alt mekanikler ayrıca belirtilmiştir.
1) Sınır Yakınında Açı/Yükseklik Değiştiren, Histerezisli (Dead-Zone) 3D Takip Kamerası
Referans 1: ramokz/phantom-camera
GitHub Linki: https://github.com/ramokz/phantom-camera
Lisans: MIT License
Godot Sürümü: Godot 4.x (v0.11.x serisi Godot 4.7+ ile aktif geliştirilmektedir; Godot 4.8 ile uyumlu API yapısı sunar).
İlgili Dosya Yolu ve Fonksiyon/Özellik Adları:
addons/phantom_camera/scripts/phantom_camera/phantom_camera_3d.gd (_interpolate_rotation, FollowMode.FRAMED, Priority, Follow Offset, Follow Dampening).
PhantomCameraHost ve PhantomCamera3D düğümleri.
Mantığın Adım Adım Özeti:
Histerezis / Dead-Zone (FollowMode.FRAMED): Hedef oyuncu ekran merkezindeki yatay ve dikey dead-zone sınırları içinde kaldığı sürece kamera sabit durur; oyuncu bu eşiği aştığında yumuşak sönümleme (Follow Dampening) ile takip başlar.
Kamera Bölgeleri (Priority Geçişleri): Sahneye yerleştirilen birden fazla PhantomCamera3D düğümünden yüksek Priority değeri alan kamera aktifleşir ve PhantomCameraHost, aktif Camera3D'yi eski kameranın pozisyon/rotasyon/FOV değerlerinden yeni kameranın değerlerine akıcı biçimde enterpole eder.
Bizim Oyuna Uyarlama Notu: Sekizgen arena için merkezde açılı (Follow Offset, örn. (0, 14, 10)) bir ana PhantomCamera3D (Priority = 1) ve arena kenar çemberine yakın bir Area3D tetikleyicisi içine girildiğinde Priority = 10 yapılan, daha dik açılı ve yüksek (Follow Offset, örn. (0, 18, 3)) ikinci bir PhantomCamera3D tanımlanabilir. Tek bir sürekli formül (radyal mesafeye bağlı lerp + giriş/çıkış eşik farkı) için ise repo içindeki PhantomCamera3D geçiş mantığı referans alınarak özel bir Camera3D betiği yazmak daha hafif olur.
2) Yerel Hit-Stop (Görsel) ve Trauma Tabanlı Ekran Sarsıntısı
Referans 1: saltmire/saltmire-juice
GitHub Linki: https://github.com/saltmire/saltmire-juice
Lisans: MIT License
Godot Sürümü: Godot 4.x
İlgili Dosya Yolu ve Fonksiyon Adları:
Juice autoload API: Juice.shake(camera, amount), Juice.hitstop(duration), Juice.flash(node, color), Juice.pop(node).
Mantığın Adım Adım Özeti:
Juice.shake(camera, amount) çağrısı kameraya kümülatif trauma ekler (küçük vuruşlar hafif, ağır vuruşlar sert sarsıntı üretir) ve aktif olduğu sürece kamera offset ve rotation değerlerini modüle eder.
Juice.flash(node, color) ve Juice.pop(node) vuruş anında materyal/renk parlaması ve elastik ölçek tepkisi uygular.
Kritik Fark ve Uyarlama Notu: saltmire-juice içindeki Juice.hitstop(duration) global Engine.time_scale kullanır. Sizin 2–4 kişilik ENet co-op mimarinizde global Engine.time_scale kullanmak ağ senkronizasyonunu ve diğer oyuncuları donduracağı için kullanılmamalıdır. Trauma tabanlı 3D sarsıntı (h_offset, v_offset ve küçük Z-roll üzerinde trauma^2 * max_offset * noise) bu repodan alınmalı; yerel hit-stop ise hedefin yalnızca görsel alt ağacında (MeshInstance3D / AnimationPlayer.speed_scale = 0.0 + lokal pozisyon titreşimi) bağımsız bir zamanlayıcıyla uygulanmalıdır.
Referans 2: pnscripts/godot-whumpkit-lite
GitHub Linki: https://github.com/pnscripts/godot-whumpkit-lite
Lisans: MIT License
Godot Sürümü: Godot 4.x (Ekim 2026 güncellemeli)
İlgili Düğümler / Özellikler: Sahneye doğrudan eklenen 2D/3D trauma tabanlı kamera sarsıntısı ve hit-stop düğümleri.
Bizim Oyuna Uyarlama Notu: 3D kamera desteği hazır geldiği için 3D Camera3D sarsıntı parametreleri referans olarak kullanılabilir; ancak hit-stop kısmı yine global time_scale yerine yalnızca ilgili karakterin görsel düğümünü durduracak şekilde uyarlanmalıdır.
Not: Engine.time_scale kullanmadan yalnızca düğüm bazlı görsel hit-stop uygulayan ayrı bir açık kaynak Godot 4 reposu bulunamadı.
3) Düşman Saldırı Ön Uyarısı (Windup -> Attack -> Recovery) ve Knockback
Referans 1: CodingQuests/godot-enemy-ai
GitHub Linki: https://github.com/CodingQuests/godot-enemy-ai
Lisans: MIT License
Godot Sürümü: Godot 4.x (2026)
İlgili Dosya Yolu ve Fonksiyon Adları:
scripts/EnemyBase.gd ve scenes/EnemyBase.tscn
Durumlar: IDLE, CHASE, TELEGRAPH, ATTACK, RECOVERY, DEAD
Fonksiyonlar / Değişkenler: _physics_process(), _ai_process(), telegraph_time, recovery_time, HitboxComponent, HurtboxComponent.
Mantığın Adım Adım Özeti:
EnemyBase.gd tüm düşmanlar için ortak sonlu durum makinesini (IDLE -> CHASE -> TELEGRAPH -> ATTACK -> RECOVERY -> DEAD) yönetir; alt sınıflar yalnızca _ai_process() kancasını ezer.
TELEGRAPH (windup) aşamasında saldırı yönü/alanı kilitlenir ve zeminde/hedefte kırmızı uyarı şekli çizilir (telegraph_time süresi boyunca).
ATTACK aşamasında HitboxComponent aktifleşir; ardından RECOVERY durumuna geçilerek recovery_time boyunca düşman savunmasız/hareketsiz bırakılır.
Knockback ve Hit-Stun: Düşman hasar aldığında mevcut hareket vektörünün üzerine ekleme yapmak yerine, vuruş yönündeki geri tepme vektörü mevcut hareketinin yerine geçer (hit-stun süresince).
Bizim Oyuna Uyarlama Notu: Repo 2D (CharacterBody2D) tabanlıdır; ancak durum makinesi akışı, telegraph_time / recovery_time ayrımı ve knockback'in mevcut hızın üzerine binmeyip hızı ezmesi (velocity = knockback_dir * knockback_force) doğrudan 3D CharacterBody3D (XZ düzlemi) düşmanlarınıza taşınabilir. Zemin uyarıları 2D çizim yerine Decal veya yarı saydam MeshInstance3D ile gösterilmelidir.
Referans 2: 0xEvsky/Godot-Framitor
GitHub Linki: https://github.com/0xEvsky/Godot-Framitor
Lisans: Belirtilmemiş (GitHub reposunda açık kaynak eklenti olarak yayınlanmıştır)
Godot Sürümü: Godot 4.x
İlgili Düğümler / Özellikler: HitboxManager (autoload), AttackFrameDataNode (Wind-up, Active ve Recovery kare tipleri; kare başına hasar ve knockback verisi).
Bizim Oyuna Uyarlama Notu: Saldırı animasyonlarını kare bazlı (hitbox kapalı windup -> hitbox açık active -> hitbox kapalı recovery) veri odaklı yönetmek isterseniz mimari referans olarak incelenebilir.
4) Atılma (Dash) Sırasında I-Frames (Dokunulmazlık Kareleri)
Referans 1: CodingQuests/godot-top-down-controller
GitHub Linki: https://github.com/CodingQuests/godot-top-down-controller
Lisans: MIT License (kod tabanı; üçüncü parti asset detayları THIRD_PARTY_ASSETS.md içindedir)
Godot Sürümü: Godot 4.x (2026)
İlgili Dosya Yolu ve Fonksiyon Adları:
scripts/ klasörü ve scenes/Player.tscn
Fonksiyonlar / Değişkenler: _physics_process(delta), _update_dash(delta), _emit_afterimages(), get_dash_ratio(), _is_dashing, is_invincible, dash_speed, dash_duration, dash_cooldown.
Mantığın Adım Adım Özeti:
Dash tetiklendiğinde o anki hareket yönü (veya karakter duruyorsa fare yönü) kilitlenir; dash süresince oyuncu yön değiştiremez (_is_dashing == true iken sabit dash_speed uygulanır).
Dash aktif olduğu sürece is_invincible = true bayrağı açılır ve karakter görsel geri bildirim (renk tonu / afterimage izi) verir; dash_duration dolduğunda is_invincible = false olur ve dash_cooldown sayacı işler.
Hasar uygulama noktasında if player.is_invincible: return kontrolü ile hasar ve knockback yok sayılır.
Bizim Oyuna Uyarlama Notu: Host otoriter ENet mimarinizde is_invincible bayrağı ve dash_duration zamanlayıcısı host (sunucu) tarafında doğrulanmalıdır; istemci yalnızca dash girdisini (input_dir) göndermeli, host çarpışma/hasar kontrolünde if target.is_invincible: return kararını vermelidir.
5) Godot 4 Multiplayer'da @rpc("authority") ile Görsel Olay Yayını ve Event ID ile Tekrar Önleme
Referans 1: ssebs/multiplayer-poc-godot
GitHub Linki: https://github.com/ssebs/multiplayer-poc-godot
Lisans: GitHub snippet'lerinde lisans dosyası bilgisi bulunamadı (repoyu inceleyerek kontrol ediniz).
Godot Sürümü: Godot 4.x
İlgili Dosya Yolu ve Fonksiyon/Kavram Adları:
Repo içi ağ yöneticisi ve oyuncu/düşman betikleri (MultiplayerSpawner, MultiplayerSynchronizer, shoot_bullet(), play_rotate_anim(), InputSynchronizer).
Mantığın Adım Adım Özeti:
Sunucu (host) düşman spawn zamanlayıcılarını, çarpışma/hasar tespitini ve otoriter konumları yönetir.
İstemciler yalnızca girdi (InputSynchronizer) gönderir; sunucu otoriter kararı verdikten sonra görsel efektleri ve animasyonları (play_rotate_anim(), mermi görseli vb.) tüm eşlere RPC ile tetikler.
Referans 2: gamedev-skills/awesome-gamedev-agent-skills (godot-multiplayer/SKILL.md)
GitHub Linki: https://github.com/gamedev-skills/awesome-gamedev-agent-skills/blob/main/skills/godot/godot-multiplayer/SKILL.md
Lisans: GitHub snippet'lerinde lisans bilgisi bulunamadı.
Godot Sürümü: Godot 4.7+ ENet
İlgili Kurallar ve Desenler:
Host otoriter node'larda @rpc("authority", "call_local", "reliable") kullanımı (host aynı zamanda oyuncu olduğu için call_local zorunludur).
Sunucu kaynaklı RPC'lerin istemci otoritesine devredilmiş oyuncu düğümleri yerine sunucu otoritesindeki merkezi bir yönetici düğüm (örn. CombatEventBus / GameManager) üzerinden yayınlanması.
Not: @rpc("authority") yanında monolitik olarak event_id tabanlı tekilleştirme (deduplication / ring-buffer) içeren hazır bir açık kaynak Godot 4 reposu bulunamadı. Bu mekanizma için yukarıdaki @rpc("authority", "call_local", "reliable") deseni üzerine sunucuda artan next_event_id: int sayacı ve istemcide son işlenen ID'leri tutan sabit boyutlu bir Dictionary / halka tampon eklenmelidir.
Codex için uygulama talimatı
Aşağıdaki kurallara ve referans eşleşmelerine göre Godot 4.8 GDScript kod tabanını uygula:
Mekanik 1 — Sekizgen Arena Histerezisli 3D Takip Kamerası (Camera3D):
ramokz/phantom-camera içindeki FollowMode.FRAMED (dead-zone) ve yüksek öncelikli bölge geçiş mantığını referans al; ancak harici eklenti bağımlılığı yerine projeye özel tek bir ArenaFollowCamera3D.gd (extends Camera3D) yaz.
Oyuncunun XZ düzlemindeki konumunu takip ederken merkezde dead-zone (histerezis) uygula; oyuncunun sekizgen merkezine olan uzaklığı giriş eşiğini (RenterR_{\text{enter}}Renter​) geçtiğinde kameranın yüksekliğini (YYY) artırıp bakış açısını (XXX rotasyonunu) daha dik tepe görünümüne yumuşakça (lerp / damp) geçir, çıkış eşiğini (Rexit<RenterR_{\text{exit}} < R_{\text{enter}}Rexit​<Renter​) altına inmeden eski açıya dönme.
Mekanik 2 — Trauma Tabanlı 3D Kamera Sarsıntısı ve Yerel Görsel Hit-Stop:
saltmire/saltmire-juice ve pnscripts/godot-whumpkit-lite içindeki trauma birikimi ve sönümleme matematiğini (shake_strength = trauma * trauma, trauma = max(trauma - decay * delta, 0.0)) ArenaFollowCamera3D.gd içine h_offset, v_offset ve rotation.z modülasyonu olarak entegre et.
Kesinlikle Engine.time_scale kullanma. Bunun yerine her savaşçı/düşman sahnesine bir LocalHitStopComponent ekle: tetiklendiğinde yalnızca hedefin görsel alt düğümünü (VisualRoot: Node3D ve varsa AnimationPlayer.speed_scale = 0.0) duration (örn. 0.05–0.09 sn) boyunca dondurup mikro pozisyon titreşimi uygula; fizik ve ENet ağ döngüsünü kesintiye uğratma.
Mekanik 3 — Düşman Saldırı Ön Uyarısı (Windup -> Attack -> Recovery) ve Knockback:
CodingQuests/godot-enemy-ai içindeki scripts/EnemyBase.gd durum makinesi mimarisini (IDLE, CHASE, TELEGRAPH, ATTACK, RECOVERY, DEAD) 3D CharacterBody3D üzerine uyarla.
TELEGRAPH (windup) durumunda saldırı yönünü kilitle ve zeminde 3D görsel uyarı (Decal veya şeffaf MeshInstance3D alanı) göster; ATTACK durumunda yalnızca sunucuda aktif olan Area3D hitbox'ı aç; RECOVERY durumunda recovery_time boyunca düşmanı hareketsiz bırak.
Knockback uygularken mevcut hareket vektörüne ekleme yapma; CodingQuests/godot-enemy-ai mantığındaki gibi hit-stun süresince düşmanın XZ hızını doğrudan knockback_direction * knockback_force ile ez.
Mekanik 4 — Dash Sırasında I-Frames:
CodingQuests/godot-top-down-controller içindeki _update_dash(delta) ve is_invincible bayrak mantığını host otoriter oyuncu kontrolcüsüne uyarla.
Dash başladığında hareket yönünü (hareket yoksa fareyle çizilen/hedeflenen yönü) kilitle, dash_duration boyunca is_invincible = true yap ve dash_cooldown tamamlanana kadar yeni dash'i engelle.
Sunucu tarafındaki tüm hasar ve knockback fonksiyonlarının en başına if target.is_invincible: return kontrolü koy; istemcilere i-frame durumunu görsel efekt (materyal/renk tonu veya iz) için yansıt.
Mekanik 5 — @rpc("authority") ile Görsel Olay Yayını ve event_id Tekilleştirme:
ssebs/multiplayer-poc-godot ve godot-multiplayer kılavuzundaki host otoriter deseni uygula: sunucu otoritesindeki merkezi bir CombatEventDispatcher (Node) üzerinde artan bir _next_event_id: int tut.
Hit-stop, ekran sarsıntısı, kılıç izi vuruşu, düşman telegraph uyarısı ve dash efekti gibi görsel olayları @rpc("authority", "call_local", "reliable") imzalı rpc_play_visual_event(event_id: int, event_type: StringName, payload: Dictionary) fonksiyonu ile yayınla.
Alıcı tarafta son işlenen event_id değerlerini sabit kapasiteli bir halka tamponda (Array[int] / Dictionary, örn. son 256 ID) sakla; event_id daha önce işlenmişse fonksiyonun başında erken dönüş (return) yaparak tekrar oynatmayı önle.