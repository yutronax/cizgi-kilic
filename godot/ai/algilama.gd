# Uyarlandı: godot-goap/scenes/satyr.gd (MIT) — algılama girdisinden bilgi kaydı ve bilgi yaşlandırma fikri; kod yeniden yazıldı
extends RefCounted

const ALGI_SURE := 4.0  # sn: son adil bilgi bu süreden sonra kullanılmaz (AC-2: 2–4 sn)

var _bilgi: Dictionary = {}  # player_id -> {zaman, konum, blok, stamina_bandi}


# Uyarlandı: godot-goap/scenes/satyr.gd (MIT) — _on_detection_radius_body_entered desenine benzer: yalnız görülen varlığın durumu kaydedilir
func guncelle(girdi: Dictionary) -> Dictionary:
	if not _girdi_gecerli(girdi):
		return {"ok": false, "code": "AI_INVALID_PERCEPTION", "fallback": "observe"}
	var simdi: float = float(girdi.get("now", 0.0))
	var pid: int = int(girdi["player_id"])
	var gorunur: bool = bool(girdi.get("visible", false)) and not bool(girdi.get("los_blocked", false))
	var duyuldu: bool = bool(girdi.get("heard", false))
	if (gorunur or duyuldu) and girdi.has("position"):
		var kayit: Dictionary = {
			"zaman": simdi,
			"konum": girdi["position"],
			"blok": bool(girdi.get("blocking", false)),
			"stamina_bandi": stamina_bandi(float(girdi.get("stamina", -1.0))),
		}
		if girdi.has("gorus_icinde"):
			kayit["gorus_icinde"] = bool(girdi["gorus_icinde"])
		if girdi.has("gorus_aci"):
			kayit["gorus_aci"] = float(girdi["gorus_aci"])
		if girdi.has("arkadan"):
			kayit["arkadan"] = bool(girdi["arkadan"])
		_bilgi[pid] = kayit
	return taze_bilgi(pid, simdi)


# Uyarlandı: YOK — glue: sn cinsinden yaşlandırma; eski kayıt silinir ve kesin değer döndürülmez
func taze_bilgi(pid: int, simdi: float) -> Dictionary:
	var kayit = _bilgi.get(pid, null)
	if kayit == null or simdi - float(kayit["zaman"]) > ALGI_SURE:
		_bilgi.erase(pid)
		return {"ok": true, "code": "AI_TARGET_UNAVAILABLE", "player_id": pid, "position": null, "blocking": null, "stamina_band": null}
	var sonuc: Dictionary = {"ok": true, "code": "AI_PERCEIVED", "player_id": pid, "position": kayit["konum"], "blocking": kayit["blok"], "stamina_band": kayit["stamina_bandi"]}
	if kayit.has("gorus_icinde"):
		sonuc["gorus_icinde"] = bool(kayit["gorus_icinde"])
	if kayit.has("gorus_aci"):
		sonuc["gorus_aci"] = float(kayit["gorus_aci"])
	if kayit.has("arkadan"):
		sonuc["arkadan"] = bool(kayit["arkadan"])
	return sonuc


# Uyarlandı: YOK — glue: tüm taze hedeflerin sıralı listesi (player_id artan; deterministik)
func taze_tum(simdi: float) -> Array:
	var liste: Array = []
	for pid in _bilgi.keys():
		var sonuc: Dictionary = taze_bilgi(int(pid), simdi)
		if sonuc["code"] == "AI_PERCEIVED":
			liste.append(sonuc)
	liste.sort_custom(func(a, b): return int(a["player_id"]) < int(b["player_id"]))
	return liste


# Uyarlandı: YOK — glue: kesin stamina sayısı yerine yalnız üç bant; bilinmeyen değer "orta" kabul edilir
func stamina_bandi(deger: float) -> String:
	if deger >= 60.0:
		return "yuksek"
	if deger >= 25.0:
		return "orta"
	if deger >= 0.0:
		return "dusuk"
	return "orta"


# Uyarlandı: YOK — glue: allowlist benzeri tip ve alan doğrulaması (AC-S2 ruhu); geçersiz girdi bilgiye yazılmaz
func _girdi_gecerli(girdi: Dictionary) -> bool:
	var pid = girdi.get("player_id", null)
	if typeof(pid) != TYPE_INT or int(pid) < 0:
		return false
	for anahtar in ["visible", "heard", "blocking", "los_blocked"]:
		if girdi.has(anahtar) and typeof(girdi[anahtar]) != TYPE_BOOL:
			return false
	if girdi.has("position") and typeof(girdi["position"]) != TYPE_VECTOR3:
		return false
	for anahtar in ["now", "stamina"]:
		if girdi.has(anahtar) and not (typeof(girdi[anahtar]) == TYPE_INT or typeof(girdi[anahtar]) == TYPE_FLOAT):
			return false
	return true
