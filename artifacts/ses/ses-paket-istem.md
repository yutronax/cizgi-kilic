Sen kıdemli Godot 4.8 / GDScript kod inceleyicisisin. Aşağıda co-op samuray oyununun ses işinin TAMAMI var: ses.gd (tam dosya), main.gd ses bağlantıları (diff), ses testleri (diff). Host-otoriteli ağ; RPC'ler call_local, olaylar event_id ile tekilleştiriliyor.
Bak: aynı olayın host/istemcide çift çalması; ölüm sesinin tekrarı ya da çalmaması; 24'lük havuz sınırı ve düğüm sızıntısı; eksik dosyada çökme; dışa aktarılmış PCK'da ses yükleme; sesin oyun mantığını/yetkiyi değiştirmesi; başsız koşu; testlerin gerçekten ölçüp ölçmediği.
Bilinen, tekrar yazma: çimde de taş adım sesi (zemin bilgisi yok); 6 sn ve 5-12 sn aralıkları test edilmiyor.
Biçim: `- [CİDDİ|ORTA|KÜÇÜK] dosya:satır — sorun — somut senaryo — öneri`. Emin olmadığını "doğrulanamadı" diye yaz. Önce üç dosyayı da gördüğünü tek satırla belirt.
Son iki satır: ENGEL: VAR|YOK ve KARAR: ONAY|RED (yalnız CİDDİ varsa RED).

# Ses paketi (web incelemesi)

## godot/ses.gd (tam dosya)

```gdscript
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

```

## git diff -- godot/main.gd

