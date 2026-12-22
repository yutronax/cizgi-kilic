# Oyuncu samuray: "With Skin" Mixamo FBX seti -> godot/assets/oyuncu_samuray.glb
# ve her animasyon icin kontrol videosu (artifacts/oyuncu-model/video/<ad>.mp4).
# Kullanim: blender -b --python blender/oyuncu_birlestir.py
# Karakter = ilk dosyanin armature+mesh'i. Diger dosyalarin action'lari AYNI iskelet/karakterden
# geldigi icin dogrudan bu armature'a atanir; kemik duzeltmesi/retarget yok.
# Kok (Hips): konum X/Y sifir (Z ve rotasyon korunur). Olcum skinli (degerlendirilmis) sinirdan.
import bpy
import math
import os
import json
import shutil
import subprocess
import tempfile
from mathutils import Matrix, Quaternion, Vector

try:
    KOK = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
except NameError:
    KOK = os.getcwd()
ANIM_DIR = os.path.join(KOK, "blender", "oyuncu", "anim_skin")
GLB = os.path.join(KOK, "godot", "assets", "oyuncu_samuray.glb")
VIDEO_DIR = os.path.join(KOK, "artifacts", "oyuncu-model", "video")
HIPS_RAPOR = os.path.join(KOK, "artifacts", "oyuncu-model", "o11-hips.md")

# Dosya adi -> cikti animasyon adi. Ilk satir karakter kaynagi.
ESLEME = [
    ("Two Hand Sword Combo", "saldir2"),
    ("Great Sword Idle", "idle"),
    ("Walking (1)", "yuru"),
    ("Sprint", "kos"),
    ("Running Backward", "geri"),
    ("Stable Sword Inward Slash", "saldir1"),
    ("Blocking", "blok"),
    ("Death From The Front", "olum"),
    ("Air Squat Bent Arms", "comel"),
    ("Sword And Shield Crouch Idle", "comel_idle"),
    ("Injured Hurting Idle", "yarali_idle"),
]
BOY = 1.8
FPS = 24
VIDEO_KARE = 48
VIDEO_BOYUT = 720
SALDIR1_BASLANGIC_KARE = 10
SALDIR1_BITIS_KARE = 32
SALDIR1_HIZLI_KARE = 29
FFMPEG = shutil.which("ffmpeg") or (
    r"C:\Users\kuyus\AppData\Local\Microsoft\WinGet\Packages\Gyan.FFmpeg_Microsoft.Winget.Source_8wekyb3d8bbwe"
    r"\ffmpeg-9.0.2-full_build\bin\ffmpeg.exe")


def fbx_al(yol):
    once = set(bpy.data.objects)
    bpy.ops.import_scene.fbx(filepath=yol, automatic_bone_orientation=False, ignore_leaf_bones=True)
    return [o for o in bpy.data.objects if o not in once]


def fcurves_of(act):
    try:
        return list(act.fcurves)
    except AttributeError:
        out = []
        for layer in act.layers:
            for strip in layer.strips:
                for cb in strip.channelbags:
                    out += list(cb.fcurves)
        return out


def fcurve_sil(act, fc):
    if hasattr(act, "fcurves"):
        act.fcurves.remove(fc)
        return
    for layer in act.layers:
        for strip in layer.strips:
            for cb in strip.channelbags:
                for aday in cb.fcurves:
                    if aday == fc:
                        cb.fcurves.remove(aday)
                        return


def kok_xy_sifirla(act):
    for fc in fcurves_of(act):
        if "mixamorig:Hips" in fc.data_path and fc.data_path.endswith("location") and fc.array_index in (0, 1):
            for kp in fc.keyframe_points:
                kp.co[1] = 0.0
                kp.handle_left[1] = 0.0
                kp.handle_right[1] = 0.0
            fc.update()


def saldir1_kirp(act):
    kaydirma = SALDIR1_BASLANGIC_KARE - 1
    for fc in fcurves_of(act):
        for index in range(len(fc.keyframe_points) - 1, -1, -1):
            kp = fc.keyframe_points[index]
            if kp.co.x < SALDIR1_BASLANGIC_KARE or kp.co.x > SALDIR1_BITIS_KARE:
                fc.keyframe_points.remove(fc.keyframe_points[index])
                continue
            kp.co.x -= kaydirma
            kp.handle_left.x -= kaydirma
            kp.handle_right.x -= kaydirma
        fc.update()


def _yaw_derece(q):
    ileri = q @ Vector((0.0, 1.0, 0.0))
    return math.degrees(math.atan2(-ileri.x, ileri.y))


