import math
import os
import shutil
import sys

import bpy
from mathutils import Vector


HEDEF_UCGEN = 15000
HEDEF_BOY = 1.8
AZAMI_DOKU = 1024


def argumanlar():
    if "--" not in sys.argv:
        raise SystemExit("Kullanim: blender -b --python blender/oyuncu_hazirla.py -- <girdi.glb> <cikti.fbx> <cikti_onizleme.png>")
    degerler = sys.argv[sys.argv.index("--") + 1:]
    if len(degerler) != 3:
        raise SystemExit("Uc arguman gerekli: <girdi.glb> <cikti.fbx> <cikti_onizleme.png>")
    return [os.path.abspath(x) for x in degerler]


def dunya_sinir(nesne):
    bpy.context.view_layer.update()
    noktalar = [nesne.matrix_world @ v.co for v in nesne.data.vertices]
    if not noktalar:
        raise RuntimeError("Mesh'te kose yok")
    alt = Vector((min(p.x for p in noktalar), min(p.y for p in noktalar), min(p.z for p in noktalar)))
    ust = Vector((max(p.x for p in noktalar), max(p.y for p in noktalar), max(p.z for p in noktalar)))
    return alt, ust


def ucgen_sayisi(nesne):
    nesne.data.calc_loop_triangles()
    return len(nesne.data.loop_triangles)


def iskeleti_sok():
    for armatur in [o for o in bpy.data.objects if o.type == "ARMATURE"]:
        armatur.data.pose_position = "REST"
    bpy.context.view_layer.update()
    # glTF ice aktarimi sahne disi koleksiyona (glTF_not_exported) gizli nesne koyabilir; bunlar birlestirilemez
    meshler = [o for o in bpy.context.view_layer.objects if o.type == "MESH" and o.visible_get()]
    secilen = {o.name for o in meshler}
    for nesne in list(bpy.data.objects):
        if nesne.name not in secilen:
            bpy.data.objects.remove(nesne, do_unlink=True)
    for nesne in meshler:
        dunya = nesne.matrix_world.copy()
        nesne.parent = None
        nesne.matrix_world = dunya
        for degistirici in list(nesne.modifiers):
            if degistirici.type == "ARMATURE":
                nesne.modifiers.remove(degistirici)
        if nesne.vertex_groups:
            nesne.vertex_groups.clear()
    for nesne in list(bpy.data.objects):
        if nesne.type != "MESH":
            bpy.data.objects.remove(nesne, do_unlink=True)
    return meshler


def baglam(aktif, secililer):
    return bpy.context.temp_override(
        active_object=aktif,
        object=aktif,
        selected_objects=secililer,
        selected_editable_objects=secililer,
    )


def birlestir(meshler):
    for nesne in meshler:
        nesne.hide_set(False)
        nesne.hide_render = False
    aktif = meshler[0]
    with baglam(aktif, meshler):
        bpy.ops.object.join()
    nesne = aktif
    nesne.name = "Oyuncu_Samuray"
    with baglam(nesne, [nesne]):
        bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    return nesne


def azalt(nesne):
    once = ucgen_sayisi(nesne)
    if once <= HEDEF_UCGEN:
        return once
    oran = HEDEF_UCGEN / once
    degistirici = nesne.modifiers.new("Mixamo_15K", "DECIMATE")
    degistirici.decimate_type = "COLLAPSE"
    degistirici.ratio = oran
    degistirici.use_collapse_triangulate = True
    with baglam(nesne, [nesne]):
        bpy.ops.object.modifier_apply(modifier=degistirici.name)
    return ucgen_sayisi(nesne)


ZEMIN_ADI = "plane__0"
KILIC_ADI = "pCylinder21_initialShadingGroup_0"


def kilici_ve_zemini_ayir(meshler):
    # zemin levhasini sil; kilici govdeden cikar (GLB olarak sonra yazilir)
    kalan = []
    kilic = None
    for nesne in meshler:
        if nesne.name == ZEMIN_ADI:
            bpy.data.objects.remove(nesne, do_unlink=True)
        elif nesne.name == KILIC_ADI:
            kilic = nesne
        else:
            kalan.append(nesne)
    return kalan, kilic


def kilic_yaz(nesne, yol):
    if nesne is None:
        return
    os.makedirs(os.path.dirname(yol) or ".", exist_ok=True)
    nesne.hide_viewport = False
    nesne.hide_render = False
    nesne.hide_set(False)
    with baglam(nesne, [nesne]):
        bpy.ops.export_scene.gltf(filepath=yol, use_selection=True, export_format="GLB")
    bpy.data.objects.remove(nesne, do_unlink=True)


