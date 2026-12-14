# F2.9 teşhis betiği (ağ ister; test suite'e EKLENMEZ).
# Koş: godot --headless --path godot -s res://tests/evren_canli.gd
# Anahtar ASLA yazdırılmaz; yalnız result adı, http kodu ve gövdenin ilk 200 karakteri.
extends SceneTree

const URL := "https://evren-llmapi.ssyz.org.tr/v1/chat/completions"
const MODEL := "deepseek-v4.1-flash"
const SURE := 60.0
const SONUC_ADLARI := ["SUCCESS", "CHUNKED_BODY_SIZE_MISMATCH", "CANT_CONNECT", "CANT_RESOLVE", "CONNECTION_ERROR", "TLS_HANDSHAKE_ERROR", "NO_RESPONSE", "BODY_SIZE_LIMIT_EXCEEDED", "BODY_DECOMPRESS_FAILED", "REQUEST_FAILED", "DOWNLOAD_FILE_CANT_OPEN", "DOWNLOAD_FILE_WRITE_ERROR", "REDIRECT_LIMIT_REACHED", "TIMEOUT"]

var _http: HTTPRequest = null
var _gecen := 0.0
var _bitti := false
var _t0 := 0


func _initialize() -> void:
	_baslat.call_deferred()


func _baslat() -> void:
	var anahtar := _anahtar_oku()
	if anahtar.is_empty():
		print("EVREN_CANLI anahtar_yok")
		quit(2)
		return
	_t0 = Time.get_ticks_msec()
	_http = HTTPRequest.new()
	_http.timeout = SURE
	root.add_child(_http)
	_http.request_completed.connect(_on_bitti)
	var basliklar := PackedStringArray(["Content-Type: application/json", "Authorization: Bearer " + anahtar])
	var govde := JSON.stringify({"model": MODEL, "messages": [{"role": "user", "content": "Sadece OK yaz."}]})
	var istek_kodu := _http.request(URL, basliklar, HTTPClient.METHOD_POST, govde)
	print("EVREN_CANLI request_kodu=%d (0=OK)" % istek_kodu)
	if istek_kodu != OK:
		quit(3)


func _process(delta: float) -> bool:
	if _bitti:
		return false
	_gecen += delta
	if _gecen > SURE + 5.0:
		print("EVREN_CANLI zaman_asimi_bekleme_bitti")
		quit(4)
	return false


func _on_bitti(sonuc: int, kod: int, _basliklar: PackedStringArray, govde: PackedByteArray) -> void:
	_bitti = true
	var adi: String = SONUC_ADLARI[sonuc] if sonuc >= 0 and sonuc < SONUC_ADLARI.size() else "BILINMIYOR"
	var metin := govde.get_string_from_utf8().substr(0, 200)
	print("EVREN_CANLI result=%s(%d) code=%d sure=%.1fs govde=%s" % [adi, sonuc, kod, (Time.get_ticks_msec() - _t0) / 1000.0, metin])
	quit(0 if sonuc == HTTPRequest.RESULT_SUCCESS and kod == 200 else 1)


func _anahtar_oku() -> String:
	var ortam := OS.get_environment("EVREN_LLM_API_KEY").strip_edges()
	if not ortam.is_empty():
		return ortam
	var ev := OS.get_environment("USERPROFILE")
	if ev.is_empty():
		ev = OS.get_environment("HOME")
	var yol := ev.path_join(".config/evren/api_key")
	if ev.is_empty() or not FileAccess.file_exists(yol):
		return ""
	return FileAccess.get_file_as_string(yol).strip_edges()
