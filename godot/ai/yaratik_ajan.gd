# Uyarlandı: godot-goap/goap/agent.gd (MIT) — algı→hedef→plan döngüsünün tek ajan sınıfında toplanması fikri; kod yeniden yazıldı
extends RefCounted

const ALGILAMA := preload("res://ai/algilama.gd")
const INANC := preload("res://ai/inanc.gd")
const UTILITY := preload("res://ai/utility_hedef_secici.gd")
const PLANLAYICI := preload("res://ai/goap_planlayici.gd")

const TELEGRAF_SURE := 0.5
const TEPKI_SURE := 0.25
const DURMA_MESAFESI := 1.2
const GUVENLI_MESAFE := 6.0
const VARSAYILAN_PLAN := ["gozle", "mesafe_koru"]
const VARSAYILAN_PROFIL := "KIR_ACISI"
const GERI_CEKILME_AZAMI_SN := 4.0
const GERI_CEKILME_SOGUMA_SN := 6.0
const KORU_HIZ_CARPANI := 1.6
const KORU_MESAFESI := 1.5

var _algi = ALGILAMA.new()
var _inanc = INANC.new()
var _utility = UTILITY.new()
var _planlayici = PLANLAYICI.new()
var _bekleyen_plan: Dictionary = {}
var _uygulanan_plan: Dictionary = {}
var _geri_cekilme_baslangici := -INF
var _geri_cekilme_soguma_bitisi := -INF


