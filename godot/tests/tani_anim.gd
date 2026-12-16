extends SceneTree

const MODEL_YOLU := "res://assets/yaratik_samuray.glb"
const BACAK_ADAYLARI: Array[String] = ["mixamorig:LeftUpLeg", "LeftUpLeg", "mixamorig_LeftUpLeg"]

func _initialize() -> void:
	call_deferred("_calistir")

func _calistir() -> void:
	var kaynak: Resource = load(MODEL_YOLU)
	if not kaynak is PackedScene:
		_tani("MODEL_YUKLENEMEDI yol=%s" % MODEL_YOLU)
		quit(1)
		return
	var model: Node = (kaynak as PackedScene).instantiate()
	root.add_child(model)
	_tani("DOGRUDAN model=%s" % MODEL_YOLU)
	_agaci_tanit(model)
	var oynatici: AnimationPlayer = model.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if oynatici != null:
		_izleri_tanit(oynatici, "yuru")
		await _pozu_olc(model, oynatici, "yuru", "DOGRUDAN")
	model.queue_free()
	await process_frame
	await _oyun_yolunu_tanit()
	await _donguyu_tanit()
	quit()

func _agaci_tanit(kok: Node) -> void:
	var iskeletler: Array[Node] = kok.find_children("*", "Skeleton3D", true, false)
	for aday in iskeletler:
		var iskelet: Skeleton3D = aday as Skeleton3D
		var adlar: Array[String] = []
		for i in mini(8, iskelet.get_bone_count()):
			adlar.append(iskelet.get_bone_name(i))
		_tani("SKELETON yol=%s kemik_sayisi=%d ilk8=%s" % [kok.get_path_to(iskelet), iskelet.get_bone_count(), str(adlar)])
	var oynaticilar: Array[Node] = kok.find_children("*", "AnimationPlayer", true, false)
	for aday in oynaticilar:
		var oynatici: AnimationPlayer = aday as AnimationPlayer
		_tani("ANIMATION_PLAYER yol=%s root_node=%s active=%s playback_process_mode=%d animasyonlar=%s" % [kok.get_path_to(oynatici), oynatici.root_node, oynatici.active, oynatici.playback_process_mode, str(oynatici.get_animation_list())])
	var agaclar: Array[Node] = kok.find_children("*", "AnimationTree", true, false)
	_tani("ANIMATION_TREE var=%s yollar=%s" % [not agaclar.is_empty(), str(_yollar(kok, agaclar))])

func _izleri_tanit(oynatici: AnimationPlayer, animasyon_adi: String) -> void:
	if not oynatici.has_animation(animasyon_adi):
		_tani("IZ animasyon=%s yok" % animasyon_adi)
		return
	var animasyon: Animation = oynatici.get_animation(animasyon_adi)
	var kok: Node = oynatici.get_node_or_null(oynatici.root_node)
	_tani("IZ_KOK animation_player=%s root_cozuldu=%s" % [oynatici.get_path(), kok != null])
	for i in mini(8, animasyon.get_track_count()):
		var yol: NodePath = animasyon.track_get_path(i)
		var dugum_yolu: NodePath = NodePath(yol.get_concatenated_names())
		var hedef: Node = kok.get_node_or_null(dugum_yolu) if kok != null else null
		var kemik_adi := ""
		if yol.get_subname_count() > 0:
			kemik_adi = yol.get_subname(0)
		var kemik: int = (hedef as Skeleton3D).find_bone(kemik_adi) if hedef is Skeleton3D and not kemik_adi.is_empty() else -1
		_tani("IZ no=%d path=%s tip=%d dugum=%s kemik_adi=%s kemik=%d" % [i, yol, animasyon.track_get_type(i), hedef != null, kemik_adi, kemik])