def _hips_ornekle(hed, act):
    hed.animation_data.action = act
    if hasattr(hed.animation_data, "action_slot") and len(act.slots):
        hed.animation_data.action_slot = act.slots[0]
    hips = hed.pose.bones["mixamorig:Hips"]
    f0, f1 = [int(v) for v in act.frame_range]
    sonuc = []
    for kare in range(f0, f1 + 1):
        bpy.context.scene.frame_set(kare)
        bpy.context.view_layer.update()
        sonuc.append((kare, hips.matrix.to_quaternion().normalized()))
    return sonuc


def hips_yaw_sabitle(hed, aksiyonlar):
    once = {}
    sonra = {}
    onceki_anim_q = None
    for ad, act in aksiyonlar.items():
        ornekler = _hips_ornekle(hed, act)
        once[ad] = (_yaw_derece(ornekler[0][1]), _yaw_derece(ornekler[-1][1]))
        for fc in list(fcurves_of(act)):
            if "mixamorig:Hips" in fc.data_path and fc.data_path.endswith(("rotation_quaternion", "rotation_euler", "rotation_axis_angle")):
                fcurve_sil(act, fc)
        hips = hed.pose.bones["mixamorig:Hips"]
        hips.rotation_mode = "QUATERNION"
        onceki_q = onceki_anim_q
        for kare, global_q in ornekler:
            egim = global_q.to_euler("XYZ")
            egim.z = 0.0
            hedef_global_q = egim.to_quaternion().normalized()
            bpy.context.scene.frame_set(kare)
            bpy.context.view_layer.update()
            mevcut = hips.matrix.copy()
            hedef = Matrix.LocRotScale(mevcut.to_translation(), hedef_global_q, mevcut.to_scale())
            hips.matrix = hedef
            q = hips.rotation_quaternion.normalized()
            if onceki_q is not None and q.dot(onceki_q) < 0.0:
                q = Quaternion((-q.w, -q.x, -q.y, -q.z))
                hips.rotation_quaternion = q
            hips.keyframe_insert("rotation_quaternion", frame=kare, group=hips.name)
            onceki_q = q.copy()
        onceki_anim_q = onceki_q
        duzeltilmis = _hips_ornekle(hed, act)
        sonra[ad] = (_yaw_derece(duzeltilmis[0][1]), _yaw_derece(duzeltilmis[-1][1]))
    hed.animation_data.action = None
    os.makedirs(os.path.dirname(HIPS_RAPOR), exist_ok=True)
    with open(HIPS_RAPOR, "w", encoding="utf-8") as f:
        f.write("# O11 Hips yaw teşhisi\n\n")
        f.write("Blend 0 iken ani tur görünmez; 0,15 sn geçişte kaynak kliplerin farklı Hips yaw değerleri uzun dönüş üretiyordu.\n\n")
        f.write("| Animasyon | Önce ilk | Önce son | Sonra ilk | Sonra son |\n|---|---:|---:|---:|---:|\n")
        for ad in aksiyonlar:
            f.write("| %s | %.2f° | %.2f° | %.2f° | %.2f° |\n" % (ad, once[ad][0], once[ad][1], sonra[ad][0], sonra[ad][1]))


def sinir(obj):
    # Skinli (degerlendirilmis) mesh sinirlari.
    bpy.context.view_layer.update()
    ev = obj.evaluated_get(bpy.context.evaluated_depsgraph_get())
    p = [ev.matrix_world @ v.co for v in ev.data.vertices]
    alt = Vector((min(v.x for v in p), min(v.y for v in p), min(v.z for v in p)))
    ust = Vector((max(v.x for v in p), max(v.y for v in p), max(v.z for v in p)))
    return alt, ust


def karakter_ve_aksiyonlar():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    adlar = []
    hed = None
    mesh = None
    aksiyonlar = {}
    for dosya, ad in ESLEME:
        yol = os.path.join(ANIM_DIR, dosya + ".fbx")
        if not os.path.exists(yol):
            raise RuntimeError("Dosya yok: " + yol)
        yeni = fbx_al(yol)
        kay = next(o for o in yeni if o.type == "ARMATURE")
        act = kay.animation_data.action
        act.use_fake_user = True
        act.name = ad
        aksiyonlar[ad] = act
        if hed is None:
            hed = kay
            mesh = next(o for o in yeni if o.type == "MESH")
            for o in yeni:
                if o not in (hed, mesh):
                    bpy.data.objects.remove(o, do_unlink=True)
        else:
            # Karakter armature'ina baglanacak tek sey action; import iskeletini at.
            for o in yeni:
                bpy.data.objects.remove(o, do_unlink=True)
        adlar.append(ad)
    if hed.animation_data is None:
        hed.animation_data_create()
    for t in list(hed.animation_data.nla_tracks):
        hed.animation_data.nla_tracks.remove(t)
    return hed, mesh, aksiyonlar


