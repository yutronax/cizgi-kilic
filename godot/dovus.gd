class_name Dovus
extends RefCounted

# Uyarlandı: YOK — glue: host yaw sınırı; en fazla bu hızla (rad/sn) dönüş kabul edilir, aşan kısım kırpılır (reddedilmez)
const MAX_DONUS_HIZI := 20.0
const DONUS_TOLERANS := 0.2
const NORMAL_SALDIRI_HIZI := 1.2
const NORMAL_SALDIRI_SURE_SN := 0.76
const NORMAL_VURUS_SN := 0.66
const NORMAL_BEKLEME_SN := 1.2
const CIFT_TIK_SURE_SN := 0.25

# Uyarlandı: Third-Person-Controller---Godot-Souls-like/scripts/PlayerTemplate.gd::_physics_process (MIT) — koşu/yürüme durumuna göre kaynak tüketimi ayrımı
static func stamina_guncelle(stamina: float, son_harcama: float, simdi: float, dt: float, kosuyor: bool, duraklat: bool = false) -> float:
	if kosuyor:
		return clampf(stamina - 15.0 * dt, 0.0, 100.0)
	if duraklat:
		return clampf(stamina, 0.0, 100.0)
	if simdi - son_harcama >= 0.75:
		return clampf(stamina + 20.0 * dt, 0.0, 100.0)
	return clampf(stamina, 0.0, 100.0)

# Uyarlandı: Third-Person-Controller---Godot-Souls-like/scripts/PlayerTemplate.gd::roll (MIT) — eylem öncesi kaynak kapısı
static func stamina_harca(stamina: float, maliyet: float) -> Dictionary:
	if maliyet < 0.0 or stamina < maliyet:
		return {"basarili": false, "stamina": clampf(stamina, 0.0, 100.0)}
	return {"basarili": true, "stamina": clampf(stamina - maliyet, 0.0, 100.0)}

# Uyarlandı: Third-Person-Controller---Godot-Souls-like/scripts/PlayerTemplate.gd::attack1,attack2,bigattack (MIT) — ardışık saldırı girdisini özel saldırıya çevirme fikri
static func tik_ayir(ilk_tik: float, ikinci_tik: float, stamina: float, uygun: bool) -> Dictionary:
	if not uygun:
		return {"tur": "normal", "normal_iptal": false}
	var fark: float = ikinci_tik - ilk_tik
	if fark <= 0.25 and fark >= 0.0 and stamina > 50.0:
		return {"tur": "hiper", "normal_iptal": true}
	if fark > 0.25:
		return {"tur": "iki_normal", "normal_iptal": false}
	return {"tur": "normal", "normal_iptal": false}

# Uyarlandı: YOK — glue: yatay görüş yayında kalan hedefleri tekilleştirir
static func yayda_hedefler(konum: Vector3, ileri: Vector3, hedefler: Dictionary, menzil: float, toplam_aci: float) -> Array:
	var sonuc: Array = []
	for hedef_id in hedefler:
		var hedef_konum: Vector3 = hedefler[hedef_id]
		var fark: Vector3 = hedef_konum - konum
		fark.y = 0.0
		if fark.length() <= menzil and yay_acisi_gecerli(ileri, fark, toplam_aci):
			sonuc.append(hedef_id)
	return sonuc

# Uyarlandı: YOK — glue: blok konisi, stamina maliyeti ve blok kırılmasını tek sonuçta çözer
static func blok_darbesi(blok_aktif: bool, stamina: float, oyuncu_ileri: Vector3, darbe_yonu: Vector3, tam_hasar: int, peer_id: int) -> Dictionary:
	if not blok_aktif or not blok_acisi_gecerli(oyuncu_ileri, darbe_yonu):
		return {"durum":"HASAR_OK","bloklandi":false,"hasar":tam_hasar,"stamina":stamina,"log":"HASAR_OK peer_id=%d bloklandi=false neden=koni_disi" % peer_id}
	if stamina < 20.0:
		return {"durum":"BLOK_KIRILDI","hasar":tam_hasar,"kilit_suresi":1.0,"stamina":stamina,"log":"BLOK_KIRILDI peer_id=%d stamina=%s" % [peer_id, _sayi(stamina)]}
	return {"durum":"BLOK_DARBE_OK","hasar":0,"stamina_maliyeti":20,"stamina":stamina - 20.0,"log":"BLOK_DARBE_OK peer_id=%d hasar=0 stamina=%s" % [peer_id, _sayi(stamina - 20.0)]}

