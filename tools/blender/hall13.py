"0.13: cuts the old slot into body, lever and three reels; makes the player's body (Microsoft Rocketbox Male_Adult_03, MIT)."
import bpy,sys,math,os
from mathutils import Vector
OUT='/home/claude/last-call/assets/models/'; RB='/tmp/sk/rb/'
def clean(): bpy.ops.wm.read_factory_settings(use_empty=True)
def slot():
    clean(); bpy.ops.import_scene.gltf(filepath=RB+'vslot.glb')
    o=[x for x in bpy.data.objects if x.type=='MESH'][0]
    bpy.context.view_layer.objects.active=o; o.select_set(True); bpy.ops.object.parent_clear(type='CLEAR_KEEP_TRANSFORM'); bpy.ops.object.transform_apply(location=True,rotation=True,scale=True)
    # split by linked parts, but keep the normals and the doubled points: find the parts by place
    me=o.data; n=len(me.vertices); par=list(range(n))
    def f(x):
        while par[x]!=x: par[x]=par[par[x]]; x=par[x]
        return x
    key={}
    for v in me.vertices:
        k=tuple(round(c,5) for c in v.co); 
        if k in key: par[f(v.index)]=f(key[k])
        else: key[k]=v.index
    for e in me.edges: par[f(e.vertices[0])]=f(e.vertices[1])
    P={}
    for v in me.vertices: P.setdefault(f(v.index),[]).append(v.index)
    grp={}
    for r,vs in P.items():
        C=[me.vertices[i].co for i in vs]; lo=[min(c[i] for c in C) for i in range(3)]; hi=[max(c[i] for c in C) for i in range(3)]
        name='body'
        if lo[0]>.18: name='lever'; hub=(lo,hi)
        elif .36<lo[2]<.375 and .61<hi[2]<.63: name='reel%d'%[-.128,-.064,-.001].index(min((-.128,-.064,-.001),key=lambda q:abs(q-lo[0]))); 
        for i in vs: grp[i]=name
    piv={'body':Vector((0,0,0)),'lever':Vector((.2,.0745,.3275))}
    for r in range(3): piv['reel%d'%r]=Vector((0,.0445,.495))
    for name in ('lever','reel0','reel1','reel2'):
        bpy.ops.object.select_all(action='DESELECT'); bpy.context.view_layer.objects.active=o; o.select_set(True)
        cur=o.data.attributes.new('g','INT','POINT') if 'g' not in o.data.attributes else o.data.attributes['g']
        if name=='lever':
            for i in range(n): cur.data[i].value={'body':0,'lever':1,'reel0':2,'reel1':3,'reel2':4}[grp[i]]
        want={'lever':1,'reel0':2,'reel1':3,'reel2':4}[name]
        bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_mode(type='VERT'); bpy.ops.mesh.select_all(action='DESELECT'); bpy.ops.object.mode_set(mode='OBJECT')
        g=o.data.attributes['g']
        for v in o.data.vertices: v.select=g.data[v.index].value==want
        bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.separate(type='SELECTED'); bpy.ops.object.mode_set(mode='OBJECT')
        new=[x for x in bpy.context.selected_objects if x is not o][0]; new.name=name; new.data.name=name
        new.data.transform(__import__('mathutils').Matrix.Translation(-piv[name])); new.location=piv[name]
    o.name='body'; o.data.name='body'
    for x in bpy.data.objects:
        if x.type=='MESH': x.data.attributes.remove(x.data.attributes['g']); print(x.name,len(x.data.vertices),x.location[:])
    for x in list(bpy.data.objects):
        if x.type!='MESH': bpy.data.objects.remove(x)
    bpy.ops.export_scene.gltf(filepath=OUT+'oldslot.glb',export_format='GLB')
