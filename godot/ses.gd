extends Node

const HAVUZ_SINIRI := 24
const HIRILTI_ESZAMANLI_SINIR := 3
const SES_KLASORU := "res://assets/ses"

var varyantlar: Dictionary = {}
var son_varyant: Dictionary = {}
var havuz: Array[AudioStreamPlayer3D] = []
var kullanma_sirasi: Dictionary = {}
var sira := 0
var adim_sayaclari: Dictionary = {}
var calim_sayilari: Dictionary = {}
var tek_seferlikler: Dictionary = {}
var ortam: AudioStreamPlayer
var basliksiz: bool = DisplayServer.get_name() == "headless"
var temizlendi := false
var rastgele: RandomNumberGenerator = RandomNumberGenerator.new()
var mantiksal_saat := 0.0

func _ready() -> void:
	varyantlari_yukle()
	ortami_baslat()

func _process(delta: float) -> void:
	zamani_ilerlet(delta)

# Başsız modda oynatıcı gerçekte çalmaz; mantıksal süre bu sayaçla takip edilir.
func zamani_ilerlet(sn: float) -> void:
	mantiksal_saat += sn

# Uyarlandı: insideout-andrew/godot-audio-manager (MIT) — sınırlı oynatıcı havuzu ve yeniden kullanım fikri.
func varyantlari_yukle() -> void:
	varyantlar.clear()
	# DirAccess paketlenmiş oyunda .wav'ı değil .import dosyasını gösterir; ResourceLoader.list_directory ise yüklenebilir adları verir.
	var dosyalar: PackedStringArray = ResourceLoader.list_directory(SES_KLASORU)
	dosyalar.sort()
	for dosya in dosyalar:
		var olay: String = olay_adi(dosya)
		if olay.is_empty():
			continue
		var akis: AudioStream = load("%s/%s" % [SES_KLASORU, dosya]) as AudioStream
		if akis != null:
			if not varyantlar.has(olay):
				varyantlar[olay] = []
			(varyantlar[olay] as Array).append(akis)

# "olay_N.wav" adından olay adını çıkarır; uymayan ad için "" döner.
static func olay_adi(dosya: String) -> String:
	if not dosya.ends_with(".wav"):
		return ""
	var taban: String = dosya.get_basename()
	var ayirac: int = taban.rfind("_")
	if ayirac <= 0 or not taban.substr(ayirac + 1).is_valid_int():
		return ""
	return taban.substr(0, ayirac)

func oynat(olay: String, konum: Vector3 = Vector3.ZERO) -> bool:
	var secenekler: Array = varyantlar.get(olay, [])
	if secenekler.is_empty():
		return false
	if olay == "yaratik_hirilti" and etkin_sayisi(olay) >= HIRILTI_ESZAMANLI_SINIR:
		return false
	var indis: int = rastgele.randi_range(0, secenekler.size() - 1)
	if secenekler.size() > 1 and indis == int(son_varyant.get(olay, -1)):
		indis = (indis + 1 + rastgele.randi_range(0, secenekler.size() - 2)) % secenekler.size()
	son_varyant[olay] = indis
	var oynatici: AudioStreamPlayer3D = _oynatici_al()
	oynatici.stream = secenekler[indis] as AudioStream
	oynatici.position = konum
	oynatici.pitch_scale = rastgele.randf_range(0.95, 1.05)
	oynatici.set_meta("olay", olay)
	sira += 1
	kullanma_sirasi[oynatici] = sira
	calim_sayilari[olay] = int(calim_sayilari.get(olay, 0)) + 1
	if basliksiz:
		oynatici.set_meta("mantiksal_etkin", true)
		oynatici.set_meta("mantiksal_bitis", mantiksal_saat + (secenekler[indis] as AudioStream).get_length() / maxf(oynatici.pitch_scale, 0.01))
	else:
		oynatici.play()
	return true

func bir_kez_oynat(anahtar: String, olay: String, konum: Vector3 = Vector3.ZERO) -> bool:
	if tek_seferlikler.has(anahtar):
		return false
	tek_seferlikler[anahtar] = true
	return oynat(olay, konum)

func bir_kez_sifirla(anahtar: String) -> void:
	tek_seferlikler.erase(anahtar)

func _oynatici_al() -> AudioStreamPlayer3D:
	for oynatici in havuz:
		if not _oynatici_etkin(oynatici):
			return oynatici
	if havuz.size() < HAVUZ_SINIRI:
		var yeni := AudioStreamPlayer3D.new()
		add_child(yeni)
		havuz.append(yeni)
		kullanma_sirasi[yeni] = 0
		return yeni
	var en_eski: AudioStreamPlayer3D = havuz[0]
	for oynatici in havuz:
		if int(kullanma_sirasi.get(oynatici, 0)) < int(kullanma_sirasi.get(en_eski, 0)):
			en_eski = oynatici
	en_eski.stop()
	en_eski.set_meta("mantiksal_etkin", false)
	return en_eski

func _oynatici_etkin(oynatici: AudioStreamPlayer3D) -> bool:
	if not basliksiz:
		return oynatici.playing
	return bool(oynatici.get_meta("mantiksal_etkin", false)) and mantiksal_saat < float(oynatici.get_meta("mantiksal_bitis", 0.0))

func etkin_sayisi(olay: String) -> int:
	var toplam := 0
	for oynatici in havuz:
		if _oynatici_etkin(oynatici) and String(oynatici.get_meta("olay", "")) == olay:
			toplam += 1
	return toplam

func oyuncu_adimi(id: int, hareketli: bool, kosuyor: bool, konum: Vector3, dt: float) -> void:
	if not hareketli:
		adim_sayaclari[id] = 0.0
		return
	var kalan: float = float(adim_sayaclari.get(id, 0.0)) - dt
	if kalan <= 0.0:
		oynat("ayak_tas", konum)
		kalan = 0.28 if kosuyor else 0.46
	adim_sayaclari[id] = kalan

func ortami_baslat() -> void:
	if basliksiz:
		return
	var yol: String = "%s/ortam_ruzgar_gece.ogg" % SES_KLASORU
	if not ResourceLoader.exists(yol):
		return
	ortam = AudioStreamPlayer.new()
	ortam.volume_db = -22.0
	ortam.stream = load(yol) as AudioStream
	if ortam.stream != null:
		ortam.stream.loop = true
	add_child(ortam)
	ortam.play()

func _exit_tree() -> void:
	_temizle()

func _notification(ne: int) -> void:
	if ne == NOTIFICATION_PREDELETE:
		_temizle()

# Uyarlandı: insideout-andrew/godot-audio-manager (MIT) — oynatıcı yaşam döngüsü kapanışta durdurulur ve stream referansları bırakılır.
func _temizle() -> void:
	if temizlendi:
		return
	temizlendi = true
	if is_instance_valid(ortam):
		ortam.stop()
		ortam.stream = null
	ortam = null
	for oynatici in havuz:
		if is_instance_valid(oynatici):
			oynatici.stop()
			oynatici.stream = null
			oynatici.set_meta("mantiksal_etkin", false)
	havuz.clear()
	kullanma_sirasi.clear()
	varyantlar.clear()
	son_varyant.clear()
