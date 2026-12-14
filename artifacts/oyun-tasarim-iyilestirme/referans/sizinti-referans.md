# Gemini web — çıkış sızıntısı

Godot 4.x (özellikle 4.3–4.8 sürümleri) üzerinde --quit-after veya pencere kapatıldığında karşılaştığınız bu hata ve uyarılar, GDScript nesne yaşam döngüsü, rendering server temizleme sırası (shutdown order race condition) ve static/pooled kaynakların serbest bırakılmamasının klasik bir birleşimidir.
Söz konusu hata mesajlarındaki:
ObjectDB leaks (25 instances): Sahne ağacından koparılmış ancak bellekte kalmış nesneler (Node/Resource/RefCounted).
GeometryInstanceForwardClustered / Instance / Mesh / VertexBuffer / Material / Shader leaks: Bu sızan nesnelere bağlı 3D çizim (MeshInstance3D, ImmediateMesh) kaynaklarının RenderingServer tarafından yok edilememesi.
Leaked instance dependency: RenderingServer'ın nesneyi silerken bağlı olduğu Godot Instance'ının silindiğine dair bildirim alamaması (instance_notify_deleted).
1. Olası Nedenler (Root Causes)
Efekt Havuzu (MeshInstance3D Pool) ve remove_child() Tuzağı:
Havuzdaki efektleri remove_child() ile sahneden çıkarıp bir Array içinde tutuyorsanız, sahne ağacı kapanırken bu nesneler ağaçta olmadıkları için otomatik olarak serbest bırakılmazlar. Bellekte asılı kalırlar (25 ObjectDB leaks). Onlara bağlı mesh, material ve instance RID'leri de sızar.
--quit-after ve queue_free() Yarış Koşulu (Race Condition):
--quit-after çalıştırıldığında veya get_tree().quit() çağrıldığında, Godot o karede queue_free() kuyruğunda bekleyen nesneleri silmeden hemen motor kapatma (shutdown) fazına geçebilir.
ImmediateMesh ve material_override Temizliği:
ImmediateMesh her kareden dinamik mesh ve VertexBuffer üretir. Nesne veya materyal referansı (özellikle material_override) sahne kapanırken sıfırlanmazsa, mesh, material ve vertex buffer RID'leri açıkta kalır.
Static Değişkenler ve Preload'lar (static func / static var):
Yardımcı script'lerde veya static var içinde tutulan reference-counted nesneler (Resource, Array, Dictionary), GDScript ortamı tamamen boşaltılana kadar bellekte kalır. RenderingServer bunlardan önce kapandığı için RID sızıntısına yol açar.
Aktif Tween'ler ve ENet Bağlantıları:
Çalışmaya devam eden Tween'ler (tween_callback ile nesne referansı tutanlar) ve serbest bırakılmayan network peer'ları referans sayacını (ref count) sıfırın üstünde tutarak ObjectDB sızıntısı üretir.
2. Kanıt Linkleri (GitHub Issues & Forumlar)
godotengine/godot #125235: "ParticleProcessMaterial / BaseMaterial3D shader cache keys hash unused bit-field bits, causing shader leaks ('shaders of type SceneForwardClusteredShaderRD were never freed')". BaseMaterial3D ve shader önbellek anahtarlarının hash uyuşmazlığından dolayı SceneForwardClustered shader'larının kapatmada serbest bırakılamaması sorunu.
godotengine/godot #77430 & #80295: "Crash on exit in SceneShaderForwardClustered destructor / Pages in use exist at exit in PagedAllocator (GeometryInstanceForwardClustered)". 3D nesnelerin ve sahne shader'larının çıkışta silinme sırası hatası.
godotengine/godot #87166: "Leaked instance dependency: Bug - did not call instance_notify_deleted when freeing". Çoklu 3D örnekler (MultiMesh/Dynamic instances) ve nesne yok edilmesindeki bağımlılık sızıntıları.
godotengine/godot #125489 & #110101: "WARNING: ObjectDB instances were leaked at exit / RID allocations leaked at exit" --headless / CLI quit sırasında silinme sırası yarışları.
Godot Forums (March 2025): --quit-after / quit() sırasında GeometryInstanceForwardClustered ve SceneForwardClusteredShaderRD sızıntılarının, sahne ağacı dışındaki (unfreed .new() or pooled) nesnelerden kaynaklandığının tespiti.
3. Bilnen Motor Hatası mı, Kod Hatası mı?
İkisinin kombinasyonudur:
Godot'ta SceneForwardClusteredShaderRD ve GeometryInstanceForwardClustered sızıntıları, motorun shutdown sırasında bazen renderer'ı sahne ağacından önce sonlandırmasından kaynaklanan bilinen bir zafiyettir.
Ancak 25 ObjectDB sızıntısı ve 10 VertexBuffer, 5 Mesh, 5 Instance sızıntısı kesinlikle projenizdeki GDScript kodundan kaynaklanır. Kodunuzdaki 3D nesneleri düzgün temizlediğinizde, motora bağlı rendering RID sızıntıları da sıfıra inecektir.
4. Codex Uygulama Talimatı ve Çözüm Şablonu
Çıkış sürecini güvenli hale getirmek için main.gd üzerinde şu adımları uygulayın:
NOTIFICATION_WM_CLOSE_REQUEST yakalanarak çıkış durdurulmalı, tüm temizlik işlemleri senkronize yapılmalı, ardından çıkılmalıdır.
Havuzdaki nesneler (Pool), queue_free() yerine doğrudan free() edilmelidir (çünkü çıkışta frame queue çalışmayabilir).
ImmediateMesh ve material_override referansları temizlenmelidir.
Static script'lerdeki cache/referanslar nulllanmalıdır.
main.gd Temizlik Şablonu:
extends Node3D