# Uyarlandı: Third-Person-Controller---Godot-Souls-like/scripts/PlayerTemplate.gd::attack1,bigattack,_physics_process (MIT) — saldırı/durum kapılarını host doğrulamasına taşır
static func host_istek_dogrula(istek: Dictionary, peer_id: int, host_durum: Dictionary, simdi: float) -> Dictionary:
	if istek.size() != 3 or not istek.has("tip") or not istek.has("yaw") or not istek.has("sequence"):
		return sonuc_red("gecersiz_istek", {"peer_id":peer_id})
	var tip: String = String(istek["tip"])
	if tip not in ["normal","hiper","blok_basla","blok_bitir"]:
		return sonuc_red("gecersiz_istek", {"peer_id":peer_id})
	var yaw: float = float(istek["yaw"])
	if not is_finite(yaw):
		return sonuc_red("gecersiz_yaw", {"peer_id":peer_id})
	var son_yaw: float = float(host_durum.get("son_yaw", 0.0))
	var son_yaw_zamani: float = float(host_durum.get("son_yaw_zamani", -INF))
	var fark: float = wrapf(yaw - son_yaw, -PI, PI)
	var izin: float = INF if son_yaw_zamani == -INF else MAX_DONUS_HIZI * maxf(0.0, simdi - son_yaw_zamani) + DONUS_TOLERANS
	var kirpildi: bool = absf(fark) > izin
	if kirpildi:
		yaw = wrapf(son_yaw + signf(fark) * izin, -PI, PI)
	var sequence: int = int(istek["sequence"])
	if sequence <= int(host_durum.get("son_sequence", 0)):
		return sonuc_red("sequence_tekrar", {"peer_id":peer_id,"sequence":sequence})
	var blok: bool = bool(host_durum.get("blok_aktif", false))
	if tip == "blok_basla":
		if blok: return sonuc_red("gecersiz_durum", {"tip":tip,"peer_id":peer_id})
		return {"durum":"BLOK_OK","aktif":true,"stamina":float(host_durum.get("stamina",0.0)),"yaw":yaw,"kirpildi":kirpildi,"log":"BLOK_OK aktif=true peer_id=%d" % peer_id}
	if tip == "blok_bitir":
		if not blok: return sonuc_red("gecersiz_durum", {"tip":tip,"peer_id":peer_id})
		return {"durum":"BLOK_OK","aktif":false,"stamina":float(host_durum.get("stamina",0.0)),"yaw":yaw,"kirpildi":kirpildi,"log":"BLOK_OK aktif=false peer_id=%d" % peer_id}
	if blok: return sonuc_red("blok_aktif", {"peer_id":peer_id})
	if tip == "normal" and float(host_durum.get("stamina",0.0)) < 10.0:
		var mevcut: float = float(host_durum.get("stamina",0.0))
		return {"durum":"SALDIRI_RED","reason":"stamina_yetersiz","tip":"normal","mevcut":mevcut,"gerekli_esik":10,"log":"SALDIRI_RED reason=stamina_yetersiz tip=normal mevcut=%s gerekli_esik=10" % _sayi(mevcut)}
	if tip == "hiper" and float(host_durum.get("stamina",0.0)) <= 50.0:
		var mevcut: float = float(host_durum.get("stamina",0.0))
		return {"durum":"SALDIRI_RED","reason":"stamina_yetersiz","tip":"hiper","mevcut":mevcut,"gerekli_esik":50,"log":"SALDIRI_RED reason=stamina_yetersiz tip=hiper mevcut=%s gerekli_esik=50" % _sayi(mevcut)}
	var son_deger: Variant = host_durum.get("son_saldiri_zamani", -INF)
	var son: float = -INF if son_deger == null else float(son_deger)
	var yukseltiyor: bool = tip == "hiper" and host_durum.has("bekleyen") and String(host_durum.get("son_saldiri_turu", "")) == "normal" and simdi - son <= CIFT_TIK_SURE_SN + 0.000001
	if not yukseltiyor and not siklik_gecerli(tip, son, simdi): return sonuc_red("siklik_siniri", {"tip":tip,"peer_id":peer_id})
	return {"durum":"ISTEK_OK","tip":tip,"peer_id":peer_id,"sequence":sequence,"yaw":yaw,"kirpildi":kirpildi}

# Uyarlandı: Third-Person-Controller---Godot-Souls-like/scripts/PlayerTemplate.gd::bigattack,roll (MIT) — ileri dash davranışını yatay ve sınırlı hedef konuma dönüştürür
static func hiper_hedef_konum(baslangic: Vector3, ileri: Vector3, fizik_siniri: float, sure: float, peer_id: int) -> Dictionary:
	if fizik_siniri > 4.0 or sure > 0.35:
		return sonuc_red("hiper_mesafe_siniri", {"peer_id":peer_id})
	var yatay: Vector3 = Vector3(ileri.x,0.0,ileri.z).normalized()
	return {"durum":"HIPER_HAREKET_OK","konum":baslangic + yatay * fizik_siniri,"sure":sure}

# Uyarlandı: YOK — glue: tüm oyuncu durumları için tek tam başlangıç sözlüğü (host ve istemci aynı kaynağı kullanır)
static func durum_olustur(_peer_id: int) -> Dictionary:
	return {"stamina":100.0,"blok_aktif":false,"son_yaw":0.0,"son_sequence":0,"son_normal":-INF,"son_hiper":-INF,"son_harcama":-INF,"son_saldiri_turu":null,"son_saldiri_zamani":null}

