# Uyarlandı: godot-utility-ai/addons/utility_ai/core/utility_ai.gd (MIT) — en yüksek skoru seçme fikri; rastgele eşitlik yerine sıralı deterministik tie-break
extends RefCounted

const PROFILLER := {
	"KIR_ACISI": {"blind_angle": 1.5},
	"NEFES_VERGICISI": {"exhaust": 1.5},
	"KILIC_YANKISI": {"break_rhythm": 1.5},
}
const HEDEF_SIRASI := ["hayatta_kal", "ritmi_boz", "takimi_ayir", "tuket", "yaklas"]
const GOAL_WEIGHT_TO_GOAL := {
	"survive": "hayatta_kal",
	"blind_angle": "yaklas",
	"exhaust": "tuket",
	"break_rhythm": "ritmi_boz",
	"separate": "takimi_ayir",
}


# Uyarlandı: godot-utility-ai/addons/utility_ai/core/utility_ai_behavior.gd (MIT) — ağırlıklı toplam skor fikri; yeniden yazıldı
func hedef_sec(durum: Dictionary, agirliklar: Dictionary) -> Dictionary:
	var mesafe: float = float(durum.get("distance", 0.0))
	var dusuk: bool = String(durum.get("stamina_band", "orta")) == "dusuk"
	var takim_arasi_acik: bool = bool(durum.get("takim_arasi_acik", false))
	var puanlar: Dictionary = {
		"yaklas": (1.0 + (0.5 if mesafe > 2.2 else 0.0)) * _agirlik(agirliklar, "blind_angle"),
		"tuket": (0.3 + (0.6 if dusuk else 0.0)) * _agirlik(agirliklar, "exhaust"),
		"hayatta_kal": (0.4 + (0.3 if dusuk else 0.0)) * _agirlik(agirliklar, "survive"),
		"ritmi_boz": 0.4 * _agirlik(agirliklar, "break_rhythm"),
		"takimi_ayir": (1.2 if takim_arasi_acik else 0.2) * _agirlik(agirliklar, "separate"),
	}
	var secilen := ""
	var en: float = -INF
	# Uyarlandı: YOK — glue: sabit sıra ile yalnız katı ">" karşılaştırması; eşitlikte alfabetik ilk kazanır (deterministik)
	for hedef in HEDEF_SIRASI:
		if float(puanlar[hedef]) > en:
			en = float(puanlar[hedef])
			secilen = hedef
	return {"target_id": int(durum.get("target_id", -1)), "goal": secilen, "score": en, "scores": puanlar}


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
