# F2.14 canlı çeşitlilik betiği (ağ ister; test suite'e EKLENMEZ).
# Koş: godot --headless --path godot -s res://tests/komutan_cesitlilik.gd
extends SceneTree

const EVREN_KOMUTAN := preload("res://ai/evren_komutan.gd")
const SURE := 240.0
const OZETLER := [
	["cok_blok", "oyuncu_sayisi=2, blok_orani=0.8, ortalama_stamina=60, oyuncular_arasi_mesafe=8, olen_toplam=2/6, saldiri_ritmi=duzensiz"],
	["yuksek_stamina", "oyuncu_sayisi=2, blok_orani=0.1, ortalama_stamina=90, oyuncular_arasi_mesafe=8, olen_toplam=2/6, saldiri_ritmi=duzensiz"],
	["duzenli_ritim", "oyuncu_sayisi=1, blok_orani=0.2, ortalama_stamina=50, oyuncular_arasi_mesafe=0, olen_toplam=2/6, saldiri_ritmi=duzenli 0.8 sn"],
	["yakin_takim", "oyuncu_sayisi=2, blok_orani=0.2, ortalama_stamina=50, oyuncular_arasi_mesafe=3, olen_toplam=2/6, saldiri_ritmi=duzensiz"],
	["karisik", "oyuncu_sayisi=2, blok_orani=0.3, ortalama_stamina=55, oyuncular_arasi_mesafe=9, olen_toplam=2/6, saldiri_ritmi=duzensiz"],
]

var _komutan = null
var _indeks := 0
var _gecen := 0.0
var _istek_baslangici := 0.0
var _stratejiler := {}


func _initialize() -> void:
	_baslat.call_deferred()


# Uyarlandı: YOK — glue: sabit özetleri gerçek komutan çağrı/prompt yoluna sırayla verir
func _baslat() -> void:
	_komutan = EVREN_KOMUTAN.new()
	_komutan.saglayici_ayarla("ollama")
	_komutan.ebeveyn_ayarla(root)
	_sonraki_ozeti_sor()


# Uyarlandı: YOK — glue: her canlı vaka için ayrı dalga numarasıyla gerçek dalga_cagir yolunu kullanır
func _sonraki_ozeti_sor() -> void:
	_istek_baslangici = _gecen
	var sonuc: Dictionary = _komutan.dalga_cagir(_indeks + 1, true, {"summary": OZETLER[_indeks][1], "wave": _indeks + 1})
	if not bool(sonuc.get("ok", false)):
		print("OZET=%s strategy=FAIL weights={} sure=%.1f" % [OZETLER[_indeks][0], _gecen - _istek_baslangici])
		quit(3)


func _process(delta: float) -> bool:
	_gecen += delta
	var zaman_asimi: Dictionary = _komutan.zaman_asimi_denetle()
	if _komutan.cevap_var():
		var cevap: Dictionary = _komutan.cevap_al()
		var strateji := str(cevap.get("strategy", ""))
		_stratejiler[strateji] = true
		print("OZET=%s strategy=%s weights=%s sure=%.1f load_duration=%.3f total_duration=%.3f" % [OZETLER[_indeks][0], strateji, str(cevap.get("goal_weights", {})), _gecen - _istek_baslangici, float(cevap.get("load_duration", -1.0)), float(cevap.get("total_duration", -1.0))])
		_indeks += 1
		if _indeks >= OZETLER.size():
			print("CESITLILIK farkli_strateji=%d hedef=4" % _stratejiler.size())
			quit(0 if _stratejiler.size() >= 4 else 2)
		else:
			_sonraki_ozeti_sor()
	elif not bool(zaman_asimi.get("ok", true)) or _gecen - _istek_baslangici > SURE:
		print("OZET=%s strategy=FAIL weights={} sure=%.1f" % [OZETLER[_indeks][0], _gecen - _istek_baslangici])
		quit(1)
	return false
