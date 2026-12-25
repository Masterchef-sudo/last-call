import bpy,sys,math
import numpy as np
from mathutils import Vector,Matrix
G='/home/claude/game/assets/models/'; F='/home/claude/art/f/'
def mat(n,col,met=0,rough=.25,coat=0,em=0):
    m=bpy.data.materials.new(n); m.use_nodes=True; b=m.node_tree.nodes['Principled BSDF']; b.inputs['Base Color'].default_value=(*col,1); b.inputs['Metallic'].default_value=met; b.inputs['Roughness'].default_value=rough; b.inputs['Coat Weight'].default_value=coat
    return m
def gold(r=.22): return mat('gold',(1.0,.56,.10),1,r)
def imp(p):
    bpy.ops.import_scene.gltf(filepath=p); bpy.context.view_layer.update(); return [o for o in bpy.data.objects if o.type=='MESH']
def text(t,font,ext_,bev,face,side,size=1):
    c=bpy.data.curves.new('t','FONT'); c.body=t; c.font=bpy.data.fonts.load(F+font+'.ttf'); c.size=size; c.extrude=ext_; c.bevel_depth=bev; c.bevel_resolution=4; c.align_x='CENTER'; c.align_y='CENTER'
    o=bpy.data.objects.new('t',c); bpy.context.scene.collection.objects.link(o); bpy.context.view_layer.objects.active=o; o.select_set(True); bpy.ops.object.convert(target='MESH'); o=bpy.context.object
    o.data.materials.clear(); o.data.materials.append(side); o.data.materials.append(face); zt=max(v.co.z for v in o.data.vertices)
    for p in o.data.polygons: p.material_index=1 if p.normal.z>.99 and p.center.z>zt-.002 else 0
    o.rotation_euler=(math.pi/2,0,0); bpy.context.view_layer.update(); return o
def render(name,view,targets=None,fill=.94,res=720):
    S=bpy.context.scene; bpy.context.view_layer.update(); dg=bpy.context.evaluated_depsgraph_get(); P=[]
    for o in (targets or [o for o in bpy.data.objects if o.type=='MESH']):
        e=o.evaluated_get(dg); me=e.to_mesh(); P+=[e.matrix_world@v.co for v in me.vertices]
    c=(Vector([min(p[i] for p in P) for i in range(3)])+Vector([max(p[i] for p in P) for i in range(3)]))/2; r=max((p-c).length for p in P)
    d=Vector(view).normalized(); cam=bpy.data.objects.new('c',bpy.data.cameras.new('c')); S.collection.objects.link(cam); S.camera=cam; cam.data.type='ORTHO'; cam.data.clip_end=1e5; cam.data.clip_start=r*.01
    cam.rotation_euler=(-d).to_track_quat('-Z','Y').to_euler(); M=cam.rotation_euler.to_matrix(); X=M@Vector((1,0,0)); Y=M@Vector((0,1,0)); u=[(p-c).dot(X) for p in P]; v=[(p-c).dot(Y) for p in P]
    c=c+X*(max(u)+min(u))/2+Y*(max(v)+min(v))/2; cam.location=c+d*r*4; W=max(u)-min(u); H=max(v)-min(v); cam.data.ortho_scale=max(W,H)/fill; S.render.resolution_x=res if W>=H else int(res*max(W/H,.4)); S.render.resolution_y=res if H>=W else int(res*max(H/W,.4)); cam.data.ortho_scale=max(W,H)/fill
    def L(p,e,s,col=(1,1,1)):
        l=bpy.data.lights.new('l','AREA'); l.energy=e*r*r; l.size=s*r; l.color=col; o=bpy.data.objects.new('l',l); o.location=c+(X*p[0]+Y*p[1]+d*p[2])*r; o.rotation_euler=(c-o.location).to_track_quat('-Z','Y').to_euler(); S.collection.objects.link(o)
    L((-1.4,2.0,2.2),150,1.4); L((1.8,.4,1.6),60,1.2,(1,.85,.7)); L((0,-1.8,1.5),30,1.5,(.7,.8,1)); L((1.6,1.6,-1.6),180,1); L((-1.8,.6,-1.4),120,1)
    w=bpy.data.worlds.new('w'); S.world=w; w.use_nodes=True; nt=w.node_tree; bg=nt.nodes['Background']; g=nt.nodes.new('ShaderNodeTexGradient'); mp=nt.nodes.new('ShaderNodeMapping'); tc=nt.nodes.new('ShaderNodeTexCoord'); cr=nt.nodes.new('ShaderNodeValToRGB'); mp.inputs['Rotation'].default_value=(0,math.pi/2,0)
    nt.links.new(tc.outputs['Generated'],mp.inputs[0]); nt.links.new(mp.outputs[0],g.inputs[0]); nt.links.new(g.outputs[0],cr.inputs[0]); nt.links.new(cr.outputs[0],bg.inputs[0]); cr.color_ramp.elements[0].color=(.05,.05,.06,1); cr.color_ramp.elements[1].color=(1,1,1,1); bg.inputs[1].default_value=.9
    S.render.engine='CYCLES'; S.cycles.samples=56; S.cycles.use_denoising=False; S.render.film_transparent=True; S.view_settings.view_transform='Standard'; S.render.filepath=f'/home/claude/art/sym3/{name}.png'; bpy.ops.render.render(write_still=True)
