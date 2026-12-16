# Mixamo FBX animasyonlarını Tripo iskeletine dünya-uzayı rest farkı düzeltmesiyle aktarır (ham eğri kopyası değil).
import bpy,sys,os,json
from mathutils import Matrix
a=sys.argv[sys.argv.index('--')+1:]; model,anim_dir,cikis=a[0],a[1],a[2]
adlar={"Zombie Idle":"idle","Walking":"yuru","Zombie Attack":"saldir","Zombie Reaction Hit":"darbe","Zombie Dying":"olum"}
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=model)
for o in list(bpy.data.objects):
    if o.name.startswith('Icosphere'): bpy.data.objects.remove(o,do_unlink=True)
hed=next(o for o in bpy.data.objects if o.type=='ARMATURE'); mesh=next(o for o in bpy.data.objects if o.type=='MESH')
for x in list(bpy.data.actions): bpy.data.actions.remove(x)
if hed.animation_data is None: hed.animation_data_create()
for t in list(hed.animation_data.nla_tracks): hed.animation_data.nla_tracks.remove(t)
sc=bpy.context.scene; rap={}
def sira(arm):
    out=[];
    def gez(b): out.append(b.name); [gez(c) for c in b.children]
    [gez(b) for b in arm.data.bones if b.parent is None]; return out
for dosya in sorted(os.listdir(anim_dir)):
    ad=adlar.get(os.path.splitext(dosya)[0])
    if not ad: continue
    once=set(bpy.data.objects)
    bpy.ops.import_scene.fbx(filepath=os.path.join(anim_dir,dosya),automatic_bone_orientation=False)
    yeni=[o for o in bpy.data.objects if o not in once]
    kay=next(o for o in yeni if o.type=='ARMATURE'); kact=kay.animation_data.action
    f0,f1=[int(v) for v in kact.frame_range]
    ortak=[n for n in sira(hed) if n in kay.data.bones]
    # rest dünya rotasyonları
    Rk={n:(kay.matrix_world@kay.data.bones[n].matrix_local).to_quaternion() for n in ortak}
    Rh={n:(hed.matrix_world@hed.data.bones[n].matrix_local).to_quaternion() for n in ortak}
    from mathutils import Vector
    for n in ortak:   # A-poz -> T-poz: hedef rest kemik yönünü kaynak rest yönüne çevir
        dk=Rk[n]@Vector((0,1,0)); dh=Rh[n]@Vector((0,1,0))
        Rh[n]=dh.rotation_difference(dk)@Rh[n]
    hk=(kay.matrix_world@kay.data.bones['mixamorig:Hips'].head_local).z; hh=(hed.matrix_world@hed.data.bones['mixamorig:Hips'].head_local).z
    oran=hh/hk
    act=bpy.data.actions.new(ad); hed.animation_data.action=act
    hips0=None
    for f in range(f0,f1+1):
        sc.frame_set(f)
        for n in ortak:
            pk=kay.pose.bones[n]; ph=hed.pose.bones[n]
            qk=(kay.matrix_world@pk.matrix).to_quaternion()
            qw=qk@Rk[n].inverted()@Rh[n]       # hedef dünya rotasyonu
            parent=ph.parent
            # hedef pose bone matrisi (armature uzayı)
            qa=hed.matrix_world.to_quaternion().inverted()@qw
            loc=ph.matrix.to_translation()
            if n=='mixamorig:Hips':
                wk=(kay.matrix_world@pk.matrix).to_translation()
                if hips0 is None: hips0=wk.copy()
                d=(wk-hips0)*oran; d.x=0; d.y=0   # yerinde: yalnız dikey
                base=hed.matrix_world@hed.data.bones[n].head_local
                loc=hed.matrix_world.inverted()@(base+d)
            ph.matrix=Matrix.Translation(loc)@qa.to_matrix().to_4x4()
            bpy.context.view_layer.update()
            ph.keyframe_insert('rotation_quaternion',frame=f-f0+1)
            if n=='mixamorig:Hips': ph.keyframe_insert('location',frame=f-f0+1)
    act.use_fake_user=True
    tr=hed.animation_data.nla_tracks.new(); tr.name=ad
    st=tr.strips.new(ad,1,act)
    if hasattr(st,'action_slot') and len(act.slots): st.action_slot=act.slots[0]
    hed.animation_data.action=None
    for pb in hed.pose.bones: pb.matrix_basis=Matrix()
    rap[ad]=[1,f1-f0+1]
    for o in yeni: bpy.data.objects.remove(o,do_unlink=True)
for t in hed.animation_data.nla_tracks: t.mute=False
for o in bpy.data.objects: o.select_set(o in (hed,mesh) or o.parent==hed)
bpy.ops.export_scene.gltf(filepath=cikis,export_format='GLB',use_selection=True,export_animations=True,export_animation_mode='NLA_TRACKS')
print('SONUC',json.dumps(rap))