# Uyarlandı: godot-goap/goap/agent.gd (MIT) — karar_ver: algı, hedef ve plan adımlarının host tarafında sırayla çalışması
func karar_ver(girdi: Dictionary) -> Dictionary:
	if not bool(girdi.get("host", false)):
		# Uyarlandı: YOK — glue: istemci yalnız host'un yayınladığı kodu okur; karar üretmez
		var rpc: Dictionary = girdi.get("rpc_state", {})
		return {
			"ok": true,
			"authority": "replica",
			"decided": false,
			"dusunce_kodu": rpc.get("dusunce_kodu", "BEKLE"),
			"hedef_id": rpc.get("hedef_id", -1),
			"strategy": rpc.get("strategy", "BALANCED"),
		}
	var simdi := float(girdi.get("now", 0.0))
	for p in girdi.get("players", []):
		var algi_girdi: Dictionary = {
			"now": simdi,
			"player_id": p.get("id", -1),
			"visible": bool(p.get("visible", false)),
			"position": p.get("position", Vector3.ZERO),
		}
		if p.has("gorus_icinde"):
			algi_girdi["gorus_icinde"] = bool(p["gorus_icinde"])
		if p.has("gorus_aci"):
			algi_girdi["gorus_aci"] = float(p["gorus_aci"])
		if p.has("arkadan"):
			algi_girdi["arkadan"] = bool(p["arkadan"])
		var algi_sonucu: Dictionary = _algi.guncelle(algi_girdi)
		if not bool(algi_sonucu.get("ok", false)):
			return {"ok": false, "code": "AI_INVALID_PERCEPTION", "target_id": -1, "goal": "", "dusunce_kodu": "gozle", "scores": {}, "plan": VARSAYILAN_PLAN.duplicate(), "search_position": Vector3.ZERO}
	var taze: Array = _algi.taze_tum(simdi)
	if taze.is_empty():
		return {"ok": true, "code": "AI_TARGET_UNAVAILABLE", "target_id": -1, "goal": "", "dusunce_kodu": "gozle", "scores": {}, "plan": VARSAYILAN_PLAN.duplicate(), "search_position": Vector3.ZERO}
	var dusman_konumu: Vector3 = girdi.get("enemy_pos", Vector3.ZERO)
	var hedef: Dictionary = _en_yakin_hedef(taze, dusman_konumu)
	var seed := int(girdi.get("seed", 0))
	var durum: Dictionary = _inanc.dunya_durumu(hedef, dusman_konumu, int(girdi.get("enemy_id", -1)), seed)
	# Uyarlandı: YOK — glue: utility koşullarını yalnız host'un adil algı ve dövüş özetinden gelen sinyallere bağlar
	durum["blocking"] = bool(hedef.get("blocking", false))
	var gorus_var: bool = hedef.has("gorus_icinde") or girdi.has("gorus_icinde")
	var gorus_icinde: bool = bool(hedef.get("gorus_icinde", girdi.get("gorus_icinde", true)))
	var gorus_aci: float = float(hedef.get("gorus_aci", girdi.get("gorus_aci", 0.0)))
	var gorus_disi_aci: float = float(girdi.get("gorus_disi_aci", 0.0 if gorus_icinde else gorus_aci))
	durum["gorus_disi_aci"] = gorus_disi_aci
	if gorus_var:
		durum["gorus_icinde"] = gorus_icinde
	durum["gorus_aci"] = gorus_aci
	durum["arkadan"] = bool(hedef.get("arkadan", girdi.get("arkadan", gorus_aci > 90.0)))
	durum["ritim_duzenli"] = bool(girdi.get("ritim_duzenli", false))
	durum["can_orani"] = float(girdi.get("can_orani", 1.0))
	durum["olum_yogunlugu"] = float(girdi.get("olum_yogunlugu", 0.0))
	durum["oyuncu_sayisi"] = taze.size()
	durum["takim_mesafesi"] = _takim_mesafesi(taze)
	var geri_cekilme_kosulu := float(durum["can_orani"]) <= 0.35 or float(durum["olum_yogunlugu"]) >= 0.5
	if not geri_cekilme_kosulu:
		_geri_cekilme_baslangici = -INF
	elif _geri_cekilme_baslangici > -INF and simdi - _geri_cekilme_baslangici >= GERI_CEKILME_AZAMI_SN:
		_geri_cekilme_soguma_bitisi = _geri_cekilme_baslangici + GERI_CEKILME_AZAMI_SN + GERI_CEKILME_SOGUMA_SN
		_geri_cekilme_baslangici = -INF
	var geri_cekilme_izinli := simdi >= _geri_cekilme_soguma_bitisi
	if geri_cekilme_kosulu and geri_cekilme_izinli and _geri_cekilme_baslangici == -INF:
		_geri_cekilme_baslangici = simdi
	durum["hayatta_kal_izinli"] = geri_cekilme_izinli
	durum["geri_cekilme_zorunlu_yaklas"] = geri_cekilme_kosulu and not geri_cekilme_izinli
	var yarali_dost: Dictionary = girdi.get("yarali_dost", {})
	durum["yarali_dost"] = yarali_dost
	# Uyarlandı: YOK — glue: komutan ağırlıkları (host'ta doğrulanmış tek paket) kişilik ağırlığıyla çarpılır
	var strateji := String(girdi.get("komutan_strateji", "BALANCED"))
	var uygulanan_strateji := "BALANCED" if strateji == "SEPARATE" and taze.size() < 2 else strateji
	var komut_agirliklari: Dictionary = {} if uygulanan_strateji != strateji else girdi.get("komut_agirliklari", {})
	var agirlik: Dictionary = _utility.komutan_carp(_utility.profil_agirliklari(String(girdi.get("profile", VARSAYILAN_PROFIL))), komut_agirliklari)
	var karar: Dictionary = _utility.hedef_sec(durum, agirlik)
	var plan_sonuc: Dictionary = _planlayici.planla(durum, String(karar["goal"]), seed)
	var plan: Array = plan_sonuc.get("plan", VARSAYILAN_PLAN.duplicate())
	var dusunce_kodu := "%s:%s" % [karar["goal"], karar["neden"]] if karar["goal"] == "hayatta_kal" else String(karar["goal"])
	if String(karar["goal"]) == "yaklas" and bool(durum.get("arkadan", false)):
		dusunce_kodu = "yaklas:arkadan"
	return {
		"ok": true,
		"authority": "host",
		"target_id": int(hedef["player_id"]),
		"goal": karar["goal"],
		"dusunce_kodu": dusunce_kodu,
		"neden": karar["neden"],
		"strategy": uygulanan_strateji,
		"scores": karar["scores"],
		"plan": plan,
		"max_depth": PLANLAYICI.MAX_DERINLIK,
		"gorus_icinde": bool(durum.get("gorus_icinde", true)),
		"gorus_aci": float(durum.get("gorus_aci", 0.0)),
	}