def yon_ve_olcek(hed, mesh):
    # Yuz +Y'ye (varliklar.py kurali). Yalniz nesne duzeyinde; kemiklere dokunulmaz.
    hed.animation_data.action = None
    mw = hed.matrix_world
    sol = mw @ hed.data.bones["mixamorig:LeftArm"].head_local
    sag = mw @ hed.data.bones["mixamorig:RightArm"].head_local
    l = sol - sag
    f = l.cross(Vector((0, 0, 1)))
    delta = math.pi / 2 - math.atan2(f.y, f.x)
    delta = (delta + math.pi) % (2 * math.pi) - math.pi
    hed.rotation_mode = "XYZ"
    hed.rotation_euler.z += delta
    bpy.context.view_layer.update()
    alt, ust = sinir(mesh)
    print("ONCE boyut x/y/z:", round(ust.x - alt.x, 4), round(ust.y - alt.y, 4), round(ust.z - alt.z, 4), "yon_rad:", round(delta, 4))
    hed.scale = tuple(v * (BOY / (ust.z - alt.z)) for v in hed.scale)
    bpy.context.view_layer.update()
    alt, ust = sinir(mesh)
    hed.location += Vector((-(alt.x + ust.x) / 2, -(alt.y + ust.y) / 2, -alt.z))
    bpy.context.view_layer.update()
    alt, ust = sinir(mesh)
    print("SONRA boyut:", round(ust.x - alt.x, 3), round(ust.y - alt.y, 3), round(ust.z - alt.z, 3), "alt z", round(alt.z, 4))


def nla_ekle(hed, aksiyonlar, uzunluk):
    for ad, act in aksiyonlar.items():
        kok_xy_sifirla(act)
        f0, f1 = [int(v) for v in act.frame_range]
        uzunluk[ad] = f1 - f0 + 1
        tr = hed.animation_data.nla_tracks.new()
        tr.name = ad
        st = tr.strips.new(ad, 1, act)
        if hasattr(st, "action_slot") and len(act.slots):
            st.action_slot = act.slots[0]
        print("ANIM", ad, "kare", uzunluk[ad])


def dokulari_png_yap():
    # Gomulu dokular JPEG; Godot bunlari yuklerken "Not a PNG" hatasi veriyordu.
    # Her dokuyu gercek PNG dosyasina yazip kaynak olarak onu kullan (AUTO export PNG bayti kopyalar).
    klasor = tempfile.mkdtemp(prefix="o2_doku_")
    for img in bpy.data.images:
        if img.type != "IMAGE" or img.size[0] == 0 or img.size[1] == 0:
            continue
        yol = os.path.join(klasor, img.name + ".png")
        img.filepath_raw = yol
        img.file_format = "PNG"
        img.save()
        if img.packed_file is not None:
            img.unpack(method="REMOVE")
        img.filepath = yol
        img.reload()
        print("DOKU_PNG", img.name, img.size[0], img.size[1], os.path.getsize(yol))


def glb_yaz(hed, mesh):
    os.makedirs(os.path.dirname(GLB), exist_ok=True)
    dokulari_png_yap()
    for t in hed.animation_data.nla_tracks:
        t.mute = False
    hed.animation_data.action = None
    bpy.ops.object.select_all(action="DESELECT")
    hed.select_set(True)
    mesh.select_set(True)
    bpy.context.view_layer.objects.active = hed
    bpy.ops.export_scene.gltf(
        filepath=GLB,
        export_format="GLB",
        use_selection=True,
        export_animations=True,
        export_animation_mode="NLA_TRACKS",
        export_image_format="AUTO",  # dokular dosyada zaten PNG (dokulari_png_yap)
    )
    print("GLB", GLB, os.path.getsize(GLB), "bayt")


def kamera_ayari():
    sc = bpy.context.scene
    sc.render.engine = "BLENDER_WORKBENCH"
    sc.display.shading.light = "STUDIO"
    sc.display.shading.color_type = "TEXTURE"
    sc.render.resolution_x = VIDEO_BOYUT
    sc.render.resolution_y = VIDEO_BOYUT
    sc.render.resolution_percentage = 100
    sc.render.fps = FPS
    sc.render.fps_base = 1.0
    sc.render.image_settings.file_format = "PNG"
    cam = bpy.data.objects.new("KontrolKamera", bpy.data.cameras.new("KontrolKamera"))
    sc.collection.objects.link(cam)
    cam.location = (2.6, 4.2, 1.2)
    cam.rotation_euler = (Vector((0, 0, 0.9)) - cam.location).to_track_quat("-Z", "Y").to_euler()
    sc.camera = cam
    return sc


