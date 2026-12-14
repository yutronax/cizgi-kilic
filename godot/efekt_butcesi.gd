extends RefCounted

func limit(tip: String, _oyuncu_id: int = 0) -> int:
	return {"particle": 256, "trail": 24, "spark": 8, "death_piece": 6}.get(tip, 0)

func butce_karari(tip: String, aktif: Array, yeni_oncelik: int, oyuncu_id: int = 0) -> Dictionary:
	var sinir: int = limit(tip, oyuncu_id)
	if aktif.size() < sinir:
		return {"karar": "ACCEPT", "index": -1, "log": ""}
	var log: String = "FX_BUDGET_DROP type=%s active=%d limit=%d" % [tip, aktif.size(), sinir]
	var secim: int = -1
	var dusuk: int = yeni_oncelik
	var eski: float = -1.0
	for i in aktif.size():
		var kayit: Dictionary = aktif[i]
		var oncelik: int = kayit.oncelik
		var yas: float = kayit.yas
		if oncelik < yeni_oncelik and (secim < 0 or oncelik < dusuk or (oncelik == dusuk and yas > eski)):
			secim = i
			dusuk = oncelik
			eski = yas
	if secim < 0:
		return {"karar": "DROP", "index": -1, "log": log}
	return {"karar": "RECYCLE_OLDEST", "index": secim, "log": log}

func olum_parcasi_karari(aktif: int) -> Dictionary:
	var yeni: int = aktif + 2
	if yeni <= 6:
		return {"karar": "ACCEPT", "adet": 2, "geri_donustur": 0, "aktif_sonra": yeni, "log": ""}
	return {"karar": "RECYCLE_OLDEST", "adet": 2, "geri_donustur": yeni - 6, "aktif_sonra": 6, "log": "FX_BUDGET_DROP type=death_piece active=%d limit=6" % aktif}

func sarsinti_birlestir(mevcut: float, yeni: float, ust_sinir: float) -> float:
	return minf(mevcut + yeni, ust_sinir)