@onready var effect_pool: Array[MeshInstance3D] = [] # Havuzdaki efektler
@onready var immediate_mesh_node: MeshInstance3D = $ImmediateMeshNode
@onready var active_tweens: Array[Tween] = []

# static yardımcılarda cache varsa temizlemek için:
const HelperScript = preload("res://helper_script.gd")

func _ready() -> void:
	# Pencere kapatma isteğini kendimiz yöneteceğiz
	get_tree().set_auto_accept_quit(false)

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		cleanup_and_quit()
	elif what == NOTIFICATION_PREDELETE:
		# En son nesne yok edilirken garanti temizlik
		_perform_hard_cleanup()

func cleanup_and_quit() -> void:
	_perform_hard_cleanup()
	
	# ENet multiplayer temizliği
	if multiplayer.multiplayer_peer:
		multiplayer.multiplayer_peer.close()
	
	# queue_free yerine hemen çıkmadan önce sahnenin işlenmesini bekle veya çık
	get_tree().quit()

func _perform_hard_cleanup() -> void:
	# 1. Aktif Tween'leri durdur
	for tween in active_tweens:
		if tween and tween.is_valid():
			tween.kill()
	active_tweens.clear()

	# 2. Efekt Havuzundaki (Sahne ağacında olmayan) Nesneleri FREE et (Çok Kritik!)
	for fx in effect_pool:
		if is_instance_valid(fx):
			if fx.get_parent():
				fx.get_parent().remove_child(fx)
			fx.free() # queue_free() DEĞİL, hemen free!
	effect_pool.clear()

	# 3. ImmediateMesh ve material_override Referanslarını Sıfırla
	if is_instance_valid(immediate_mesh_node):
		if immediate_mesh_node.mesh is ImmediateMesh:
			immediate_mesh_node.mesh.clear_surfaces()
		immediate_mesh_node.mesh = null
		immediate_mesh_node.material_override = null

	# 4. Dinamik GLB/PackedScene Örneklerini Temizle
	for child in get_children():
		if child != immediate_mesh_node:
			child.free()

	# 5. Static Yardımcı Referansları Sıfırla (Bellekte sarkan Resource'lar)
	if HelperScript.has_method("clear_static_cache"):
		HelperScript.clear_static_cache()
Yardımcı Script (helper_script.gd):
# helper_script.gd
class_name HelperScript

static var cached_material: Material = null
static var cached_resources: Dictionary = {}

static func clear_static_cache() -> void:
	cached_material = null
	cached_resources.clear()