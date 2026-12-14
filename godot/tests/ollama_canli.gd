# F2.10 canlı teşhis betiği (ağ ister; test suite'e EKLENMEZ).
# Ön koşul: Ollama çalışıyor (http://localhost:11434), model qwen3:4b indirilmiş.
# Koş: godot --headless --path godot -s res://tests/ollama_canli.gd
# Anahtar yazdırılmaz; yalnız sağlayıcı logu ve seçilen strateji yazılır.
extends SceneTree

const EVREN_KOMUTAN := preload("res://ai/evren_komutan.gd")
const SURE := 240.0

var _komutan = null
var _gecen := 0.0
var _bitti := false


func _initialize() -> void:
	_baslat.call_deferred()


func _baslat() -> void:
	_komutan = EVREN_KOMUTAN.new()
	_komutan.saglayici_ayarla("ollama")
	_komutan.ebeveyn_ayarla(root)
	var ozet := {"summary": "dalga 1, oyuncu 2, blok_orani 0.7, ort_stamina 85, birbirine_mesafe 3, olen_yaratik 6/6", "wave": 1}
	var sonuc: Dictionary = _komutan.dalga_cagir(1, true, ozet)
	print("OLLAMA_CANLI cagri code=%s ok=%s" % [sonuc.get("code"), sonuc.get("ok")])
	if not bool(sonuc.get("ok", false)):
		quit(3)


func _process(delta: float) -> bool:
	if _bitti:
		return false
	_gecen += delta
	var z: Dictionary = _komutan.zaman_asimi_denetle()
	if _komutan.cevap_var():
		var c: Dictionary = _komutan.cevap_al()
		_bitti = true
		print("OLLAMA_CANLI sonuc=SUCCESS strategy=%s agirliklar=%s gecen=%.1fs" % [c.get("strategy"), str(c.get("goal_weights")), _gecen])
		quit(0)
		return false
	if not bool(z.get("ok", true)) or _gecen > SURE:
		_bitti = true
		print("OLLAMA_CANLI sonuc=FAIL code=%s gecen=%.1fs" % [z.get("code"), _gecen])
		quit(1)
	return false
