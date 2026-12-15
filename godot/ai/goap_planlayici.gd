# Uyarlandı: godot-goap/goap/action_planner.gd (MIT) — önkoşul/etki ile ileri arama ve en ucuz planı seçme fikri; visited-state ve derinlik sınırı eklendi
extends RefCounted

const MAX_DERINLIK := 6
const EYLEMLER := {
	"hedefe_don": {"onkosul": ["hedef_var"], "etki": ["hedef_yonunde"], "maliyet": 1},
	"yaklas": {"onkosul": ["hedef_var", "hedef_yonunde"], "etki": ["hedef_menzilde"], "maliyet": 2},
	"gozle": {"onkosul": [], "etki": ["gozleniyor"], "maliyet": 1},
	"mesafe_koru": {"onkosul": ["hedef_var"], "etki": ["guvenli_mesafe"], "maliyet": 2},
	"tuket_hamle": {"onkosul": ["hedef_menzilde"], "etki": ["hedef_yoruldu"], "maliyet": 3},
	"ritmi_boz": {"onkosul": ["hedef_menzilde"], "etki": ["ritim_bozuldu"], "maliyet": 3},
	"takimi_ayir": {"onkosul": ["hedef_var"], "etki": ["takim_ayrildi"], "maliyet": 2},
	"koru": {"onkosul": ["hedef_var"], "etki": ["dost_korundu"], "maliyet": 1},
}
const HEDEFLER := {
	"yaklas": "hedef_menzilde",
	"tuket": "hedef_yoruldu",
	"hayatta_kal": "guvenli_mesafe",
	"ritmi_boz": "ritim_bozuldu",
	"takimi_ayir": "takim_ayrildi",
	"koru": "dost_korundu",
}
const MAKS_MALIYET := 1000000

var _log_sayaci: Dictionary = {}


# Uyarlandı: godot-goap/goap/action_planner.gd (MIT) — get_plan/_find_best_plan karşılığı; sonuç deterministiktir
func planla(durum: Dictionary, hedef: String, seed: int) -> Dictionary:
	var dusman := int(durum.get("enemy_id", -1))
	if not HEDEFLER.has(hedef):
		return _plan_yok(dusman, hedef)
	var baslangic: Array = []
	if int(durum.get("target_id", -1)) >= 0:
		baslangic.append("hedef_var")
	var sonuc: Dictionary = {"plan": [], "maliyet": MAKS_MALIYET, "anahtar": "", "bulundu": false}
	_ara(baslangic, [], 0, HEDEFLER[hedef], seed, sonuc, {})
	if not bool(sonuc["bulundu"]):
		return _plan_yok(dusman, hedef)
	return {"ok": true, "goal": hedef, "plan": sonuc["plan"], "cost": int(sonuc["maliyet"]), "max_depth": MAX_DERINLIK, "fallback": false}


# Uyarlandı: godot-goap/goap/action_planner.gd (MIT) — _build_plans/_transform_tree_into_array karşılığı; döngü için visited ve derinlik sınırı eklendi
func _ara(kume: Array, plan: Array, maliyet: int, hedef_etki: String, seed: int, sonuc: Dictionary, gorulen: Dictionary) -> void:
	var anahtar := _kume_anahtari(kume)
	if gorulen.has(anahtar) and int(gorulen[anahtar]) <= maliyet:
		return
	gorulen[anahtar] = maliyet
	if kume.has(hedef_etki):
		var aday := "%d:%s" % [seed, ",".join(PackedStringArray(plan))]
		if maliyet < int(sonuc["maliyet"]) or (maliyet == int(sonuc["maliyet"]) and aday < String(sonuc["anahtar"])):
			sonuc["plan"] = plan.duplicate()
			sonuc["maliyet"] = maliyet
			sonuc["anahtar"] = aday
			sonuc["bulundu"] = true
		return
	if plan.size() >= MAX_DERINLIK:
		return
	var adlar: Array = EYLEMLER.keys()
	adlar.sort()
	for ad in adlar:
		var eylem: Dictionary = EYLEMLER[ad]
		if not _onkosul_saglandi(eylem["onkosul"], kume):
			continue
		var yeni_kume: Array = kume.duplicate()
		for etki in eylem["etki"]:
			if not yeni_kume.has(etki):
				yeni_kume.append(etki)
		if yeni_kume.size() == kume.size():
			continue
		var yeni_plan: Array = plan.duplicate()
		yeni_plan.append(ad)
		_ara(yeni_kume, yeni_plan, maliyet + int(eylem["maliyet"]), hedef_etki, seed, sonuc, gorulen)


# Uyarlandı: YOK — glue: durum kümesini sıralı metne çevirip visited anahtarı üretir
func _kume_anahtari(kume: Array) -> String:
	var kopya: Array = kume.duplicate()
	kopya.sort()
	return "|".join(PackedStringArray(kopya))


# Uyarlandı: YOK — glue: önkoşul kontrolü (tüm önkoşullar kümede olmalı)
func _onkosul_saglandi(onkosullar: Array, kume: Array) -> bool:
	for onkosul in onkosullar:
		if not kume.has(onkosul):
			return false
	return true


# Uyarlandı: YOK — glue: AI_NO_PLAN güvenli sonucu; log her yaratık/hedef için sayılır, döndürülen log bir kez yazılmalıdır
func _plan_yok(dusman: int, hedef: String) -> Dictionary:
	var anahtar := "%d:%s" % [dusman, hedef]
	_log_sayaci[anahtar] = int(_log_sayaci.get(anahtar, 0)) + 1
	return {
		"ok": false,
		"code": "AI_NO_PLAN",
		"action": "gozle",
		"attack": false,
		"log": "AI_NO_PLAN enemy=%d goal=%s" % [dusman, hedef],
		"log_count": int(_log_sayaci[anahtar]),
	}