def normal_dokular():
    normal = set()
    for malzeme in bpy.data.materials:
        if not malzeme.node_tree:
            continue
        for dugum in malzeme.node_tree.nodes:
            if dugum.type == "NORMAL_MAP":
                for baglanti in dugum.inputs["Color"].links:
                    kaynak = baglanti.from_node
                    if kaynak.type == "TEX_IMAGE" and kaynak.image:
                        normal.add(kaynak.image.name)
    return normal


def jpege_cevir(resim, gecici):
    ayar = bpy.context.scene.render.image_settings
    onceki = (ayar.file_format, ayar.quality)
    ayar.file_format = "JPEG"
    ayar.quality = 85
    os.makedirs(gecici, exist_ok=True)
    yol = os.path.join(gecici, resim.name + ".jpg")
    resim.save_render(yol)
    ayar.file_format, ayar.quality = onceki
    yeni = bpy.data.images.load(yol, check_existing=False)
    yeni.pack()
    for malzeme in bpy.data.materials:
        if malzeme.node_tree:
            for dugum in malzeme.node_tree.nodes:
                if dugum.type == "TEX_IMAGE" and dugum.image == resim:
                    dugum.image = yeni
    bpy.data.images.remove(resim)
    return yeni


def dokulari_kucult(gecici):
    normal = normal_dokular()
    kullanilan = set()
    for malzeme in bpy.data.materials:
        if malzeme.node_tree:
            for dugum in malzeme.node_tree.nodes:
                if dugum.type == "TEX_IMAGE" and dugum.image:
                    kullanilan.add(dugum.image.name)
    for resim in list(bpy.data.images):
        if resim.name not in kullanilan:
            bpy.data.images.remove(resim)
            continue
        # boyut okumak dokuyu yukler; has_data yuklemeden once False olabiliyor
        genislik, yukseklik = resim.size
        if resim.type not in {"IMAGE", "GENERATED"} or not resim.has_data:
            continue
        buyuk = max(genislik, yukseklik)
        if buyuk > AZAMI_DOKU:
            oran = AZAMI_DOKU / buyuk
            resim.scale(max(1, round(genislik * oran)), max(1, round(yukseklik * oran)))
        if resim.name not in normal:
            # renk/AO/metal-rough dokular JPEG (kalite 85); normal haritalar PNG kalir
            resim = jpege_cevir(resim, gecici)
        else:
            resim.pack()
        print(f"DOKU {resim.name} {tuple(resim.size)} {resim.file_format} {resim.packed_file.size if resim.packed_file else 0}")


def boyutlandir_ve_yerlestir(nesne):
    alt, ust = dunya_sinir(nesne)
    boy = ust.z - alt.z
    if boy <= 0:
        raise RuntimeError("Model boyu hesaplanamadi")
    olcek = HEDEF_BOY / boy
    nesne.scale *= olcek
    with baglam(nesne, [nesne]):
        bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    alt, ust = dunya_sinir(nesne)
    merkez = (alt + ust) * 0.5
    nesne.location += Vector((-merkez.x, -merkez.y, -alt.z))
    bpy.context.view_layer.update()
    alt, ust = dunya_sinir(nesne)
    return ust.z - alt.z


def sahneyi_temizle(nesne):
    # Mixamo "bilinmeyen motion" hatasi icin: yalniz tek mesh kalsin, animasyon verisi olmasin
    for o in list(bpy.data.objects):
        if o is not nesne:
            bpy.data.objects.remove(o, do_unlink=True)
    for o in bpy.data.objects:
        if o.animation_data:
            o.animation_data_clear()
    for m in bpy.data.meshes:
        if m.animation_data:
            m.animation_data_clear()
    for a in list(bpy.data.actions):
        bpy.data.actions.remove(a)


def obj_zip(nesne, zip_yolu, gecici):
    import zipfile
    import shutil as _sh
    klasor = gecici
    os.makedirs(klasor, exist_ok=True)
    normal = normal_dokular()
    ayar = bpy.context.scene.render.image_settings
    onceki = (ayar.file_format, ayar.quality)
    for resim in bpy.data.images:
        if resim.name in ("Render Result", "Viewer Node") or not resim.has_data:
            continue
        taban = os.path.splitext(resim.name)[0]
        uzanti = "png" if resim.name in normal else "jpg"
        ayar.file_format = "PNG" if uzanti == "png" else "JPEG"
        ayar.quality = 85
        yol = os.path.join(klasor, f"{taban}.{uzanti}")
        resim.save_render(yol)
        resim.filepath = yol
    ayar.file_format, ayar.quality = onceki
    obj_yolu = os.path.join(klasor, "samurai_mixamo.obj")
    with baglam(nesne, [nesne]):
        bpy.ops.wm.obj_export(
            filepath=obj_yolu,
            export_selected_objects=True,
            export_materials=True,
            path_mode="COPY",
            forward_axis="NEGATIVE_Y",
            up_axis="Z",
        )
    os.makedirs(os.path.dirname(zip_yolu) or ".", exist_ok=True)
    with zipfile.ZipFile(zip_yolu, "w", zipfile.ZIP_DEFLATED) as z:
        for ad in sorted(os.listdir(klasor)):
            z.write(os.path.join(klasor, ad), arcname=ad)
    _sh.rmtree(klasor, ignore_errors=True)


