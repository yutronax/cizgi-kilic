extends RefCounted

const FARE_HASSASIYET := 0.0025      # rad / piksel (yatay fare -> karakter yaw)
const FOKUS_ILERI := 1.5             # kamera odağı karakterin önünde: karakter ekranın alt kısmında kalır

func kenar_bilgisi(konum: Vector2, apotem: float) -> Dictionary:
	var mesafeler: Array[float] = []
	for i in 8:
		var aci: float = i * PI / 4.0
		mesafeler.append(apotem - konum.dot(Vector2(cos(aci), sin(aci))))
	var sirali: Array = []
	for i in mesafeler.size():
		sirali.append({"mesafe": mesafeler[i], "indeks": i})
	sirali.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.mesafe < b.mesafe)
	var ilk: Dictionary = sirali[0]
	var ikinci: Dictionary = sirali[1]
	var fark: int = absi(int(ilk.indeks) - int(ikinci.indeks))
	var komsu: bool = fark == 1 or fark == 7
	var komsu_iki: Array = [ilk.mesafe, ikinci.mesafe]
	return {"mesafeler": mesafeler, "en_yakin": ilk.mesafe, "komsu_iki": komsu_iki, "kose": komsu and ikinci.mesafe <= 2.5}

# Uyarlandı: YOK — glue: taban eğim 70° (CENTER); kenarda 85°'e yükselir (histerezis aynı)
func kamera_hedefi(konum: Vector2, onceki_mod: String, apotem: float) -> Dictionary:
	var bilgi: Dictionary = kenar_bilgisi(konum, apotem)
	var mesafe: float = bilgi.en_yakin
	var mod: String = onceki_mod
	var log: String = ""
	if onceki_mod == "CENTER":
		if mesafe <= 5.0:
			mod = "EDGE"
			log = "CAMERA_MODE edge_enter distance=%.2f" % mesafe
	else:
		if mesafe > 5.75:
			mod = "CENTER"
			log = "CAMERA_MODE edge_exit distance=%.2f" % mesafe
		elif mesafe > 5.0:
			log = "CAMERA_HYSTERESIS hold=%s distance=%.2f" % [onceki_mod, mesafe]
	if mod != "CENTER" and (mesafe <= 2.5 or bilgi.kose):
		mod = "TOP_DOWN"
	if mod == "CENTER":
		return {"mod": mod, "yukseklik": 10.0, "pitch": 70.0, "fov": 58.0, "mesafe": mesafe, "log": log}
	var yakinlik: float = clampf((5.0 - mesafe) / 2.5, 0.0, 1.0)
	return {"mod": mod, "yukseklik": lerpf(10.0, 16.0, yakinlik), "pitch": lerpf(70.0, 85.0, yakinlik), "fov": lerpf(58.0, 68.0, yakinlik), "mesafe": mesafe, "kose": bilgi.kose, "log": log}

# Uyarlandı: phantom-camera/addons/phantom_camera/examples/scripts/3D/player_controller_third_person.gd (MIT) — yatay fare hareketini yaw'a çevirme (rotation.y -= relative.x * hassasiyet)
func fare_yaw(yaw: float, rel_x: float) -> float:
	return yaw - rel_x * FARE_HASSASIYET


# Uyarlandı: YOK — glue: girdi vektörünü (W=-Z) karakter yaw'ına göre dünyaya çevirir; W karakterin önüne yürütür
func dunya_hareket(girdi: Vector3, yaw: float) -> Vector3:
	return girdi.rotated(Vector3.UP, yaw)


# Uyarlandı: YOK — glue: kamera konumu odağın arkasında (ileri = karakter yatay ileri yönü), yükseklik yukarıda
func kamera_konumu(odak: Vector3, ileri: Vector3, yatay: float, yukseklik: float) -> Vector3:
	return odak - ileri * yatay + Vector3.UP * yukseklik


# Uyarlandı: YOK — glue: kadraj odağı karakter gövdesinin biraz üstü
func kadraj_odagi(oyuncu: Vector3) -> Vector3:
	return oyuncu + Vector3.UP * 0.8

func kamera_yatay_uzaklik(yukseklik: float, pitch: float, kose: bool) -> float:
	if kose:
		return 0.5
	return yukseklik / maxf(tan(deg_to_rad(pitch)), 0.01)

func gecis_ornekle(baslangic: Dictionary, hedef: Dictionary, gecen: float, sure: float) -> Dictionary:
	var t: float = clampf(gecen / maxf(sure, 0.0001), 0.0, 1.0)
	var eased: float = 1.0 - pow(1.0 - t, 3.0)
	return {"yukseklik": lerpf(baslangic.yukseklik, hedef.yukseklik, eased), "pitch": lerpf(baslangic.pitch, hedef.pitch, eased), "fov": lerpf(baslangic.fov, hedef.fov, eased)}

func hedef_yok(son_gecerli: Dictionary) -> Dictionary:
	return {"durum": "NO_TARGET_KEEP_LAST_VALID", "kamera": son_gecerli, "log": "CAMERA_TARGET_UNAVAILABLE action=keep_last_valid"}
