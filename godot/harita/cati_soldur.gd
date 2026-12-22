extends Node3D

const GECIS_SURESI: float = 0.3

@onready var cati: Node3D = $Cati
@onready var ic: Area3D = $Ic

var _meshler: Array[MeshInstance3D] = []
var _gecis: Tween
var _iceridekiler: Dictionary = {}
var _ozgun_malzemeler: Dictionary = {}


func _ready() -> void:
	_meshleri_hazirla(cati)
	ic.body_entered.connect(_govde_girdi)
	ic.body_exited.connect(_govde_cikti)
	ic.area_entered.connect(_alan_girdi)
	ic.area_exited.connect(_alan_cikti)


func _meshleri_hazirla(dugum: Node) -> void:
	for cocuk in dugum.get_children():
		if cocuk is MeshInstance3D:
			var mesh_dugumu: MeshInstance3D = cocuk as MeshInstance3D
			_meshler.append(mesh_dugumu)
			var yuzeyler: Array[Material] = []
			if mesh_dugumu.mesh != null:
				for yuzey in mesh_dugumu.mesh.get_surface_count():
					yuzeyler.append(mesh_dugumu.get_surface_override_material(yuzey))
			_ozgun_malzemeler[mesh_dugumu] = {"material_override": mesh_dugumu.material_override, "yuzeyler": yuzeyler, "gorunur": mesh_dugumu.visible}
			if mesh_dugumu.material_override != null:
				mesh_dugumu.material_override = mesh_dugumu.material_override.duplicate()
				_malzeme_saydam_hazirla(mesh_dugumu.material_override)
			if mesh_dugumu.mesh == null:
				_meshleri_hazirla(cocuk)
				continue
			for yuzey in mesh_dugumu.mesh.get_surface_count():
				var malzeme: Material = mesh_dugumu.get_active_material(yuzey)
				if malzeme == null:
					malzeme = StandardMaterial3D.new()
				else:
					malzeme = malzeme.duplicate()
				_malzeme_saydam_hazirla(malzeme)
				mesh_dugumu.set_surface_override_material(yuzey, malzeme)
		_meshleri_hazirla(cocuk)


func _malzeme_saydam_hazirla(malzeme: Material) -> void:
	if malzeme is BaseMaterial3D:
		(malzeme as BaseMaterial3D).transparency = BaseMaterial3D.TRANSPARENCY_ALPHA


func _yerel_oyuncu(dugum: Node) -> bool:
	return dugum.is_in_group("yerel_oyuncu") or bool(dugum.get_meta("yerel_oyuncu", false))


# Cikista yuzey override malzemelerini bosalt: aksi halde motor, serbest kalan
# malzemeye ait ornek gorunumunu (dummy/headless) "material is null" hatasiyla bildirir.
func _exit_tree() -> void:
	if _gecis != null and _gecis.is_valid():
		_gecis.kill()
	_gecis = null
	for mesh_dugumu in _meshler:
		if not is_instance_valid(mesh_dugumu):
			continue
		var ozgun: Dictionary = _ozgun_malzemeler.get(mesh_dugumu, {})
		mesh_dugumu.visible = bool(ozgun.get("gorunur", true))
		mesh_dugumu.material_override = ozgun.get("material_override") as Material
		if mesh_dugumu.mesh == null:
			continue
		var yuzeyler: Array = ozgun.get("yuzeyler", [])
		for yuzey in mesh_dugumu.mesh.get_surface_count():
			var malzeme: Material = yuzeyler[yuzey] as Material if yuzey < yuzeyler.size() else null
			mesh_dugumu.set_surface_override_material(yuzey, malzeme)
	_meshler.clear()
	_ozgun_malzemeler.clear()
	_iceridekiler.clear()


func _govde_girdi(govde: Node3D) -> void:
	if _yerel_oyuncu(govde):
		_iceridekiler[govde.get_instance_id()] = govde
		if _iceridekiler.size() == 1:
			_catiyi_ayarla(0.0)


func _govde_cikti(govde: Node3D) -> void:
	if _yerel_oyuncu(govde):
		_iceridekiler.erase(govde.get_instance_id())
		if _iceridekiler.is_empty():
			_catiyi_ayarla(1.0)


func _alan_girdi(alan: Area3D) -> void:
	_govde_girdi(alan)


func _alan_cikti(alan: Area3D) -> void:
	_govde_cikti(alan)


func _catiyi_ayarla(hedef: float) -> void:
	if _gecis != null and _gecis.is_valid():
		_gecis.kill()
	for mesh_dugumu in _meshler:
		mesh_dugumu.visible = true
	var baslangic: float = _mevcut_alpha()
	_gecis = create_tween()
	_gecis.tween_method(_alpha_uygula, baslangic, hedef, GECIS_SURESI)
	if is_zero_approx(hedef):
		_gecis.tween_callback(_catiyi_gizle)


func _mevcut_alpha() -> float:
	if _meshler.is_empty():
		return 1.0
	var malzeme: Material = _meshler[0].material_override
	if malzeme == null and _meshler[0].mesh != null and _meshler[0].mesh.get_surface_count() > 0:
		malzeme = _meshler[0].get_active_material(0)
	if malzeme is StandardMaterial3D:
		return (malzeme as StandardMaterial3D).albedo_color.a
	if malzeme is ShaderMaterial:
		return float((malzeme as ShaderMaterial).get_shader_parameter("alpha"))
	return 1.0


func _alpha_uygula(alpha: float) -> void:
	for mesh_dugumu in _meshler:
		_malzeme_alpha_uygula(mesh_dugumu.material_override, alpha)
		if mesh_dugumu.mesh == null:
			continue
		for yuzey in mesh_dugumu.mesh.get_surface_count():
			var malzeme: Material = mesh_dugumu.get_active_material(yuzey)
			_malzeme_alpha_uygula(malzeme, alpha)


func _malzeme_alpha_uygula(malzeme: Material, alpha: float) -> void:
	if malzeme is StandardMaterial3D:
		var standart: StandardMaterial3D = malzeme as StandardMaterial3D
		var renk: Color = standart.albedo_color
		renk.a = alpha
		standart.albedo_color = renk
	elif malzeme is ShaderMaterial:
		(malzeme as ShaderMaterial).set_shader_parameter("alpha", alpha)


func _catiyi_gizle() -> void:
	for mesh_dugumu in _meshler:
		mesh_dugumu.visible = false
