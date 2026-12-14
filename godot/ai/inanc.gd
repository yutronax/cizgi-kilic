# Uyarlandı: godot-goap/world/world_state.gd (MIT) — durum anahtar-değer sözlüğü fikri; kod yeniden yazıldı
extends RefCounted

const BANDLAR := ["yuksek", "orta", "dusuk"]


# Uyarlandı: godot-goap/world/world_state.gd (MIT) — set_state/get_state yerine tek seferlik sözlük üretimi
func dunya_durumu(hedef_bilgi: Dictionary, dusman_konumu: Vector3, dusman_id: int, seed: int) -> Dictionary:
	var gecerli: bool = hedef_bilgi.get("code", "") == "AI_PERCEIVED"
	var band: String = String(hedef_bilgi.get("stamina_band", "orta")) if gecerli else "orta"
	if not BANDLAR.has(band):
		band = "orta"
	var hedef_id := -1
	var mesafe := 0.0
	if gecerli:
		hedef_id = int(hedef_bilgi["player_id"])
		var konum: Vector3 = hedef_bilgi["position"]
		mesafe = dusman_konumu.distance_to(konum)
	return {
		"enemy_id": dusman_id,
		"target_id": hedef_id,
		"hedef_var": hedef_id >= 0,
		"hedef_gorunur": gecerli,
		"distance": mesafe,
		"stamina_band": band,
		"seed": seed,
	}