```diff
diff --git a/godot/main.gd b/godot/main.gd
index c24281b..6441279 100644
--- a/godot/main.gd
+++ b/godot/main.gd
@@ -249,12 +249,16 @@ var stamina_yazi: Label
 var can_bar: ProgressBar
 var can_yazi: Label
 var blok_yazi: Label
+var ses: Node
+var ses_rastgele: RandomNumberGenerator = RandomNumberGenerator.new()
 
 
 # Uyarlandı: YOK — glue: çizgi düğümünün mesh ve materyal referanslarını kapanışta bırakabilmek için düğümü kaydeder
 func _ready() -> void:
 	if test_modu:
 		return
+	ses = preload("res://ses.gd").new()
+	add_child(ses)
 	var arg: Array = OS.get_cmdline_user_args()
 	var gorsel_bayraklari: Dictionary = _gorsel_bayraklari_oku(OS.get_cmdline_user_args())
 	duz_gorsel = gorsel_bayraklari.duz_gorsel
@@ -1135,6 +1139,8 @@ func _animasyon(id: int, dt: float) -> void:
 	var a: Dictionary = anim[id]
 	var hiz: float = (o.position - a.onceki).length() / max(dt, 0.0001)
 	var hareket: Vector3 = o.position - a.onceki
+	if ses != null and not bool(_durum(id).get("olu", false)):
+		ses.oyuncu_adimi(id, hareket.length() > 0.001, bool(_durum(id).get("kosuyor", false)), o.position, dt)
 	a.onceki = o.position
 	var oynatici: AnimationPlayer = a.get("oynatici") as AnimationPlayer
 	if oynatici != null:
@@ -1485,6 +1491,13 @@ func _sunucu_adim(dt: float) -> void:
 	_kusatma_slot_onbellegini_yenile()
 	for did in sunucu_dusman.keys():
 		var d: Dictionary = sunucu_dusman[did]
+		if not d.has("hirilti_kalan"):
+			d["hirilti_kalan"] = ses_rastgele.randf_range(5.0, 12.0)
+		var hirilti_kalan: float = float(d["hirilti_kalan"]) - dt
+		d["hirilti_kalan"] = hirilti_kalan
+		if hirilti_kalan <= 0.0:
+			d["hirilti_kalan"] = ses_rastgele.randf_range(5.0, 12.0)
+			_ses_yayinla("yaratik_hirilti", d.pos)
 		var hedef := _en_yakin_oyuncu(d.pos)
 		if hedef == null:
 			continue
@@ -2023,8 +2036,12 @@ func yaratik_zihni_adim(did: int, dt: float) -> Dictionary:
 	var koruyor: bool = uygulanan_plan.has("koru") and not yarali_dost.is_empty()
 	d["koruma_hedefi"] = int(yarali_dost.get("id", -1)) if koruyor else -1
 	var koru_dost: Dictionary = yarali_dost if koruyor else {}
+	var onceki_hedef: int = int(d.get("hedef_id", -1))
 	var hedef_id: int = int(karar.get("target_id", -1))
 	d["hedef_id"] = hedef_id
+	if onceki_hedef < 0 and hedef_id >= 0 and _simdi() - float(d.get("fark_sesi_zamani", -INF)) >= 6.0:
+		d["fark_sesi_zamani"] = _simdi()
+		_ses_yayinla("yaratik_fark_etti", d.pos)
 	var kod: String = String(karar.get("dusunce_kodu", karar.get("goal", "")))
 	if kod != "" and kod != String(d.get("dusunce_kodu", "")):
 		d["dusunce_kodu"] = kod
@@ -2442,13 +2459,21 @@ func _darbe_uygula(id: int, darbe_konumu: Vector3) -> void:
 		st.blok_aktif = false
 		st.kilit_bitis = _simdi() + float(r.kilit_suresi)
 	takim_can -= int(r.hasar)
+	if int(r.hasar) > 0:
+		_ses_yayinla("yaratik_isirik", darbe_konumu)
 	if takim_can <= 0 and not oyuncular_olu:
 		_oyuncu_olum_durumu_ayarla(true)
 	_dovus_durumu_yayinla(id)
 
 
 func _oyuncu_olum_durumu_ayarla(olu: bool) -> void:
+	var yeni_olum: bool = olu and not oyuncular_olu
 	oyuncular_olu = olu
+	if yeni_olum:
+		var olum_konumu: Vector3 = _yerel_oyuncu_konumu()
+		_ses_yayinla("oyuncu_olum", olum_konumu)
+	elif not olu and ses != null:
+		ses.bir_kez_sifirla("oyuncu_olum")
 	yeniden_dogma_kalan = OYUNCU_YENIDEN_DOGMA_SN if olu else 0.0
 	for oyuncu_id in oyuncular.keys():
 		_durum(oyuncu_id)["olu"] = olu
@@ -2622,10 +2647,13 @@ func _dovus_durumu_yayinla(id: int) -> void:
 func dovus_durumu_al(y: Dictionary) -> void:
 	var id: int = int(y.peer_id)
 	var yerel: Dictionary = _durum(id)
+	var onceki_olu: bool = bool(yerel.get("olu", false))
 	yerel["kosuyor"] = bool(y.get("kosuyor", false))
 	yerel["comeliyor"] = bool(y.get("comeliyor", false))
 	yerel["olu"] = bool(y.get("olu", false))
 	yerel.merge(y.duplicate(true), true)
+	if onceki_olu and not bool(yerel["olu"]) and ses != null:
+		ses.bir_kez_sifirla("oyuncu_olum")
 	if id == multiplayer.get_unique_id():
 		_hud(yerel)
 
@@ -2899,12 +2927,17 @@ func savur(id: int, noktalar: PackedVector3Array, sure: float = -1.0) -> void:
 	a.kesim = noktalar
 	a.kesim_sure = sure if sure > 0.0 else clampf(uzunluk / KESIM_HIZ, 0.12, 0.5)
 	a.kesim_t = 0.0
+	if ses != null:
+		var ses_konumu: Vector3 = oyuncular[id].position if oyuncular.has(id) else Vector3.ZERO
+		ses.oynat("kilic_savur", ses_konumu)
 	_trail_uret(id, noktalar)
 
 @rpc("authority", "reliable", "call_local")
 func olum_goster(event_id: int, dusman_id: int, aci: float, konum: Vector3) -> void:
 	if not _event_ilk_uygulama(event_id):
 		return
+	if ses != null:
+		ses.oynat("yaratik_olum", konum)
 	if ozellikler.death_split:
 		_olum_parcala(dusman_id, aci, konum)
 
@@ -2913,12 +2946,42 @@ func olum_goster(event_id: int, dusman_id: int, aci: float, konum: Vector3) -> v
 func isabet_goster(event_id: int, konum: Vector3) -> void:
 	if not _event_ilk_uygulama(event_id):
 		return
+	if ses != null:
+		ses.oynat("kilic_isabet", konum)
 	_hit_stop_baslat(0.05)
 	_sarsinti_ekle(0.12, 0.08)
 	if ozellikler.particles:
 		_fx_mesh("spark", konum + Vector3.UP, Color.WHITE, 2, 0.12)
 
 
+func _ses_yayinla(olay: String, konum: Vector3) -> void:
+	event_sirasi += 1
+	if test_modu:
+		ses_goster(event_sirasi, olay, konum)
+		return
+	ses_goster.rpc(event_sirasi, olay, konum)
+
+
+@rpc("authority", "reliable", "call_local")
+func ses_goster(event_id: int, olay: String, konum: Vector3) -> void:
+	if not _event_ilk_uygulama(event_id):
+		return
+	if ses != null:
+		if olay == "oyuncu_olum":
+			ses.bir_kez_oynat("oyuncu_olum", olay, _yerel_oyuncu_konumu())
+		else:
+			ses.oynat(olay, konum)
+
+
+func _yerel_oyuncu_konumu() -> Vector3:
+	var yerel_id: int = _yerel_id()
+	if oyuncular.has(yerel_id):
+		return (oyuncular[yerel_id] as Node3D).position
+	if not oyuncular.is_empty():
+		return (oyuncular.values()[0] as Node3D).position
+	return Vector3.ZERO
+
+
 func _event_ilk_uygulama(event_id: int) -> bool:
 	if uygulanan_eventler.has(event_id):
 		return false

```

