# Blender'da low-poly oyun varlıklarını üretir ve godot/assets altına .glb olarak aktarır.
# Çalıştır: blender -b -P blender/varliklar.py
import bpy, math, os

KOK = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CIKTI = os.path.join(KOK, "godot", "assets")
os.makedirs(CIKTI, exist_ok=True)


def temizle():
    bpy.ops.wm.read_factory_settings(use_empty=True)


def mat(ad, renk, emissive=None, metallic=0.0, roughness=0.7):
    m = bpy.data.materials.get(ad) or bpy.data.materials.new(ad)
    m.use_nodes = True
    b = m.node_tree.nodes["Principled BSDF"]
    b.inputs["Base Color"].default_value = (*renk, 1)
    b.inputs["Roughness"].default_value = roughness
    b.inputs["Metallic"].default_value = metallic
    if emissive:
        b.inputs["Emission Color"].default_value = (*emissive, 1)
    return m


def ekle(op, ad, malz, ebeveyn=None, yumusak=False, pah=0.0, **kw):
    op(**kw)
    o = bpy.context.active_object
    o.name = ad
    o.data.materials.append(malz)
    if pah:  # köşeleri yuvarlat
        b = o.modifiers.new("Pah", "BEVEL")
        b.width, b.segments = pah, 4
    if yumusak or pah:
        bpy.ops.object.shade_smooth()
    else:
        bpy.ops.object.shade_flat()
    if ebeveyn:
        o.parent = ebeveyn
    return o


def disa_aktar(dosya):
    bpy.ops.export_scene.gltf(filepath=os.path.join(CIKTI, dosya), export_format="GLB", export_apply=True)


# --- Oyuncu: hasır şapkalı, pelerinli gezgin (renk oyuncuya göre Godot'ta değişir) ---
#     Eklemler boş (empty) düğüm: Omuz_R/L > Dirsek_R/L > El_R/L, Kalca_R/L. Godot bunları döndürerek animasyon yapar.
#     Yüz +Y yönüne bakar (Godot'ta -Z = ileri). Kollar ve bacaklar dinlenmede aşağı (-Z) sarkar.
temizle()
ten, kumas, sapka, kemer, koyu = (mat("Ten", (0.9, 0.7, 0.55)), mat("Kumas", (0.85, 0.85, 0.85)),
                                  mat("Sapka", (0.85, 0.7, 0.35)), mat("Kemer", (0.15, 0.1, 0.08)), mat("Koyu", (0.2, 0.2, 0.25)))


def bos(ad, ebeveyn, konum):
    o = bpy.data.objects.new(ad, None)
    bpy.context.scene.collection.objects.link(o)
    o.parent = ebeveyn
    o.location = konum
    return o


kok = bos("Oyuncu", None, (0, 0, 0))
# Tombul "chibi" oran: büyük yuvarlak baş, top gibi gövde, kısa kalın kol/bacak. Her şey pürüzsüz.
kure = bpy.ops.mesh.primitive_uv_sphere_add
silindir = bpy.ops.mesh.primitive_cylinder_add
ekle(kure, "Govde", kumas, kok, True, segments=24, ring_count=12, radius=0.42, location=(0, 0, 0.95), scale=(1, 0.9, 1.05))
ekle(silindir, "Kemer", kemer, kok, True, vertices=24, radius=0.425, depth=0.1, location=(0, 0, 0.88))
ekle(kure, "Bas", ten, kok, True, segments=24, ring_count=12, radius=0.36, location=(0, 0, 1.6))
for x in (-0.13, 0.13):
    ekle(kure, "Goz", koyu, kok, True, segments=12, ring_count=6, radius=0.055, location=(x, 0.32, 1.64), scale=(1, 0.6, 1.3))
    ekle(kure, "Yanak", mat("Yanak", (1, 0.55, 0.55)), kok, True, segments=12, ring_count=6, radius=0.06, location=(x * 1.6, 0.3, 1.52), scale=(1, 0.4, 0.7))
ekle(bpy.ops.mesh.primitive_cone_add, "Sapka", sapka, kok, True, vertices=24, radius1=0.62, radius2=0.08, depth=0.28, location=(0, 0, 1.98))
ekle(silindir, "SapkaBand", kemer, kok, True, vertices=24, radius=0.39, depth=0.08, location=(0, 0, 1.88))
ekle(bpy.ops.mesh.primitive_cone_add, "OmuzSali", mat("OmuzSali", (0.2, 0.32, 0.62)), kok, True, vertices=16, radius1=0.48, radius2=0.31, depth=0.22, location=(0, 0, 1.24))
ekle(bpy.ops.mesh.primitive_torus_add, "AyakYonHalkasi", mat("YonHalkasi", (0.2, 0.6, 1.0), emissive=(0.2, 0.6, 1.0)), kok, major_radius=0.38, minor_radius=0.025, location=(0, 0, 0.04))
for taraf, x in (("R", 0.42), ("L", -0.42)):
    omuz = bos(f"Omuz_{taraf}", kok, (x, 0, 1.15))
    ekle(kure, f"OmuzTop_{taraf}", kumas, omuz, True, segments=16, ring_count=8, radius=0.13)
    ekle(silindir, f"UstKol_{taraf}", kumas, omuz, True, vertices=16, radius=0.12, depth=0.4, location=(0, 0, -0.2))
    dirsek = bos(f"Dirsek_{taraf}", omuz, (0, 0, -0.4))
    ekle(kure, f"DirsekTop_{taraf}", ten, dirsek, True, segments=16, ring_count=8, radius=0.11)
    ekle(silindir, f"OnKol_{taraf}", ten, dirsek, True, vertices=16, radius=0.1, depth=0.35, location=(0, 0, -0.175))
    el = bos(f"El_{taraf}", dirsek, (0, 0, -0.35))
    ekle(kure, f"Avuc_{taraf}", ten, el, True, segments=16, ring_count=8, radius=0.12)
    kalca = bos(f"Kalca_{taraf}", kok, (x * 0.4, 0, 0.55))
    ekle(silindir, f"Bacak_{taraf}", koyu, kalca, True, vertices=16, radius=0.13, depth=0.4, location=(0, 0, -0.2))
    ekle(kure, f"Ayak_{taraf}", koyu, kalca, True, segments=16, ring_count=8, radius=0.15, location=(0, 0.05, -0.43), scale=(1, 1.3, 0.8))