def fbx_yaz(nesne, yol):
    os.makedirs(os.path.dirname(yol) or ".", exist_ok=True)
    with baglam(nesne, [nesne]):
        bpy.ops.export_scene.fbx(
            filepath=yol,
            use_selection=True,
            object_types={"MESH"},
            apply_unit_scale=True,
            bake_space_transform=False,
            axis_forward="-Y",
            axis_up="Z",
            path_mode="COPY",
            embed_textures=True,
            add_leaf_bones=False,
            bake_anim=False,
        )


def onizleme(nesne, yol):
    alt, ust = dunya_sinir(nesne)
    merkez = (alt + ust) * 0.5
    cap = max(ust.x - alt.x, ust.z - alt.z)
    kamera_veri = bpy.data.cameras.new("On_Kamera")
    kamera = bpy.data.objects.new("On_Kamera", kamera_veri)
    bpy.context.scene.collection.objects.link(kamera)
    kamera.location = Vector((0.0, -max(3.2, cap * 2.2), merkez.z))
    kamera.rotation_euler = ((merkez - kamera.location).to_track_quat("-Z", "Y").to_euler())
    kamera_veri.type = "ORTHO"
    kamera_veri.ortho_scale = cap * 1.18
    bpy.context.scene.camera = kamera

    dunya = bpy.context.scene.world or bpy.data.worlds.new("Dunya")
    bpy.context.scene.world = dunya
    dunya.use_nodes = True
    dunya.node_tree.nodes["Background"].inputs["Color"].default_value = (0.055, 0.065, 0.085, 1.0)
    dunya.node_tree.nodes["Background"].inputs["Strength"].default_value = 0.45
    for ad, konum, enerji, boyut in (
        ("Ana_Isik", (-3.0, -4.0, 4.5), 1100.0, 4.0),
        ("Dolgu_Isik", (3.0, -1.0, 2.5), 650.0, 3.0),
    ):
        veri = bpy.data.lights.new(ad, "AREA")
        veri.energy = enerji
        veri.shape = "DISK"
        veri.size = boyut
        isik = bpy.data.objects.new(ad, veri)
        bpy.context.scene.collection.objects.link(isik)
        isik.location = konum
        isik.rotation_euler = ((merkez - isik.location).to_track_quat("-Z", "Y").to_euler())

    sahne = bpy.context.scene
    sahne.render.engine = "BLENDER_EEVEE"
    sahne.render.resolution_x = 768
    sahne.render.resolution_y = 768
    sahne.render.resolution_percentage = 100
    sahne.render.image_settings.file_format = "PNG"
    sahne.render.film_transparent = False
    sahne.render.filepath = yol
    os.makedirs(os.path.dirname(yol) or ".", exist_ok=True)
    bpy.ops.render.render(write_still=True)


def ana():
    girdi, cikti, onizleme_yolu = argumanlar()
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=girdi)
    meshler = iskeleti_sok()
    meshler, kilic = kilici_ve_zemini_ayir(meshler)
    if not meshler:
        raise RuntimeError("GLB icinde mesh bulunamadi")
    nesne = birlestir(meshler)
    ucgen = azalt(nesne)
    gecici = os.path.join(os.path.dirname(cikti), "_doku_gecici")
    dokulari_kucult(gecici)
    shutil.rmtree(gecici, ignore_errors=True)
    boy = boyutlandir_ve_yerlestir(nesne)
    kilic_yaz(kilic, os.path.join(os.path.dirname(cikti), "kilic.glb"))
    sahneyi_temizle(nesne)
    fbx_yaz(nesne, cikti)
    obj_zip(nesne, os.path.join(os.path.dirname(cikti), "samurai_mixamo_obj.zip"), os.path.join(os.path.dirname(cikti), "_obj_gecici"))
    onizleme(nesne, onizleme_yolu)
    print(f"UCGEN_SAYISI={ucgen}")
    print(f"BOYUT_M={boy:.4f}")
    print(f"DOSYA_BOYUTU_BYTE={os.path.getsize(cikti)}")


if __name__ == "__main__":
    ana()