## git diff -- godot/tests/calistir.gd

```diff
diff --git a/godot/tests/calistir.gd b/godot/tests/calistir.gd
index 749613a..812605d 100644
--- a/godot/tests/calistir.gd
+++ b/godot/tests/calistir.gd
@@ -50,7 +50,7 @@ func _ana_kosucu() -> void:
 	var calistirilabilir := OS.get_executable_path()
 	var proje_yolu := ProjectSettings.globalize_path("res://")
 	var headless := DisplayServer.get_name() == "headless"
-	var suiteler := PackedStringArray(["kamera", "fx", "varlik", "main", "cikis", "dovus", "dovus_sahne", "dovus_v2", "yeni_kamera", "yaratik_zihni", "evren", "dalga", "f27", "f28", "f210", "f212", "f214", "f215", "f216", "g1", "a2", "g2", "f219", "f220", "f221", "f222", "f223", "f224", "f225", "f226", "f227", "f228", "t1", "o3", "h0"])
+	var suiteler := PackedStringArray(["kamera", "fx", "varlik", "main", "cikis", "dovus", "dovus_sahne", "dovus_v2", "yeni_kamera", "yaratik_zihni", "evren", "dalga", "f27", "f28", "f210", "f212", "f214", "f215", "f216", "g1", "a2", "g2", "f219", "f220", "f221", "f222", "f223", "f224", "f225", "f226", "f227", "f228", "t1", "o3", "ses", "h0"])
 	for suite in suiteler:
 		var vaka_sayisi: int = _vaka_sayisi_bul(calistirilabilir, proje_yolu, headless, suite)
 		if vaka_sayisi < 0:
@@ -206,6 +206,8 @@ func _alt_kosucu(suite: String) -> void:
 			_t1_testleri()
 		"o3":
 			_o3_testleri()
+		"ses":
+			_ses_testleri()
 		"h0":
 			await _h0_testleri()
 		_:
@@ -4055,6 +4057,149 @@ func _o3_testleri() -> void:
 	m.free()
 
 
+func _ses_testleri() -> void:
+	var s = load("res://ses.gd").new()
+	root.add_child(s)
+	if s.ortam != null:
+		s.ortam.stop()
+	var olaylar := ["kilic_savur", "kilic_isabet", "yaratik_isirik", "yaratik_fark_etti", "yaratik_hirilti", "yaratik_olum", "oyuncu_olum", "ayak_tas"]
+	if _vaka_sec():
+		var hepsi_var := true
+		for olay in olaylar:
+			hepsi_var = hepsi_var and not (s.varyantlar.get(olay, []) as Array).is_empty()
+		_esit_dogrula("S1_TUM_OLAYLAR_YUKLENIR", hepsi_var, true)
+	if _vaka_sec():
+		s.oynat("kilic_isabet")
+		var ilk: int = int(s.son_varyant["kilic_isabet"])
+		s.oynat("kilic_isabet")
+		_esit_dogrula("S1_ARKA_ARKAYA_AYNI_VARYANT_YOK", int(s.son_varyant["kilic_isabet"]) != ilk, true)
+	if _vaka_sec():
+		for i in 40:
+			s.oynat("kilic_savur", Vector3(i, 0, 0))
+		_esit_dogrula("S1_HAVUZ_24_ILE_SINIRLI", s.havuz.size(), 24)
+	if _vaka_sec():
+		s.varyantlar["oyuncu_olum"] = s.varyantlar["kilic_savur"]
+		s.bir_kez_oynat("oyuncu_olum", "oyuncu_olum")
+		s.bir_kez_oynat("oyuncu_olum", "oyuncu_olum")
+		_esit_dogrula("S1_OYUNCU_OLUM_BIR_KEZ", int(s.calim_sayilari.get("oyuncu_olum", 0)), 1)
+	if _vaka_sec():
+		var once: int = int(s.calim_sayilari.get("ayak_tas", 0))
+		s.oyuncu_adimi(1, false, false, Vector3.ZERO, 1.0)
+		_esit_dogrula("S1_DURURKEN_ADIM_YOK", int(s.calim_sayilari.get("ayak_tas", 0)), once)
+	if _vaka_sec():
+		_esit_dogrula("S1_EKSIK_SES_SESSIZ_GECER", s.oynat("olmayan_olay"), false)
+	root.remove_child(s)
+	s.free()
+	if _vaka_sec():
+		var m = _dovus_sahne_kur()
+		var ms = load("res://ses.gd").new()
+		m.add_child(ms)
+		m.ses = ms
+		m.dovus_durumu_al({"peer_id": 1, "olu": true})
+		m.ses_goster(9001, "oyuncu_olum", Vector3(99.0, 0.0, 0.0))
+		m.dovus_durumu_al({"peer_id": 1, "olu": false})
+		m.dovus_durumu_al({"peer_id": 1, "olu": true})
+		m.ses_goster(9002, "oyuncu_olum", Vector3(99.0, 0.0, 0.0))
+		_esit_dogrula("S1C_ISTEMCI_IKI_OLUM_IKI_SES", int(ms.calim_sayilari.get("oyuncu_olum", 0)), 2)
+		m.free()
+	if _vaka_sec():
+		var m = _dovus_sahne_kur()
+		var ms = load("res://ses.gd").new()
+		m.add_child(ms)
+		m.ses = ms
+		m.dovus_durumu_al({"peer_id": 1, "olu": true})
+		m.ses_goster(9011, "oyuncu_olum", Vector3.ZERO)
+		var once: int = int(ms.calim_sayilari.get("oyuncu_olum", 0))
+		m.dovus_durumu_al({"peer_id": 1, "olu": true})
+		m.ses_goster(9011, "oyuncu_olum", Vector3.ZERO)
+		_esit_dogrula("S1C_TEKRAR_DURUM_EK_SES_YOK", int(ms.calim_sayilari.get("oyuncu_olum", 0)), once)
+		m.free()
+	if _vaka_sec():
+		var m = _dovus_sahne_kur()
+		var ms = load("res://ses.gd").new()
+		m.add_child(ms)
+		m.ses = ms
+		m.oyuncular[1].position = Vector3(4.0, 0.0, 7.0)
+		m.ses_goster(9021, "oyuncu_olum", Vector3(99.0, 0.0, 0.0))
+		var oynatici: AudioStreamPlayer3D = ms.havuz[0]
+		_esit_dogrula("S1C_OLUM_SESI_YEREL_KONUM", oynatici.position, Vector3(4.0, 0.0, 7.0))
+		m.free()
+	if _vaka_sec():
+		var m = _dovus_sahne_kur()
+		var ms = load("res://ses.gd").new()
+		m.add_child(ms)
+		m.ses = ms
+		seed(741852)
+		var beklenen: float = randf()
+		seed(741852)
+		m._ses_yayinla("kilic_savur", Vector3.ZERO)
+		m.sunucu_dusman[77] = {"pos": Vector3(8.0, 0.0, 8.0), "tip": 0, "can": float(m.DUSMAN_CAN)}
+		m._sunucu_adim(0.01)
+		var gercek: float = randf()
+		_esit_dogrula("S1C_SES_GLOBAL_RNGYI_DEGISTIRMEZ", gercek, beklenen)
+		m.free()
+	if _vaka_sec():
+		var m = _dovus_sahne_kur()
+		var ms = load("res://ses.gd").new()
+		m.add_child(ms)
+		m.ses = ms
+		var o: Node3D = m.oyuncular[1]
+		o.position = Vector3(1.0, 0.0, 0.0)
+		m._animasyon(1, 0.5)
+		var yururken: int = int(ms.calim_sayilari.get("ayak_tas", 0))
+		m._durum(1)["olu"] = true
+		o.position = Vector3(2.0, 0.0, 0.0)
+		m._animasyon(1, 0.5)
+		_esit_dogrula("S1C_OLUYKEN_ADIM_YOK", [yururken, int(ms.calim_sayilari.get("ayak_tas", 0))], [1, 1])
+		m.free()
+	if _vaka_sec():
+		var m = _dovus_sahne_kur()
+		var ms = load("res://ses.gd").new()
+		m.add_child(ms)
+		m.ses = ms
+		for i in 5:
+			m._ses_yayinla("yaratik_hirilti", Vector3(float(i), 0.0, 0.0))
+		_esit_dogrula("S1C_HIRILTI_EN_COK_UC", [int(ms.calim_sayilari.get("yaratik_hirilti", 0)), ms.etkin_sayisi("yaratik_hirilti")], [3, 3])
+		m.free()
+
+	if _vaka_sec():
+		var h = load("res://ses.gd").new()
+		root.add_child(h)
+		for i in 3:
+			h.oynat("yaratik_hirilti")
+		var dolu_iken: bool = h.oynat("yaratik_hirilti")
+		h.zamani_ilerlet(60.0)
+		var sure_sonra: bool = h.oynat("yaratik_hirilti")
+		_esit_dogrula("S1D_HIRILTI_SURE_BITINCE_YENIDEN_CALAR", [dolu_iken, sure_sonra, h.etkin_sayisi("yaratik_hirilti")], [false, true, 1])
+		root.remove_child(h)
+		h.free()
+	if _vaka_sec():
+		var m = _dovus_sahne_kur()
+		var ms = load("res://ses.gd").new()
+		m.add_child(ms)
+		m.ses = ms
+		m.oyuncular[1].position = Vector3(4.0, 0.0, 7.0)
+		m._ses_yayinla("oyuncu_olum", Vector3(99.0, 0.0, 0.0))
+		m._ses_yayinla("oyuncu_olum", Vector3(99.0, 0.0, 0.0))
+		var oynatici: AudioStreamPlayer3D = ms.havuz[0]
+		_esit_dogrula("S1D_TEST_MODU_OLUM_GERCEK_YOL", [int(ms.calim_sayilari.get("oyuncu_olum", 0)), oynatici.position], [1, Vector3(4.0, 0.0, 7.0)])
+		m.free()
+	if _vaka_sec():
+		var adlar := ["ayak_tas_1.wav", "ayak_tas.wav", "a_b_x.wav", "kilic_savur_2.ogg", "ortam_ruzgar_gece.ogg"]
+		var cikti: Array = []
+		for ad in adlar:
+			cikti.append(load("res://ses.gd").olay_adi(ad))
+		_esit_dogrula("S1E_OLAY_ADI_AYIKLAMA", cikti, ["ayak_tas", "", "", "", ""])
+	if _vaka_sec():
+		var t = load("res://ses.gd").new()
+		root.add_child(t)
+		var sayilar: Dictionary = {}
+		for olay in ["kilic_savur", "kilic_isabet", "yaratik_isirik", "yaratik_fark_etti", "yaratik_hirilti", "yaratik_olum", "oyuncu_olum", "ayak_tas"]:
+			sayilar[olay] = (t.varyantlar.get(olay, []) as Array).size()
+		root.remove_child(t)
+		t.free()
+		_esit_dogrula("S1E_LISTE_VARYANT_SAYILARI", sayilar, {"kilic_savur": 1, "kilic_isabet": 4, "yaratik_isirik": 1, "yaratik_fark_etti": 4, "yaratik_hirilti": 5, "yaratik_olum": 3, "oyuncu_olum": 3, "ayak_tas": 4})
+
 func _h0_testleri() -> void:
 	var sahne: PackedScene = load("res://sahneler/ev_sablon.tscn")
 	var ev: Node3D = sahne.instantiate()

```