def go(n):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    if n=='lemon': imp(G+'lemon.glb'); render(n,(.3,-1,.45))
    if n=='cherry': imp('glb/cherry.glb'); render(n,(0,-1,.1))
    if n=='bell':
        for o in imp('glb/bellx.glb'):
            o.data.materials.clear(); o.data.materials.append(gold(.16))
            for p in o.data.polygons: p.use_smooth=True
        render(n,(0,-1,.12))
    if n=='crown':
        for o in imp('glb/crowny.glb'):
            for i,mm in enumerate(o.data.materials):
                c=mm.node_tree.nodes.get('Principled BSDF').inputs['Base Color']; print('Z',o.name,mm.name,c.default_value[:],bool(c.links))
                if not(c.default_value[0]>.3 and c.default_value[1]<.2): o.data.materials[i]=gold(.18)
        render(n,(0,-1,.28))
    if n=='duck': imp('glb/rduck.glb'); render(n,(.75,-1,.18))
    if n=='watch': imp(G+'pocket_watch.glb'); print('Z',[ (o.name,[round(x,3) for x in o.dimensions]) for o in bpy.data.objects if o.type=='MESH']); render(n,(0,-1,.12))
    if n=='seven': text('7','Ultra',.13,.028,mat('r',(.80,.012,.012),0,.12,1),gold(.2)); render(n,(-.26,-1,.16))
    if n=='bar':
        d=text('BAR','Ultra',.09,.022,mat('w',(.9,.84,.7),0,.2,1),gold(.2)); lo=[min((d.matrix_world@v.co)[i] for v in d.data.vertices) for i in (0,1,2)]; hi=[max((d.matrix_world@v.co)[i] for v in d.data.vertices) for i in (0,1,2)]
        import bmesh
        def plate(w,h,t,y,z,m):
            bm=bmesh.new(); bmesh.ops.create_cube(bm,size=1); bmesh.ops.scale(bm,vec=(w,t,h),verts=bm.verts); bmesh.ops.bevel(bm,geom=bm.edges[:],offset=.035,segments=4,profile=.5,affect='EDGES'); me=bpy.data.meshes.new('p'); bm.to_mesh(me); o=bpy.data.objects.new('p',me); bpy.context.scene.collection.objects.link(o); o.location=((lo[0]+hi[0])/2,y,z); me.materials.append(m)
        W=hi[0]-lo[0]+.34; H=hi[2]-lo[2]; zc=(hi[2]+lo[2])/2
        plate(W,H+.34,.12,.14,zc,mat('b',(.012,.01,.012),0,.2,1)); plate(W+.10,H+.46,.10,.20,zc,gold(.25)); render(n,(-.16,-1,.12))
    if n=='sun':
        from PIL import Image
        import cv2
        a=np.array(Image.open('/home/claude/art/png/336512.png').convert('RGBA')).astype(np.float32); al=a[...,3]/255; L=a[...,:3].mean(2)*al+255*(1-al); L=cv2.resize(L,(360,360),interpolation=cv2.INTER_AREA)
        b=(L<150).astype('uint8'); b=cv2.morphologyEx(b,cv2.MORPH_CLOSE,np.ones((5,5),np.uint8)); p=cv2.copyMakeBorder(b,2,2,2,2,cv2.BORDER_CONSTANT); ms=np.zeros((p.shape[0]+2,p.shape[1]+2),np.uint8); f=p.copy(); cv2.floodFill(f,ms,(0,0),2); sil=(f!=2)[2:-2,2:-2].astype('uint8')
        ds=cv2.distanceTransform(sil,cv2.DIST_L2,5); h=np.sqrt(np.clip(ds/16,0,1))*.05+ (cv2.GaussianBlur(L,(0,0),1.1)/255)*.030; yy,xx=np.mgrid[0:360,0:360]; r=np.hypot(xx-180,yy-180)/110; h+=np.sqrt(np.clip(1-r*r,0,1))*.12
        N=360; V=[((x-180)/180,-(h[y,x] if sil[y,x] else 0),(180-y)/180) for y in range(N) for x in range(N)]; Fs=[(y*N+x,y*N+x+1,(y+1)*N+x+1,(y+1)*N+x) for y in range(N-1) for x in range(N-1) if sil[y,x] and sil[y,x+1] and sil[y+1,x] and sil[y+1,x+1]]
        me=bpy.data.meshes.new('s'); me.from_pydata(V,[],[f[::-1] for f in Fs]); 
        import bmesh
        bm=bmesh.new(); bm.from_mesh(me); bmesh.ops.delete(bm,geom=[v for v in bm.verts if not v.link_faces],context='VERTS'); bm.to_mesh(me)
        for q in me.polygons: q.use_smooth=True
        me.materials.append(gold(.30)); o=bpy.data.objects.new('s',me); bpy.context.scene.collection.objects.link(o); render(n,(0,-1,.02))
    if n=='rat':
        from mathutils import Euler
        imp(G+'vince.glb'); S=bpy.context.scene; hd=[a for a in bpy.data.objects if a.type=='ARMATURE'][0]; b=[b for b in hd.pose.bones if b.name.startswith('Head_M')][0]; h=(hd.matrix_world@b.matrix).translation
        bf=set(bpy.data.objects); imp(G+'fedora.glb')
        for o in set(bpy.data.objects)-bf:
            if o.type=='MESH': o.parent=None; o.matrix_world=Matrix.Translation((0,.045,1.598))@Euler((math.radians(-9),0,0)).to_matrix().to_4x4()@Matrix.Scale(.215,4)
        me=bpy.data.meshes.new('t'); me.from_pydata([(h.x+x,h.y+y,h.z+z) for x in(-.20,.20) for y in(-.12,.12) for z in(-.10,.262)],[],[]); t=bpy.data.objects.new('t',me); S.collection.objects.link(t); render(n,(-.42,-1,.02),[t],1.0)
for a in sys.argv[1:]: go(a)
