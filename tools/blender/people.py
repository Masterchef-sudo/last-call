"v2: the regulars. People: Microsoft Rocketbox avatars, motion: Rocketbox recordings of real people (MIT). python3 people.py [name ...]"
import bpy,sys,os
from PIL import Image
RP='/tmp/sk/rp/'; OUT='/home/claude/last-call/assets/models/'; TMP='/tmp/w/pp/'
M=['sit:m_sit_table_idle_neutral_02','think:m_sit_table_gestic_thoughtful','look:m_sit_table_idle_look_around','face:m_sit_table_idle_touch_face','stand:m_idle_neutral_01','drunk:m_idle_drunk_01','hold:m_drink_idle','drink:m_drink_drinking','clap:m_claphands_01']
F=['sit:f_sit_table_idle_neutral_01','look:f_sit_table_idle_look_around','face:f_sit_table_idle_touch_hair','hold:f_drink_idle','drink:f_drink_drinking','clap:f_claphands_01']
WHO={'p_wood':('Delivery_Male_01','m112',None),'p_pilot':('Pilot_Male_01','m150',None),'p_fisher':('Male_Adult_05','m009',M),'p_vest':('Male_Adult_13','m010',None),'p_lady':('Female_Adult_09','f009',F),'p_party':('Female_Party_02','f022',None),'p_dealer':('Business_Male_04','m015',None)}
def one(name):
    src,k,clips=WHO[name]
    bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.fbx(filepath=RP+src+'.fbx')
    A=[o for o in bpy.data.objects if o.type=='ARMATURE'][0]; me=[o for o in bpy.data.objects if o.type=='MESH']
    print(name,[(m.name,len(m.data.polygons),[x.name for x in m.data.materials]) for m in me],len(A.pose.bones))
    O=max(me,key=lambda m:len(m.data.polygons))
    for x in list(bpy.data.objects):
        if x not in (A,O): bpy.data.objects.remove(x)
    def img(t,s,q=90):
        p=TMP+f'{name}_{t}.jpg'; Image.open(RP+f'{k}_{t}.tga').convert('RGB').resize((s,s),Image.LANCZOS).save(p,quality=q); return bpy.data.images.load(p)
    for i,m in enumerate(list(O.data.materials)):
        part='body' if 'body' in m.name else ('head' if 'head' in m.name else 'hair')
        mt=bpy.data.materials.new(f'{name}_{part}'); mt.use_nodes=True; nt=mt.node_tree; b=nt.nodes['Principled BSDF']; b.inputs['Roughness'].default_value=.8
        t=nt.nodes.new('ShaderNodeTexImage')
        if part=='hair':
            p=TMP+f'{name}_hair.png'; Image.open(RP+f'{k}_opacity_color.tga').convert('RGBA').resize((512,512),Image.LANCZOS).save(p); t.image=bpy.data.images.load(p)
            nt.links.new(t.outputs[1],b.inputs['Alpha'])
        else:
            t.image=img(part+'_color',1024)
            t2=nt.nodes.new('ShaderNodeTexImage'); t2.image=img(part+'_normal',512); t2.image.colorspace_settings.name='Non-Color'; nm=nt.nodes.new('ShaderNodeNormalMap'); nt.links.new(t2.outputs[0],nm.inputs[1]); nt.links.new(nm.outputs[0],b.inputs['Normal'])
        nt.links.new(t.outputs[0],b.inputs['Base Color']); O.data.materials[i]=mt
    for p in O.data.polygons: p.use_smooth=True
    O.name='Body'; O.data.name='Body'; A.animation_data_clear()
    for a in list(bpy.data.actions): bpy.data.actions.remove(a)
    S=bpy.context.scene; S.render.fps=30
    for c in clips or []:
        cn,f=c.split(':'); old=set(bpy.data.objects); acts=set(bpy.data.actions)
        bpy.ops.import_scene.fbx(filepath=RP+f+'.fbx'); S.render.fps=30
        W=[o for o in bpy.data.objects if o not in old and o.type=='ARMATURE'][0]; src_act=W.animation_data.action; r=[int(x) for x in src_act.frame_range]
        for pb in A.pose.bones:
            if pb.name in W.pose.bones and 'Nub' not in pb.name:
                q=pb.constraints.new('COPY_ROTATION'); q.target=W; q.subtarget=pb.name
                if pb.name=='Bip01 Pelvis':
                    q=pb.constraints.new('COPY_LOCATION'); q.target=W; q.subtarget=pb.name
        bpy.ops.object.select_all(action='DESELECT'); A.select_set(True); bpy.context.view_layer.objects.active=A; bpy.ops.object.mode_set(mode='POSE'); bpy.ops.pose.select_all(action='SELECT')
        bpy.ops.nla.bake(frame_start=r[0],frame_end=r[1],step=2,only_selected=False,visual_keying=True,clear_constraints=True,use_current_action=False,bake_types={'POSE'}); bpy.ops.object.mode_set(mode='OBJECT')
        act=A.animation_data.action; act.name=cn; tr=A.animation_data.nla_tracks.new(); tr.name=cn; tr.strips.new(cn,r[0],act); tr.mute=True; A.animation_data.action=None
        for x in list(bpy.data.objects):
            if x not in (A,O): bpy.data.objects.remove(x)
        for a in list(bpy.data.actions):
            if a not in acts and a is not act: bpy.data.actions.remove(a)
        for pb in A.pose.bones: pb.matrix_basis.identity()
        print(name,cn,r)
    bpy.ops.export_scene.gltf(filepath=OUT+name+'.glb',export_format='GLB',export_animations=bool(clips),export_animation_mode='NLA_TRACKS',export_frame_step=2,export_optimize_animation_size=True,export_image_format='AUTO')
    print(name,'done',os.path.getsize(OUT+name+'.glb'))
for n in sys.argv[1:] or WHO: one(n)
