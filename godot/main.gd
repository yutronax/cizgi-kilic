extends Node3D
## Samuray dövüşü — co-op arena prototipi.
## WASD: yürü · Shift: koş · Sol tık: normal · Çift sol tık: hiper · Sağ tık basılı: blok · Space: atıl · Fare: bakış yönü
## Sunucu (host) düşmanları ve isabetleri yönetir; istemciler yalnız kendi konumunu gönderir.

const PORT := 7777
const MAX_OYUNCU := 4
const DOVUS := preload("res://dovus.gd")

# Hareket
const YURUME_HIZ := 5.0
const KOSMA_HIZ := 8.5
const ATILMA_HIZ := 18.0
const ATILMA_SURE := 0.15
const ATILMA_BEKLEME := 1.0

# Kol ve kılıç (Blender modeliyle aynı ölçüler)
const UST_KOL := 0.4
const ALT_KOL := 0.35 + 1.41          # ön kol + katana uzunluğu
const DIRSEK_SINIR := 2.6             # radyan (~150°): dirsek bundan fazla bükülmez
const OMUZ_SINIR := 1.4               # radyan (~80°): omuz gövdeye göre bundan fazla yana dönmez
const KESIM_YUKSEKLIK := 1.0
const KESIM_HIZ := 9.0                # savur süresi yoksa uzunluk tabanlı kılıç hızı (m/sn)
const MENZIL := 2.0                   # çizgi oyuncudan en fazla bu kadar uzağa çizilebilir
const EVENT_DEDUP_LIMIT := 256

# Görüş
const GORUS_YARICAP_M := 4.5
const GORUS_DILIM_SAYISI := 128
const YAKIN_HIS := 1.5                # arkadan yaklaşanı bu mesafede hissedersin

# Kamera: oyuncunun arkasından ve yukarısından takip eder (~45°)
const KAMERA_UZAKLIK := Vector3(0, 7.5, 7.5)
const KAMERA_YUMUSAKLIK := 6.0
const KAMERA_FARE_HASSASIYETI := 0.003
const ARENA_APOTEM := 11.0

const MENU_KONUM := Vector2(740.0, 280.0)    # Host/Katıl menüsü: slot sütununun sağında (çakışma yok)
const MENU_BOYUT := Vector2(200.0, 140.0)
const OYUNCU_SALDIRI_HIZI := DOVUS.NORMAL_SALDIRI_HIZI
const TEMAS_SURE := DOVUS.NORMAL_VURUS_SN
const NORMAL_BEKLEME := DOVUS.NORMAL_BEKLEME_SN
const HIPER_BEKLEME := DOVUS.NORMAL_BEKLEME_SN
const KUYRUK_BOYUT := 2               # girdi kuyruğu kapasitesi: 1 aktif + 2 bekleyen; fazlası "henüz değil"
const YAW_YAYIN_ARALIK := 0.05       # host'un kabul ettiği yaw güncelleme aralığı (20 Hz)
const KOSU_BILDIRIM := 0.25           # koşu durumu periyodik bildirim aralığı (sn)
const DURUM_YAYIN_ARALIK := 0.25      # host durum yayını aralığı (sn)
const HIPER_GERI_AL_SURE := 0.1       # reddedilen hiper konum geri alma süresi (sn)
const TRAIL_HZ := 30.0                # kılıç izi üretim sınırı (Hz)
const TRAIL_OMUR := 0.25              # kılıç izi ömrü (sn)
const SAVUR_SURE := TEMAS_SURE
const CIFT_TIK_SURE := 0.25           # çift sol tık penceresi (sn)
const HIPER_MALIYET := 20.0           # hiper stamina maliyeti (ATDD AC-2)
const NORMAL_MALIYET := 10.0
const HIPER_ESIK := 50.0              # hiper için gereken minimum stamina (ATDD AC-2: > 50)
const DUSMAN_CAN := 50                # düşman canı (normal 25 + iki vuruş; hiper 40)
const YARATIK_YENILENME_HIZI := float(DUSMAN_CAN) * 0.08
const KORUYUCU_AZAMI := 2               # bir yaralı dostu en çok bu kadar yaratık korur
const KORUMA_MENZILI := 8.0             # yaralı dost bu mesafe içindeyse koruma adayıdır (m)
const YARALI_ESIK := 0.35               # can oranı bu değerin altındaysa yaralı sayılır
const NORMAL_MENZIL := 2.2            # normal/hiper menzil (ATDD)
const NORMAL_ACI := 100.0             # normal/hiper yay toplam açısı (ATDD)
const EVREN_KOMUTAN := preload("res://ai/evren_komutan.gd")  # host-only LLM komutan; anahtar yoksa devre dışı
const YARATIK_AJAN := preload("res://ai/yaratik_ajan.gd")  # yaratık zihni (host-only); planner kapalıysa kullanılmaz
const CEL_SHADER := preload("res://shaders/cel-shader-base.gdshader")
const OUTLINE_SHADER := preload("res://shaders/post_process_outline.gdshader")
const CIZGI_DERINLIK_ESIGI := 0.03
const CIZGI_NORMAL_ESIGI := 1.0
const CIZGI_KALINLIK := 1.25
const OUTLINE_RENDER_ONCELIGI := -1
const ETIKET_RENDER_ONCELIGI := 1
const ZEMIN_CEL_RENGI := Color("665c6d")
const DIREK_CEL_RENGI := Color("6e6266")
const ALGI_MESAFESI := 14.0            # yaratığın oyuncuyu algıladığı azami mesafe (m)
const DUSUNCE_GOSTERIM_SURESI := 2.5
const DUSUNCE_SOLMA_SURESI := 0.5
const DUSUNCE_KUME_MESAFESI := 2.5
const DUSUNCE_KATMAN_YUKSEKLIGI := 0.35
const YARATIK_SALDIRI_MENZIL_PAYI := 0.15
const YARATIK_SALDIRI_MENZILI := YARATIK_AJAN.DURMA_MESAFESI + YARATIK_SALDIRI_MENZIL_PAYI
const YARATIK_SALDIRI_BEKLEME_SN := 1.2
const YARATIK_VURUS_ANI_SN := 1.47
const YARATIK_VURUS_MENZIL_M := 1.5
const YARATIK_GERI_SEKME_M := 0.6
const YARATIK_MODEL_YOLU := "res://assets/yaratik_samuray.glb"
const OYUNCU_MODEL_YOLU := "res://assets/oyuncu_samuray.glb"
const OYUNCU_ANIM_BLEND := 0.09
const OYUNCU_SALDIRI_GOSTERIM_SN := DOVUS.NORMAL_SALDIRI_SURE_SN
const OYUNCU_YENIDEN_DOGMA_SN := 5.0
const YARATIK_MODEL_BOY_OLCEGI := 1.8
const YARATIK_ANIM_BLEND := 0.15
const YARATIK_DURMA_ESIK_SN := 0.15
const YARATIK_TIP_TON_ORANI := 0.22
const YARATIK_DONUS_HIZI := 10.0
const OYUNCU_DONUS_HIZI := 10.0
const OYUNCU_SALDIRI_DONUS_CARPANI := 0.5
const OYUNCU_MODEL_YAW_OFSETI := PI
const KILIC_YEREL_KONUM := Vector3(0.0, 0.0, 0.08)
const KILIC_YEREL_DONUS := Vector3(90.0, 0.0, 0.0)
const KUSATMA_ADAY_SAYISI := 72
const KUSATMA_HALKA_ARALIGI := 0.75
const DUSUNCE_ETIKETLERI := {
	"yaklas": "Yaklaş", "takimi_ayir": "Ayır", "tuket": "Yor",
	"ritmi_boz": "Ritmi boz", "hayatta_kal": "Geri çekil", "gozle": "Gözle", "koru": "Koru!",
}
const RENKLER_ESKI := [Color(0.3, 0.6, 1), Color(1, 0.4, 0.3), Color(0.4, 0.9, 0.4), Color(0.9, 0.5, 1)]
const RENKLER := [Color(0.43, 0.62, 0.82), Color(0.82, 0.51, 0.45), Color(0.54, 0.78, 0.54), Color(0.76, 0.57, 0.80)]

var oyuncu_sahne: PackedScene
var katana_sahne: PackedScene
var arena_sahne: PackedScene
var dusman_sahneleri: Array[PackedScene] = []
var yaratik_sahne: PackedScene
var yaratik_saldiri_animasyon_suresi := -1.0

var oyuncular := {}            # peer_id -> Node3D
var oyuncu_hedefleri: Dictionary = {} # peer_id -> {konum, yon}; yalnız istemci yumuşatması
var anim := {}                 # peer_id -> eklem düğümleri ve animasyon durumu
var dusmanlar := {}            # id -> Node3D  (görüntü)
var dusman_can_gorunum: Dictionary = {} # id -> {hedef, mevcut, parilti}
var dusman_anim_durumu: Dictionary = {}
var sunucu_dusman := {}        # id -> {pos, tip}   (yalnız sunucuda)
var sonraki_id := 0
var dogma_sayac := 0.0
# Uyarlandı: YOK — glue: dalga sistemi (host): dalga N = 4+2N yaratık; hepsi ölünce 5 sn ara; EVREN çağrısı dalga başında arka planda
const DALGA_TABAN := 4
const DALGA_ARTIS := 2
const DALGA_ARA_SN := 5.0
const DALGA_HIZLI_ARA_SN := 2.0
const DALGA_HIZLI_AZAMI_SN := 20.0
const KOMUTAN_ZAMAN_ASIMI := 60.0
var dalga_no := 0
var dalga_durum := "ARA"              # ARA | SPAWN | AKTIF
var dalga_ara := 0.0
var dalga_kalan := 0
var dalga_hizli := false
var dalga_baslangic_zamani := 0.0
var komutan = null                    # evren_komutan.gd örneği (yalnız host)
var komutan_bekliyor := false
var dusunce_durumu: Dictionary = {}     # host: did -> güncel düşünce kodu (her durum paketinde gider; geç katılan istemci de görür)
var bekleyen_dusunce: Dictionary = {}  # henüz düğümü olmayan yaratık için düşünce metni
var dusunce_gosterimleri: Dictionary = {} # her eşte did -> {kod, baslangic}; aynı kod paketleri süreyi yenilemez
var dusunce_son_kod: Dictionary = {}    # her eşte did -> son kod; gösterim temizlense de aynı kodu yeniden tetiklemez
var evren_durumu := ""                # son dalga başı EVREN sonuç kodu (log/test için)
var komutan_dalga := -1
var komutan_strateji := "BALANCED"
var komutan_agirliklari: Dictionary = {}  # host: son uygulanan doğrulanmış goal_weights (boşsa nötr 1.0)
var komutan_bekleyen: Dictionary = {}     # host: gelen ama henüz uygulanmamış cevap (sonraki dalga başında uygulanır)
var komutan_loglari: Array = []           # host: uygulama logları (test ve kanıt için)
var utility_log_zamani: Dictionary = {}    # host: did -> son UTILITY log zamanı (en çok 1 Hz)
var hedef_yok_log_zamani: Dictionary = {}  # host: did -> son AI_TARGET_UNAVAILABLE log zamanı (en çok 1 Hz)
var dalga_olen := 0                         # komutan özeti: önceki dalgada oyuncuların öldürdüğü yaratık
var dalga_toplam := 0                       # komutan özeti: önceki dalganın toplam yaratık sayısı
var saldiri_zamanlari: Array[float] = []    # komutan özeti: son kabul edilen saldırıların sınırlı zaman tamponu
var gecen_sure := 0.0
var takim_can := 10
var oyuncular_olu := false
var yeniden_dogma_kalan := 0.0
var skor := 0

var atilma_kalan := 0.0
var atilma_bekleme := 0.0
var atilma_yon := Vector3.ZERO

var kamera: Camera3D
var kamera_orbit_yaw := 0.0
var bilgi: Label
var menu: VBoxContainer
var ip_kutu: LineEdit
var demo_sayac := -1.0       # --demo: otomatik dövüş döngüsü (test için)
var demo_hareket_zamani := 0.0
var demo_adim := 0
var zaman_kaydirma := 0.0               # test seam: sahte saat ofseti
var zaman_dondurulmus := false          # test seam: true ise saat duvar saatinden bağımsız, yalnız zaman_kaydirma'dır
var girdi_kuyrugu: Array = []
var son_baslangic := -INF
var son_hiper_zamani := -INF
var son_tik_zamani := -INF
var son_tik_normal := false
var vurus_baslangic := -INF
var vurus_bekliyor := false
var hiper_baslangic := Vector3.ZERO
var geri_al_kalan := 0.0
var geri_al_hedef := Vector3.ZERO
var kosu_son_bildirim := -INF
var kosu_son_durum := false
var trail_drop_sayac := 0
var trail_son_zamanlari: Dictionary = {}
var kamera_log_sayac := 0
var son_kamera_logu := ""
var henuz_degil_zaman := -INF
var henuz_degil_sayac := 0
var son_yayin_zamani := -INF
var demo_kose := false
var demo_kose_sure := 0.0
var demo_kose_faz := -1
var hile_isinla := false
var hile_isinla_sayac := 10.0
var hile_isinla_yapildi := false
var konum_durumlari: Dictionary = {}   # host: peer -> son geçerli konum/zaman, atılma ve red penceresi
var kamera_modu := "CENTER"
var kamera_gecis_baslangici := {"yukseklik": 10.0, "pitch": 45.0, "fov": 58.0}
var kamera_hedef := {"yukseklik": 10.0, "pitch": 45.0, "fov": 58.0}
var kamera_gecis_sure := 0.0
var kamera_gecis_toplam := 0.4
var kamera_mantigi = preload("res://kamera_mantigi.gd").new()
signal oyuncu_dovus_durumu_degisti(yuk: Dictionary)
var efekt_butcesi = preload("res://efekt_butcesi.gd").new()
var varlik_secimi = preload("res://varlik_secimi.gd").new()
var ozellikler: Dictionary = {}
var fallback_loglari: Dictionary = {}
var fx_kayitlari: Dictionary = {"particle": [], "spark": [], "death_piece": []}
var trail_kayitlari: Dictionary = {}
# Aktif ve boş efekt düğümleri main'in çocuklarıdır; havuza dönerken yalnızca gizlenirler.
var fx_bos: Dictionary = {"particle": [], "spark": [], "death_piece": [], "trail": []}
var fx_yas := 0.0
var hit_stop_kalan := 0.0
var sarsinti_trauma := 0.0
var sarsinti_azalma := 0.0
var sarsinti_zaman := 0.0
var sarsinti_noise := FastNoiseLite.new()
var sarsinti_ofset := Vector3.ZERO
var sarsinti_rotasyon := Vector3.ZERO
var event_sirasi := 0
var uygulanan_eventler: Dictionary = {}
var uygulanan_event_sirasi: Array[int] = []
var fx_tweenleri: Dictionary = {}
var dusuk_can_kalan := 0.0
var ag_koptu := false
var kamera_hedef_yok_loglandi := false
var temizlendi := false
var test_modu := false
var duz_gorsel := false
var cizgisiz := false
var cel_malzeme_loglanan: Dictionary = {}
var cel_uniform_loglanan: Dictionary = {}
var creature_planner_enabled := OS.get_environment("CREATURE_PLANNER_ENABLED") != "false"
var yaratik_ajanlari: Dictionary = {}  # düşman id -> yaratik_ajan (yalnız host)
var ipucu_etiketi: Label
var imlec_serbest := false              # Esc ile imleç serbest; sol tık ile tekrar yakalanır
var yayin_kayitlari: Array = []        # test modu: savur/olay yayınlarının kaydı
# Dövüş durumu: peer_id -> Dovus.durum_olustur biçimi (stamina, blok, son saldırı). Host kararları burada tutulur.
var dovus_durumlari: Dictionary = {}
var dovus_sequence := 0                 # yerel istek sıra numarası (host tekrarı reddeder)
var ilk_tik_zamani := -INF              # sol tık ilk basış zamanı (çift tık tespiti)
var normal_bekliyor := false            # tek tık normal saldırıyı çift tık penceresi bitene kadar bekletir
var blok_basili := false                # sağ tık basılı mı
var stamina_bar: ProgressBar
var stamina_yazi: Label
var can_bar: ProgressBar
var can_yazi: Label
var blok_yazi: Label
var ses: Node
var ses_rastgele: RandomNumberGenerator = RandomNumberGenerator.new()


# Uyarlandı: YOK — glue: çizgi düğümünün mesh ve materyal referanslarını kapanışta bırakabilmek için düğümü kaydeder
func _ready() -> void:
	if test_modu:
		return
	ses = preload("res://ses.gd").new()
	add_child(ses)
	var arg: Array = OS.get_cmdline_user_args()
	var gorsel_bayraklari: Dictionary = _gorsel_bayraklari_oku(OS.get_cmdline_user_args())
	duz_gorsel = gorsel_bayraklari.duz_gorsel
	cizgisiz = gorsel_bayraklari.cizgisiz
	ozellikler = _ozellik_bayraklari(arg)
	for bayrak in ozellikler:
		if not ozellikler[bayrak]:
			print("FEATURE_DISABLED flag=%s" % bayrak)
	_varliklari_yukle()
	add_child(_asset_ornekle(arena_sahne, "Arena"))
	var gunes := DirectionalLight3D.new()
	gunes.rotation_degrees = Vector3(-55, 30, 0)
	gunes.shadow_enabled = true
	gunes.light_color = Color("f2d6b5") if ozellikler.lighting_fx and not duz_gorsel else (Color("ffd39a") if ozellikler.lighting_fx else Color.WHITE)
	gunes.light_energy = 1.15 if ozellikler.lighting_fx and not duz_gorsel else 1.0
	add_child(gunes)
	var ortam := WorldEnvironment.new()
	ortam.environment = Environment.new()
	ortam.environment.background_mode = Environment.BG_COLOR
	ortam.environment.background_color = Color("20253b") if ozellikler.lighting_fx else Color(0.2, 0.22, 0.28)
	ortam.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	ortam.environment.ambient_light_color = Color("8f8793") if ozellikler.lighting_fx and not duz_gorsel else (Color(0.32, 0.36, 0.55) if ozellikler.lighting_fx else Color(0.6, 0.6, 0.65))
	ortam.environment.ambient_light_energy = 0.75 if ozellikler.lighting_fx and not duz_gorsel else 1.0
	add_child(ortam)
	kamera = Camera3D.new()
	kamera.position = Vector3(0, 10, 10)
	kamera.fov = 58
	kamera.rotation_degrees = Vector3(-45, 0, 0)
	add_child(kamera)
	_outline_ekle(kamera)
	_arayuz()
	multiplayer.peer_connected.connect(_oyuncu_ekle)
	multiplayer.peer_disconnected.connect(_ag_peer_koptu)
	multiplayer.connection_failed.connect(_baglanti_basarisiz)
	multiplayer.server_disconnected.connect(_sunucu_koptu)
	# Uyarlandı: YOK — glue: açılışta HUD ipucunu yeniler; dövüş durumu ilk kullanımda oluşturulur
	_ipucu_guncelle()
	# Test kolaylığı: godot -- --host  /  godot -- --join 127.0.0.1
	if "--demo" in arg:
		demo_sayac = 1.0
	_dalga_hizli_ayarla(arg)
	if "--demo-kose" in arg:
		demo_kose = true
	_hile_isinla_ayarla(arg)
	if "--host" in arg:
		_kur.call_deferred()
	elif "--join" in arg:
		var i := arg.find("--join")
		if i + 1 < arg.size():
			ip_kutu.text = arg[i + 1]
		_katil.call_deferred()


func _varliklari_yukle() -> void:
	var sonuclar: Array = []
	oyuncu_sahne = _guvenli_sahne(OYUNCU_MODEL_YOLU, "CapsuleMesh", _fallback_oyuncu())
	sonuclar.append(oyuncu_sahne.resource_path != "")
	yaratik_sahne = _yaratik_sahnesini_yukle()
	katana_sahne = _guvenli_sahne("res://assets/katana.glb", "BoxMesh", _fallback_katana())
	sonuclar.append(katana_sahne.resource_path != "")
	dusman_sahneleri.append(_guvenli_sahne("res://assets/dusman_kup.glb", "BoxMesh", _fallback_dusman(false)))
	sonuclar.append(dusman_sahneleri[0].resource_path != "")
	dusman_sahneleri.append(_guvenli_sahne("res://assets/dusman_piramit.glb", "PrismMesh", _fallback_dusman(true)))
	sonuclar.append(dusman_sahneleri[1].resource_path != "")
	arena_sahne = _guvenli_sahne("res://assets/arena.glb", "CylinderMesh", _fallback_arena())
	sonuclar.append(arena_sahne.resource_path != "")
	var ozet: Dictionary = varlik_secimi.ozet(sonuclar)
	if ozet.fallback > 0:
		print(ozet.log)


# Uyarlandı: YOK — glue: kemikli yaratık GLB'sini varsa seçer, yoksa oyuncu modelini geri dönüş olarak kullanır
func _yaratik_sahnesini_yukle() -> PackedScene:
	if ResourceLoader.exists(YARATIK_MODEL_YOLU):
		var kaynak: Resource = ResourceLoader.load(YARATIK_MODEL_YOLU)
		if kaynak is PackedScene and _sahne_gecerli(kaynak as PackedScene):
			return kaynak as PackedScene
	return oyuncu_sahne