def person():
    clean(); bpy.ops.import_scene.fbx(filepath=RB+'Male_Adult_03.fbx')
    A=[o for o in bpy.data.objects if o.type=='ARMATURE'][0]; M=[o for o in bpy.data.objects if o.type=='MESH'][0]
    for im,(s,q) in {'body_03.tga':('diff',92),'m004_body_normal.tga':('nor',92)}.items():
        from PIL import Image
        Image.open(RB+im).convert('RGB').resize((1024 if s=='nor' else 2048,)*2,Image.LANCZOS).save(RB+f'me_{s}.jpg',quality=q)
    # only the body material: head, eyes and hair go
    names=[m.name for m in M.data.materials]; keep=names.index('m004_body')
    bpy.context.view_layer.objects.active=M; bpy.ops.object.select_all(action='DESELECT'); M.select_set(True)
    bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='DESELECT'); bpy.ops.object.mode_set(mode='OBJECT')
    gi={g.index:g.name for g in M.vertex_groups}
    for p in M.data.polygons: p.select=p.material_index!=keep
    bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_mode(type='FACE'); bpy.ops.mesh.delete(type='FACE'); bpy.ops.object.mode_set(mode='OBJECT')
    while len(M.data.materials)>1:
        k=[i for i,m in enumerate(M.data.materials) if m.name!='m004_body'][0]; M.active_material_index=k; bpy.ops.object.material_slot_remove()
    mt=bpy.data.materials.new('me'); mt.use_nodes=True; nt=mt.node_tree; b=nt.nodes['Principled BSDF']; b.inputs['Roughness'].default_value=.85
    t=nt.nodes.new('ShaderNodeTexImage'); t.image=bpy.data.images.load(RB+'me_diff.jpg'); nt.links.new(t.outputs[0],b.inputs['Base Color'])
    t2=nt.nodes.new('ShaderNodeTexImage'); t2.image=bpy.data.images.load(RB+'me_nor.jpg'); t2.image.colorspace_settings.name='Non-Color'; nm=nt.nodes.new('ShaderNodeNormalMap'); nt.links.new(t2.outputs[0],nm.inputs[1]); nt.links.new(nm.outputs[0],b.inputs['Normal'])
    M.data.materials[0]=mt
    # arms and the rest become two meshes: the arms may move on their own
    def arm(v):
        s=0
        for g in v.groups:
            if any(k in gi[g.group] for k in ('UpperArm','Forearm','Hand','Finger')): s+=g.weight
        return s>.5
    ar=[arm(v) for v in M.data.vertices]
    for p in M.data.polygons: p.select=all(ar[i] for i in p.vertices)
    bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.separate(type='SELECTED'); bpy.ops.object.mode_set(mode='OBJECT')
    m2=[x for x in bpy.data.objects if x.type=='MESH' and x is not M][0]; m2.name='Arms'; m2.data.name='Arms'; M.name='Trunk'; M.data.name='Trunk'
    for x in (M,m2):
        bpy.context.view_layer.objects.active=x; bpy.ops.object.select_all(action='DESELECT'); x.select_set(True)
        for p in x.data.polygons: p.use_smooth=True
        print(x.name,len(x.data.vertices))
    # walk
    old=set(bpy.data.objects); acts=set(bpy.data.actions)
    bpy.ops.import_scene.fbx(filepath=RB+'walk.fbx')
    W=[o for o in bpy.data.objects if o not in old and o.type=='ARMATURE'][0]
    S=bpy.context.scene; S.render.fps=30; S.frame_start=1; S.frame_end=33
    A.animation_data_clear()
    for pb in A.pose.bones:
        if pb.name in W.pose.bones and any(k in pb.name for k in ('Pelvis','Spine','Thigh','Calf','Foot','Toe','UpperArm','Forearm','Clavicle')):
            c=pb.constraints.new('COPY_ROTATION'); c.target=W; c.subtarget=pb.name
    bpy.ops.object.select_all(action='DESELECT'); A.select_set(True); bpy.context.view_layer.objects.active=A; bpy.ops.object.mode_set(mode='POSE'); bpy.ops.pose.select_all(action='SELECT')
    bpy.ops.nla.bake(frame_start=1,frame_end=33,only_selected=False,visual_keying=True,clear_constraints=True,use_current_action=False,bake_types={'POSE'}); bpy.ops.object.mode_set(mode='OBJECT')
    A.animation_data.action.name='walk'
    for x in list(bpy.data.objects):
        if x not in (A,M,m2): bpy.data.objects.remove(x)
    for a in list(bpy.data.actions):
        if a.name!='walk': bpy.data.actions.remove(a)
    bpy.ops.export_scene.gltf(filepath=OUT+'me.glb',export_format='GLB',export_animations=True,export_image_format='JPEG',export_jpeg_quality=90)
    S.render.engine='CYCLES'; S.cycles.samples=8; S.render.resolution_x=400; S.render.resolution_y=700; S.view_settings.view_transform='Standard'
    w=bpy.data.worlds.new('w'); S.world=w; w.use_nodes=True; w.node_tree.nodes['Background'].inputs[0].default_value=(1,1,1,1)
    cam=bpy.data.objects.new('c',bpy.data.cameras.new('c')); S.collection.objects.link(cam); S.camera=cam; cam.data.lens=50
    for i,(fr,p) in enumerate([(1,(0,-3.2,1)),(9,(2.6,-1.8,1)),(17,(2.6,-1.8,1))]):
        S.frame_set(fr); cam.location=p; cam.rotation_euler=(Vector((0,0,.8))-cam.location).to_track_quat('-Z','Y').to_euler(); S.render.filepath=f'/tmp/w/me{i}.png'; bpy.ops.render.render(write_still=True)
