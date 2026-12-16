# Uyarlandı: godot-utility-ai/addons/utility_ai/core/utility_ai.gd (MIT) — en yüksek skoru seçme fikri; rastgele eşitlik yerine sıralı deterministik tie-break
extends RefCounted

const PROFILLER := {
	"KIR_ACISI": {"blind_angle": 1.5},
	"NEFES_VERGICISI": {"exhaust": 1.5},
	"KILIC_YANKISI": {"break_rhythm": 1.5},
}
const HEDEF_SIRASI := ["koru", "hayatta_kal", "ritmi_boz", "takimi_ayir", "tuket", "yaklas"]
const KORU_TABAN := 1.5
const GORUS_DISI_YAKLAS_CARPAN := 1.4
const ARKADAN_YAKLAS_EK := 0.2
const GORUS_ICINDE_HAYATTA_KAL_EK := 0.3
const GORUS_ICINDE_CAN_ESIK := 0.5
const GORUS_ICINDE_RITIM_EK := 0.15
const GOAL_WEIGHT_TO_GOAL := {
	"survive": "hayatta_kal",
	"blind_angle": "yaklas",
	"exhaust": "tuket",
	"break_rhythm": "ritmi_boz",
	"separate": "takimi_ayir",
	"protect": "koru",
}


# Uyarlandı: godot-utility-ai/addons/utility_ai/core/utility_ai_behavior.gd (MIT) — ağırlıklı toplam skor fikri; yeniden yazıldı
func hedef_sec(durum: Dictionary, agirliklar: Dictionary) -> Dictionary:
	var stamina_bandi := String(durum.get("stamina_band", "orta"))
	var blokluyor := bool(durum.get("blocking", false))
	var gorus_icinde_var: bool = durum.has("gorus_icinde")
	var gorus_icinde: bool = bool(durum.get("gorus_icinde", true))
	var gorus_disi_aci: float = float(durum.get("gorus_disi_aci", 0.0))
	var gorus_disi: bool = (not gorus_icinde) if gorus_icinde_var else (gorus_disi_aci > 0.0)
	var arkadan: bool = bool(durum.get("arkadan", false))
	var ritim_duzenli := bool(durum.get("ritim_duzenli", false))
	var can_orani := clampf(float(durum.get("can_orani", 1.0)), 0.0, 1.0)
	var olum_yogunlugu := clampf(float(durum.get("olum_yogunlugu", 0.0)), 0.0, 1.0)
	var oyuncu_sayisi := int(durum.get("oyuncu_sayisi", 1))
	var takim_mesafesi := float(durum.get("takim_mesafesi", INF))
	var hayatta_kal_izinli := bool(durum.get("hayatta_kal_izinli", true))
	var hayatta_kal_tetikli := (can_orani <= 0.35 or olum_yogunlugu >= 0.5) and hayatta_kal_izinli
	var zorunlu_yaklas := bool(durum.get("geri_cekilme_zorunlu_yaklas", false))
	var yarali_dost: Dictionary = durum.get("yarali_dost", {})
	var koru_tetikli: bool = not yarali_dost.is_empty() and can_orani > 0.35 and not zorunlu_yaklas
	var neden := ""
	if hayatta_kal_tetikli:
		neden = "can_az" if can_orani <= 0.35 else "cok_kayip"
	var ayirma_tetikli := oyuncu_sayisi >= 2 and takim_mesafesi <= 5.0
	var puanlar: Dictionary = {
		"koru": (KORU_TABAN * _agirlik(agirliklar, "protect")) if koru_tetikli else 0.0,
		"yaklas": (1.2 if blokluyor or gorus_disi else 0.45) * _agirlik(agirliklar, "blind_angle"),
		"tuket": (1.15 if stamina_bandi == "yuksek" else 0.15) * _agirlik(agirliklar, "exhaust"),
		"hayatta_kal": -INF if zorunlu_yaklas or not hayatta_kal_izinli else (1.2 if hayatta_kal_tetikli else 0.15) * _agirlik(agirliklar, "survive"),
		"ritmi_boz": (1.15 if ritim_duzenli else 0.15) * _agirlik(agirliklar, "break_rhythm"),
		"takimi_ayir": (1.25 if ayirma_tetikli else 0.1) * _agirlik(agirliklar, "separate"),
	}
	if gorus_icinde_var:
		if not gorus_icinde:
			puanlar["yaklas"] = float(puanlar["yaklas"]) * GORUS_DISI_YAKLAS_CARPAN
		elif can_orani <= GORUS_ICINDE_CAN_ESIK:
			if not zorunlu_yaklas and hayatta_kal_izinli:
				puanlar["hayatta_kal"] = float(puanlar["hayatta_kal"]) + GORUS_ICINDE_HAYATTA_KAL_EK
		else:
			puanlar["ritmi_boz"] = float(puanlar["ritmi_boz"]) + GORUS_ICINDE_RITIM_EK
	if zorunlu_yaklas:
		if arkadan:
			puanlar["yaklas"] = float(puanlar["yaklas"]) + ARKADAN_YAKLAS_EK
		return {"target_id": int(durum.get("target_id", -1)), "goal": "yaklas", "score": puanlar["yaklas"], "scores": puanlar, "neden": ""}
	if arkadan:
		puanlar["yaklas"] = float(puanlar["yaklas"]) + ARKADAN_YAKLAS_EK
	var secilen := ""
	var en: float = -INF
	# Uyarlandı: YOK — glue: sabit sıra ile yalnız katı ">" karşılaştırması; eşitlikte alfabetik ilk kazanır (deterministik)
	for hedef in HEDEF_SIRASI:
		if float(puanlar[hedef]) > en:
			en = float(puanlar[hedef])
			secilen = hedef
	return {"target_id": int(durum.get("target_id", -1)), "goal": secilen, "score": en, "scores": puanlar, "neden": neden if secilen == "hayatta_kal" else ""}


# Uyarlandı: YOK — glue: profil adından ağırlık sözlüğü (varsayılan 1.0; üç profil)
func profil_agirliklari(profil: String) -> Dictionary:
	var temel: Dictionary = {"survive": 1.0, "blind_angle": 1.0, "exhaust": 1.0, "break_rhythm": 1.0, "separate": 1.0}
	if PROFILLER.has(profil):
		for anahtar in PROFILLER[profil].keys():
			temel[anahtar] = float(PROFILLER[profil][anahtar])
	return temel


# Uyarlandı: YOK — glue: kişilik ağırlığı × komutan ağırlığı (anahtar bazlı çarpım; eksik komutan anahtarı 1.0)
func komutan_carp(temel: Dictionary, komut: Dictionary) -> Dictionary:
	var sonuc: Dictionary = temel.duplicate()
	for anahtar in komut.keys():
		if sonuc.has(anahtar):
			sonuc[anahtar] = float(sonuc[anahtar]) * float(komut[anahtar])
	return sonuc


# Uyarlandı: YOK — glue: eksik ağırlık 1.0 kabul edilir
func _agirlik(agirliklar: Dictionary, anahtar: String) -> float:
	return float(agirliklar.get(anahtar, 1.0))