# Uyarlandı: YOK — glue: GLB doğrulamasının geçici örneğini sahne ağacına eklemeden serbest bırakır
func _sahne_gecerli(sahne: PackedScene) -> bool:
	if not sahne.can_instantiate():
		return false
	var ornek: Node = sahne.instantiate()
	var gecerli := ornek is Node3D
	if ornek != null:
		ornek.free()
	return gecerli


func _guvenli_sahne(yol: String, fallback_adi: String, fallback: PackedScene) -> PackedScene:
	if ResourceLoader.exists(yol):
		var kaynak: Resource = ResourceLoader.load(yol)
		if kaynak is PackedScene:
			var aday := kaynak as PackedScene
			if _sahne_gecerli(aday):
				return aday
	var karar: Dictionary = varlik_secimi.sec(yol, false, fallback_adi, fallback_loglari.has(yol))
	if karar.log != "":
		fallback_loglari[yol] = true
		print(karar.log)
	return fallback


# Uyarlandı: YOK — glue: fallback üretilirken geçici, uyumsuz sahne örneğini hemen serbest bırakır
func _asset_ornekle(sahne: PackedScene, ad: String, yedek_renk: Color = Color(0.62, 0.60, 0.56, 1.0)) -> Node3D:
	var dugum: Node = sahne.instantiate() if sahne != null and sahne.can_instantiate() else null
	if dugum is Node3D:
		if not duz_gorsel and not sahne.resource_path.is_empty():
			_asset_cel_uygula(dugum, yedek_renk)
		return dugum as Node3D
	if dugum != null:
		dugum.free()
	var guvenli := Node3D.new()
	guvenli.name = ad
	return guvenli


# Uyarlandı: YOK — glue: paketleme tamamlanınca geçici fallback ağacının sahipliğini sonlandırır
func _paketle(kok: Node3D) -> PackedScene:
	var sahne := PackedScene.new()
	sahne.pack(kok)
	kok.free()
	return sahne


func _fallback_oyuncu() -> PackedScene:
	var kok := Node3D.new()
	kok.name = "Oyuncu"
	var govde := MeshInstance3D.new()
	govde.name = "Govde"
	govde.mesh = CapsuleMesh.new()
	kok.add_child(govde)
	govde.owner = kok
	for taraf in ["R", "L"]:
		var omuz := Node3D.new()
		omuz.name = "Omuz_%s" % taraf
		kok.add_child(omuz); omuz.owner = kok
		var dirsek := Node3D.new()
		dirsek.name = "Dirsek_%s" % taraf
		omuz.add_child(dirsek); dirsek.owner = kok
		var el := Node3D.new()
		el.name = "El_%s" % taraf
		dirsek.add_child(el); el.owner = kok
		var kalca := Node3D.new()
		kalca.name = "Kalca_%s" % taraf
		kok.add_child(kalca); kalca.owner = kok
	return _paketle(kok)


func _fallback_katana() -> PackedScene:
	var kok := Node3D.new()
	var bicak := MeshInstance3D.new()
	bicak.mesh = BoxMesh.new()
	bicak.scale = Vector3(0.04, 1.4, 0.1)
	kok.add_child(bicak); bicak.owner = kok
	return _paketle(kok)


func _fallback_dusman(hizli: bool) -> PackedScene:
	var kok := Node3D.new()
	var govde := MeshInstance3D.new()
	govde.mesh = PrismMesh.new() if hizli else BoxMesh.new()
	govde.material_override = _duz_malzeme(Color.ORANGE if hizli else Color.RED)
	kok.add_child(govde); govde.owner = kok
	return _paketle(kok)


func _fallback_arena() -> PackedScene:
	var kok := Node3D.new()
	var zemin := MeshInstance3D.new()
	var silindir := CylinderMesh.new()
	silindir.top_radius = 12.0; silindir.bottom_radius = 12.0; silindir.height = 0.3; silindir.radial_segments = 8
	zemin.mesh = silindir
	kok.add_child(zemin); zemin.owner = kok
	return _paketle(kok)