disa_aktar("oyuncu.glb")

# --- Katana (Y ekseni boyunca, sap orijinde) ---
temizle()
celik, sap, siper = mat("Celik", (0.85, 0.88, 0.92)), mat("Sap", (0.1, 0.1, 0.15)), mat("Siper", (0.7, 0.55, 0.2))
k = bpy.data.objects.new("Katana", None); bpy.context.scene.collection.objects.link(k)
ekle(bpy.ops.mesh.primitive_cube_add, "Sap", sap, k, size=1, location=(0, 0.15, 0), scale=(0.05, 0.3, 0.05))
ekle(bpy.ops.mesh.primitive_cylinder_add, "Siper", siper, k, vertices=8, radius=0.09, depth=0.03, location=(0, 0.31, 0), rotation=(math.pi / 2, 0, 0))
ekle(bpy.ops.mesh.primitive_cube_add, "Bicak", celik, k, size=1, location=(0, 0.86, 0), scale=(0.02, 1.1, 0.07))
disa_aktar("katana.glb")

# --- Düşmanlar ---
temizle()
kirmizi = mat("Kirmizi", (0.55, 0.12, 0.12))
ekle(bpy.ops.mesh.primitive_cube_add, "DusmanKup", kirmizi, pah=0.15, size=0.8, location=(0, 0, 0.4))
ekle(bpy.ops.mesh.primitive_cube_add, "TasMaske", mat("TasMaske", (0.35, 0.36, 0.4)), pah=0.05, size=0.5, location=(0, -0.36, 0.48), scale=(0.8, 0.15, 0.55))
ekle(bpy.ops.mesh.primitive_cube_add, "KirmiziCatlak", mat("Catlak", (1.0, 0.08, 0.02), emissive=(1.0, 0.04, 0.01)), size=0.12, location=(0, -0.45, 0.5), scale=(0.2, 0.1, 1.8))
ekle(bpy.ops.mesh.primitive_torus_add, "AgirUyari", mat("AgirUyari", (0.8, 0.05, 0.02), emissive=(0.45, 0.02, 0.01)), major_radius=0.52, minor_radius=0.035, location=(0, 0, 0.05))
disa_aktar("dusman_kup.glb")
temizle()
hizli = ekle(bpy.ops.mesh.primitive_cone_add, "DusmanPiramit", mat("Turuncu", (1.0, 0.42, 0.05)), pah=0.08, vertices=3, radius1=0.5, depth=0.8, location=(0, 0, 0.4))
bos("TozIzi", hizli, (0, 0.35, -0.35))
disa_aktar("dusman_piramit.glb")

# --- Arena: sekizgen taş zemin + kenar direkleri ---
temizle()
zemin, tas = mat("ZeminMerkez", (0.18, 0.2, 0.3)), mat("Tas", (0.32, 0.34, 0.43))
a = bpy.data.objects.new("Arena", None); bpy.context.scene.collection.objects.link(a)
ekle(bpy.ops.mesh.primitive_cylinder_add, "Zemin", zemin, a, vertices=8, radius=12, depth=0.3, location=(0, 0, -0.15))
ekle(bpy.ops.mesh.primitive_cylinder_add, "ZeminCevre", mat("ZeminCevre", (0.11, 0.13, 0.22)), a, vertices=8, radius=11.8, depth=0.02, location=(0, 0, 0.01))
ekle(bpy.ops.mesh.primitive_torus_add, "IcKenarHalkasi", mat("IcHalka", (0.8, 0.45, 0.16), emissive=(0.35, 0.12, 0.02)), a, major_radius=10.8, minor_radius=0.05, major_segments=8, minor_segments=4, location=(0, 0, 0.02))
for i in range(8):
    aci = i * math.pi / 4 + math.pi / 8
    ekle(bpy.ops.mesh.primitive_cylinder_add, "DirekTabani", mat("DirekTabani", (0.18, 0.2, 0.3)), a, vertices=8, radius=0.72, depth=0.12, location=(12 * math.cos(aci), 12 * math.sin(aci), 0.06))
    ekle(bpy.ops.mesh.primitive_cylinder_add, "Direk", tas, a, vertices=6, radius=0.5, depth=2, location=(12 * math.cos(aci), 12 * math.sin(aci), 1))
disa_aktar("arena.glb")
print("TAMAM", CIKTI)