# Uyarlandı: YOK — glue: SEPARATE koşulu için algılanan oyuncu çiftleri arasındaki en kısa mesafeyi deterministik hesaplar
func _takim_mesafesi(taze: Array) -> float:
	var en_yakin := INF
	for i in range(taze.size()):
		for j in range(i + 1, taze.size()):
			var ilk: Vector3 = taze[i]["position"]
			var ikinci: Vector3 = taze[j]["position"]
			en_yakin = minf(en_yakin, ilk.distance_to(ikinci))
	return en_yakin


# Uyarlandı: YOK — glue: adil algı kayıtlarındaki oyuncu konumlarından takım açıklığını ölçer
# Kullanılmıyor (F2.15'te _takim_mesafesi ile değişti); silme kuralı gereği korunuyor
func _takim_arasi_acik(taze: Array) -> bool:
	for i in range(taze.size()):
		for j in range(i + 1, taze.size()):
			var ilk: Vector3 = taze[i]["position"]
			var ikinci: Vector3 = taze[j]["position"]
			if ilk.distance_to(ikinci) >= 6.0:
				return true
	return false


# Uyarlandı: YOK — glue: dalga başı bayrak okuma; planner kapalıysa Faz 1 yolu, EVREN kapalıysa yerel planner
func dalga_baslat(girdi: Dictionary) -> Dictionary:
	var dalga := int(girdi.get("wave", 0))
	if not bool(girdi.get("host", false)):
		return {"ok": false, "code": "HOST_AUTHORITY_REQUIRED"}
	if not bool(girdi.get("planner_enabled", true)):
		return {"ok": true, "code": "CREATURE_PLANNER_DISABLED", "source": "phase1_legacy", "log": "CREATURE_PLANNER_DISABLED fallback=phase1 wave=%d" % dalga}
	if not bool(girdi.get("evren_enabled", false)):
		return {"ok": true, "code": "EVREN_DISABLED", "source": "planner", "log": "EVREN_DISABLED wave=%d" % dalga}
	return {"ok": true, "code": "EVREN_REQUESTED", "source": "evren", "wave": dalga}


# Uyarlandı: godot-goap/goap/agent.gd (MIT) — plan kuyruğu: saldırı animasyonu sürerken yeni plan ertelenir
func saldiri_planini_kuyrukla(_simdi: float, animasyon_suruyor: bool, plan: Dictionary) -> Dictionary:
	if animasyon_suruyor:
		_bekleyen_plan = plan.duplicate()
		return {
			"ok": true,
			"code": "AI_PLAN_QUEUED",
			"telegraph_seconds": TELEGRAF_SURE,
			"reaction_seconds": TEPKI_SURE,
			"apply_after_animation": true,
			"attack_started": false,
		}
	_uygulanan_plan = plan.duplicate()
	return {
		"ok": true,
		"code": "AI_PLAN_APPLIED",
		"telegraph_seconds": TELEGRAF_SURE,
		"reaction_seconds": TEPKI_SURE,
		"apply_after_animation": false,
		"attack_started": false,
	}


