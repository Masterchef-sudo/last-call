import bpy,sys,math
from mathutils import Matrix,Vector
OUT='/home/claude/game/assets/models/'
def imp(f):
    a=set(bpy.data.objects); bpy.ops.import_scene.gltf(filepath=f'glb/{f}.glb'); bpy.context.view_layer.update(); O=[o for o in bpy.data.objects if o not in a]; M=[o for o in O if o.type=='MESH']
    for o in M: mw=o.matrix_world.copy(); o.data=o.data.copy(); o.data.transform(mw)
    for o in M: o.parent=None; o.matrix_world=Matrix()
    for o in O:
        if o.type!='MESH': bpy.data.objects.remove(o)
    return M
def dec(o,n):
    if len(o.data.polygons)>n: m=o.modifiers.new('d','DECIMATE'); m.ratio=n/len(o.data.polygons)
def join(M,name):
    bpy.ops.object.select_all(action='DESELECT')
    for o in M: o.select_set(True)
    bpy.context.view_layer.objects.active=M[0]; bpy.ops.object.convert(target='MESH')
    if len(M)>1: bpy.ops.object.join()
    M[0].name=name; return M[0]
def shrink(px):
    for i in bpy.data.images:
        if i.size[0]>px: i.scale(px,px)
def out(name): 
    bpy.ops.object.select_all(action='SELECT'); bpy.ops.export_scene.gltf(filepath=OUT+name+'.glb',use_selection=True,export_apply=True)
def reset(): bpy.ops.wm.read_factory_settings(use_empty=True)
def ext(M):
    P=[v.co for o in M for v in o.data.vertices]; return Vector([min(p[i] for p in P) for i in range(3)]),Vector([max(p[i] for p in P) for i in range(3)])
# houses: front looks to -Y (Godot +Z), stands on z=0
reset()
for f in('brno1','brno2'):
    M=imp(f)
    for o in M: dec(o,26000)
    join(M,f)
out('houses')
reset(); M=imp('cadillac'); 
for o in M: dec(o,6000); 
lo,hi=ext(M)
for o in M: o.data.transform(Matrix.Translation(Vector((-(lo.x+hi.x)/2,-(lo.y+hi.y)/2,-lo.z))))
join(M,'car'); shrink(1024); out('car'); print('Z car',lo,hi)
reset(); M=imp('olamp'); k=5.4/682
for o in M: dec(o,5000); o.data.transform(Matrix.Scale(k,4))
for o,n in zip(M,('body','glass','bulb')): o.name=n; print('Z',o.name,ext([o]))
shrink(512); out('streetlamp')
reset(); M=imp('keg'); lo,hi=ext(M); k=.58/(hi.z-lo.z)
for o in M: o.data.transform(Matrix.Scale(k,4)@Matrix.Translation(Vector((-(lo.x+hi.x)/2,-(lo.y+hi.y)/2,-lo.z))))
join(M,'keg'); out('keg')
reset(); M=imp('bbox'); lo,hi=ext(M); print('Z bbox',lo,hi); k=.42/max(hi.x-lo.x,hi.y-lo.y)
for o in M: o.data.transform(Matrix.Scale(k,4)@Matrix.Translation(Vector((-(lo.x+hi.x)/2,-(lo.y+hi.y)/2,-lo.z))))
join(M,'bbox'); out('crate_bottles')
reset(); M=imp('vodka'); lo,hi=ext(M); k=.225/(hi.z-lo.z)
for o in M: o.data.transform(Matrix.Scale(k,4)@Matrix.Translation(Vector((-(lo.x+hi.x)/2,-(lo.y+hi.y)/2,-lo.z))))
M[0].name='bottle'; M[1].name='cap'; print('Z vodka',ext(M)); out('vodka')