def seer():
    "the woman in the box (Rocketbox Female_Adult_15) and the box without its old doll"
    clean(); bpy.ops.import_scene.fbx(filepath=RB+'w_Female_Adult_15.fbx')
    from PIL import Image
    A=[o for o in bpy.data.objects if o.type=='ARMATURE'][0]; M=[o for o in bpy.data.objects if o.type=='MESH'][0]
    for x in list(bpy.data.objects):
        if x not in (A,M): bpy.data.objects.remove(x)
    for k,s in (('body_color',1024),('body_normal',512),('head_color',1024),('head_normal',512)):
        Image.open(RB+f'w_f018_{k}.tga').convert('RGB').resize((s,s),Image.LANCZOS).save(RB+f'seer_{k}.jpg',quality=92)
    Image.open(RB+'w_f018_opacity_color.tga').convert('RGBA').resize((1024,1024),Image.LANCZOS).save(RB+'seer_hair.png')
    print([m.name for m in M.data.materials], 'tall', max((M.matrix_world@v.co).z for v in M.data.vertices))
    for i,m in enumerate(list(M.data.materials)):
        k='body' if 'body' in m.name else ('head' if 'head' in m.name else 'hair')
        mt=bpy.data.materials.new('seer_'+k); mt.use_nodes=True; nt=mt.node_tree; b=nt.nodes['Principled BSDF']; b.inputs['Roughness'].default_value=.6
        t=nt.nodes.new('ShaderNodeTexImage'); t.image=bpy.data.images.load(RB+('seer_hair.png' if k=='hair' else f'seer_{k}_color.jpg')); nt.links.new(t.outputs[0],b.inputs['Base Color'])
        if k=='hair': nt.links.new(t.outputs[1],b.inputs['Alpha'])
        else:
            t2=nt.nodes.new('ShaderNodeTexImage'); t2.image=bpy.data.images.load(RB+f'seer_{k}_normal.jpg'); t2.image.colorspace_settings.name='Non-Color'; nm=nt.nodes.new('ShaderNodeNormalMap'); nt.links.new(t2.outputs[0],nm.inputs[1]); nt.links.new(nm.outputs[0],b.inputs['Normal'])
        M.data.materials[i]=mt
    # only what stands behind the glass
    W=M.matrix_world; gi={g.index:g.name for g in M.vertex_groups}
    def arm(v): return any(any(k in gi[g.group] for k in ('Forearm','Hand','Finger','UpperArm')) and g.weight>.3 for g in v.groups)
    low=[(W@v.co).z<.97 and not arm(v) for v in M.data.vertices]
    bpy.context.view_layer.objects.active=M; bpy.ops.object.select_all(action='DESELECT'); M.select_set(True)
    bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_mode(type='FACE'); bpy.ops.mesh.select_all(action='DESELECT'); bpy.ops.object.mode_set(mode='OBJECT')
    for p in M.data.polygons: p.select=all(low[i] for i in p.vertices); p.use_smooth=True
    bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.delete(type='FACE'); bpy.ops.object.mode_set(mode='OBJECT')
    M.name='Seer'; A.animation_data_clear()
    for a in list(bpy.data.actions): bpy.data.actions.remove(a)
    bpy.ops.export_scene.gltf(filepath=OUT+'seer.glb',export_format='GLB',export_animations=False,export_image_format='AUTO')
    clean(); bpy.ops.import_scene.gltf(filepath=RB+'fortune.glb')
    o=[x for x in bpy.data.objects if x.type=='MESH'][0]; me=o.data; W=o.matrix_world; k=[i for i,m in enumerate(me.materials) if m.name=='Fortune'][0]
    par=list(range(len(me.vertices)))
    def f(x):
        while par[x]!=x: par[x]=par[par[x]]; x=par[x]
        return x
    key={}
    for v in me.vertices:
        q=tuple(round(c,4) for c in v.co)
        if q in key: par[f(v.index)]=f(key[q])
        else: key[q]=v.index
    for e in me.edges: par[f(e.vertices[0])]=f(e.vertices[1])
    top={}
    for v in me.vertices: r=f(v.index); top[r]=max(top.get(r,-9),(W@v.co).z)
    bpy.context.view_layer.objects.active=o; o.select_set(True); bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_mode(type='FACE'); bpy.ops.mesh.select_all(action='DESELECT'); bpy.ops.object.mode_set(mode='OBJECT')
    for p in me.polygons: p.select=p.material_index==k and top[f(p.vertices[0])]>1.25
    print('doll faces',sum(p.select for p in me.polygons),'kept',sum(p.material_index==k and not p.select for p in me.polygons))
    bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.delete(type='FACE'); bpy.ops.object.mode_set(mode='OBJECT')
    bpy.ops.export_scene.gltf(filepath=OUT+'fortune.glb',export_format='GLB')
if 'seer' in sys.argv: seer()
if 'slot' in sys.argv: slot()
if 'person' in sys.argv: person()