# Uyarlandı: godot-goap/goap/actions/find_cover.gd (MIT) — perform/get_cost deseni: plan kararı harekete çevrilir; öncelik mesafe_koru > takimi_ayir > yaklas/tuket_hamle/ritmi_boz, gozle ve boş plan hareketsiz; yeniden yazıldı (F2.19)
func hareket_hesapla(konum: Vector3, hedef: Vector3, hiz: float, dt: float, plan: Array, diger_oyuncular: Array = [], arena_yaricap: float = INF, yarali_dost: Dictionary = {}, kusatma_hedefi: Vector3 = Vector3(INF, INF, INF)) -> Vector3:
	var adim: float = hiz * dt
	var hedef_xz: Vector3 = Vector3(hedef.x, konum.y, hedef.z)
	var fark: Vector3 = hedef_xz - konum
	var mesafe: float = fark.length()
	var sonuc: Vector3 = konum
	if plan.has("koru") and not yarali_dost.is_empty():
		var dost_pos: Vector3 = yarali_dost.get("pos", konum)
		var tehdit_pos: Vector3 = yarali_dost.get("tehdit_pos", hedef)
		var fark_tehdit: Vector3 = Vector3(tehdit_pos.x - dost_pos.x, 0.0, tehdit_pos.z - dost_pos.z)
		var yon: Vector3 = fark_tehdit.normalized() if fark_tehdit.length() > 0.0001 else Vector3(1, 0, 0)
		var ara_nokta: Vector3 = Vector3(dost_pos.x, konum.y, dost_pos.z) + yon * KORU_MESAFESI
		sonuc = konum.move_toward(ara_nokta, adim * KORU_HIZ_CARPANI)
	elif plan.has("mesafe_koru"):
		# F2.19 2. tur: mesafe >= GUVENLI_MESAFE ise yerinde durur; diger dallara gecilmez (salinim onlenir)
		if mesafe < GUVENLI_MESAFE:
			var geri: Vector3 = -fark
			if geri.length() < 0.0001:
				geri = Vector3(1, 0, 0)
			# F2.19 2. tur: geri cekilme GUVENLI_MESAFE'yi asmaz
			sonuc = konum + geri.normalized() * minf(adim, GUVENLI_MESAFE - mesafe)
	elif plan.has("takimi_ayir") and not diger_oyuncular.is_empty():
		var en_yakin: Vector3 = _en_yakin_diger(hedef, diger_oyuncular)
		var orta: Vector3 = (hedef + en_yakin) * 0.5
		orta.y = konum.y
		sonuc = konum.move_toward(orta, adim)
	elif plan.has("takimi_ayir") or plan.has("yaklas") or plan.has("tuket_hamle") or plan.has("ritmi_boz"):
		if kusatma_hedefi.is_finite():
			sonuc = konum.move_toward(kusatma_hedefi, adim)
		elif mesafe > DURMA_MESAFESI:
			sonuc = konum + fark.normalized() * minf(adim, mesafe - DURMA_MESAFESI)
	return _arena_kirp(sonuc, arena_yaricap)


# F2.19: takımi_ayir için hedefe en yakın diğer oyuncunun konumu (diger_oyuncular boş değilken çağrılır)
# Uyarlandı: YOK — glue: takimi_ayir için hedefe en yakın diğer algılanan oyuncuyu seçer
func _en_yakin_diger(hedef: Vector3, diger: Array) -> Vector3:
	var en: Vector3 = diger[0]
	for p in diger:
		if hedef.distance_to(p) < hedef.distance_to(en):
			en = p
	return en


# F2.19: XZ'de arena yarıçapına kırpar; Y korunur
# Uyarlandı: YOK — glue: yaratık konumunu XZ düzleminde arena yarıçapına kırpar, Y korunur
func _arena_kirp(p: Vector3, arena_yaricap: float) -> Vector3:
	var xz: Vector2 = Vector2(p.x, p.z)
	if xz.length() <= arena_yaricap:
		return p
	xz = xz.normalized() * arena_yaricap
	return Vector3(xz.x, p.y, xz.y)


# Uyarlandı: YOK — glue: taze hedefler arasında en yakın olanı seçer (eşitlikte düşük player_id)
func _en_yakin_hedef(taze: Array, konum: Vector3) -> Dictionary:
	var en: Dictionary = taze[0]
	var en_mesafe: float = konum.distance_to(en["position"])
	for h in taze:
		var m: float = konum.distance_to(h["position"])
		if m < en_mesafe or (is_equal_approx(m, en_mesafe) and int(h["player_id"]) < int(en["player_id"])):
			en = h
			en_mesafe = m
	return en