func _duz_malzeme(renk: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = renk
	if renk.a < 1:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m


# Uyarlandı: YOK — glue: görsel komut satırı bayraklarını yan etkisiz ve test edilebilir biçimde ayrıştırır
func _gorsel_bayraklari_oku(args: PackedStringArray) -> Dictionary:
	return {"duz_gorsel": "--duz-gorsel" in args, "cizgisiz": "--cizgisiz" in args}


# Uyarlandı: godot4-cel-shader/demo/shaders/cel-shader-base.gdshader — cel shader parametrelerini oyun malzemesine bağlar
func _cel_malzeme(renk: Color, doku: Texture2D = null, vertex_rengi_kullan: bool = false) -> ShaderMaterial:
	if CEL_SHADER == null:
		return null
	var m: ShaderMaterial = ShaderMaterial.new()
	m.shader = CEL_SHADER
	if m.shader == null:
		return null
	m.set_shader_parameter("color", Color(renk.r, renk.g, renk.b, 1.0))
	m.set_shader_parameter("alpha", renk.a)
	m.set_shader_parameter("use_vertex_color", vertex_rengi_kullan)
	if doku != null:
		m.set_shader_parameter("albedo_texture", doku)
		m.set_shader_parameter("albedo_texture_var", true)
	return m


# Uyarlandı: YOK — teşhis: cel atamasının kaynak ve sonucunu düğüm adı başına bir kez yazar
func _cel_malzeme_logla(mesh_dugumu: MeshInstance3D, kaynak: String, albedo: Color, doku: Texture2D, yuzey: int, sonuc_renk: Color) -> void:
	if not OS.is_debug_build() and "--gorsel-log" not in OS.get_cmdline_user_args():
		return
	var anahtar := String(mesh_dugumu.name)
	if cel_malzeme_loglanan.has(anahtar):
		return
	cel_malzeme_loglanan[anahtar] = true
	print("CEL_MALZEME dugum=%s kaynak=%s albedo=%s doku=%s yuzey=%d sonuc_renk=%s" % [
		_dugum_log_adi(mesh_dugumu), kaynak, str(albedo), "var" if doku != null else "yok", yuzey, str(sonuc_renk)
	])


# Uyarlandı: YOK — teşhis: sahneye eklenmemiş örneklerde de okunabilir bir düğüm yolu üretir
func _dugum_log_adi(n: Node) -> String:
	var parcalar: PackedStringArray = []
	var simdiki: Node = n
	while simdiki != null:
		parcalar.insert(0, String(simdiki.name))
		simdiki = simdiki.get_parent()
	return "/".join(parcalar)


# Uyarlandı: YOK — teşhis: direk ve tip 1 yaratığın cel uniformlarını hedef başına bir kez yazar
func _cel_uniform_logla(n: Node, hedef: String) -> void:
	if not OS.is_debug_build() and "--gorsel-log" not in OS.get_cmdline_user_args():
		return
	if cel_uniform_loglanan.has(hedef):
		return
	if n is MeshInstance3D and (n as MeshInstance3D).material_override is ShaderMaterial:
		var mesh_dugumu := n as MeshInstance3D
		var cel := mesh_dugumu.material_override as ShaderMaterial
		cel_uniform_loglanan[hedef] = true
		print("CEL_UNIFORM hedef=%s dugum=%s taban_renk=%s golge_tabani=%s" % [
			hedef, _dugum_log_adi(mesh_dugumu), str(cel.get_shader_parameter("color")), str(cel.get_shader_parameter("shadow_floor"))
		])
		return
	for cocuk in n.get_children():
		_cel_uniform_logla(cocuk, hedef)
		if cel_uniform_loglanan.has(hedef):
			return


# Uyarlandı: YOK — glue: GLB yüzey renk/dokularını yüzey başına koruyup tüm alt meshleri soluk cel malzemeye geçirir
func _asset_cel_uygula(n: Node, yedek_renk: Color = Color(0.62, 0.60, 0.56, 1.0)) -> void:
	if n is MeshInstance3D:
		var mesh_dugumu: MeshInstance3D = n as MeshInstance3D
		# Uyarlandı: YOK — glue: Godot #85817 geçici çözümü, paylaşılan mesh RID ömrü
		if mesh_dugumu.mesh is ArrayMesh:
			mesh_dugumu.mesh = mesh_dugumu.mesh.duplicate() as Mesh
		var yuzey_sayisi: int = mesh_dugumu.mesh.get_surface_count() if mesh_dugumu.mesh != null else 0
		var override_kaynak: Material = mesh_dugumu.material_override
		for yuzey in yuzey_sayisi:
			var renk: Color = yedek_renk
			var doku: Texture2D = null
			var kaynak_turu: String = "fallback"
			var kaynak: Material = override_kaynak
			if kaynak != null:
				kaynak_turu = "override"
			elif mesh_dugumu.mesh != null and yuzey < yuzey_sayisi:
				var yuzey_malzemesi: Material = mesh_dugumu.mesh.surface_get_material(yuzey)
				if yuzey_malzemesi != null:
					kaynak = yuzey_malzemesi
					kaynak_turu = "yuzey"
			var vertex_rengi_kullan: bool = mesh_dugumu.mesh is ArrayMesh and yuzey < yuzey_sayisi and (((mesh_dugumu.mesh as ArrayMesh).surface_get_format(yuzey) & Mesh.ARRAY_FORMAT_COLOR) != 0)
			if kaynak is StandardMaterial3D:
				var standart := kaynak as StandardMaterial3D
				renk = standart.albedo_color
				doku = standart.albedo_texture
				vertex_rengi_kullan = vertex_rengi_kullan or standart.vertex_color_use_as_albedo
			var kaynak_albedo: Color = renk
			var kaynak_doku: Texture2D = doku
			if renk.get_luminance() < 0.02 and doku == null:
				renk = yedek_renk
			if mesh_dugumu.name.begins_with("Zemin"):
				renk = ZEMIN_CEL_RENGI
				doku = null
			elif mesh_dugumu.name.begins_with("Direk"):
				renk = DIREK_CEL_RENGI
				doku = null
			var sonuc_renk: Color = _soluklastir(renk)
			var cel: ShaderMaterial = _cel_malzeme(sonuc_renk, doku, vertex_rengi_kullan)
			if cel == null or cel.shader == null:
				continue
			if override_kaynak != null:
				mesh_dugumu.material_override = cel
			else:
				mesh_dugumu.set_surface_override_material(yuzey, cel)
			_cel_malzeme_logla(mesh_dugumu, kaynak_turu, kaynak_albedo, kaynak_doku, yuzey, sonuc_renk)
		if mesh_dugumu.name.begins_with("Direk"):
			_cel_uniform_logla(mesh_dugumu, "direk")
	for cocuk in n.get_children():
		_asset_cel_uygula(cocuk, yedek_renk)


# Uyarlandı: YOK — glue: kaynak albedonun ton ve parlaklığını korurken doygunluğu yaklaşık yüzde 35 azaltır
func _soluklastir(renk: Color) -> Color:
	var gri := Color(renk.get_luminance(), renk.get_luminance(), renk.get_luminance(), renk.a)
	return renk.lerp(gri, 0.35)


# Uyarlandı: godot-toon-outline/post_process_outline.gdshader — tam ekran quad'ını aktif kameraya bağlar
func _outline_ekle(hedef_kamera: Camera3D) -> void:
	if duz_gorsel or cizgisiz or hedef_kamera == null:
		return
	var quad := MeshInstance3D.new()
	quad.name = "G2OutlineQuad"
	var mesh := QuadMesh.new()
	mesh.size = Vector2(2, 2)
	mesh.flip_faces = true
	quad.mesh = mesh
	quad.extra_cull_margin = 16384.0
	quad.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var malzeme := ShaderMaterial.new()
	malzeme.shader = OUTLINE_SHADER
	malzeme.render_priority = OUTLINE_RENDER_ONCELIGI
	malzeme.set_shader_parameter("outlineColor", Color("1a1612"))
	malzeme.set_shader_parameter("depth_threshold", CIZGI_DERINLIK_ESIGI)
	malzeme.set_shader_parameter("normal_threshold", CIZGI_NORMAL_ESIGI)
	malzeme.set_shader_parameter("max_thickness", CIZGI_KALINLIK)
	quad.material_override = malzeme
	hedef_kamera.add_child(quad)


# Uyarlandı: YOK — glue: HUD etiketleri, host/katıl menüsü ve stamina çubuğu/BLOK göstergesini bir CanvasLayer içine kurar
func _arayuz() -> void:
	var ui := CanvasLayer.new()
	add_child(ui)
	bilgi = Label.new()
	bilgi.position = Vector2(16, 12)
	bilgi.add_theme_font_size_override("font_size", 22)
	ui.add_child(bilgi)
	ipucu_etiketi = Label.new()
	ipucu_etiketi.text = hud_ipucu_metni()
	ipucu_etiketi.position = Vector2(16, 680)
	ui.add_child(ipucu_etiketi)
	menu = VBoxContainer.new()
	menu.position = MENU_KONUM
	ui.add_child(menu)
	var kur := Button.new()
	kur.text = "Oyun Kur (Host)"
	kur.pressed.connect(_kur)
	menu.add_child(kur)
	ip_kutu = LineEdit.new()
	ip_kutu.text = "127.0.0.1"
	menu.add_child(ip_kutu)
	var katil := Button.new()
	katil.text = "Katıl"
	katil.pressed.connect(_katil)
	menu.add_child(katil)
	can_bar = ProgressBar.new()
	can_bar.name = "CanBar"
	can_bar.position = Vector2(16, 60)
	can_bar.size = Vector2(240, 18)
	can_bar.max_value = 10.0
	can_bar.show_percentage = false
	var can_dolgu := StyleBoxFlat.new()
	can_dolgu.bg_color = Color("b74343")
	can_bar.add_theme_stylebox_override("fill", can_dolgu)
	ui.add_child(can_bar)
	can_yazi = Label.new()
	can_yazi.position = Vector2(266, 56)
	ui.add_child(can_yazi)
	stamina_bar = ProgressBar.new()
	stamina_bar.name = "SaldiriBar"
	stamina_bar.position = Vector2(16, 84)
	stamina_bar.size = Vector2(240, 18)
	stamina_bar.max_value = 100.0
	stamina_bar.show_percentage = false
	var saldiri_dolgu := StyleBoxFlat.new()
	saldiri_dolgu.bg_color = Color("d58b35")
	stamina_bar.add_theme_stylebox_override("fill", saldiri_dolgu)
	stamina_bar.visible = true
	ui.add_child(stamina_bar)
	stamina_yazi = Label.new()
	stamina_yazi.position = Vector2(266, 80)
	ui.add_child(stamina_yazi)
	blok_yazi = Label.new()
	blok_yazi.position = Vector2(16, 108)
	ui.add_child(blok_yazi)


# Uyarlandı: YOK — glue: ertelenmiş host başlangıcının kapanışta çalışmasını engeller
func _kur() -> void:
	if temizlendi:
		return
	var peer := ENetMultiplayerPeer.new()
	var sonuc: Error = peer.create_server(PORT, MAX_OYUNCU)
	if sonuc != OK:
		bilgi.text = "Sunucu açılamadı"
		print("NETWORK_HOST_FAILED port=7777 code=%d" % sonuc)
		return
	multiplayer.multiplayer_peer = peer
	ag_koptu = false
	menu.hide()
	_oyuncu_ekle(1)
	_komutan_isit()


# Uyarlandı: YOK — glue: host oyunu açınca komutanı hazırlar ve yerel modeli arka planda ısıtır (dalga 1 cevabını geciktirmez; istemci Ollama'ya gitmez)
func _komutan_isit() -> void:
	if komutan == null:
		komutan = EVREN_KOMUTAN.new()
		komutan.ebeveyn_ayarla(self)
	var s: Dictionary = komutan.isinma_baslat(true)
	print("KOMUTAN_ISINMA_BASLADI ok=%s code=%s" % [str(s.get("ok")), str(s.get("code"))])


# Uyarlandı: YOK — glue: ertelenmiş istemci bağlantısının kapanışta çalışmasını engeller
func _katil() -> void:
	if temizlendi:
		return
	var peer := ENetMultiplayerPeer.new()
	var sonuc: Error = peer.create_client(ip_kutu.text, PORT)
	if sonuc != OK:
		bilgi.text = "Bağlanılamadı"
		print("NETWORK_JOIN_FAILED host=%s port=7777 code=%d" % [ip_kutu.text, sonuc])
		return
	multiplayer.multiplayer_peer = peer
	ag_koptu = false
	menu.hide()
	multiplayer.connected_to_server.connect(func(): _oyuncu_ekle(multiplayer.get_unique_id()))


func _baglanti_basarisiz() -> void:
	bilgi.text = "Bağlanılamadı"
	menu.show()
	ag_koptu = true
	print("NETWORK_JOIN_FAILED host=%s port=7777 code=%d" % [ip_kutu.text, ERR_CANT_CONNECT])


func _sunucu_koptu() -> void:
	_ag_baglanti_kesildi(1)


# Uyarlandı: godot-demo-projects/networking/multiplayer_bomber/gamestate.gd (MIT) — peer koptuğunda oyuncu kaydını temizleme kalıbı; dövüş durumu temizliği eklendi
func _ag_peer_koptu(id: int) -> void:
	dovus_durumlari.erase(id)
	konum_durumlari.erase(id)
	_oyuncu_sil(id)
	print("NETWORK_DISCONNECTED peer=%d" % id)


func _ag_baglanti_kesildi(id: int) -> void:
	ag_koptu = true
	bilgi.text = "Bağlantı kesildi"
	menu.show()
	print("NETWORK_DISCONNECTED peer=%d" % id)
	multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()


func _bagli() -> bool:
	if ag_koptu:
		return false
	var p := multiplayer.multiplayer_peer
	return p != null and not p is OfflineMultiplayerPeer \
		and p.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED

func _ozellik_bayraklari(arg: Array) -> Dictionary:
	return {"camera_fx": not "--no-camera-fx" in arg, "lighting_fx": not "--no-lighting-fx" in arg, "particles": not "--no-particles" in arg, "death_split": not "--no-death-split" in arg, "hud_fx": not "--no-hud-fx" in arg}


func _gorsel_rpc_dogrula(olay: String, gonderen: int, yetkili: int, durum_once: Dictionary) -> Dictionary:
	if gonderen != yetkili:
		return {"durum": "REJECTED_NON_AUTHORITY", "durum_sonra": durum_once, "log": "VISUAL_RPC_REJECT event=%s sender=%d reason=non_authority" % [olay, gonderen]}
	return {"durum": "ACCEPTED", "durum_sonra": durum_once, "log": ""}


@rpc("any_peer", "reliable")
func gorsel_rpc_iste(olay: String, event_id: int, konum: Vector3, dusman_id: int = 0, aci: float = 0.0) -> Dictionary:
	var gonderen := multiplayer.get_remote_sender_id()
	var ret: Dictionary = _gorsel_rpc_iste_uygula(olay, gonderen, event_id, konum, dusman_id, aci)
	if ret.durum != "ACCEPTED":
		print(ret.log)
	return ret


# Uyarlandı: YOK — glue: görsel RPC'nin yetkili doğrulama sonucunu uygular; kombo kolu kaldırıldı
func _gorsel_rpc_iste_uygula(olay: String, gonderen: int, event_id: int, konum: Vector3, dusman_id: int, aci: float) -> Dictionary:
	var once := {"skor": skor, "can": takim_can, "dedup": uygulanan_eventler.size(), "fx": fx_kayitlari.particle.size() + fx_kayitlari.spark.size() + fx_kayitlari.death_piece.size()}
	var ret: Dictionary = _gorsel_rpc_dogrula(olay, gonderen, 1, once)
	if ret.durum != "ACCEPTED":
		return ret
	match olay:
		"death": olum_goster(event_id, dusman_id, aci, konum)
		"hit": isabet_goster(event_id, konum)
		_:
			return {"durum": "REJECTED_UNKNOWN_EVENT", "durum_sonra": once, "log": "VISUAL_RPC_REJECT event=%s sender=%d reason=unknown_event" % [olay, gonderen]}
	return {"durum": "ACCEPTED", "durum_sonra": once, "log": ""}


# ---------------- Oyuncular ----------------

# Uyarlandı: YOK — glue: oyuncu parçalarını görsel moda göre (cel/düz) boyar
func _oyuncu_ekle(id: int) -> void:
	if oyuncular.has(id):
		return
	var o: Node3D = Node3D.new()
	o.name = "Oyuncu%d" % id
	var model: Node3D = oyuncu_sahne.instantiate()
	model.name = "Gorsel"
	model.rotation.y = OYUNCU_MODEL_YAW_OFSETI
	o.add_child(model)
	var oyuncu_renkleri: Array = _oyuncu_renkleri()
	var takim_rengi: Color = oyuncu_renkleri[oyuncular.size() % oyuncu_renkleri.size()]
	var oynatici: AnimationPlayer = model.find_child("AnimationPlayer", true, false) as AnimationPlayer
	var iskelet: Skeleton3D = model.find_child("Skeleton3D", true, false) as Skeleton3D
	_oyuncu_modelini_yatay_merkezle(model, iskelet)
	if oynatici != null:
		_oyuncu_hips_quaternion_surekliligi(oynatici)
		oynatici.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
		_asset_cel_uygula(model, takim_rengi)
	else:
		_boya(model, takim_rengi)
	_oyuncu_kilic_bagla(model, iskelet)
	o.position = Vector3(randf_range(-2, 2), 0, randf_range(-2, 2))
	add_child(o)
	oyuncular[id] = o
	anim[id] = {
		"oynatici": oynatici, "onceki": o.position, "faz": 0.0, "kesim": PackedVector3Array(),
		"kesim_t": -1.0, "kesim_sure": 0.0, "aktif": "", "tek_sefer": false,
	}
	if multiplayer.multiplayer_peer and id == multiplayer.get_unique_id():
		o.add_child(_gorus_konisi(o))


func _oyuncu_modelini_yatay_merkezle(model: Node3D, iskelet: Skeleton3D) -> void:
	if model == null or iskelet == null:
		return
	var kalca_index: int = -1
	for ad in ["mixamorig:Hips", "Hips", "mixamorig_Hips"]:
		kalca_index = iskelet.find_bone(ad)
		if kalca_index >= 0:
			break
	if kalca_index < 0:
		return
	var merkez: Vector3 = iskelet.get_bone_global_rest(kalca_index).origin
	var dugum: Node3D = iskelet
	while dugum != null and dugum != model:
		merkez = dugum.transform * merkez
		dugum = dugum.get_parent() as Node3D
	if dugum != model:
		return
	model.position -= model.basis * Vector3(merkez.x, 0.0, merkez.z)


# Uyarlandı: YOK — glue: oyuncu düğümünü ve A2 uzak hedef kaydını temizler
func _oyuncu_sil(id: int) -> void:
	if oyuncular.has(id):
		oyuncular[id].queue_free()
		oyuncular.erase(id)
		anim.erase(id)
	oyuncu_hedefleri.erase(id)


# Uyarlandı: godot4-cel-shader/demo/shaders/cel-shader-base.gdshader (MIT) — oyuncu meshlerini cel malzeme uniformlarına bağlar
func _oyuncu_renkleri() -> Array:
	return RENKLER_ESKI if duz_gorsel else RENKLER


# Uyarlandı: godot4-cel-shader/demo/shaders/cel-shader-base.gdshader (MIT) — düz/cel malzeme seçimi
func _boya(n: Node, renk: Color) -> void:
	for c in n.get_children():
		if c is MeshInstance3D and (c.name.begins_with("Govde") or c.name.begins_with("OmuzTop") or c.name.begins_with("UstKol")):
			if duz_gorsel:
				var m := StandardMaterial3D.new()
				m.albedo_color = renk
				c.material_override = m
			else:
				var cel: ShaderMaterial = _cel_malzeme(renk)
				if cel != null and cel.shader != null:
					c.material_override = cel
					_cel_malzeme_logla(c as MeshInstance3D, "fallback", renk, null, -1, renk)
		_boya(c, renk)


func _gorus_konisi(oyuncu: Node3D) -> MeshInstance3D:
	var im := ArrayMesh.new()
	var mi := MeshInstance3D.new()
	mi.name = "GorusKonisi"
	mi.mesh = im
	mi.material_override = _duz_malzeme(Color(1, 1, 0.8, 0.1))
	mi.top_level = true
	mi.position.y = 0.03
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_gorus_meshini_yaz(im, oyuncu, mi)
	return mi


func _gorus_meshini_yaz(im: ArrayMesh, oyuncu: Node3D, gosterge: MeshInstance3D = null) -> void:
	var merkez: Vector2 = Vector2(oyuncu.position.x, oyuncu.position.z)
	var kenarda: bool = _arena_kenarina_mesafe(merkez) < GORUS_YARICAP_M
	if gosterge != null:
		gosterge.position = Vector3(0.0, 0.03, 0.0) if kenarda else Vector3(merkez.x, 0.03, merkez.y)
		if not kenarda and gosterge.has_meta("gorus_kenarda") and not bool(gosterge.get_meta("gorus_kenarda")):
			return
		gosterge.set_meta("gorus_kenarda", kenarda)
	im.clear_surfaces()
	var yuzey: SurfaceTool = SurfaceTool.new()
	yuzey.begin(Mesh.PRIMITIVE_TRIANGLES)
	var cokgen: PackedVector2Array = PackedVector2Array()
	for i in GORUS_DILIM_SAYISI:
		var aci: float = TAU * float(i) / float(GORUS_DILIM_SAYISI)
		var nokta: Vector2 = Vector2(cos(aci), sin(aci)) * GORUS_YARICAP_M
		cokgen.append(nokta + merkez if kenarda else nokta)
	if kenarda:
		cokgen = _gorus_cokgenini_arenaya_kirp(cokgen)
	for i in range(1, cokgen.size() - 1):
		yuzey.add_vertex(Vector3(cokgen[0].x, 0.0, cokgen[0].y))
		yuzey.add_vertex(Vector3(cokgen[i].x, 0.0, cokgen[i].y))
		yuzey.add_vertex(Vector3(cokgen[i + 1].x, 0.0, cokgen[i + 1].y))
	yuzey.commit(im)


func _gorus_dikdortgeni_yaz(im: ImmediateMesh, oyuncu: Node3D, min_x: float, max_x: float, min_z: float, max_z: float) -> void:
	var cokgen: PackedVector2Array = PackedVector2Array([
		Vector2(min_x, min_z), Vector2(max_x, min_z), Vector2(max_x, max_z), Vector2(min_x, max_z)
	])
	for i in 8:
		var aci: float = float(i) * PI / 4.0
		var normal: Vector2 = Vector2(cos(aci), sin(aci))
		var sinir: float = ARENA_APOTEM - 0.001  # float32 yuvarlamasi arena sinirini asmasin diye iceri alindi
		var kirpilmis: PackedVector2Array = PackedVector2Array()
		if cokgen.is_empty():
			break
		for j in cokgen.size():
			var a_yerel: Vector2 = cokgen[j]
			var b_yerel: Vector2 = cokgen[(j + 1) % cokgen.size()]
			var a_dunya3: Vector3 = oyuncu.global_transform * Vector3(a_yerel.x, 0.0, a_yerel.y)
			var b_dunya3: Vector3 = oyuncu.global_transform * Vector3(b_yerel.x, 0.0, b_yerel.y)
			var a_dunya: Vector2 = Vector2(a_dunya3.x, a_dunya3.z)
			var b_dunya: Vector2 = Vector2(b_dunya3.x, b_dunya3.z)
			var a_ic: bool = normal.dot(a_dunya) <= sinir
			var b_ic: bool = normal.dot(b_dunya) <= sinir
			if a_ic:
				kirpilmis.append(a_yerel)
			if a_ic != b_ic:
				var payda: float = normal.dot(b_dunya - a_dunya)
				var oran: float = (sinir - normal.dot(a_dunya)) / payda
				kirpilmis.append(a_yerel.lerp(b_yerel, oran))
		cokgen = kirpilmis
	for i in range(1, cokgen.size() - 1):
		im.surface_add_vertex(Vector3(cokgen[0].x, 0.0, cokgen[0].y))
		im.surface_add_vertex(Vector3(cokgen[i].x, 0.0, cokgen[i].y))
		im.surface_add_vertex(Vector3(cokgen[i + 1].x, 0.0, cokgen[i + 1].y))


func _arena_kenarina_mesafe(nokta: Vector2) -> float:
	var en_yakin: float = INF
	for i in 8:
		var aci: float = float(i) * PI / 4.0
		en_yakin = minf(en_yakin, ARENA_APOTEM - Vector2(cos(aci), sin(aci)).dot(nokta))
	return en_yakin


func _gorus_cokgenini_arenaya_kirp(cokgen: PackedVector2Array) -> PackedVector2Array:
	for i in 8:
		var aci: float = float(i) * PI / 4.0
		var normal: Vector2 = Vector2(cos(aci), sin(aci))
		var sinir: float = ARENA_APOTEM - 0.001  # float32 yuvarlamasi arena sinirini asmasin diye iceri alindi
		var kirpilmis: PackedVector2Array = PackedVector2Array()
		for j in cokgen.size():
			var a: Vector2 = cokgen[j]
			var b: Vector2 = cokgen[(j + 1) % cokgen.size()]
			var a_ic: bool = normal.dot(a) <= sinir
			var b_ic: bool = normal.dot(b) <= sinir
			if a_ic:
				kirpilmis.append(a)
			if a_ic != b_ic:
				var payda: float = normal.dot(b - a)
				var oran: float = (sinir - normal.dot(a)) / payda
				kirpilmis.append(a.lerp(b, oran))
		cokgen = kirpilmis
		if cokgen.is_empty():
			break
	return cokgen


# Uyarlandı: YOK — glue: istemci konumunu hız, atılma ve arena sınırıyla saf biçimde doğrular
func konum_dogrula(son_konum: Vector3, yeni_konum: Vector3, dt: float, atilma_hazir: bool) -> Dictionary:
	var sinirli_dt: float = clampf(dt, 0.0, 0.5)
	var temel_izin: float = KOSMA_HIZ * 1.3 * sinirli_dt + 0.5
	var atilma_izni: float = ATILMA_HIZ * ATILMA_SURE * 1.2 if atilma_hazir else 0.0
	var izin: float = temel_izin + atilma_izni
	var mesafe: float = son_konum.distance_to(yeni_konum)
	if not son_konum.is_finite() or not yeni_konum.is_finite():
		return {"kabul": false, "izin": izin, "mesafe": mesafe, "neden": "gecersiz", "atilma_kullanildi": false}
	if Vector2(yeni_konum.x, yeni_konum.z).length() > ARENA_APOTEM or absf(yeni_konum.y) > 0.5:
		return {"kabul": false, "izin": izin, "mesafe": mesafe, "neden": "sinir_disi", "atilma_kullanildi": false}
	var kabul: bool = mesafe <= izin + 0.0001
	return {"kabul": kabul, "izin": izin, "mesafe": mesafe, "neden": "" if kabul else "hiz", "atilma_kullanildi": kabul and mesafe > temel_izin}


# Uyarlandı: YOK — glue: peer başına son geçerli konum, gerçek saat, atılma beklemesi ve 10 saniyelik red penceresini tutar
func _konum_host_uygula(id: int, p: Vector3, yon: float, simdi_ms: int, host_id: int = 1) -> Dictionary:
	if id == host_id:
		return {"kabul": true, "neden": "host_yerel"}
	if not oyuncular.has(id):
		return {"kabul": false, "neden": "oyuncu_yok"}
	if not konum_durumlari.has(id):
		konum_durumlari[id] = {"son_konum": oyuncular[id].position, "son_zaman": simdi_ms, "son_atilma_zamani": simdi_ms - int(ATILMA_BEKLEME * 1000.0), "red_zamanlari": [], "suphe_loglandi": false, "son_hile_log_zamani": -1000}
	var durum: Dictionary = konum_durumlari[id]
	var dt: float = maxf(0.0, float(simdi_ms - int(durum.son_zaman)) / 1000.0)
	var atilma_hazir: bool = simdi_ms - int(durum.son_atilma_zamani) >= int(ATILMA_BEKLEME * 1000.0)
	var karar: Dictionary = konum_dogrula(durum.son_konum, p, dt, atilma_hazir)
	if not is_finite(yon):
		karar.kabul = false
		karar.neden = "gecersiz"
	if karar.kabul:
		oyuncular[id].position = p
		oyuncular[id].rotation.y = yon
		durum.son_konum = p
		durum.son_zaman = simdi_ms
		if karar.atilma_kullanildi:
			durum.son_atilma_zamani = simdi_ms
		return karar
	_konum_red_kaydet(id, durum, simdi_ms, karar)
	_konum_duzelt_gonder(id, durum.son_konum)
	return karar


# Uyarlandı: YOK — glue: reddedilen konumları kayan pencerede sayar ve peer başına logları hız sınırlar
func _konum_red_kaydet(id: int, durum: Dictionary, simdi_ms: int, karar: Dictionary) -> bool:
	var suphe_yazildi: bool = false
	var redler: Array = durum.red_zamanlari
	redler.append(simdi_ms)
	while not redler.is_empty() and simdi_ms - int(redler[0]) > 10000:
		redler.pop_front()
	if simdi_ms - int(durum.son_hile_log_zamani) >= 1000:
		var ek: String = " neden=%s" % karar.neden if karar.neden in ["gecersiz", "sinir_disi"] else ""
		print("HILE_KONUM peer=%d mesafe=%.2f izin=%.2f%s" % [id, float(karar.mesafe), float(karar.izin), ek])
		durum.son_hile_log_zamani = simdi_ms
	if redler.size() >= 5 and not bool(durum.suphe_loglandi):
		print("HILE_SUPHESI peer=%d" % id)
		durum.suphe_loglandi = true
		suphe_yazildi = true
	return suphe_yazildi


# Uyarlandı: YOK — glue: host düzeltmesini yalnız reddedilen peer'a yollar; test modunda yayını kaydeder
func _konum_duzelt_gonder(id: int, p: Vector3) -> void:
	if test_modu:
		yayin_kayitlari.append(["konum_duzelt", id, p])
	else:
		konum_duzelt.rpc_id(id, p)


# Uyarlandı: YOK — glue: authority düzeltmesini alan istemci yalnız kendi oyuncusunu son geçerli konuma alır
@rpc("authority", "reliable")
func konum_duzelt(p: Vector3) -> void:
	var id: int = multiplayer.get_unique_id()
	if oyuncular.has(id) and p.is_finite():
		oyuncular[id].position = p


# Uyarlandı: YOK — glue: konum RPC'sini yalnız host işler ve gönderen peer kimliğini hedef oyuncu olarak kullanır
@rpc("any_peer", "unreliable")
func konum(p: Vector3, yon: float) -> void:
	if not multiplayer.is_server():
		return
	var id: int = multiplayer.get_remote_sender_id()
	if id <= 1:
		return
	if not oyuncular.has(id):
		_oyuncu_ekle(id)
	var karar: Dictionary = _konum_host_uygula(id, p, yon, Time.get_ticks_msec())
	if not karar.kabul:
		return
	# Host yaw'ı en fazla YAW_YAYIN_ARALIK'ta bir kabul eder (20 Hz); saldırı yaw sınırı buna göre hesaplanır.
	if multiplayer.is_server() and is_finite(yon):
		var d: Dictionary = _durum(id)
		var s := _simdi()
		if s - float(d.get("son_yaw_zamani", -INF)) >= YAW_YAYIN_ARALIK:
			d.son_yaw = yon
			d.son_yaw_zamani = s


# ---------------- Eklemler: yürüme, kol IK, kılıç takibi ----------------

func _oyuncu_kilic_bagla(o: Node3D, iskelet: Skeleton3D) -> void:
	if iskelet == null or katana_sahne == null:
		return
	var kemik: int = iskelet.find_bone("mixamorig_RightHand")
	if kemik < 0:
		kemik = iskelet.find_bone("mixamorig:RightHand")
	if kemik < 0:
		return
	var bag: BoneAttachment3D = BoneAttachment3D.new()
	bag.name = "KilicBaglantisi"
	bag.bone_name = iskelet.get_bone_name(kemik)
	iskelet.add_child(bag)
	var k: Node3D = katana_sahne.instantiate()
	k.position = KILIC_YEREL_KONUM
	k.rotation_degrees = KILIC_YEREL_DONUS
	bag.add_child(k)


func _oyuncu_hips_quaternion_surekliligi(oynatici: AnimationPlayer) -> void:
	var onceki: Quaternion = Quaternion.IDENTITY
	var onceki_var: bool = false
	var hareket_referansi: Quaternion = Quaternion.IDENTITY
	var referans_var: bool = false
	if oynatici.has_animation("idle"):
		var idle: Animation = oynatici.get_animation("idle")
		for iz in idle.get_track_count():
			if idle.track_get_type(iz) == Animation.TYPE_ROTATION_3D and "Hips" in String(idle.track_get_path(iz)) and idle.track_get_key_count(iz) > 0:
				hareket_referansi = idle.track_get_key_value(iz, 0)
				referans_var = true
				break
	for ad in oynatici.get_animation_list():
		var klip: Animation = oynatici.get_animation(ad)
		for iz in klip.get_track_count():
			if klip.track_get_type(iz) != Animation.TYPE_ROTATION_3D or not "Hips" in String(klip.track_get_path(iz)):
				continue
			for anahtar in klip.track_get_key_count(iz):
				var q: Quaternion = klip.track_get_key_value(iz, anahtar)
				if referans_var and ad in [&"idle", &"yuru", &"kos", &"geri"]:
					q = hareket_referansi
					klip.track_set_key_value(iz, anahtar, q)
				if onceki_var and q.dot(onceki) < 0.0:
					q = Quaternion(-q.x, -q.y, -q.z, -q.w)
					klip.track_set_key_value(iz, anahtar, q)
				onceki = q
				onceki_var = true


func _oyuncu_animasyon_oynat(id: int, ad: String, dongu: bool, hiz: float = 1.0, yeniden_baslat: bool = false) -> void:
	if not anim.has(id):
		return
	var a: Dictionary = anim[id]
	var oynatici: AnimationPlayer = a.get("oynatici") as AnimationPlayer
	if oynatici == null or not oynatici.has_animation(ad):
		return
	if not yeniden_baslat and String(a.get("aktif", "")) == ad and (oynatici.is_playing() or not dongu):
		oynatici.speed_scale = hiz
		return
	var klip: Animation = oynatici.get_animation(ad)
	klip.loop_mode = Animation.LOOP_LINEAR if dongu else Animation.LOOP_NONE
	oynatici.play(ad, OYUNCU_ANIM_BLEND)
	oynatici.speed_scale = hiz
	if yeniden_baslat:
		oynatici.seek(0.0, true)
	a["aktif"] = ad
	a["tek_sefer"] = not dongu


func _oyuncu_animasyon_sec(id: int, hiz: float, hareket: Vector3) -> String:
	var d: Dictionary = _durum(id)
	if bool(d.get("olu", oyuncular_olu)):
		return "olum"
	if bool(d.get("comeliyor", false)):
		return "comel" if hiz > 0.05 else "comel_idle"
	if bool(d.get("blok_aktif", false)):
		return "blok"
	var son_saldiri_ham: Variant = d.get("son_saldiri_zamani", null)
	var son_saldiri: float = float(son_saldiri_ham) if son_saldiri_ham != null else -INF
	if _simdi() - son_saldiri <= OYUNCU_SALDIRI_GOSTERIM_SN:
		return "saldir1"
	var yerel_girdi_var: bool = id == _yerel_id() and _yon_girdisi().length_squared() > 0.000001
	if yerel_girdi_var or hiz > 0.05:
		return "kos" if bool(d.get("kosuyor", false)) else "yuru"
	return "yarali_idle" if takim_can <= 3 else "idle"


func _animasyon(id: int, dt: float) -> void:
	var o: Node3D = oyuncular[id]
	var a: Dictionary = anim[id]
	var hiz: float = (o.position - a.onceki).length() / max(dt, 0.0001)
	var hareket: Vector3 = o.position - a.onceki
	if ses != null and not bool(_durum(id).get("olu", false)):
		ses.oyuncu_adimi(id, hareket.length() > 0.001, bool(_durum(id).get("kosuyor", false)), o.position, dt)
	a.onceki = o.position
	var oynatici: AnimationPlayer = a.get("oynatici") as AnimationPlayer
	if oynatici != null:
		var secilen: String = _oyuncu_animasyon_sec(id, hiz, hareket)
		var saldiri_zamani: float = _zaman_al(_durum(id), "son_saldiri_zamani")
		var yeniden_baslat: bool = secilen in ["saldir1", "saldir2"] and saldiri_zamani > _zaman_al(a, "son_saldiri_animasyon_zamani")
		var animasyon_hizi: float = OYUNCU_SALDIRI_HIZI if secilen == "saldir1" else (clampf(hiz / YURUME_HIZ, 0.75, 1.5) if secilen in ["yuru", "geri", "kos"] else 1.0)
		_oyuncu_animasyon_oynat(id, secilen, secilen not in ["saldir1", "saldir2", "olum", "comel"], animasyon_hizi, yeniden_baslat)
		if yeniden_baslat:
			a["son_saldiri_animasyon_zamani"] = saldiri_zamani
		if dt > 0.0:
			oynatici.advance(dt)
		return
	var omuz_r: Node3D = o.find_child("Omuz_R", true, false) as Node3D
	var dirsek_r: Node3D = o.find_child("Dirsek_R", true, false) as Node3D
	var omuz_l: Node3D = o.find_child("Omuz_L", true, false) as Node3D
	var kalca_r: Node3D = o.find_child("Kalca_R", true, false) as Node3D
	var kalca_l: Node3D = o.find_child("Kalca_L", true, false) as Node3D
	if omuz_r == null or dirsek_r == null or omuz_l == null or kalca_r == null or kalca_l == null:
		return
	a.faz += dt * min(hiz, KOSMA_HIZ) * 2.2
	var salin: float = sin(a.faz) * clampf(hiz / KOSMA_HIZ, 0, 1)
	kalca_r.rotation.x = salin * 0.8
	kalca_l.rotation.x = -salin * 0.8
	omuz_l.rotation.x = -salin * 0.6
	var hedef: Vector3
	if a.kesim_t >= 0:
		a.kesim_t += dt
		var oran: float = a.kesim_t / a.kesim_sure
		if oran >= 1.0:
			a.kesim_t = -1.0
		hedef = _cizgide_nokta(a.kesim, min(oran, 1.0))
	else:
		hedef = o.to_global(Vector3(0.7, KESIM_YUKSEKLIK - 0.2, -1.5))   # nöbet duruşu: kılıç önde
	_kol_ik(o, {"omuz_r": omuz_r, "dirsek_r": dirsek_r}, hedef)


func _oyuncu_yonunu_guncelle(id: int, hareket: Vector3, dt: float) -> void:
	if dt <= 0.0 or not oyuncular.has(id):
		return
	var d: Dictionary = _durum(id)
	var son_saldiri_ham: Variant = d.get("son_saldiri_zamani", null)
	var saldiriyor: bool = son_saldiri_ham != null and _simdi() - float(son_saldiri_ham) <= OYUNCU_SALDIRI_GOSTERIM_SN
	var yon: Vector3 = hareket
	yon.y = 0.0
	if yon.length_squared() <= 0.000001:
		return
	var hedef_yaw: float = atan2(-yon.x, -yon.z)
	var oyuncu: Node3D = oyuncular[id]
	var donus_hizi: float = OYUNCU_DONUS_HIZI * (OYUNCU_SALDIRI_DONUS_CARPANI if saldiriyor else 1.0)
	# En kısa yoldan dönüş: açı farkı sarmalanır; hız sınırı aynı kalır (±π geçişinde uzun yoldan dönme olmaz).
	var adim: float = clampf(angle_difference(oyuncu.rotation.y, hedef_yaw), -donus_hizi * dt, donus_hizi * dt)
	oyuncu.rotation.y += adim


## İki kemikli kol: omuz -> dirsek -> (ön kol + kılıç ucu). Kılıç ucu hedefe gider.
func _kol_ik(o: Node3D, a: Dictionary, hedef: Vector3) -> void:
	var omuz: Node3D = a.omuz_r
	var dirsek: Node3D = a.dirsek_r
	var s := omuz.global_position
	# Omuz sınırı: hedef gövdenin önüne göre en fazla OMUZ_SINIR kadar yana dönebilir.
	var yerel := o.to_local(hedef) - omuz.position
	var aci := atan2(yerel.x, -yerel.z)
	if absf(aci) > OMUZ_SINIR:
		var yatay := Vector2(yerel.x, yerel.z).length()
		var sinirli := signf(aci) * OMUZ_SINIR
		yerel = Vector3(sin(sinirli) * yatay, yerel.y, -cos(sinirli) * yatay)
		hedef = o.to_global(yerel + omuz.position)
	var v := hedef - s
	var d := v.length()
	if d < 0.01:
		return
	var yon := v / d
	# Dirsek sınırı: kol en fazla DIRSEK_SINIR kadar bükülür, bu yüzden çok yakın hedefe uzanmaz.
	var d_min := sqrt(UST_KOL * UST_KOL + ALT_KOL * ALT_KOL - 2 * UST_KOL * ALT_KOL * cos(PI - DIRSEK_SINIR))
	d = clampf(d, d_min, UST_KOL + ALT_KOL - 0.001)
	var a1 := acos(clampf((UST_KOL * UST_KOL + d * d - ALT_KOL * ALT_KOL) / (2 * UST_KOL * d), -1, 1))
	var eksen := yon.cross(Vector3.UP)
	eksen = Vector3.RIGHT if eksen.length() < 0.01 else eksen.normalized()
	var ust := yon.rotated(eksen, a1)
	omuz.global_basis = _taban(eksen, ust)
	var e := s + ust * UST_KOL
	var alt := (s + yon * d - e).normalized()
	dirsek.global_basis = _taban(eksen, alt)


## Yerel -Y ekseni `yon`a bakan, X ekseni `x` olan dönüş.
func _taban(x: Vector3, yon: Vector3) -> Basis:
	var y := -yon
	return Basis(x, y, x.cross(y))

func _cizgide_nokta(n: PackedVector3Array, oran: float) -> Vector3:
	if n.size() == 1:
		return n[0]
	var toplam := 0.0
	for i in n.size() - 1:
		toplam += n[i].distance_to(n[i + 1])
	var kalan := toplam * oran
	for i in n.size() - 1:
		var l := n[i].distance_to(n[i + 1])
		if kalan <= l and l > 0:
			return n[i].lerp(n[i + 1], kalan / l)
		kalan -= l
	return n[n.size() - 1]


func _ileri(o: Node3D) -> Vector3:
	var f := -o.global_basis.z
	f.y = 0
	return f.normalized()

func _yon_girdisi() -> Vector3:
	var eksen: Vector2 = Input.get_vector("sol", "sag", "ileri", "geri")
	var yerel: Vector3 = Vector3(eksen.x, 0.0, eksen.y)
	return _kamera_yonune_cevir(yerel)


func _kamera_ileri() -> Vector3:
	return Vector3.FORWARD.rotated(Vector3.UP, kamera_orbit_yaw)


func _kamera_yonune_cevir(yerel: Vector3) -> Vector3:
	return yerel.rotated(Vector3.UP, kamera_orbit_yaw)


# Uyarlandı: saltmire-juice/addons/saltmire_juice/juice.gd (MIT) — kare sürelerini azaltıp süresi dolan efekt durumunu temizleme kalıbı
# Uyarlandı: YOK — glue: her karede HUD ipucu, hit-stop/efekt sürelerini, dövüş adımını (stamina, çift tık bekleme), yerel hareket/kamera ve host düşman adımını çalıştırır
func _process(dt: float) -> void:
	_dusunce_gosterimleri_guncelle()
	for did in dusman_can_gorunum.keys():
		_yaratik_can_gorunum_guncelle(did, dt)
	for did in dusman_anim_durumu.keys():
		_yaratik_animasyon_guncelle(int(did), dt)
	_ipucu_guncelle()
	fx_yas += dt
	_imlec_guncelle()
	hit_stop_kalan = maxf(0.0, hit_stop_kalan - dt)
	dusuk_can_kalan = maxf(0.0, dusuk_can_kalan - dt)
	_fx_temizle()
	for id in oyuncular:
		var yerel: bool = multiplayer.multiplayer_peer != null and id == multiplayer.get_unique_id()
		_animasyon(id, 0.0 if yerel and hit_stop_kalan > 0.0 else dt)
	_dovus_adim(dt)
	_geri_al_adim(dt)
	if not multiplayer.is_server():
		_oyuncu_hedeflerini_uygula(dt)
	_kosu_gonder(Input.is_action_pressed("kos") and _yon_girdisi() != Vector3.ZERO)
	if not _bagli():
		return
	var id := multiplayer.get_unique_id()
	if oyuncular.has(id):
		kamera_hedef_yok_loglandi = false
		var ben: Node3D = oyuncular[id]
		if demo_kose and multiplayer.is_server():
			_demo_kose_adim(ben, dt)
		atilma_bekleme -= dt
		if atilma_kalan > 0:
			atilma_kalan -= dt
			ben.position += atilma_yon * ATILMA_HIZ * dt
		else:
			var g: Vector3 = _yon_girdisi()
			if demo_sayac >= 0.0 and g == Vector3.ZERO:
				demo_hareket_zamani += dt
				g = Vector3.FORWARD.rotated(Vector3.UP, demo_hareket_zamani * 0.8)
			if g != Vector3.ZERO:
				var hiz: float = KOSMA_HIZ if Input.is_action_pressed("kos") else YURUME_HIZ
				ben.position += g.normalized() * hiz * dt
				_oyuncu_yonunu_guncelle(id, g, dt)
		ben.position = ben.position.limit_length(11.0)
		_hile_isinla_adim(ben, dt)
		konum.rpc(ben.position, ben.rotation.y)
		_sarsinti_temizle()
		if ozellikler.camera_fx:
			_kamera_guncelle(ben, dt)
		else:
			var bakis: Vector3 = ben.position + Vector3.UP * 0.8
			var ileri: Vector3 = _kamera_ileri()
			kamera.position = bakis - ileri * KAMERA_UZAKLIK.z + Vector3.UP * KAMERA_UZAKLIK.y
			kamera.look_at(bakis)
		_sarsinti_uygula(dt)
		if demo_sayac >= 0:
			demo_sayac -= dt
			if demo_sayac <= 0:
				demo_sayac = 1.2
				_dovus_istek(demo_tip(demo_adim))
				demo_adim += 1
		_gorus_uygula(ben)
	elif not kamera_hedef_yok_loglandi:
		kamera_hedef_yok_loglandi = true
		print("CAMERA_TARGET_UNAVAILABLE action=keep_last_valid")
	if multiplayer.is_server():
		_sunucu_adim(dt)
	if bilgi != null:
		bilgi.text = hud_bilgi_satiri()
	if takim_can <= 3 and dusuk_can_kalan <= 0.0 and ozellikler.hud_fx:
		dusuk_can_kalan = 0.8


# Uyarlandı: saltmire-juice/addons/saltmire_juice/juice.gd (MIT)
func _hit_stop_baslat(sure: float) -> void:
	hit_stop_kalan = maxf(hit_stop_kalan, sure)


# Uyarlandı: saltmire-juice/addons/saltmire_juice/juice.gd (MIT)
func _sarsinti_ekle(genlik: float, sure: float) -> void:
	var eklenen := clampf(genlik / 0.35, 0.0, 1.0)
	sarsinti_trauma = clampf(sarsinti_trauma + eklenen, 0.0, 1.0)
	sarsinti_azalma = sarsinti_trauma / maxf(sure, 0.001)


# Uyarlandı: godot-whumpkit-lite/addons/whumpkit_lite/whumpkit_shake_3d.gd (MIT)
func _sarsinti_uygula(dt: float) -> void:
	if not ozellikler.camera_fx or kamera == null or sarsinti_trauma <= 0.0:
		return
	sarsinti_zaman += dt * 18.0
	var miktar := sarsinti_trauma * sarsinti_trauma
	sarsinti_ofset = kamera.basis * Vector3(
		sarsinti_noise.get_noise_2d(sarsinti_zaman, 0.0) * 0.18,
		sarsinti_noise.get_noise_2d(sarsinti_zaman, 1000.0) * 0.12,
		0.0) * miktar
	sarsinti_rotasyon = Vector3(
		sarsinti_noise.get_noise_2d(sarsinti_zaman, 2000.0),
		sarsinti_noise.get_noise_2d(sarsinti_zaman, 3000.0),
		sarsinti_noise.get_noise_2d(sarsinti_zaman, 4000.0) * 2.0) * deg_to_rad(2.0) * miktar
	kamera.position += sarsinti_ofset
	kamera.rotation += sarsinti_rotasyon
	sarsinti_trauma = maxf(0.0, sarsinti_trauma - sarsinti_azalma * dt)


# Uyarlandı: godot-whumpkit-lite/addons/whumpkit_lite/whumpkit_shake_3d.gd (MIT)
func _sarsinti_temizle() -> void:
	if kamera != null:
		kamera.position -= sarsinti_ofset
		kamera.rotation -= sarsinti_rotasyon
	sarsinti_ofset = Vector3.ZERO
	sarsinti_rotasyon = Vector3.ZERO


# Uyarlandı: YOK — glue: kamera karakterin arkasında; odak karakterin önünde, konum karakter yaw'ıyla döner (phantom-camera third-person takip kalıbı)
func _kamera_guncelle(ben: Node3D, dt: float) -> void:
	var hedef: Dictionary = kamera_mantigi.kamera_hedefi(Vector2(ben.position.x, ben.position.z), kamera_modu, ARENA_APOTEM)
	if hedef.log != son_kamera_logu:
		son_kamera_logu = hedef.log
		if hedef.log != "":
			kamera_log_sayac += 1
			print(hedef.log)
	if hedef.mod != kamera_modu:
		kamera_gecis_baslangici = {"yukseklik": kamera.position.y - ben.position.y, "pitch": -kamera.rotation_degrees.x, "fov": kamera.fov}
		kamera_hedef = {"yukseklik": hedef.yukseklik, "pitch": hedef.pitch, "fov": hedef.fov}
		kamera_gecis_sure = 0.0
		kamera_gecis_toplam = 0.6 if hedef.mod == "CENTER" else 0.4
		kamera_modu = hedef.mod
	else:
		kamera_hedef = {"yukseklik": hedef.yukseklik, "pitch": hedef.pitch, "fov": hedef.fov}
	kamera_gecis_sure += dt
	var ornek: Dictionary = kamera_mantigi.gecis_ornekle(kamera_gecis_baslangici, kamera_hedef, kamera_gecis_sure, kamera_gecis_toplam)
	var yatay: float = kamera_mantigi.kamera_yatay_uzaklik(ornek.yukseklik, ornek.pitch, bool(hedef.get("kose", false)))
	var ileri: Vector3 = _kamera_ileri()
	var odak_ileri: float = 0.0 if bool(hedef.get("kose", false)) else kamera_mantigi.FOKUS_ILERI
	var bakis: Vector3 = kamera_mantigi.kadraj_odagi(ben.position) + ileri * odak_ileri
	var hedef_kamera_konumu: Vector3 = kamera_mantigi.kamera_konumu(bakis, ileri, yatay, ornek.yukseklik)
	var takip_orani: float = 1.0 - exp(-KAMERA_YUMUSAKLIK * maxf(dt, 0.0))
	kamera.position = kamera.position.lerp(hedef_kamera_konumu, takip_orani)
	kamera.fov = ornek.fov
	kamera.look_at(bakis)
	_direk_saydamligi(ben.position, dt)


# Uyarlandı: YOK — glue: kamera ile oyuncu arasındaki direklerin cel alfa uniformunu yumuşakça değiştirir
func _direk_saydamligi(oyuncu_konumu: Vector3, dt: float) -> void:
	var a := Vector2(kamera.position.x, kamera.position.z)
	var b := Vector2(oyuncu_konumu.x, oyuncu_konumu.z)
	for dugum in find_children("Direk*", "MeshInstance3D", true, false):
		var direk: MeshInstance3D = dugum
		var direk_konumu: Vector3 = direk.global_position if direk.is_inside_tree() else direk.position
		var p := Vector2(direk_konumu.x, direk_konumu.z)
		var yakin: Vector2 = Geometry2D.get_closest_point_to_segment(p, a, b)
		var hedef_alfa: float = 0.25 if p.distance_to(yakin) < 0.7 else 1.0
		if direk.material_override is ShaderMaterial:
			var cel := direk.material_override as ShaderMaterial
			var mevcut_alfa: float = float(cel.get_shader_parameter("alpha"))
			cel.set_shader_parameter("alpha", move_toward(mevcut_alfa, hedef_alfa, dt / 0.2))
			continue
		var yuzey_cel_guncellendi: bool = false
		if direk.mesh != null:
			var override_yuzey_sayisi: int = direk.get_surface_override_material_count()
			for yuzey in mini(direk.mesh.get_surface_count(), override_yuzey_sayisi):
				var yuzey_cel: ShaderMaterial = direk.get_surface_override_material(yuzey) as ShaderMaterial
				if yuzey_cel != null and yuzey_cel.shader != null:
					var mevcut_yuzey_alfa: float = float(yuzey_cel.get_shader_parameter("alpha"))
					yuzey_cel.set_shader_parameter("alpha", move_toward(mevcut_yuzey_alfa, hedef_alfa, dt / 0.2))
					yuzey_cel_guncellendi = true
		if yuzey_cel_guncellendi:
			continue
		var malzeme: StandardMaterial3D
		if direk.material_override is StandardMaterial3D:
			malzeme = direk.material_override as StandardMaterial3D
		else:
			malzeme = StandardMaterial3D.new()
			malzeme.albedo_color = Color(0.45, 0.45, 0.5, 1.0)
			malzeme.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			direk.material_override = malzeme
		var renk: Color = malzeme.albedo_color
		renk.a = move_toward(renk.a, hedef_alfa, dt / 0.2)
		malzeme.albedo_color = renk


func _demo_kose_adim(ben: Node3D, dt: float) -> void:
	demo_kose_sure += dt
	var yeni_faz: int = mini(int(demo_kose_sure / 2.0), 3)
	if yeni_faz != demo_kose_faz:
		demo_kose_faz = yeni_faz
		print("DEMO_KOSE phase=%s" % ["center", "edge", "corner", "return"][yeni_faz])
	var hedefler := [Vector3.ZERO, Vector3(7, 0, 0), Vector3(7.7, 0, 7.7), Vector3.ZERO]
	ben.position = ben.position.move_toward(hedefler[yeni_faz], 4.0 * dt)


## Yalnız kendi görüş konindeki (veya çok yakındaki) düşmanları gösterir.
func _gorus_uygula(ben: Node3D) -> void:
	var koni := ben.get_node_or_null("GorusKonisi") as MeshInstance3D
	if koni != null and koni.mesh is ArrayMesh:
		_gorus_meshini_yaz(koni.mesh as ArrayMesh, ben, koni)
	for n in dusmanlar.values():
		n.visible = gorus_bolgesinde(ben.position, ben.rotation.y, n.position)

# ---------------- Sunucu mantığı ----------------

# Uyarlandı: YOK — glue: sunucu adımı; düşman darbesi Dovus.blok_darbesi ile çözülür (blok/hasar)
func _sunucu_adim(dt: float) -> void:
	if not multiplayer.is_server():
		return
	gecen_sure += dt
	if oyuncular_olu:
		yeniden_dogma_kalan = maxf(0.0, yeniden_dogma_kalan - dt)
		if yeniden_dogma_kalan <= 0.0:
			takim_can = 10
			_oyuncu_olum_durumu_ayarla(false)
			skor = 0
			gecen_sure = 0
			sunucu_dusman.clear()
			yaratik_ajanlari.clear()
			dalga_no = 0
			dalga_durum = "ARA"
			dalga_ara = 0.0
			dalga_kalan = 0
	dogma_sayac -= dt
	_dalga_adim(dt)
	_kusatma_slot_onbellegini_yenile()
	for did in sunucu_dusman.keys():
		var d: Dictionary = sunucu_dusman[did]
		if not d.has("hirilti_kalan"):
			d["hirilti_kalan"] = ses_rastgele.randf_range(5.0, 12.0)
		var hirilti_kalan: float = float(d["hirilti_kalan"]) - dt
		d["hirilti_kalan"] = hirilti_kalan
		if hirilti_kalan <= 0.0:
			d["hirilti_kalan"] = ses_rastgele.randf_range(5.0, 12.0)
			_ses_yayinla("yaratik_hirilti", d.pos)
		var hedef := _en_yakin_oyuncu(d.pos)
		if hedef == null:
			continue
		if d.has("saldiri_animasyon_gecen"):
			_yaratik_saldiri_adim(did, hedef, dt)
			continue
		if creature_planner_enabled:
			yaratik_zihni_adim(did, dt)
		else:
			# Uyarlandı: YOK — glue: CREATURE_PLANNER_ENABLED=false yolu; Faz 1 "en yakın oyuncuya yürü" davranışı aynen korunur
			var hiz := 3.2 if d.tip == 1 else 1.8
			d.pos += (hedef.position - d.pos).normalized() * hiz * dt
		_yaratik_saldiri_adim(did, hedef, dt)
	for ajan_id in yaratik_ajanlari.keys():
		if not sunucu_dusman.has(ajan_id):
			yaratik_ajanlari.erase(ajan_id)
			utility_log_zamani.erase(ajan_id)
			hedef_yok_log_zamani.erase(ajan_id)
	var ids := PackedInt32Array()
	var konumlar := PackedVector3Array()
	var tipler := PackedByteArray()
	for did in sunucu_dusman:
		ids.append(did)
		konumlar.append(sunucu_dusman[did].pos)
		tipler.append(sunucu_dusman[did].tip)
	for k in dusunce_durumu.keys():
		if not sunucu_dusman.has(k):
			dusunce_durumu.erase(k)
	var oyuncu_paketi: Dictionary = _oyuncu_durum_paketi()
	var canlar := PackedFloat32Array()
	var animasyonlar := PackedByteArray()
	for did in sunucu_dusman:
		canlar.append(clampf(float(sunucu_dusman[did].get("can", DUSMAN_CAN)) / float(DUSMAN_CAN), 0.0, 1.0))
		animasyonlar.append(1 if sunucu_dusman[did].has("saldiri_animasyon_gecen") else 0)
	durum.rpc(ids, konumlar, tipler, takim_can, skor, dalga_no, dusunce_durumu, komutan_strateji, oyuncu_paketi.ids, oyuncu_paketi.konumlar, oyuncu_paketi.yonler, canlar, animasyonlar)


# Uyarlandı: YOK — glue: host yaratık saldırısını animasyon süresi ve tek vuruş anıyla yürütür
func _yaratik_saldiri_adim(did: int, hedef: Node3D, dt: float) -> void:
	if oyuncular_olu or not sunucu_dusman.has(did):
		return
	var d: Dictionary = sunucu_dusman[did]
	if d.has("saldiri_bekleme_kalan"):
		var bekleme_kalan: float = float(d["saldiri_bekleme_kalan"]) - dt
		if bekleme_kalan > 0.0:
			d["saldiri_bekleme_kalan"] = bekleme_kalan
			return
		d.erase("saldiri_bekleme_kalan")
	if d.has("saldiri_animasyon_gecen"):
		var hedef_id: int = int(d.get("saldiri_hedef_id", -1))
		var onceki_gecen: float = float(d["saldiri_animasyon_gecen"])
		var yeni_gecen: float = onceki_gecen + dt
		d["saldiri_animasyon_gecen"] = yeni_gecen
		if not bool(d.get("saldiri_vurus_isledi", false)) and onceki_gecen < YARATIK_VURUS_ANI_SN and yeni_gecen >= YARATIK_VURUS_ANI_SN:
			d["saldiri_vurus_isledi"] = true
			if oyuncular.has(hedef_id):
				var oyuncu_konumu: Vector3 = (oyuncular[hedef_id] as Node3D).position
				var yatay_fark: Vector2 = Vector2(d.pos.x - oyuncu_konumu.x, d.pos.z - oyuncu_konumu.z)
				if yatay_fark.length() <= YARATIK_VURUS_MENZIL_M:
					_darbe_uygula(hedef_id, d.pos)
		if yeni_gecen >= float(d.get("saldiri_animasyon_suresi", 0.0)):
			_saldiri_durumunu_temizle(d)
			d["saldiri_bekleme_kalan"] = YARATIK_SALDIRI_BEKLEME_SN
		return
	if d.pos.distance_to(hedef.position) > YARATIK_SALDIRI_MENZILI:
		return
	var hedef_id: int = int(oyuncular.find_key(hedef))
	if not yaratik_ajanlari.has(did):
		yaratik_ajanlari[did] = YARATIK_AJAN.new()
	var sonuc: Dictionary = yaratik_ajanlari[did].saldiri_planini_kuyrukla(_simdi(), false, {"action": "saldir", "target_id": hedef_id})
	if str(sonuc.get("status", "")) == "rejected":
		return
	d["saldiri_animasyon_gecen"] = 0.0
	d["saldiri_animasyon_suresi"] = _yaratik_saldiri_suresini_oku()
	d["saldiri_vurus_isledi"] = false
	d["saldiri_hedef_id"] = hedef_id


func _saldiri_durumunu_temizle(d: Dictionary) -> void:
	d.erase("saldiri_animasyon_gecen")
	d.erase("saldiri_animasyon_suresi")
	d.erase("saldiri_vurus_isledi")
	d.erase("saldiri_hedef_id")


func _yaratik_saldiri_suresini_oku() -> float:
	if yaratik_saldiri_animasyon_suresi > 0.0:
		return yaratik_saldiri_animasyon_suresi
	var kaynak: Resource = load(YARATIK_MODEL_YOLU)
	if kaynak is PackedScene:
		var ornek: Node = (kaynak as PackedScene).instantiate()
		var oynatici: AnimationPlayer = ornek.find_child("AnimationPlayer", true, false) as AnimationPlayer
		if oynatici != null and oynatici.has_animation("saldir"):
			yaratik_saldiri_animasyon_suresi = oynatici.get_animation("saldir").length
		ornek.free()
	return maxf(yaratik_saldiri_animasyon_suresi, YARATIK_VURUS_ANI_SN)


# Uyarlandı: YOK — glue: host'un kabul edilmiş oyuncu düğümlerini durum yayını için paralel dizilere döker
func _oyuncu_durum_paketi() -> Dictionary:
	var ids: PackedInt32Array = PackedInt32Array()
	var konumlar: PackedVector3Array = PackedVector3Array()
	var yonler: PackedFloat32Array = PackedFloat32Array()
	for id in oyuncular:
		var oyuncu: Node3D = oyuncular[id]
		ids.append(int(id))
		konumlar.append(oyuncu.position)
		yonler.append(oyuncu.rotation.y)
	return {"ids": ids, "konumlar": konumlar, "yonler": yonler}


# Uyarlandı: YOK — glue: dalga durum makinesi (ARA → SPAWN → AKTIF → ARA); dalga N'de 4+2N yaratık, hepsi ölünce 5 sn ara
func _dalga_adim(dt: float) -> void:
	if komutan != null:
		_komutan_adim()
	if dalga_durum == "ARA":
		dalga_ara -= dt
		if dalga_ara <= 0.0:
			dalga_no += 1
			dalga_kalan = DALGA_TABAN + DALGA_ARTIS * dalga_no
			dalga_durum = "SPAWN"
			dalga_baslangic_zamani = _simdi()
			_dalga_basladi()
			dalga_toplam = dalga_kalan
		return
	_dalga_hizli_bitir_gerekirse()
	if dalga_durum == "SPAWN":
		if dogma_sayac <= 0:
			dogma_sayac = max(0.35, 1.6 - gecen_sure * 0.01) / max(1, oyuncular.size() * 0.7)
			var a := randf() * TAU
			var spawn_konumu := _spawn_konumu_algilanabilir_yap(Vector3(cos(a), 0, sin(a)) * 11.5)
			sunucu_dusman[sonraki_id] = {"pos": spawn_konumu, "tip": int(randf() < 0.3), "can": DUSMAN_CAN}
			sonraki_id += 1
			dalga_kalan -= 1
			if dalga_kalan <= 0:
				dalga_durum = "AKTIF"
		return
	if sunucu_dusman.is_empty():
		dalga_durum = "ARA"
		dalga_ara = _dalga_ara_suresi()


# Uyarlandı: YOK — glue: komut satırı bayrağını yalnız demo ile birlikte etkinleştirir
func _dalga_hizli_ayarla(arg: PackedStringArray) -> void:
	dalga_hizli = "--demo" in arg and "--dalga-hizli" in arg
	if dalga_hizli:
		print("DALGA_HIZLI aktif=true")


# Uyarlandı: YOK — glue: ışınlanma kanıt bayrağını yalnız demo istemcisinde etkinleştirir
func _hile_isinla_ayarla(arg: Array) -> void:
	hile_isinla = "--demo" in arg and "--hile-isinla" in arg and "--join" in arg and not "--host" in arg


# Uyarlandı: YOK — glue: demo istemcisinin onuncu saniyede tek seferlik 30 m hatalı konum göndermesini sağlar
func _hile_isinla_adim(ben: Node3D, dt: float) -> void:
	if not hile_isinla or hile_isinla_yapildi or multiplayer.is_server():
		return
	hile_isinla_sayac -= dt
	if hile_isinla_sayac <= 0.0:
		hile_isinla_yapildi = true
		konum.rpc(ben.position + Vector3(30.0, 0.0, 0.0), ben.rotation.y)


# Uyarlandı: YOK — glue: hızlı demo için gerçek saat dolunca normal boş-dalga yolunu hazırlar
func _dalga_hizli_bitir_gerekirse() -> void:
	if not dalga_hizli or dalga_durum == "ARA":
		return
	if _simdi() - dalga_baslangic_zamani < DALGA_HIZLI_AZAMI_SN:
		return
	print("DALGA_HIZLI_BITIR wave=%d" % dalga_no)
	sunucu_dusman.clear()
	dalga_kalan = 0
	dalga_durum = "AKTIF"


# Uyarlandı: YOK — glue: hızlı demoda dalgalar arası beklemeyi iki saniyeye indirir
func _dalga_ara_suresi() -> float:
	return DALGA_HIZLI_ARA_SN if dalga_hizli else DALGA_ARA_SN


# Uyarlandı: YOK — glue: dalga numarasını tüm istemcilere yayınlar (HUD senkronu); test modunda kayda yazar
func _dalga_yayinla(no: int) -> void:
	if test_modu:
		yayin_kayitlari.append(["dalga", no])
		return
	dalga_bildir.rpc(no)


@rpc("authority", "reliable", "call_local")
# Uyarlandı: YOK — glue: dalga numarasını istemciye uygular (HUD)
func dalga_bildir(no: int) -> void:
	dalga_bildir_al(no)


# Uyarlandı: YOK — glue: istemcide dalga numarasını yerel HUD'a yazar
func dalga_bildir_al(no: int) -> void:
	dalga_no = no
	if bilgi != null:
		bilgi.text = hud_bilgi_satiri()


# Uyarlandı: YOK — glue: dalga başında EVREN komutanını arka planda çağırır; cevap beklenmez (oyun bloke olmaz)
func _dalga_basladi() -> void:
	_komutan_uygula()
	print("DALGA_BASLADI wave=%d yaratik=%d" % [dalga_no, DALGA_TABAN + DALGA_ARTIS * dalga_no])
	_dalga_yayinla(dalga_no)
	if komutan == null:
		komutan = EVREN_KOMUTAN.new()
		if not test_modu:
			komutan.ebeveyn_ayarla(self)
	var ozet := {"summary": _komutan_dalga_ozeti(), "wave": dalga_no}
	var sonuc: Dictionary = komutan.dalga_cagir(dalga_no, true, ozet)
	dalga_olen = 0
	evren_durumu = String(sonuc.get("code", ""))
	if bool(sonuc.get("ok", false)):
		komutan_bekliyor = true
		komutan_dalga = dalga_no


# Uyarlandı: YOK — glue: host dövüş durumunu LLM komutanının kısa, altı alanlı dalga özetine çevirir
func _komutan_dalga_ozeti() -> String:
	var sayi := oyuncular.size()
	var bloklu := 0
	var stamina_toplam := 0.0
	for id in oyuncular:
		var durum: Dictionary = _durum(id)
		bloklu += 1 if bool(durum.get("blok_aktif", false)) else 0
		stamina_toplam += float(durum.get("stamina", 100.0))
	var blok_orani := float(bloklu) / float(sayi) if sayi > 0 else 0.0
	var ortalama_stamina := stamina_toplam / float(sayi) if sayi > 0 else 0.0
	var mesafe := 0.0
	var cift_sayisi := 0
	var kimlikler: Array = oyuncular.keys()
	for i in range(kimlikler.size()):
		for j in range(i + 1, kimlikler.size()):
			mesafe += (oyuncular[kimlikler[i]] as Node3D).position.distance_to((oyuncular[kimlikler[j]] as Node3D).position)
			cift_sayisi += 1
	if cift_sayisi > 0:
		mesafe /= float(cift_sayisi)
	return "oyuncu_sayisi=%d, blok_orani=%.2f, ortalama_stamina=%.1f, oyuncular_arasi_mesafe=%.1f, olen_toplam=%d/%d, saldiri_ritmi=%s" % [sayi, blok_orani, ortalama_stamina, mesafe, dalga_olen, dalga_toplam, _saldiri_ritmi_ozeti()]


# Uyarlandı: YOK — glue: son saldırı aralıklarının sapmasından kısa düzenli/düzensiz ritim etiketi üretir
func _saldiri_ritmi_ozeti() -> String:
	if saldiri_zamanlari.size() < 3:
		return "yetersiz"
	var araliklar: Array[float] = []
	for i in range(1, saldiri_zamanlari.size()):
		araliklar.append(saldiri_zamanlari[i] - saldiri_zamanlari[i - 1])
	var ortalama := 0.0
	for aralik in araliklar:
		ortalama += aralik
	ortalama /= float(araliklar.size())
	var en_buyuk_sapma := 0.0
	for aralik in araliklar:
		en_buyuk_sapma = max(en_buyuk_sapma, abs(aralik - ortalama))
	return ("duzenli %.1f sn" % ortalama) if en_buyuk_sapma <= 0.15 else "duzensiz"


# Uyarlandı: YOK — glue: komutan zaman aşımı denetimi ve geç gelen cevabın bir sonraki dalgaya uygulanması
func _komutan_adim() -> void:
	if komutan_bekliyor:
		var z: Dictionary = komutan.zaman_asimi_denetle()
		if not bool(z.get("ok", true)):
			komutan_bekliyor = false
			return
		if komutan.cevap_var():
			var c: Dictionary = komutan.cevap_al()
			komutan_bekliyor = false
			komutan_bekleyen = c  # Uyarlandı: YOK — glue: cevap hemen değil, sonraki dalga başında atomik uygulanır
			print("KOMUTAN_CEVAP_GELDI wave=%d dalga=%d" % [int(c.get("wave", 0)), dalga_no])


# Uyarlandı: YOK — glue: bekleyen doğrulanmış cevabı tek adımda uygular (strateji + tüm ağırlıklar); log yazar
func _komutan_uygula() -> void:
	if komutan_bekleyen.is_empty():
		return
	var c: Dictionary = komutan_bekleyen
	komutan_bekleyen = {}
	komutan_strateji = String(c.get("strategy", komutan_strateji))
	komutan_agirliklari = (c.get("goal_weights", {}) as Dictionary).duplicate()
	var satir := "EVREN_STRATEGY_APPLIED strategy=%s wave=%d agirlik_kaynagi=tablo uygulandi_dalga=%d" % [komutan_strateji, int(c.get("wave", 0)), dalga_no]
	komutan_loglari.append(satir)
	print(satir)


# Uyarlandı: YOK — glue: düşünce kodunu host'ta saklar ve herkese yayınlar; test modunda kayda yazar
func _dusunce_yayinla(did: int, kod: String) -> void:
	print("DUSUNCE did=%d kod=%s" % [did, kod])
	dusunce_durumu[did] = kod
	if test_modu:
		yayin_kayitlari.append(["dusunce", did, kod])
		return
	dusunce_goster.rpc(did, kod)


# Uyarlandı: YOK — glue: ağdan gelen düşünceyi yalnız kod değiştiğinde yerel süreli gösterime alır
@rpc("authority", "unreliable", "call_local")
func dusunce_goster(did: int, kod: String) -> void:
	if String(dusunce_son_kod.get(did, "")) == kod:
		return
	dusunce_son_kod[did] = kod
	dusunce_gosterimleri[did] = {"kod": kod, "baslangic": _simdi()}
	if not dusmanlar.has(did):
		bekleyen_dusunce[did] = kod  # düğüm durum() ile oluşunca uygulanır
		return
	_dusunce_etiketi_hazirla(dusmanlar[did])
	_dusunce_gosterimleri_guncelle()


# Uyarlandı: YOK — glue: düşünce Label3D'sini F2.8 boyutlarıyla tek yerde oluşturur
func _dusunce_etiketi_hazirla(n: Node3D) -> Label3D:
	var etiket: Label3D = n.find_child("Dusunce", false, false) as Label3D
	if etiket == null:
		etiket = Label3D.new()
		etiket.name = "Dusunce"
		etiket.position = Vector3(0, 1.9, 0)
		etiket.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		etiket.no_depth_test = true
		etiket.font_size = 32
		etiket.pixel_size = 0.006
		etiket.outline_size = 6
		etiket.render_priority = ETIKET_RENDER_ONCELIGI
		etiket.visible = false
		n.add_child(etiket)
	return etiket


# Uyarlandı: YOK — glue: iç düşünce kodunu yalnız ekranda kısa Türkçe etikete çevirir
func _dusunce_gorunum_metni(kod: String) -> String:
	if kod == "hayatta_kal:can_az":
		return "Geri çekil: canım az"
	if kod == "hayatta_kal:cok_kayip":
		return "Geri çekil: çok kayıp"
	if kod == "yaklas:arkadan":
		return "Arkadan"
	if kod == "kusat":
		return "Kuşat"
	return String(DUSUNCE_ETIKETLERI.get(kod, kod))


# Uyarlandı: YOK — glue: aynı kodlu yakın yaratıkları bağlı bileşen olarak kümeler
func _dusunce_ayni_kod_kumesi(baslangic: int, adaylar: Array[int]) -> Array[int]:
	var sonuc: Array[int] = [baslangic]
	var kuyruk: Array[int] = [baslangic]
	while not kuyruk.is_empty():
		var did: int = kuyruk.pop_front()
		var kod: String = String((dusunce_gosterimleri.get(did, {}) as Dictionary).get("kod", ""))
		for diger: int in adaylar:
			if sonuc.has(diger) or not dusmanlar.has(diger):
				continue
			var diger_kod: String = String((dusunce_gosterimleri.get(diger, {}) as Dictionary).get("kod", ""))
			if diger_kod == kod and (dusmanlar[did] as Node3D).global_position.distance_to((dusmanlar[diger] as Node3D).global_position) < DUSUNCE_KUME_MESAFESI:
				sonuc.append(diger)
				kuyruk.append(diger)
	return sonuc


# Uyarlandı: YOK — glue: süre/solma, aynı kod kümelemesi ve farklı kod dikey katmanını her eşte uygular
func _dusunce_gosterimleri_guncelle() -> void:
	var simdi: float = _simdi()
	var aktifler: Array[int] = []
	for anahtar: Variant in dusunce_gosterimleri.keys():
		var did: int = int(anahtar)
		var kayit: Dictionary = dusunce_gosterimleri[did]
		var yas: float = simdi - float(kayit.get("baslangic", simdi))
		if dusmanlar.has(did):
			var etiket: Label3D = _dusunce_etiketi_hazirla(dusmanlar[did])
			etiket.visible = false
			etiket.modulate.a = 1.0
			etiket.outline_modulate.a = 1.0
			etiket.position.y = 1.9
		else:
			if yas < DUSUNCE_GOSTERIM_SURESI and bekleyen_dusunce.has(did):
				continue
			dusunce_gosterimleri.erase(did)
			if not bekleyen_dusunce.has(did):
				dusunce_son_kod.erase(did)
			continue
		aktifler.append(did)
	var islenen: Dictionary = {}
	var temsilciler: Array[int] = []
	var kume_boyutlari: Dictionary = {}
	var kume_baslangiclari: Dictionary = {}
	var kume_uyeleri: Dictionary = {}
	aktifler.sort()
	for did: int in aktifler:
		if islenen.has(did):
			continue
		var kume: Array[int] = _dusunce_ayni_kod_kumesi(did, aktifler)
		for uye: int in kume:
			islenen[uye] = true
		var temsilci: int = int(kume.min())
		var kume_baslangici: float = -INF
		for uye: int in kume:
			var uye_kayit: Dictionary = dusunce_gosterimleri[uye]
			kume_baslangici = maxf(kume_baslangici, float(uye_kayit.get("baslangic", simdi)))
		if simdi - kume_baslangici >= DUSUNCE_GOSTERIM_SURESI:
			for uye: int in kume:
				dusunce_gosterimleri.erase(uye)
			continue
		temsilciler.append(temsilci)
		kume_boyutlari[temsilci] = kume.size()
		kume_baslangiclari[temsilci] = kume_baslangici
		kume_uyeleri[temsilci] = kume
	for temsilci: int in temsilciler:
		var temsilci_kayit: Dictionary = dusunce_gosterimleri[temsilci]
		var kod: String = String(temsilci_kayit.get("kod", ""))
		var etiket: Label3D = _dusunce_etiketi_hazirla(dusmanlar[temsilci])
		var adet: int = int(kume_boyutlari[temsilci])
		etiket.text = _dusunce_gorunum_metni(kod) + (" ×%d" % adet if adet > 1 else "")
		var katman: int = 0
		for onceki: int in temsilciler:
			if onceki == temsilci:
				break
			var onceki_kod: String = String((dusunce_gosterimleri[onceki] as Dictionary).get("kod", ""))
			var kumeler_cakisiyor: bool = false
			if onceki_kod != kod:
				for uye: int in kume_uyeleri[temsilci]:
					for onceki_uye: int in kume_uyeleri[onceki]:
						if (dusmanlar[uye] as Node3D).global_position.distance_to((dusmanlar[onceki_uye] as Node3D).global_position) < DUSUNCE_KUME_MESAFESI:
							kumeler_cakisiyor = true
							break
					if kumeler_cakisiyor:
						break
			if kumeler_cakisiyor:
				katman += 1
		etiket.position.y = 1.9 + float(katman) * DUSUNCE_KATMAN_YUKSEKLIGI
		var yas: float = simdi - float(kume_baslangiclari[temsilci])
		if yas > DUSUNCE_GOSTERIM_SURESI - DUSUNCE_SOLMA_SURESI:
			var alfa: float = clampf((DUSUNCE_GOSTERIM_SURESI - yas) / DUSUNCE_SOLMA_SURESI, 0.0, 1.0)
			etiket.modulate.a = alfa
			etiket.outline_modulate.a = alfa
		etiket.visible = true


func _en_yakin_oyuncu(p: Vector3) -> Node3D:
	var en: Node3D = null
	for o in oyuncular.values():
		if en == null or o.position.distance_to(p) < en.position.distance_to(p):
			en = o
	return en


# Uyarlandı: YOK — glue: arena kenarındaki oyuncuya karşı tarafta doğup ilk kararda algı dışı kalmayı önler
func _spawn_konumu_algilanabilir_yap(aday: Vector3) -> Vector3:
	if _en_yakin_oyuncu(aday) == null or aday.distance_to(_en_yakin_oyuncu(aday).position) <= ALGI_MESAFESI:
		return aday
	var hedef: Node3D = _en_yakin_oyuncu(Vector3.ZERO)
	var yon := hedef.position
	yon.y = 0.0
	if yon.length_squared() <= 0.0001:
		return aday
	var guvenli_spawn := hedef.position - yon.normalized() * (ALGI_MESAFESI - 0.5)
	guvenli_spawn.y = 0.0
	return guvenli_spawn.limit_length(11.5)


# Uyarlandı: YOK — glue: oyuncu merkezli dairesel görüşü ve arena sınırını sınar
func gorus_bolgesinde(oyuncu_pos: Vector3, oyuncu_yaw: float, nokta: Vector3) -> bool:
	var fark: Vector2 = Vector2(nokta.x - oyuncu_pos.x, nokta.z - oyuncu_pos.z)
	return fark.length() <= GORUS_YARICAP_M and _arena_kenarina_mesafe(Vector2(nokta.x, nokta.z)) >= -0.0001


# Uyarlandı: YOK — glue: oyuncunun bakış yönüne göre yaratığın blok görüş bölgesini ve düşünce açısını hesaplar
func _yaratik_gorus_bilgisi(o: Node3D, yaratik_pos: Vector3) -> Dictionary:
	var fark: Vector3 = yaratik_pos - o.position
	fark.y = 0.0
	var mesafe := fark.length()
	if mesafe <= 0.0001:
		return {"gorus_icinde": true, "gorus_aci": 0.0, "arkadan": false}
	var ileri := _ileri(o)
	var aci := rad_to_deg(ileri.angle_to(fark / mesafe))
	var gorus_icinde: bool = gorus_bolgesinde(o.position, o.rotation.y, yaratik_pos)
	return {"gorus_icinde": gorus_icinde, "gorus_aci": aci, "arkadan": ileri.dot(fark / mesafe) < 0.0}


func _kusatma_slotlari(hedef_id: int) -> Dictionary:
	var sonuc: Dictionary = {}
	if not oyuncular.has(hedef_id):
		return sonuc
	var hedef: Node3D = oyuncular[hedef_id]
	var yaratiklar: Array[int] = []
	for anahtar: Variant in sunucu_dusman.keys():
		var did: int = int(anahtar)
		if int(sunucu_dusman[did].get("hedef_id", -1)) == hedef_id:
			yaratiklar.append(did)
	yaratiklar.sort()
	var adaylar: Array[Dictionary] = []
	var halka: int = 0
	while adaylar.size() < yaratiklar.size():
		var yaricap: float = YARATIK_AJAN.DURMA_MESAFESI + float(halka) * KUSATMA_HALKA_ARALIGI
		for i in KUSATMA_ADAY_SAYISI:
			var aci: float = TAU * float(i) / float(KUSATMA_ADAY_SAYISI)
			var nokta: Vector3 = hedef.position + Vector3(cos(aci), 0.0, sin(aci)) * yaricap
			if _arena_kenarina_mesafe(Vector2(nokta.x, nokta.z)) >= 0.0:
				adaylar.append({"aci": aci, "pos": nokta, "halka": halka})
		halka += 1
		if halka >= KUSATMA_ADAY_SAYISI:
			break
	if adaylar.is_empty():
		return sonuc
	for i in yaratiklar.size():
		var aday_indeksi: int = int(floor(float(i) * float(adaylar.size()) / float(yaratiklar.size())))
		sonuc[yaratiklar[i]] = adaylar[mini(aday_indeksi, adaylar.size() - 1)]
	return sonuc


var kusatma_slot_onbellegi: Dictionary = {}


# Uyarlandı: YOK — glue: kuşatma dağıtımını host adımında hedef başına bir kez hesaplar
func _kusatma_slot_onbellegini_yenile() -> void:
	kusatma_slot_onbellegi.clear()
	for pid: Variant in oyuncular.keys():
		kusatma_slot_onbellegi[int(pid)] = _kusatma_slotlari(int(pid))


# Uyarlandı: YOK — glue: host tarafında tek yaratığın algı→karar→hareket adımı; yalnız ajan sonucunu uygular
func yaratik_zihni_adim(did: int, dt: float) -> Dictionary:
	var d: Dictionary = sunucu_dusman[did]
	if not yaratik_ajanlari.has(did):
		yaratik_ajanlari[did] = YARATIK_AJAN.new()
	var ajan = yaratik_ajanlari[did]
	var yarali_dost: Dictionary = _yarali_dost_bul(did, d.pos)
	var algilananlar: Array = []
	for pid in oyuncular:
		var o: Node3D = oyuncular[pid]
		var dovus_durumu: Dictionary = _durum(pid)
		var gorus: Dictionary = _yaratik_gorus_bilgisi(o, d.pos)
		algilananlar.append({"id": pid, "visible": d.pos.distance_to(o.position) <= ALGI_MESAFESI, "position": o.position, "blocking": bool(dovus_durumu.get("blok_aktif", false)), "stamina": float(dovus_durumu.get("stamina", 100.0)), "gorus_icinde": bool(gorus["gorus_icinde"]), "gorus_aci": float(gorus["gorus_aci"]), "arkadan": bool(gorus["arkadan"])})
	var olum_yogunlugu: float = float(dalga_olen) / float(dalga_toplam) if dalga_toplam > 0 else 0.0
	var karar: Dictionary = ajan.karar_ver({"host": true, "now": _simdi(), "enemy_id": did, "enemy_pos": d.pos, "seed": did, "players": algilananlar, "komutan_strateji": komutan_strateji, "komut_agirliklari": komutan_agirliklari, "can_orani": float(d.get("can", DUSMAN_CAN)) / float(DUSMAN_CAN), "olum_yogunlugu": olum_yogunlugu, "ritim_duzenli": _saldiri_ritmi_ozeti().begins_with("duzenli"), "yarali_dost": yarali_dost})
	var uygulanan_plan: Array = karar.get("plan", [])
	var koruyor: bool = uygulanan_plan.has("koru") and not yarali_dost.is_empty()
	d["koruma_hedefi"] = int(yarali_dost.get("id", -1)) if koruyor else -1
	var koru_dost: Dictionary = yarali_dost if koruyor else {}
	var onceki_hedef: int = int(d.get("hedef_id", -1))
	var hedef_id: int = int(karar.get("target_id", -1))
	d["hedef_id"] = hedef_id
	if onceki_hedef < 0 and hedef_id >= 0 and _simdi() - float(d.get("fark_sesi_zamani", -INF)) >= 6.0:
		d["fark_sesi_zamani"] = _simdi()
		_ses_yayinla("yaratik_fark_etti", d.pos)
	var kod: String = String(karar.get("dusunce_kodu", karar.get("goal", "")))
	if kod != "" and kod != String(d.get("dusunce_kodu", "")):
		d["dusunce_kodu"] = kod
		_dusunce_yayinla(did, kod)
	_utility_logla(did, karar)
	_ai_target_unavailable_logla(did, karar)
	var hareket: bool = false
	if hedef_id >= 0 and oyuncular.has(hedef_id):
		var eski: Vector3 = d.pos
		var hiz: float = 3.2 if d.tip == 1 else 1.8
		var hareket_hedefi: Vector3 = oyuncular[hedef_id].position
		var slotlar: Dictionary = kusatma_slot_onbellegi.get(hedef_id, {})
		var kusatma_hedefi: Vector3 = Vector3(INF, INF, INF)
		if slotlar.has(did) and (uygulanan_plan.has("yaklas") or uygulanan_plan.has("tuket_hamle") or uygulanan_plan.has("ritmi_boz")):
			var slot: Dictionary = slotlar[did]
			kusatma_hedefi = slot["pos"]
			if d.pos.distance_to(kusatma_hedefi) > 0.1:
				var slot_kodu: String = "yaklas:arkadan" if bool(_yaratik_gorus_bilgisi(oyuncular[hedef_id], d.pos)["arkadan"]) else "kusat"
				if slot_kodu != String(d.get("dusunce_kodu", "")):
					d["dusunce_kodu"] = slot_kodu
					_dusunce_yayinla(did, slot_kodu)
		var diger_konumlar: Array = []
		for a in algilananlar:
			if bool(a["visible"]) and int(a["id"]) != hedef_id:
				diger_konumlar.append(a["position"])
		d.pos = ajan.hareket_hesapla(d.pos, hareket_hedefi, hiz, dt, uygulanan_plan, diger_konumlar, ARENA_APOTEM - 0.8, koru_dost, kusatma_hedefi)
		hareket = d.pos.distance_to(eski) > 0.0001
	if uygulanan_plan.has("mesafe_koru") or String(karar.get("goal", "")) == "hayatta_kal":
		d["can"] = minf(float(DUSMAN_CAN), float(d.get("can", DUSMAN_CAN)) + YARATIK_YENILENME_HIZI * dt)
	if String(karar.get("code", "")) == "AI_TARGET_UNAVAILABLE":
		var arama_eski: Vector3 = d.pos
		var arama_hizi: float = (3.2 if d.tip == 1 else 1.8) * 0.5
		var arama_hedefi: Vector3 = karar.get("search_position", Vector3.ZERO)
		d.pos = d.pos.move_toward(arama_hedefi, arama_hizi * dt)
		hareket = d.pos.distance_to(arama_eski) > 0.0001
	return {"authority": "host", "perceived_player_id": hedef_id, "agent_moved": hareket, "applied_plan": uygulanan_plan.duplicate()}


# Uyarlandı: YOK — glue: host'ta en yakın yaralı dostu (can ≤ YARALI_ESIK, KORUMA_MENZILI içinde) ve ona en yakın oyuncuyu bulur; KORUYUCU_AZAMI doluysa aday değildir
func _yarali_dost_bul(did: int, konum: Vector3) -> Dictionary:
	var secilen_id := -1
	var secilen_mesafe := INF
	for k: Variant in sunucu_dusman.keys():
		var dost_id: int = int(k)
		if dost_id == did:
			continue
		var dost: Dictionary = sunucu_dusman[dost_id]
		if float(dost.get("can", DUSMAN_CAN)) / float(DUSMAN_CAN) > YARALI_ESIK:
			continue
		var mesafe: float = konum.distance_to(dost["pos"])
		if mesafe > KORUMA_MENZILI or mesafe >= secilen_mesafe:
			continue
		if _koruyucu_sayisi(dost_id, did) >= KORUYUCU_AZAMI:
			continue
		secilen_id = dost_id
		secilen_mesafe = mesafe
	if secilen_id == -1:
		return {}
	var yarali_pos: Vector3 = sunucu_dusman[secilen_id]["pos"]
	var tehdit_id := -1
	var tehdit_mesafe := INF
	var tehdit_pos := Vector3.ZERO
	for pid: Variant in oyuncular.keys():
		var o: Node3D = oyuncular[pid]
		var md: float = yarali_pos.distance_to(o.position)
		if md < tehdit_mesafe:
			tehdit_mesafe = md
			tehdit_pos = o.position
			tehdit_id = int(pid)
	if tehdit_id == -1:
		return {}
	return {"id": secilen_id, "pos": yarali_pos, "tehdit_pos": tehdit_pos}


# Uyarlandı: YOK — glue: yaralı dostu koruyan (koruma_hedefi) diğer yaratık sayısı; kendisi sayılmaz
func _koruyucu_sayisi(yarali_id: int, haric_id: int) -> int:
	var sayi := 0
	for k: Variant in sunucu_dusman.keys():
		if int(k) == haric_id:
			continue
		var kayit: Dictionary = sunucu_dusman[k]
		if int(kayit.get("koruma_hedefi", -1)) == yarali_id:
			sayi += 1
	return sayi


var son_utility_log: String = ""


# Uyarlandı: YOK — glue: host utility kararını yaratık başına en çok saniyede bir kez tanı loguna yazar
func _utility_logla(did: int, karar: Dictionary) -> void:
	var simdi := _simdi()
	if simdi - float(utility_log_zamani.get(did, -INF)) < 1.0:
		return
	utility_log_zamani[did] = simdi
	var skorlar: Dictionary = karar.get("scores", {})
	var parcalar := PackedStringArray()
	for hedef in ["hayatta_kal", "ritmi_boz", "takimi_ayir", "tuket", "yaklas"]:
		parcalar.append("%s:%.3f" % [hedef, float(skorlar.get(hedef, 0.0))])
	var secilen := String(karar.get("goal", ""))
	if secilen == "":
		secilen = "YOK neden=%s" % String(karar.get("code", "AI_NO_PLAN"))
	var uygulanan_strateji := String(karar.get("strategy", komutan_strateji))
	var strateji_metni := "%s->%s" % [komutan_strateji, uygulanan_strateji] if uygulanan_strateji != komutan_strateji else uygulanan_strateji
	var gorus_etiket := "ic" if bool(karar.get("gorus_icinde", true)) else "dis"
	var gorus_aci := float(karar.get("gorus_aci", 0.0))
	son_utility_log = "UTILITY did=%d strateji=%s secilen=%s neden=%s gorus=%s aci=%.1f skorlar=%s" % [did, strateji_metni, secilen, String(karar.get("neden", "")), gorus_etiket, gorus_aci, ",".join(parcalar)]
	print(son_utility_log)


# Uyarlandı: YOK — glue: hedef yok sonucunu yaratık başına saniyede en çok bir kez görünür kılar
func _ai_target_unavailable_logla(did: int, karar: Dictionary) -> void:
	if String(karar.get("code", "")) != "AI_TARGET_UNAVAILABLE":
		return
	var simdi := _simdi()
	if simdi - float(hedef_yok_log_zamani.get(did, -INF)) < 1.0:
		return
	hedef_yok_log_zamani[did] = simdi
	print("AI_TARGET_UNAVAILABLE did=%d" % did)

# Uyarlandı: YOK — glue: ölüm olayını yayınlar; test modunda RPC yerine kayda yazar
func _olum_yayinla(event_id: int, did: int, aci: float, konum: Vector3) -> void:
	if test_modu:
		yayin_kayitlari.append(["olum", did])
		return
	olum_goster.rpc(event_id, did, aci, konum)


# Uyarlandı: YOK — glue: isabet olayını yayınlar; test modunda RPC yerine kayda yazar
func _isabet_yayinla(event_id: int, konum: Vector3) -> void:
	if test_modu:
		yayin_kayitlari.append(["isabet"])
		return
	isabet_goster.rpc(event_id, konum)

# Uyarlandı: YOK — glue: kayıtlı yolu herkeste savur RPC'si ile (kol IK kılıcı) 0,3 sn'de oynatır; test modunda kayda yazar
func _savur_yayinla(id: int, yol: PackedVector3Array) -> void:
	if test_modu:
		yayin_kayitlari.append(["savur", id])
		return
	savur.rpc(id, yol, SAVUR_SURE)


# Uyarlandı: YOK — glue: alt ipucu etiketini günceller; bağlantıdan bağımsız, her karede çağrılır
func _ipucu_guncelle() -> void:
	if ipucu_etiketi != null:
		ipucu_etiketi.text = hud_ipucu_metni()


# Uyarlandı: YOK — glue: HUD üst bilgi satırı (tek satır; ipucu alttaki etikette)
func hud_bilgi_satiri() -> String:
	var atil := "hazır" if atilma_bekleme <= 0 else "%.1f sn" % atilma_bekleme
	var uyari: String = "   DÜŞÜK CAN" if ozellikler.hud_fx and dusuk_can_kalan > 0.0 else ""
	return "Dalga %d   Takım canı: %d   Skor: %d   Oyuncu: %d   Atılma: %s%s   Strateji: %s" % [dalga_no, takim_can, skor, oyuncular.size(), atil, uyari, komutan_strateji]


# Uyarlandı: YOK — glue: demo dövüş döngüsü adımı: normal, hiper, blok bas, blok bırak
func demo_tip(adim: int) -> String:
	return ["normal", "hiper", "blok_basla", "blok_bitir"][adim % 4]


# Uyarlandı: YOK — glue: HUD ipucu metni (kontrol özeti)
func hud_ipucu_metni() -> String:
	return "WASD yürü · Shift koş · Sol tık normal · Çift sol tık hiper · Sağ tık blok · Space atıl"


# Uyarlandı: YOK — glue: imleç modu hedefi: bağlantı yok (menü) veya Esc ile serbest ise VISIBLE; savaşta CAPTURED
func imlec_modu_hedef(bagli: bool, serbest: bool) -> int:
	if not bagli or serbest:
		return Input.MOUSE_MODE_VISIBLE
	return Input.MOUSE_MODE_CAPTURED


# Uyarlandı: YOK — glue: imleç modunu her karede hedefe göre ayarlar (fare yatay dönüşü için savaşta yakalanır)
func _imlec_guncelle() -> void:
	Input.mouse_mode = imlec_modu_hedef(_bagli(), imlec_serbest)


# Uyarlandı: YOK — glue: zaman kaynağı; testler zaman_kaydirma ile sahte saat ilerletebilir
func _simdi() -> float:
	if zaman_dondurulmus:
		return zaman_kaydirma
	return Time.get_ticks_msec() / 1000.0 + zaman_kaydirma


# Uyarlandı: YOK — glue: yerel oyuncu kimliği (çevrimdışıyken 1)
func _yerel_id() -> int:
	return multiplayer.get_unique_id()


# Uyarlandı: YOK — glue: sol tık: ilk tık normali hemen kuyruğa alır; 0,25 sn içindeki ikinci tık temas öncesiyse hipere çevirir, temas sonrasıysa hiperi kuyruğa ekler
func _sol_tik() -> void:
	var s := _simdi()
	var ikinci := son_tik_normal and s - son_tik_zamani <= CIFT_TIK_SURE
	son_tik_zamani = s
	if ikinci:
		son_tik_normal = false
		if vurus_bekliyor and s - vurus_baslangic < TEMAS_SURE:
			vurus_bekliyor = false
			_hiper_gonder()
			return
		_kuyruga_ekle("hiper" if float(_durum(_yerel_id()).stamina) > HIPER_ESIK else "normal")
		return
	son_tik_normal = true
	_kuyruga_ekle("normal")


# Uyarlandı: YOK — glue: girdi kuyruğu (en fazla KUYRUK_BOYUT); dolu ise "henüz değil" işareti zamanı kaydedilir, sessiz kalmaz
func _kuyruga_ekle(tip: String) -> void:
	if girdi_kuyrugu.size() >= KUYRUK_BOYUT:
		henuz_degil_zaman = _simdi()
		henuz_degil_sayac += 1
		return
	girdi_kuyrugu.append(tip)
	_kuyruk_isle()


# Uyarlandı: YOK — glue: kuyruğun başını ortak saldırı bekleme süresi dolunca gönderir
func _kuyruk_isle() -> void:
	if girdi_kuyrugu.is_empty():
		return
	var s := _simdi()
	var tip: String = girdi_kuyrugu[0]
	if s - son_baslangic < NORMAL_BEKLEME - 0.000001:
		return
	if tip == "normal":
		girdi_kuyrugu.pop_front()
		son_baslangic = s
		vurus_baslangic = s
		vurus_bekliyor = true
		_dovus_istek("normal")
	else:
		girdi_kuyrugu.pop_front()
		_hiper_gonder()


# Uyarlandı: YOK — glue: hiper isteği; istemci yerel atılmayı tahmin eder, başlangıç konumunu saklar (host reddederse geri alınır)
func _hiper_gonder() -> void:
	var ben: Node3D = oyuncular.get(_yerel_id())
	if ben == null:
		return
	son_hiper_zamani = _simdi()
	son_baslangic = son_hiper_zamani
	hiper_baslangic = ben.position
	_dovus_istek("hiper")
	if float(_durum(_yerel_id()).stamina) > HIPER_ESIK and not blok_basili:
		atilma_yon = _ileri(ben)
		atilma_kalan = ATILMA_SURE
		atilma_bekleme = ATILMA_BEKLEME


# Uyarlandı: YOK — glue: reddedilen hiper: konum başlangıca 0,1 sn içinde yumuşakça döner
func _hiper_reddedildi() -> void:
	geri_al_hedef = hiper_baslangic
	geri_al_kalan = HIPER_GERI_AL_SURE
	atilma_kalan = 0.0


# Uyarlandı: YOK — glue: geri alma adımı; konumu hedefe doğru kalan süreye göre yumuşatır
func _geri_al_adim(dt: float) -> void:
	if geri_al_kalan <= 0.0:
		return
	var ben: Node3D = oyuncular.get(_yerel_id())
	if ben == null:
		geri_al_kalan = 0.0
		return
	var f := minf(1.0, dt / geri_al_kalan)
	ben.position = ben.position.lerp(geri_al_hedef, f)
	geri_al_kalan = maxf(0.0, geri_al_kalan - dt)


# Uyarlandı: YOK — glue: istemci koşu durumunu (değişince veya 0,25 sn'de bir) host'a bildirir; stamina host'ta hesaplanır
func _kosu_gonder(kosuyor: bool) -> void:
	var s := _simdi()
	if kosuyor == kosu_son_durum and s - kosu_son_bildirim < KOSU_BILDIRIM:
		return
	kosu_son_durum = kosuyor
	kosu_son_bildirim = s
	if not _bagli() or multiplayer.is_server():
		_kosu_kaydet(_yerel_id(), kosuyor)
	else:
		kosu_bildir.rpc_id(1, kosuyor)


# Uyarlandı: YOK — glue: koşu durumunu peer'ın host kaydına yazar; stamina yalnız host tarafından değişir
func _kosu_kaydet(id: int, kosuyor: bool) -> void:
	_durum(id).kosuyor = kosuyor


# Uyarlandı: YOK — glue: host koşu bildirimi RPC'si; yalnız bool alır, stamina kabul edilmez
@rpc("any_peer", "reliable")
func kosu_bildir(kosuyor: bool) -> void:
	if not multiplayer.is_server():
		return
	var gonderen := multiplayer.get_remote_sender_id()
	if gonderen == 0:
		gonderen = 1
	_kosu_kaydet(gonderen, kosuyor)


# Uyarlandı: YOK — glue: host'un hiper reddi bildirimi; istemci hiper geri alma adımını başlatır
@rpc("authority", "reliable")
func hiper_reddi() -> void:
	_hiper_reddedildi()


# Uyarlandı: YOK — glue: red bildirimi; yalnız hiper reddi istemciye geri alma gönderir
func _red_bildir(gonderen: int, istek: Dictionary) -> void:
	if istek.get("tip", "") != "hiper":
		return
	if gonderen == 1:
		_hiper_reddedildi()
	else:
		hiper_reddi.rpc_id(gonderen)


# Uyarlandı: YOK — glue: host tek yetkili karar noktası; kilit ve Dovus.host_istek_dogrula ile doğrular; normal temas anını (0,15 sn) bekleyen olarak kaydeder, hiper bekleyen normali iptal eder
func _dovus_host_karar(gonderen: int, istek: Dictionary) -> void:
	var s := _simdi()
	var d: Dictionary = _durum(gonderen)
	if bool(d.get("olu", false)):
		print("SALDIRI_RED reason=olu peer_id=%d" % gonderen)
		_red_bildir(gonderen, istek)
		return
	if istek.get("tip", "") != "blok_bitir" and s < float(d.get("kilit_bitis", -INF)):
		print("SALDIRI_RED reason=blok_kilit peer_id=%d" % gonderen)
		_red_bildir(gonderen, istek)
		return
	var r: Dictionary = DOVUS.host_istek_dogrula(istek, gonderen, d, s)
	if r.durum != "ISTEK_OK" and r.durum != "BLOK_OK":
		print(r.log)
		_red_bildir(gonderen, istek)
		return
	d.son_sequence = int(istek.sequence)
	d.son_yaw = float(r.get("yaw", istek.yaw))
	d.son_yaw_zamani = s
	if r.get("kirpildi", false):
		print("SALDIRI_YAW_KIRPILDI peer_id=%d" % gonderen)
	if r.durum == "BLOK_OK":
		d.blok_aktif = bool(r.aktif)
		print(r.log)
	else:
		var tip: String = r.tip
		var maliyet: float = HIPER_MALIYET if tip == "hiper" else NORMAL_MALIYET
		# Hiper, bekleyen normali iptal eder; iptal edilen normalin stamina maliyeti iade edilir
		var iade: float = NORMAL_MALIYET if tip == "hiper" and d.has("bekleyen") else 0.0
		var harcama: Dictionary = DOVUS.stamina_harca(minf(100.0, float(d.stamina) + iade), maliyet)
		if not bool(harcama.basarili):
			print("SALDIRI_RED reason=stamina_yetersiz tip=%s mevcut=%s" % [tip, d.stamina])
			_red_bildir(gonderen, istek)
			return
		d["son_%s" % tip] = s
		d.son_saldiri_turu = tip
		d.son_saldiri_zamani = s
		saldiri_zamanlari.append(s)
		if saldiri_zamanlari.size() > 8:
			saldiri_zamanlari.pop_front()
		var ben: Node3D = oyuncular.get(gonderen)
		d.stamina = float(harcama.stamina)
		d.son_harcama = s
		if tip == "hiper":
			d.erase("bekleyen")
			_dovus_vuruslari_uygula(gonderen, tip)
		else:
			d.bekleyen = {"zaman": s + TEMAS_SURE}
		if ben != null:
			_savur_yayinla(gonderen, _yay_noktalari(ben.position, _ileri(ben)))
	_dovus_durumu_yayinla(gonderen)


# Uyarlandı: YOK — glue: bekleyen normalin temas anı geldiğinde hasarını çözer (host)
func _temas_coz(id: int) -> void:
	_durum(id).erase("bekleyen")
	if bool(_durum(id).get("olu", false)):
		return
	_dovus_vuruslari_uygula(id, "normal")
	_dovus_durumu_yayinla(id)


# Uyarlandı: YOK — glue: kabul edilen saldırının yay içindeki düşmanlarına Dovus.sonuc_ok hasarını uygular (NORMAL_MENZIL, NORMAL_ACI); can biterse ölüm ve skor +1, kalırsa isabet olayı
func _dovus_vuruslari_uygula(gonderen: int, tip: String) -> void:
	var ben: Node3D = oyuncular.get(gonderen)
	if ben == null or bool(_durum(gonderen).get("olu", false)):
		return
	var ileri := _ileri(ben)
	var hedefler := {}
	for did in sunucu_dusman:
		hedefler[did] = sunucu_dusman[did].pos
	var vurulan: Array = DOVUS.yayda_hedefler(ben.position, ileri, hedefler, NORMAL_MENZIL, NORMAL_ACI)
	var sonuc: Dictionary = DOVUS.sonuc_ok(tip, vurulan.size(), float(_durum(gonderen).stamina))
	print(sonuc.log)
	var aci := atan2(ileri.z, ileri.x)
	for did in vurulan:
		var dusman: Dictionary = sunucu_dusman[did]
		_saldiri_durumunu_temizle(dusman)
		dusman.can = int(dusman.get("can", DUSMAN_CAN)) - int(sonuc.hasar)
		if dusman.can <= 0:
			_dusman_olduur(did, aci)
			skor += 1
		else:
			event_sirasi += 1
			_isabet_yayinla(event_sirasi, dusman.pos)


# Uyarlandı: YOK — glue: saldırı yayının (NORMAL_ACI derece) görsel noktalarını üretir; savur ile kılıç izini çizer (savur süresi temas anıyla aynı)
func _yay_noktalari(konum: Vector3, ileri: Vector3) -> PackedVector3Array:
	var n := PackedVector3Array()
	var taban := atan2(ileri.z, ileri.x)
	for i in 6:
		var a := taban - deg_to_rad(NORMAL_ACI * 0.5) + deg_to_rad(NORMAL_ACI) * i / 5.0
		n.append(konum + Vector3(cos(a), 0, sin(a)) * NORMAL_MENZIL * 0.9 + Vector3.UP * KESIM_YUKSEKLIK)
	return n


# Uyarlandı: YOK — glue: düşman darbesini Dovus.blok_darbesi ile çözer; blok başarılıysa hasar yok, kırıldıysa hasar uygulanır ve blok 1,0 sn kilitlenir
func _darbe_uygula(id: int, darbe_konumu: Vector3) -> void:
	var ben: Node3D = oyuncular[id]
	var st: Dictionary = _durum(id)
	var r: Dictionary = DOVUS.blok_darbesi(bool(st.blok_aktif), float(st.stamina), _ileri(ben), darbe_konumu - ben.position, 1, id)
	print(r.log)
	st.stamina = float(r.stamina)
	if r.durum == "BLOK_KIRILDI":
		st.blok_aktif = false
		st.kilit_bitis = _simdi() + float(r.kilit_suresi)
	takim_can -= int(r.hasar)
	if int(r.hasar) > 0:
		_ses_yayinla("yaratik_isirik", darbe_konumu)
	if takim_can <= 0 and not oyuncular_olu:
		_oyuncu_olum_durumu_ayarla(true)
	_dovus_durumu_yayinla(id)


func _oyuncu_olum_durumu_ayarla(olu: bool) -> void:
	var yeni_olum: bool = olu and not oyuncular_olu
	oyuncular_olu = olu
	if yeni_olum:
		var olum_konumu: Vector3 = _yerel_oyuncu_konumu()
		_ses_yayinla("oyuncu_olum", olum_konumu)
	elif not olu and ses != null:
		ses.bir_kez_sifirla("oyuncu_olum")
	yeniden_dogma_kalan = OYUNCU_YENIDEN_DOGMA_SN if olu else 0.0
	if olu:
		# Ölüm: bekleyen vuruşlar, girdi kuyruğu ve atılma iptal edilir; diriliş sonrası eski vuruş gelmez
		girdi_kuyrugu.clear()
		vurus_bekliyor = false
		atilma_kalan = 0.0
		blok_basili = false
	for oyuncu_id in oyuncular.keys():
		if olu:
			_durum(oyuncu_id).erase("bekleyen")
		_durum(oyuncu_id)["olu"] = olu
		# Diriliş: önceki konum şimdiki konuma eşitlenir; aksi halde ölüyken yapılan konum sıçraması "geri" koşusu sanılır
		if not olu and anim.has(oyuncu_id):
			anim[oyuncu_id]["onceki"] = oyuncular[oyuncu_id].position
		_dovus_durumu_yayinla(oyuncu_id)


# Uyarlandı: YOK — glue: her karede stamina (host koşu bildirimine göre), temas anı, kuyruk, periyodik durum yayını ve yerel HUD
func _dovus_adim(dt: float) -> void:
	var s := _simdi()
	for id in oyuncular:
		var st: Dictionary = _durum(id)
		var saldiriyor: bool = s - _zaman_al(st, "son_saldiri_zamani") < OYUNCU_SALDIRI_GOSTERIM_SN
		st.stamina = DOVUS.stamina_guncelle(float(st.stamina), float(st.son_harcama), s, dt, bool(st.get("kosuyor", false)) and float(st.stamina) > 0.0, saldiriyor)
	if multiplayer.is_server() or not _bagli():
		for id in dovus_durumlari.keys():
			var d: Dictionary = dovus_durumlari[id]
			if d.has("bekleyen") and s >= float(d.bekleyen.zaman):
				_temas_coz(id)
		if s - son_yayin_zamani >= DURUM_YAYIN_ARALIK:
			son_yayin_zamani = s
			for id in oyuncular.keys():
				_dovus_durumu_yayinla(id)
	if vurus_bekliyor and s - vurus_baslangic >= TEMAS_SURE:
		vurus_bekliyor = false
	_kuyruk_isle()
	if oyuncular.has(_yerel_id()):
		_hud(_durum(_yerel_id()))


# Uyarlandı: YOK — glue: kılıç izi; 30 Hz'le sınırlı, en fazla iki parça; süresi dolan iz havuza döner; bütçe düşürmesi sayılır
func _trail_uret(oyuncu_id: int, noktalar: PackedVector3Array) -> void:
	if not ozellikler.particles:
		return
	var s := _simdi()
	if s - float(trail_son_zamanlari.get(oyuncu_id, -INF)) < 1.0 / TRAIL_HZ:
		return
	trail_son_zamanlari[oyuncu_id] = s
	if noktalar.size() > 3:
		noktalar = PackedVector3Array([noktalar[0], noktalar[noktalar.size() / 2], noktalar[noktalar.size() - 1]])
	var aktif: Array = trail_kayitlari.get(oyuncu_id, [])
	for i in noktalar.size() - 1:
		var karar: Dictionary = efekt_butcesi.butce_karari("trail", aktif, 1, oyuncu_id)
		if karar.log != "":
			print(karar.log)
		if karar.karar == "DROP":
			trail_drop_sayac += 1
			break
		var dugum: MeshInstance3D
		if karar.karar == "RECYCLE_OLDEST":
			var eski: Dictionary = aktif[karar.index]
			dugum = eski.node
			aktif.remove_at(karar.index)
		elif not fx_bos.trail.is_empty():
			dugum = fx_bos.trail.pop_back()
		else:
			dugum = MeshInstance3D.new()
			dugum.mesh = BoxMesh.new()
			add_child(dugum)
		var orta: Vector3 = (noktalar[i] + noktalar[i + 1]) * 0.5
		var uzunluk: float = noktalar[i].distance_to(noktalar[i + 1])
		dugum.visible = true
		dugum.position = orta
		dugum.scale = Vector3(0.04, 0.04, uzunluk * 0.5)
		dugum.look_at(noktalar[i + 1], Vector3.UP)
		dugum.material_override = _duz_malzeme(RENKLER[oyuncu_id % RENKLER.size()].lightened(0.35))
		aktif.append({"node": dugum, "yas": fx_yas, "oncelik": 1, "bitis": fx_yas + TRAIL_OMUR})
	trail_kayitlari[oyuncu_id] = aktif


# Uyarlandı: YOK — glue: sol tık, sağ tık blok ve Space atılma girdisi; sol tık _sol_tik kuyruğuna gider
func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_ESCAPE:
		imlec_serbest = true
		_imlec_guncelle()
		return
	if e is InputEventMouseButton and e.pressed and imlec_serbest:
		imlec_serbest = false
		_imlec_guncelle()
		return
	if e is InputEventMouseMotion and not imlec_serbest:
		kamera_orbit_yaw = wrapf(kamera_orbit_yaw - e.relative.x * KAMERA_FARE_HASSASIYETI, -PI, PI)
		return
	if not _bagli() or not oyuncular.has(_yerel_id()):
		return
	if oyuncular_olu or bool(_durum(_yerel_id()).get("olu", false)):
		return
	var ben: Node3D = oyuncular[_yerel_id()]
	if e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_SPACE and atilma_bekleme <= 0:
		var g := _yon_girdisi()
		atilma_yon = g.normalized() if g != Vector3.ZERO else _ileri(ben)
		atilma_kalan = ATILMA_SURE
		atilma_bekleme = ATILMA_BEKLEME
	elif e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and e.pressed:
		_sol_tik()
	elif e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_RIGHT and e.pressed != blok_basili:
		blok_basili = e.pressed
		_dovus_istek("blok_basla" if e.pressed else "blok_bitir")


# Uyarlandı: YOK — glue: yerel dövüş isteğini hazırlar; host kendi kararını verir, istemci dovus_iste RPC'si ile host'a gönderir
func _dovus_istek(tip: String) -> void:
	if oyuncular_olu:
		return
	dovus_sequence += 1
	var ben: Node3D = oyuncular.get(multiplayer.get_unique_id())
	var istek := {"tip": tip, "yaw": ben.rotation.y if ben != null else 0.0, "sequence": dovus_sequence}
	if multiplayer.is_server():
		_dovus_host_karar(1, istek)
	else:
		dovus_iste.rpc_id(1, istek)


# Uyarlandı: YOK — glue: host doğrulama RPC'si; yalnız host işler, gönderen peer kimliği get_remote_sender_id ile alınır
@rpc("any_peer", "reliable")
func dovus_iste(istek: Dictionary) -> void:
	if not multiplayer.is_server():
		return
	var gonderen := multiplayer.get_remote_sender_id()
	if gonderen == 0:
		gonderen = 1
	if not oyuncular.has(gonderen):
		print("SALDIRI_RED reason=bilinmeyen_oyuncu peer_id=%d" % gonderen)
		return
	_dovus_host_karar(gonderen, istek)

# Uyarlandı: YOK — glue: tek düşmanın ölümünü olay olarak yayınlar (ölüm ve isabet), sunucu sözlüğünden siler
func _dusman_olduur(did: int, aci: float) -> void:
	var olum_konumu: Vector3 = sunucu_dusman[did].pos
	sunucu_dusman.erase(did)
	dalga_olen += 1
	event_sirasi += 1
	_olum_yayinla(event_sirasi, did, aci, olum_konumu)
	event_sirasi += 1
	_isabet_yayinla(event_sirasi, olum_konumu)

# Uyarlandı: YOK — glue: oyuncunun dövüş durumunu döndürür; yoksa Dovus.durum_olustur ile tam başlangıç durumu açar
func _durum(id: int) -> Dictionary:
	if not dovus_durumlari.has(id):
		dovus_durumlari[id] = DOVUS.durum_olustur(id)
	return dovus_durumlari[id]


# null değerli zaman alanı (durum_olustur null koyar) float(null) hatası vermesin diye
func _zaman_al(sozluk: Dictionary, anahtar: String) -> float:
	var deger: Variant = sozluk.get(anahtar, null)
	return float(deger) if deger != null else -INF


# Uyarlandı: YOK — glue: stamina çubuğunu ve BLOK yazısını yerel oyuncu durumundan çizer; HUD yoksa (test modu) atlanır
func _hud(d: Dictionary) -> void:
	if stamina_bar == null:
		return
	stamina_bar.value = float(d.stamina)
	can_bar.value = float(takim_can)
	can_yazi.text = "CAN %d" % takim_can
	var bekliyor: bool = _simdi() - _zaman_al(d, "son_saldiri_zamani") < NORMAL_BEKLEME
	stamina_bar.modulate = Color(0.55, 0.55, 0.55) if bekliyor else Color.WHITE
	stamina_yazi.text = "SALDIRI %d%s" % [roundi(float(d.stamina)), "  BEKLE" if bekliyor else ""]
	blok_yazi.text = "BLOK" if d.blok_aktif else ""


# Uyarlandı: YOK — glue: Faz 2 için oyuncu durum yükünü üretir; host değişikliği herkese yayınlar, yerel sinyal yaratık zihni için emit edilir
func _dovus_durumu_yayinla(id: int) -> void:
	var y: Dictionary = DOVUS.oyuncu_durum_yuku(id, _durum(id))
	y["olu"] = bool(_durum(id).get("olu", oyuncular_olu))
	oyuncu_dovus_durumu_degisti.emit(y)
	if _bagli():
		dovus_durumu_al.rpc(y)
	else:
		dovus_durumu_al(y)


# Uyarlandı: YOK — glue: eski beş alanlı yükte eksik animasyon bayrakları false kabul edilir
@rpc("authority", "reliable", "call_local")
func dovus_durumu_al(y: Dictionary) -> void:
	var id: int = int(y.peer_id)
	var yerel: Dictionary = _durum(id)
	var onceki_olu: bool = bool(yerel.get("olu", false))
	yerel["kosuyor"] = bool(y.get("kosuyor", false))
	yerel["comeliyor"] = bool(y.get("comeliyor", false))
	# olu alanı yükte yoksa mevcut değer korunur
	if y.has("olu"):
		yerel["olu"] = bool(y["olu"])
	yerel.merge(y.duplicate(true), true)
	if onceki_olu and not bool(yerel.get("olu", false)) and ses != null:
		ses.bir_kez_sifirla("oyuncu_olum")
	if id == multiplayer.get_unique_id():
		_hud(yerel)

# ---------------- Herkese yayınlanan görüntü ----------------

@rpc("authority", "reliable", "call_local")
# Uyarlandı: YOK — glue: durum paketi; skor/can/dalga ve düşünce etiketlerini istemciye senkronlar
func durum(ids: PackedInt32Array, konumlar: PackedVector3Array, tipler: PackedByteArray, can: int, s: int, dalga_n: int, dusunceler: Dictionary, strateji: String = "BALANCED", oyuncu_ids: PackedInt32Array = PackedInt32Array(), oyuncu_konumlari: PackedVector3Array = PackedVector3Array(), oyuncu_yonleri: PackedFloat32Array = PackedFloat32Array(), can_oranlari: PackedFloat32Array = PackedFloat32Array(), animasyonlar: PackedByteArray = PackedByteArray()) -> void:
	takim_can = can
	skor = s
	# Uyarlandı: YOK — glue: strateji host kararıdır; istemci yalnız durum paketinden okur (HUD satırı)
	komutan_strateji = strateji
	if dalga_n != dalga_no:
		dalga_bildir_al(dalga_n)
	if bilgi != null:
		bilgi.text = hud_bilgi_satiri()
	for k in dusunceler.keys():
		dusunce_goster(int(k), String(dusunceler[k]))
	if not multiplayer.is_server():
		_oyuncu_hedeflerini_kaydet(oyuncu_ids, oyuncu_konumlari, oyuncu_yonleri, multiplayer.get_unique_id())
	var gorulen := {}
	for i in ids.size():
		var did := ids[i]
		gorulen[did] = true
		if not dusmanlar.has(did):
			var tip: int = int(tipler[i])
			var yedek_renk: Color = Color.ORANGE if tip == 1 else Color.RED
			var n: Node3D
			if yaratik_sahne != null and yaratik_sahne.can_instantiate():
				n = _yaratik_oyuncu_ornekle(tip)
			else:
				n = _asset_ornekle(dusman_sahneleri[tip], "Dusman", yedek_renk)
			add_child(n)
			if tip == 1:
				_cel_uniform_logla(n, "tip1")
			dusmanlar[did] = n
			dusman_anim_durumu[did] = {"onceki_konum": konumlar[i], "tek_sefer": false, "durma_suresi": 0.0}
			_yaratik_animasyon_oynat(did, "idle", true, 1.0)
			if bekleyen_dusunce.has(did):
				_dusunce_etiketi_hazirla(n)
				bekleyen_dusunce.erase(did)
		var oran: float = clampf(can_oranlari[i], 0.0, 1.0) if i < can_oranlari.size() else 1.0
		var yeni_gorunum: bool = not dusman_can_gorunum.has(did)
		var kayit: Dictionary = dusman_can_gorunum.get(did, {"hedef": oran, "mevcut": oran, "parilti": 0.0})
		if not yeni_gorunum and oran < float(kayit["hedef"]) - 0.005:
			_yaratik_animasyon_oynat(did, "darbe", false, 1.0)
		if not yeni_gorunum and oran > float(kayit["hedef"]) + 0.005:
			kayit["parilti"] = 1.0
		kayit["hedef"] = oran
		dusman_can_gorunum[did] = kayit
		dusmanlar[did].position = konumlar[i]
		_yaratik_dik_tut(did)
		if i < animasyonlar.size() and animasyonlar[i] == 1:
			_yaratik_animasyon_oynat(did, "saldir", false, 1.0)
		if yaratik_sahne == null or yaratik_sahne.resource_path != YARATIK_MODEL_YOLU:
			dusmanlar[did].rotate_y(0.05)
	for did in dusmanlar.keys():
		if not gorulen.has(did):
			_yaratik_animasyon_oynat(int(did), "olum", false, 1.0)
			var oynatici: AnimationPlayer = dusmanlar[did].find_child("AnimationPlayer", true, false) as AnimationPlayer
			var gecikme: float = oynatici.get_animation("olum").length if oynatici != null and oynatici.has_animation("olum") else 0.0
			if gecikme > 0.0:
				get_tree().create_timer(gecikme).timeout.connect(dusmanlar[did].queue_free)
			else:
				dusmanlar[did].queue_free()
			dusmanlar.erase(did)
			dusman_can_gorunum.erase(did)
			dusman_anim_durumu.erase(did)
			bekleyen_dusunce.erase(did)
			dusunce_gosterimleri.erase(did)
			dusunce_son_kod.erase(did)
	_dusunce_gosterimleri_guncelle()


# Uyarlandı: YOK — glue: yaratık düğümünü oyuncu modelinden eklem/kontrol bağı olmadan örnekler
func _yaratik_oyuncu_ornekle(tip: int) -> Node3D:
	var n: Node3D = yaratik_sahne.instantiate()
	var tip_olcegi: float = 0.88 if tip == 1 else 1.15
	if yaratik_sahne.resource_path == YARATIK_MODEL_YOLU:
		n.scale = Vector3.ONE * YARATIK_MODEL_BOY_OLCEGI * tip_olcegi
		n.rotation.y = PI
		var meshler: Array[Node] = n.find_children("*", "MeshInstance3D", true, false)
		if not meshler.is_empty():
			meshler[0].name = "Govde"
		_asset_cel_uygula(n, Color.ORANGE if tip == 1 else Color.RED)
		var oynatici: AnimationPlayer = n.find_child("AnimationPlayer", true, false) as AnimationPlayer
		if oynatici != null:
			oynatici.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
		var ton: Color = _soluklastir(Color.ORANGE if tip == 1 else Color.RED)
		for mesh_dugumu in meshler:
			var mesh: MeshInstance3D = mesh_dugumu as MeshInstance3D
			if mesh.material_override is ShaderMaterial:
				var cel_override: ShaderMaterial = mesh.material_override as ShaderMaterial
				cel_override.set_shader_parameter("tip_tonu", ton)
				cel_override.set_shader_parameter("tip_ton_orani", YARATIK_TIP_TON_ORANI)
			if mesh.mesh != null:
				for yuzey in mesh.mesh.get_surface_count():
					var yuzey_malzeme: Material = mesh.get_surface_override_material(yuzey)
					if yuzey_malzeme is ShaderMaterial:
						var cel_yuzey: ShaderMaterial = yuzey_malzeme as ShaderMaterial
						cel_yuzey.set_shader_parameter("tip_tonu", ton)
						cel_yuzey.set_shader_parameter("tip_ton_orani", YARATIK_TIP_TON_ORANI)
	else:
		n.scale = Vector3(0.88, 0.95, 0.88) if tip == 1 else Vector3(1.15, 1.15, 1.15)
		_boya(n, Color.ORANGE if tip == 1 else Color.RED)
	return n


# Uyarlandı: YOK — glue: kemikli yaratık kliplerini kısa karışımla oynatır
func _yaratik_animasyon_oynat(did: int, ad: String, dongu: bool, hiz: float) -> void:
	if not dusmanlar.has(did):
		return
	var oynatici: AnimationPlayer = dusmanlar[did].find_child("AnimationPlayer", true, false) as AnimationPlayer
	if oynatici == null or not oynatici.has_animation(ad):
		return
	if oynatici.current_animation == ad and oynatici.is_playing():
		oynatici.speed_scale = hiz
		return
	var klip: Animation = oynatici.get_animation(ad)
	klip.loop_mode = Animation.LOOP_LINEAR if dongu else Animation.LOOP_NONE
	oynatici.play(ad, YARATIK_ANIM_BLEND, hiz)
	if dusman_anim_durumu.has(did):
		dusman_anim_durumu[did]["tek_sefer"] = not dongu


# Uyarlandı: YOK — glue: ağ konum farkından idle/yürü döngüsünü ve yürüme hızını seçer
func _yaratik_animasyon_guncelle(did: int, dt: float) -> void:
	if dt <= 0.0 or not dusmanlar.has(did) or not dusman_anim_durumu.has(did):
		return
	var kayit: Dictionary = dusman_anim_durumu[did]
	var oynatici: AnimationPlayer = dusmanlar[did].find_child("AnimationPlayer", true, false) as AnimationPlayer
	if oynatici == null:
		return
	_yaratik_dik_tut(did)
	if bool(kayit.get("tek_sefer", false)) and oynatici.is_playing():
		_yaratik_yonunu_guncelle(did, Vector3.ZERO, dt)
		oynatici.advance(dt)
		return
	kayit["tek_sefer"] = false
	var onceki: Vector3 = kayit["onceki_konum"]
	var hareket_yonu: Vector3 = dusmanlar[did].position - onceki
	hareket_yonu.y = 0.0
	var hiz: float = hareket_yonu.length() / dt
	kayit["onceki_konum"] = dusmanlar[did].position
	_yaratik_yonunu_guncelle(did, hareket_yonu, dt)
	if hiz > 0.05:
		kayit["durma_suresi"] = 0.0
		_yaratik_animasyon_oynat(did, "yuru", true, clampf(hiz / 1.8, 0.6, 1.8))
	else:
		var durma_suresi: float = float(kayit.get("durma_suresi", 0.0)) + dt
		kayit["durma_suresi"] = durma_suresi
		if durma_suresi >= YARATIK_DURMA_ESIK_SN:
			_yaratik_animasyon_oynat(did, "idle", true, 1.0)
	oynatici.advance(dt)
	_yaratik_dik_tut(did)


func _yaratik_yonunu_guncelle(did: int, hareket_yonu: Vector3, dt: float) -> void:
	if not dusmanlar.has(did):
		return
	var n: Node3D = dusmanlar[did]
	var yon: Vector3 = hareket_yonu
	if yon.length_squared() <= 0.0025:
		var hedef: Node3D = _en_yakin_oyuncu(n.position)
		if hedef == null:
			return
		yon = hedef.position - n.position
	yon.y = 0.0
	if yon.length_squared() <= 0.000001:
		return
	var hedef_yaw: float = atan2(yon.x, yon.z)
	n.rotation.y = rotate_toward(n.rotation.y, hedef_yaw, YARATIK_DONUS_HIZI * dt)


func _yaratik_dik_tut(did: int) -> void:
	if not dusmanlar.has(did):
		return
	var n: Node3D = dusmanlar[did]
	var oynatici: AnimationPlayer = n.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if oynatici != null and oynatici.current_animation == "olum":
		return
	n.rotation = Vector3(0.0, n.rotation.y, 0.0)


# Uyarlandı: YOK — glue: yaratık can oranını cel malzeme parlaklık ve doygunluğuna yumuşakça uygular
func _yaratik_can_gorunum_guncelle(did: int, dt: float) -> void:
	if not dusmanlar.has(did) or not dusman_can_gorunum.has(did):
		return
	var kayit: Dictionary = dusman_can_gorunum[did]
	var hedef: float = float(kayit["hedef"])
	var mevcut: float = float(kayit["mevcut"])
	var parilti: float = float(kayit["parilti"])
	if dt > 0.0:
		mevcut = lerpf(mevcut, hedef, clampf(dt * 8.0, 0.0, 1.0))
		parilti = maxf(0.0, parilti - dt * 3.0)
		kayit["mevcut"] = mevcut
		kayit["parilti"] = parilti
	var parlaklik: float = lerpf(0.35, 1.0, mevcut) + parilti * 0.35
	var doygunluk: float = lerpf(0.25, 1.0, mevcut) + parilti * 0.25
	_dusman_malzeme_can_uygula(dusmanlar[did], parlaklik, doygunluk)


# Uyarlandı: YOK — glue: düğüm altındaki cel malzemelerine can parlaklık/doygunluk parametrelerini yazar
func _dusman_malzeme_can_uygula(n: Node, parlaklik: float, doygunluk: float) -> void:
	if n is MeshInstance3D:
		var m_dugumu: MeshInstance3D = n as MeshInstance3D
		if m_dugumu.material_override is ShaderMaterial:
			var sm: ShaderMaterial = m_dugumu.material_override as ShaderMaterial
			sm.set_shader_parameter("can_parlaklik", parlaklik)
			sm.set_shader_parameter("can_doygunluk", doygunluk)
		if m_dugumu.mesh != null:
			for yuzey in m_dugumu.mesh.get_surface_count():
				var yuzey_malzeme: Material = m_dugumu.get_surface_override_material(yuzey)
				if yuzey_malzeme is ShaderMaterial:
					(yuzey_malzeme as ShaderMaterial).set_shader_parameter("can_parlaklik", parlaklik)
					(yuzey_malzeme as ShaderMaterial).set_shader_parameter("can_doygunluk", doygunluk)
	for c in n.get_children():
		_dusman_malzeme_can_uygula(c, parlaklik, doygunluk)


# Uyarlandı: YOK — glue: istemci paketindeki uzak oyuncu hedeflerini karelik yumuşatma için saklar
func _oyuncu_hedeflerini_kaydet(ids: PackedInt32Array, konumlar: PackedVector3Array, yonler: PackedFloat32Array, yerel_id: int) -> void:
	var adet: int = mini(ids.size(), mini(konumlar.size(), yonler.size()))
	for i in adet:
		var id: int = ids[i]
		if id == yerel_id or not konumlar[i].is_finite() or not is_finite(yonler[i]):
			continue
		if not oyuncular.has(id):
			_oyuncu_ekle(id)
		oyuncu_hedefleri[id] = {"konum": konumlar[i], "yon": yonler[i]}


# Uyarlandı: YOK — glue: istemcide uzak oyuncuları her kare son ağ hedefine 15/sn oranla yaklaştırır
func _oyuncu_hedeflerini_uygula(dt: float) -> void:
	var oran: float = clampf(15.0 * dt, 0.0, 1.0)
	var yerel_id: int = multiplayer.get_unique_id()
	for id in oyuncu_hedefleri:
		if int(id) == yerel_id or not oyuncular.has(id):
			continue
		var hedef: Dictionary = oyuncu_hedefleri[id]
		var oyuncu: Node3D = oyuncular[id]
		oyuncu.position = oyuncu.position.lerp(hedef.konum, oran)
		oyuncu.rotation.y = float(hedef.yon)


# Uyarlandı: YOK — glue: istemci kendi oyuncusunu korur, uzak oyuncuları durum paketine doğru yumuşatır
func _oyuncu_durum_uygula(ids: PackedInt32Array, konumlar: PackedVector3Array, yonler: PackedFloat32Array, yerel_id: int, dt: float) -> void:
	var adet: int = mini(ids.size(), mini(konumlar.size(), yonler.size()))
	var oran: float = clampf(15.0 * dt, 0.0, 1.0)
	for i in adet:
		var id: int = ids[i]
		if id == yerel_id or not konumlar[i].is_finite() or not is_finite(yonler[i]):
			continue
		if not oyuncular.has(id):
			_oyuncu_ekle(id)
		var oyuncu: Node3D = oyuncular[id]
		oyuncu.position = oyuncu.position.lerp(konumlar[i], oran)
		oyuncu.rotation.y = yonler[i]


## Kılıç ucu çizilen çizgiyi baştan sona takip eder (her ekranda aynı).
@rpc("authority", "reliable", "call_local")
# Uyarlandı: YOK — glue: isteğe bağlı sure parametresi (normal/hiper savur 0,3 sn); verilmezse mevcut uzunluk tabanlı süre
func savur(id: int, noktalar: PackedVector3Array, sure: float = -1.0) -> void:
	if not anim.has(id):
		return
	var a: Dictionary = anim[id]
	var uzunluk := 0.0
	for i in noktalar.size() - 1:
		uzunluk += noktalar[i].distance_to(noktalar[i + 1])
	a.kesim = noktalar
	a.kesim_sure = sure if sure > 0.0 else clampf(uzunluk / KESIM_HIZ, 0.12, 0.5)
	a.kesim_t = 0.0
	if ses != null:
		var ses_konumu: Vector3 = oyuncular[id].position if oyuncular.has(id) else Vector3.ZERO
		ses.oynat("kilic_savur", ses_konumu)
	_trail_uret(id, noktalar)

@rpc("authority", "reliable", "call_local")
func olum_goster(event_id: int, dusman_id: int, aci: float, konum: Vector3) -> void:
	if not _event_ilk_uygulama(event_id):
		return
	if ses != null:
		ses.oynat("yaratik_olum", konum)
	if ozellikler.death_split:
		_olum_parcala(dusman_id, aci, konum)


@rpc("authority", "reliable", "call_local")
func isabet_goster(event_id: int, konum: Vector3) -> void:
	if not _event_ilk_uygulama(event_id):
		return
	if ses != null:
		ses.oynat("kilic_isabet", konum)
	_hit_stop_baslat(0.05)
	_sarsinti_ekle(0.12, 0.08)
	if ozellikler.particles:
		_fx_mesh("spark", konum + Vector3.UP, Color.WHITE, 2, 0.12)


func _ses_yayinla(olay: String, konum: Vector3) -> void:
	event_sirasi += 1
	if test_modu:
		ses_goster(event_sirasi, olay, konum)
		return
	ses_goster.rpc(event_sirasi, olay, konum)


@rpc("authority", "reliable", "call_local")
func ses_goster(event_id: int, olay: String, konum: Vector3) -> void:
	if not _event_ilk_uygulama(event_id):
		return
	if ses != null:
		if olay == "oyuncu_olum":
			ses.bir_kez_oynat("oyuncu_olum", olay, _yerel_oyuncu_konumu())
		else:
			ses.oynat(olay, konum)


func _yerel_oyuncu_konumu() -> Vector3:
	var yerel_id: int = _yerel_id()
	if oyuncular.has(yerel_id):
		return (oyuncular[yerel_id] as Node3D).position
	if not oyuncular.is_empty():
		return (oyuncular.values()[0] as Node3D).position
	return Vector3.ZERO


func _event_ilk_uygulama(event_id: int) -> bool:
	if uygulanan_eventler.has(event_id):
		return false
	uygulanan_eventler[event_id] = true
	uygulanan_event_sirasi.append(event_id)
	if uygulanan_event_sirasi.size() > EVENT_DEDUP_LIMIT:
		uygulanan_eventler.erase(uygulanan_event_sirasi.pop_front())
	print("VISUAL_EVENT_APPLIED event=%d source=authority" % event_id)
	return true


func _fx_mesh(tip: String, konum: Vector3, renk: Color, oncelik: int, sure: float) -> MeshInstance3D:
	var aktif: Array = fx_kayitlari[tip]
	var karar: Dictionary = efekt_butcesi.butce_karari(tip, aktif, oncelik, 0)
	if karar.log != "":
		print(karar.log)
	if karar.karar == "DROP":
		return null
	var dugum: MeshInstance3D
	if karar.karar == "RECYCLE_OLDEST":
		var eski: Dictionary = aktif[karar.index]
		dugum = eski.node
		_tween_durdur(dugum)
		aktif.remove_at(karar.index)
	elif not fx_bos[tip].is_empty():
		dugum = fx_bos[tip].pop_back()
	else:
		dugum = MeshInstance3D.new()
		dugum.mesh = BoxMesh.new()
		add_child(dugum)
	dugum.visible = true
	dugum.position = konum
	dugum.scale = Vector3(0.12, 0.12, 0.12)
	dugum.material_override = _duz_malzeme(renk)
	aktif.append({"node": dugum, "yas": fx_yas, "oncelik": oncelik, "bitis": fx_yas + sure})
	fx_kayitlari[tip] = aktif
	return dugum

# Uyarlandı: saltmire-juice/addons/saltmire_juice/damage_number.gd (MIT) — tween'i havuzdan alınan efekt düğümüne bağlar
func _olum_parcala(_dusman_id: int, aci: float, konum: Vector3) -> int:
	var aktif: Array = fx_kayitlari.death_piece
	var atomik: Dictionary = efekt_butcesi.olum_parcasi_karari(aktif.size())
	if atomik.log != "":
		print(atomik.log)
	if atomik.karar == "DROP" or atomik.adet != 2:
		return 0
	for indeks in range(int(atomik.geri_donustur) - 1, -1, -1):
		var eski: Dictionary = aktif[indeks]
		_tween_durdur(eski.node)
		eski.node.visible = false
		fx_bos.death_piece.append(eski.node)
		aktif.remove_at(indeks)
	fx_kayitlari.death_piece = aktif
	var yon := Vector3(cos(aci), 0.25, sin(aci)).normalized()
	var uretilen := 0
	for isaret in [-1.0, 1.0]:
		var parca: MeshInstance3D = _fx_mesh("death_piece", konum + Vector3.UP * 0.5, Color(0.9, 0.25, 0.15), 4, 1.0)
		if parca == null:
			# Atomik rezervasyon sonrasında bu dal yalnız beklenmeyen üretim hatasıdır;
			# o ana kadar oluşturulan parçaları da geri al.
			for i in uretilen:
				var kayit: Dictionary = fx_kayitlari.death_piece.pop_back()
				_tween_durdur(kayit.node)
				kayit.node.visible = false
				fx_bos.death_piece.append(kayit.node)
			return 0
		parca.scale = Vector3(0.35, 0.35, 0.35)
		var tween: Tween = parca.create_tween()
		fx_tweenleri[parca.get_instance_id()] = tween
		tween.tween_property(parca, "position", parca.position + yon * isaret * 1.2, 1.0)
		uretilen += 1
	return uretilen


func _tween_durdur(dugum: Node) -> void:
	var anahtar := dugum.get_instance_id()
	if fx_tweenleri.has(anahtar):
		var tween: Tween = fx_tweenleri[anahtar]
		if tween.is_valid():
			tween.kill()
		fx_tweenleri.erase(anahtar)


func _fx_temizle() -> void:
	for tip in fx_kayitlari.keys():
		var aktif: Array = fx_kayitlari[tip]
		for i in range(aktif.size() - 1, -1, -1):
			var kayit: Dictionary = aktif[i]
			if kayit.bitis <= fx_yas:
				var dugum: MeshInstance3D = kayit.node
				_tween_durdur(dugum)
				dugum.visible = false
				fx_bos[tip].append(dugum)
				aktif.remove_at(i)
		fx_kayitlari[tip] = aktif
	for oyuncu_id in trail_kayitlari.keys():
		var izler: Array = trail_kayitlari[oyuncu_id]
		for i in range(izler.size() - 1, -1, -1):
			var kayit: Dictionary = izler[i]
			if kayit.bitis <= fx_yas:
				var dugum: MeshInstance3D = kayit.node
				dugum.visible = false
				fx_bos.trail.append(dugum)
				izler.remove_at(i)
		trail_kayitlari[oyuncu_id] = izler


# Uyarlandı: YOK — glue: pencere kapanışı ve sahneye eklenmemiş örneklerin silinmesi için ortak temizliği çağırır
func _notification(ne: int) -> void:
	if ne == NOTIFICATION_WM_CLOSE_REQUEST and is_inside_tree():
		_kaynaklari_temizle()
		get_tree().quit()
	elif ne == NOTIFICATION_PREDELETE:
		_kaynaklari_temizle()


# Uyarlandı: YOK — glue: ana sahne ağaçtan ayrılırken ortak kapanış temizliğini çağırır
func _exit_tree() -> void:
	_kaynaklari_temizle()


# Uyarlandı: saltmire-juice/addons/saltmire_juice/juice.gd (MIT) — etkin tween'leri durdurup tutulan kayıtları bırakma kalıbını kapanışa uyarlar
func _kaynaklari_temizle() -> void:
	if temizlendi:
		return
	temizlendi = true
	if is_inside_tree():
		set_process(false)
		if not test_modu:
			var peer := multiplayer.multiplayer_peer
			if peer is ENetMultiplayerPeer:
				(peer as ENetMultiplayerPeer).close()
				multiplayer.multiplayer_peer = null
	for tween in fx_tweenleri.values():
		if tween is Tween and tween.is_valid():
			tween.kill()
	fx_tweenleri.clear()
	if is_instance_valid(kamera):
		_sarsinti_temizle()
	for liste in fx_kayitlari.values():
		liste.clear()
	for liste in fx_bos.values():
		liste.clear()
	trail_kayitlari.clear()
	anim.clear()
	oyuncular.clear()
	dusmanlar.clear()
	sunucu_dusman.clear()
	uygulanan_eventler.clear()
	uygulanan_event_sirasi.clear()
	dovus_durumlari.clear()
	konum_durumlari.clear()
	oyuncu_sahne = null
	katana_sahne = null
	arena_sahne = null
	dusman_sahneleri.clear()
	kamera_mantigi = null
	efekt_butcesi = null
	varlik_secimi = null