# Uyarlandı: YOK — glue: beş alanlı eski yük korunur; kosuyor/comeliyor ortak animasyon için isteğe bağlı ek alanlardır
static func oyuncu_durum_yuku(peer_id: int, durum: Dictionary) -> Dictionary:
	return {"peer_id":peer_id,"blok_aktif":bool(durum.get("blok_aktif",false)),"stamina":float(durum.get("stamina",0.0)),"son_saldiri_turu":durum.get("son_saldiri_turu",null),"son_saldiri_zamani":durum.get("son_saldiri_zamani",null),"kosuyor":bool(durum.get("kosuyor",false)),"comeliyor":bool(durum.get("comeliyor",false))}

# Uyarlandı: YOK — glue: davranış sözleşmesindeki açık ret sözlüğünü ve logunu üretir
static func sonuc_red(reason: String, ek: Dictionary = {}) -> Dictionary:
	var r: Dictionary = {"durum":"SALDIRI_RED","reason":reason}
	var log: String = "SALDIRI_RED reason=%s" % reason
	match reason:
		"gecersiz_istek","gecersiz_yaw","blok_aktif","atomik_dogrulama": log += " peer_id=%d" % int(ek.get("peer_id",0))
		"siklik_siniri","gecersiz_durum": r.tip=ek.tip; log += " tip=%s peer_id=%d" % [ek.tip,ek.peer_id]
		"hiper_mesafe_siniri": log += " peer_id=%d" % int(ek.peer_id)
		"sequence_tekrar": r.sequence=int(ek.sequence); log += " peer_id=%d sequence=%d" % [ek.peer_id,ek.sequence]
	r.log = log
	return r

# Uyarlandı: YOK — glue: hedef sayısına göre kesin hasarlı açık başarı sonucu üretir
static func sonuc_ok(tip: String, hit_count: int, stamina: float) -> Dictionary:
	var hasar: int = (25 if tip == "normal" else 40) if hit_count > 0 else 0
	return {"durum":"SALDIRI_OK","tip":tip,"hit_count":hit_count,"hasar":hasar,"stamina":stamina,"log":"SALDIRI_OK tip=%s hit_count=%d stamina=%s" % [tip,hit_count,_sayi(stamina)]}

# Uyarlandı: YOK — glue: saldırı türüne ait kesin sıklık sınırını denetler
static func siklik_gecerli(tip: String, son: float, simdi: float) -> bool:
	# Float toleransi: 10.0 - 9.65 gibi sınır değerleri ikili kesirde 0.35 altına düşebilir.
	return simdi - son >= NORMAL_BEKLEME_SN - 0.000001

# Uyarlandı: YOK — glue: 120 derecelik blok konisini yatay düzlemde denetler
static func blok_acisi_gecerli(ileri: Vector3, darbe_yonu: Vector3) -> bool:
	return yay_acisi_gecerli(ileri, darbe_yonu, 120.0)

# Uyarlandı: YOK — glue: iki yatay vektör arasındaki açıyı toplam yay sınırıyla karşılaştırır
static func yay_acisi_gecerli(ileri: Vector3, hedef_yonu: Vector3, toplam_aci: float) -> bool:
	var a: Vector3 = Vector3(ileri.x,0.0,ileri.z).normalized()
	var b: Vector3 = Vector3(hedef_yonu.x,0.0,hedef_yonu.z).normalized()
	if a.is_zero_approx() or b.is_zero_approx(): return false
	return a.angle_to(b) <= deg_to_rad(toplam_aci * 0.5) + 0.00001

# Uyarlandı: YOK — glue: başarısız uygulamada tüm yetkili snapshot alanlarını geri verir
static func atomik_uygula(once: Dictionary, sonra: Dictionary, uygulama_hatasi: bool, peer_id: int) -> Dictionary:
	if uygulama_hatasi:
		var r: Dictionary = once.duplicate(true)
		r.merge(sonuc_red("atomik_dogrulama", {"peer_id":peer_id}), true)
		return r
	return sonra.duplicate(true)

# Uyarlandı: YOK — glue: sessiz başarıyı açık sonuca dönüştürür
static func islem_sonucu(degisti: bool, tamamlandi: bool, durum: String, tip: String, peer_id: int) -> Dictionary:
	if not degisti and not tamamlandi and durum.is_empty():
		return {"durum":"SALDIRI_RED","reason":"sonucsuz_islem","log":"SALDIRI_RED reason=sonucsuz_islem peer_id=%d tip=%s" % [peer_id,tip]}
	return {"durum":durum}

# Uyarlandı: YOK — glue: kesişen hiperleri özel kombo olmadan bağımsız sonuçlara ayırır
static func hiperleri_coz(peer_ids: Array, _pencere: float) -> Array:
	var sonuc: Array = []
	for peer_id in peer_ids: sonuc.append({"durum":"SALDIRI_OK","tip":"hiper","peer_id":peer_id})
	return sonuc

# Uyarlandı: YOK — glue: loglardaki tam sayılı floatları kararlı biçimde yazar
static func _sayi(deger: float) -> String:
	return str(int(deger)) if is_equal_approx(deger, roundf(deger)) else str(deger)