def videolari_uret(hed, uzunluk):
    sc = kamera_ayari()
    os.makedirs(VIDEO_DIR, exist_ok=True)
    for ad in uzunluk:
        for t in hed.animation_data.nla_tracks:
            t.mute = t.name != ad
        sc.frame_start = 1
        sc.frame_end = min(VIDEO_KARE, uzunluk[ad])
        kare_dir = tempfile.mkdtemp(prefix="o2_" + ad + "_")
        sc.render.filepath = os.path.join(kare_dir, "k_")
        bpy.ops.render.render(animation=True)
        cikis = os.path.join(VIDEO_DIR, ad + ".mp4")
        sonuc = subprocess.run([FFMPEG, "-y", "-loglevel", "error", "-framerate", str(FPS),
                                "-i", os.path.join(kare_dir, "k_%04d.png"),
                                "-c:v", "libx264", "-pix_fmt", "yuv420p", "-crf", "23", cikis])
        print("VIDEO", cikis, "ffmpeg kod", sonuc.returncode)
    for t in hed.animation_data.nla_tracks:
        t.mute = False


KILIC_MALZEME = 5  # gomulu kinli kilic malzeme slotu (initialShadingGroupmat); onizleme ile dogrulandi


def onizleme_kaydet(ad):
    sc = kamera_ayari()
    sc.frame_start = 1
    sc.frame_end = 1
    sc.render.filepath = os.path.join(KOK, "artifacts", "oyuncu-model", ad)
    bpy.ops.render.render(write_still=True)
    print("ONIZLEME", ad)


def kilic_sil(mesh, malzeme_no):
    import bmesh
    bm = bmesh.new()
    bm.from_mesh(mesh.data)
    yuzler = [f for f in bm.faces if f.material_index == malzeme_no]
    print("SIL yuz", len(yuzler), "/", len(bm.faces))
    bmesh.ops.delete(bm, geom=yuzler, context="FACES")
    artik = [v for v in bm.verts if not v.link_faces]
    bmesh.ops.delete(bm, geom=artik, context="VERTS")
    bm.to_mesh(mesh.data)
    bm.free()
    mesh.data.update()


KIN_KUTU = (-0.30, -0.05, -0.55, -0.10, 0.70, 0.95)  # sol kalca kini (mesh-local), kutudaki tum parcalar


def kin_sil(mesh):
    import bmesh
    bm = bmesh.new()
    bm.from_mesh(mesh.data)
    bm.verts.ensure_lookup_table()
    x0, x1, y0, y1, z0, z1 = KIN_KUTU
    secilen = [v for v in bm.verts if x0 <= v.co.x <= x1 and y0 <= v.co.y <= y1 and z0 <= v.co.z <= z1]
    # Kutuya tamamen giren bagli bilesenleri sec (kismi kesit olmasin)
    kume = set(secilen)
    seen = set()
    tam = []
    for v in secilen:
        if v.index in seen:
            continue
        st = [v]; seen.add(v.index); c = []
        while st:
            cur = st.pop(); c.append(cur)
            for e in cur.link_edges:
                o = e.other_vert(cur)
                if o.index not in seen:
                    seen.add(o.index); st.append(o)
        if all(u in kume for u in c):
            tam.extend(c)
    print("KIN_SIL verts", len(tam))
    bmesh.ops.delete(bm, geom=tam, context="VERTS")
    bm.to_mesh(mesh.data)
    bm.free()
    mesh.data.update()


def main():
    hed, mesh, aksiyonlar = karakter_ve_aksiyonlar()
    print("KARAKTER", hed.name, mesh.name, "aksiyon:", len(aksiyonlar))
    yon_ve_olcek(hed, mesh)
    onizleme_kaydet("kilic_sil_once.png")
    kilic_sil(mesh, KILIC_MALZEME)
    yon_ve_olcek(hed, mesh)
    onizleme_kaydet("kilic_sil_sonra.png")
    saldir1_kirp(aksiyonlar["saldir1"])
    hips_yaw_sabitle(hed, aksiyonlar)
    uzunluk = {}
    nla_ekle(hed, aksiyonlar, uzunluk)
    glb_yaz(hed, mesh)
    videolari_uret(hed, uzunluk)
    print("OZET", json.dumps(uzunluk))


main()