func _pozu_olc(kok: Node, oynatici: AnimationPlayer, animasyon_adi: String, etiket: String) -> void:
	var iskelet: Skeleton3D = kok.find_child("Skeleton3D", true, false) as Skeleton3D
	if iskelet == null or not oynatici.has_animation(animasyon_adi):
		_tani("POZ etiket=%s animasyon=%s olculemedi" % [etiket, animasyon_adi])
		return
	var kemik: int = _bacak_bul(iskelet)
	if kemik < 0:
		_tani("POZ etiket=%s animasyon=%s LeftUpLeg_bulunamadi" % [etiket, animasyon_adi])
		return
	oynatici.play(animasyon_adi)
	var once: Quaternion = iskelet.get_bone_pose_rotation(kemik)
	for _i in 10:
		await process_frame
	var on_kare: Quaternion = iskelet.get_bone_pose_rotation(kemik)
	oynatici.advance(0.5)
	var sonra: Quaternion = iskelet.get_bone_pose_rotation(kemik)
	_tani("POZ etiket=%s animasyon=%s kemik=%s index=%d once=%s on_kare=%s advance_05=%s aci_once_son=%.6f" % [etiket, animasyon_adi, iskelet.get_bone_name(kemik), kemik, once, on_kare, sonra, once.angle_to(sonra)])

func _oyun_yolunu_tanit() -> void:
	var ana_kaynak: Resource = load("res://main.tscn")
	if not ana_kaynak is PackedScene:
		_tani("OYUN main.tscn yuklenemedi")
		return
	var ana: Node = (ana_kaynak as PackedScene).instantiate()
	if ana.has_method("_varliklari_yukle"):
		ana.call("_varliklari_yukle")
	var secilen: Variant = ana.get("yaratik_sahne")
	_tani("OYUN model_nasil_ekleniyor=_yaratik_oyuncu_ornekle instantiate=true duplicate=false kaynak=%s" % ((secilen as PackedScene).resource_path if secilen is PackedScene else "null"))
	var yaratik_var: Variant = ana.call("_yaratik_oyuncu_ornekle", 0) if ana.has_method("_yaratik_oyuncu_ornekle") else null
	if not yaratik_var is Node3D:
		_tani("OYUN yaratik_olusturulamadi")
		ana.free()
		return
	var yaratik: Node3D = yaratik_var as Node3D
	root.add_child(yaratik)
	_agaci_tanit(yaratik)
	var oynatici: AnimationPlayer = yaratik.find_child("AnimationPlayer", true, false) as AnimationPlayer
	_tani("OYUN oynatilan_animation_player=%s baska_oynatici_sayisi=%d" % [yaratik.get_path_to(oynatici) if oynatici != null else NodePath(), yaratik.find_children("*", "AnimationPlayer", true, false).size()])
	if oynatici != null:
		await _pozu_olc(yaratik, oynatici, "yuru", "OYUN")
	ana.free()
	await process_frame

func _donguyu_tanit() -> void:
	var ana_kaynak: Resource = load("res://main.tscn")
	if not ana_kaynak is PackedScene:
		return
	var ana: Node = (ana_kaynak as PackedScene).instantiate()
	root.add_child(ana)
	ana.set_process(false)
	ana.call("_varliklari_yukle")
	ana.call("durum", PackedInt32Array([1]), PackedVector3Array([Vector3.ZERO]), PackedByteArray([0]), 10, 0, 1, {})
	var yaratik: Node3D = ana.get("dusmanlar")[1] as Node3D
	var oynatici: AnimationPlayer = yaratik.find_child("AnimationPlayer", true, false) as AnimationPlayer
	var iskelet: Skeleton3D = yaratik.find_child("Skeleton3D", true, false) as Skeleton3D
	var bacak: int = _bacak_bul(iskelet)
	for kare in 60:
		yaratik.position.x += 0.03
		ana.call("_process", 1.0 / 60.0)
		if (kare + 1) % 10 == 0:
			var poz: Quaternion = iskelet.get_bone_pose_rotation(bacak)
			_tani("DONGU kare=%d animasyon=%s konum=%.6f oynuyor=%s LeftUpLeg=%s" % [kare + 1, oynatici.current_animation, oynatici.current_animation_position, oynatici.is_playing(), poz])
	ana.queue_free()
	await process_frame

func _bacak_bul(iskelet: Skeleton3D) -> int:
	for ad in BACAK_ADAYLARI:
		var index: int = iskelet.find_bone(ad)
		if index >= 0:
			return index
	for i in iskelet.get_bone_count():
		if "leftupleg" in iskelet.get_bone_name(i).to_lower().replace(":", "").replace("_", ""):
			return i
	return -1

func _yollar(kok: Node, dugumler: Array[Node]) -> Array[String]:
	var sonuc: Array[String] = []
	for dugum in dugumler:
		sonuc.append(str(kok.get_path_to(dugum)))
	return sonuc

func _tani(metin: String) -> void:
	print("TANI " + metin)
