extends RefCounted

func sec(asset: String, yuklendi: bool, fallback: String, daha_once_loglandi: bool) -> Dictionary:
	if yuklendi:
		return {"secim": "LOADED", "fallback": "", "log": "", "log_anahtari": ""}
	return {"secim": "FALLBACK", "fallback": fallback, "log": "" if daha_once_loglandi else "ASSET_FALLBACK asset=%s fallback=%s" % [asset, fallback], "log_anahtari": asset}

func ozet(sonuclar: Array) -> Dictionary:
	var yuklenen: int = 0
	var indeksler: Array = []
	for i in sonuclar.size():
		if sonuclar[i]:
			yuklenen += 1
		else:
			indeksler.append(i)
	var hata: int = indeksler.size()
	return {"durum": "PARTIAL_SUCCESS", "loaded": yuklenen, "fallback": hata, "failed": hata, "fallback_indeksleri": indeksler, "log": "ASSET_PARTIAL_SUCCESS loaded=%d fallback=%d failed=%d" % [yuklenen, hata, hata]}
