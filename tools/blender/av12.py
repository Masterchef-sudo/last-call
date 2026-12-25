import bpy,math
from mathutils import Vector,Euler,Matrix,Quaternion
bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.gltf(filepath='glb/aviator.glb')
S=bpy.context.scene; S.frame_set(1); bpy.context.view_layer.update()
A=bpy.data.objects['Object_148']; MS=[bpy.data.objects[str(i)] for i in range(4)]
P={b.name:b.matrix.copy() for b in A.pose.bones}; aw=A.matrix_world.copy()
for b in ('Shoulder_R_075','Elbow_R_078','Wrist_R_081','Shoulder_L_0103','Elbow_L_0106','Wrist_L_0109','Head_M_0101','Neck_M_098','Chest_M_073','Root_M_052'): print('Z',b,[round(x,2) for x in (aw@P[b]).translation])
A.animation_data_clear()
for o in bpy.data.objects:
    if o.animation_data: o.animation_data_clear()
A.parent=None; A.matrix_world=aw
for o in list(bpy.data.objects):
    if o is not A and o not in MS: bpy.data.objects.remove(o)
for b in A.pose.bones: b.matrix=P[b.name]; bpy.context.view_layer.update()
def rot(name,axis,deg):
    "turn a bone in world space around its own head"
    b=A.pose.bones[name]; bpy.context.view_layer.update(); M=A.matrix_world@b.matrix; h=M.translation.copy(); R=Matrix.Translation(h)@Matrix.Rotation(math.radians(deg),4,axis)@Matrix.Translation(-h); b.matrix=A.matrix_world.inverted()@R@M; bpy.context.view_layer.update()
import sys
exec(open('pose.py').read())
for n,f in(('Image_0','avn_0'),('Image_3','avn_3'),('Image_6','avn_6')):
    for m in bpy.data.materials:
        for nd in (m.node_tree.nodes if m.use_nodes else []):
            if nd.type=='TEX_IMAGE' and nd.image.name==n: nd.image=bpy.data.images.load(f'/home/claude/art/fab/r/{f}.jpg')
g=bpy.data.materials.get('modelrat_wholeblinn1SG1')
for b in ('Elbow_R_078','Wrist_R_081','Elbow_L_0106','Wrist_L_0109','Head_M_0101','Toes_R_058'): print('Z2',b,[round(x,2) for x in (A.matrix_world@A.pose.bones[b].matrix).translation])
import bmesh
bm=bmesh.new(); bm.from_mesh(MS[3].data); bm.verts.ensure_lookup_table(); par=list(range(len(bm.verts))); key={}
def ff(a_):
    while par[a_]!=a_: par[a_]=par[par[a_]]; a_=par[a_]
    return a_
for v in bm.verts:
    k=tuple(round(x,3) for x in v.co)
    if k in key: par[ff(v.index)]=ff(key[k])
    else: key[k]=v.index
for e in bm.edges: par[ff(e.verts[0].index)]=ff(e.verts[1].index)
from collections import Counter
cn=Counter(ff(v.index) for v in bm.verts); print('Z comps',sorted(cn.values())[-8:]); kill=[v for v in bm.verts if cn[ff(v.index)]<1500]
print('Z kill',len(kill)); 
if len(kill)<9000: bmesh.ops.delete(bm,geom=kill,context='VERTS'); bm.to_mesh(MS[3].data)
bm.free()
HAT=(Vector((0.0,.045,1.598)),.215,(math.radians(-9),0,math.radians(0)))
if len(sys.argv)>1 and sys.argv[-1]=='x':
    bpy.ops.object.select_all(action='SELECT'); bpy.ops.export_scene.gltf(filepath='/home/claude/game/assets/models/vince.glb',use_selection=True,export_animations=False,export_rest_position_armature=False,export_image_format='AUTO'); 
before=set(bpy.data.objects); bpy.ops.import_scene.gltf(filepath='/home/claude/game/assets/models/fedora.glb'); bpy.context.view_layer.update()
for o in set(bpy.data.objects)-before:
    if o.type=='MESH' and not o.name.startswith('Ico'): o.parent=None; o.matrix_world=Matrix.Translation(HAT[0])@Euler(HAT[2]).to_matrix().to_4x4()@Matrix.Scale(HAT[1],4)
S.render.engine='CYCLES'; S.cycles.samples=20; S.cycles.use_denoising=False; S.render.resolution_x=560; S.render.resolution_y=640
w=bpy.data.worlds.new('w'); S.world=w; w.use_nodes=True; w.node_tree.nodes['Background'].inputs[0].default_value=(.45,.4,.38,1)
c=Vector((0,0,1.42))
for p,e in(((-1,-1.4,1.2),160),((1.2,-1,.6),70)):
    l=bpy.data.lights.new('l','AREA'); l.energy=e; l.size=1; o=bpy.data.objects.new('l',l); o.location=c+Vector(p)*1.6; o.rotation_euler=(c-o.location).to_track_quat('-Z','Y').to_euler(); S.collection.objects.link(o)
cam=bpy.data.objects.new('c',bpy.data.cameras.new('c')); cam.data.clip_start=.01; S.collection.objects.link(cam); S.camera=cam
for n,p in(('a',(0,-1.1,.15)),('b',(.8,-.8,.3)),('c',(-.8,.8,.3))):
    cam.location=c+Vector(p); cam.rotation_euler=(c-cam.location).to_track_quat('-Z','Y').to_euler(); S.render.filepath=f'/home/claude/art/fab/r/av_{n}.png'; bpy.ops.render.render(write_still=True)
