import bpy,sys,math,random
import numpy as np
from collections import defaultdict
from mathutils import Matrix,Vector
OUT='/home/claude/game/assets/models/'
def new(f=None):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    if f: bpy.ops.import_scene.gltf(filepath=f); bpy.context.view_layer.update()
def bake(O):
    for o in O:
        mw=o.matrix_world.copy(); o.data=o.data.copy(); o.data.transform(mw)
        o.parent=None; o.matrix_world=Matrix()
def out(name,O):
    for o in list(bpy.data.objects):
        if o not in O: bpy.data.objects.remove(o)
    bpy.ops.object.select_all(action='SELECT'); bpy.ops.export_scene.gltf(filepath=OUT+name+'.glb',use_selection=True,export_apply=True)
def ext(O):
    P=[v.co for o in O for v in o.data.vertices]; return Vector([min(p[i] for p in P) for i in range(3)]),Vector([max(p[i] for p in P) for i in range(3)])
def pub():
    new('/home/claude/art/pub09.glb'); D=.20
    for o in bpy.data.objects:
        if o.type!='MESH' or o.name in('P_Pipes','P_Lamps','Fan0','Fan1','P_Floor','P_Walls','P_Doors','P_DoorGlass','P_Sofas'): continue
        M=o.matrix_world; I=M.inverted(); me=o.data; co=[M@v.co for v in me.vertices]
        par=list(range(len(co)))
        def f(a):
            while par[a]!=a: par[a]=par[par[a]]; a=par[a]
            return a
        key={}
        for i,c in enumerate(co):
            k=(round(c.x,3),round(c.y,3),round(c.z,3))
            if k in key: par[f(i)]=f(key[k])
            else: key[k]=i
        for e in me.edges: par[f(e.vertices[0])]=f(e.vertices[1])
        g=defaultdict(list)
        for i in range(len(co)): g[f(i)].append(i)
        n=0
        for ids in g.values():
            v=[co[i] for i in ids]; x0,x1=min(c.x for c in v),max(c.x for c in v); z0,z1=min(-c.y for c in v),max(-c.y for c in v); y0,y1=min(c.z for c in v),max(c.z for c in v)
            if x0<3.95 or z0<-1.45 or z1>4.45: continue
            fn=None
            back=x0>5.15 and z1<-.45
            if o.name=='P_Tables_Chairs':
                if 2.2<z0 and z1<4.35 and y1<1.8: fn=lambda y:.6+(y-.6)*.845      # bar stools
            elif back: pass
            elif o.name in('P_Taps','P_Hatch'): fn=lambda y:y-D
            elif abs(y1-2.0)<.02 and y0>1.7: fn=lambda y:y-D                       # the counter
            elif abs(y1-1.92)<.02 and y0<.7: fn=lambda y:.6+(y-.6)*(1.32-D)/1.32   # its front
            elif abs(y1-1.82)<.02 and .7<y0<.85: fn=lambda y:.77+(y-.77)*(1.05-D)/1.05
            elif 1.95<y0<2.01 and y1>2.9: fn=lambda y:y-D*max(0,min(1,(3.0-y)/1.0)) # posts that stand on it
            elif 1.95<y0<2.06 and y1<2.6: fn=lambda y:y-D                          # small things on it
            if fn:
                n+=1
                for i in ids: c=co[i]; me.vertices[i].co=I@Vector((c.x,c.y,fn(c.z)))
        print('Z',o.name,n)
    alcove(); backroom(); blinds(); extra()
    bpy.ops.object.select_all(action='SELECT'); bpy.ops.export_scene.gltf(filepath=OUT+'pub.glb',use_selection=True,export_image_format='AUTO')
X0,X1,H,DZ=-1.22,1.00,2.44,.76
def alcove():
    "pushes a piece of the back wall away from the room, closes the sides and the top"
    import bmesh
    for n in('P_Walls','P_Wood_tile','P_Floor'):
        o=bpy.data.objects[n]; me=o.data; M=o.matrix_world.copy(); me.transform(M); o.parent=None; o.matrix_world=Matrix()
        bm=bmesh.new(); bm.from_mesh(me); uv=bm.loops.layers.uv.active
        if n=='P_Floor':
            f=[f for f in bm.faces if f.calc_area()>10 and f.calc_center_median().x<2][0]
            L=list(f.loops); A=np.array([[l.vert.co.x,l.vert.co.y,1] for l in L]); U=np.array([list(l[uv].uv) for l in L]); K=np.linalg.lstsq(A,U,rcond=None)[0]
            q=[(X0-.1,1.30),(X1+.05,1.30),(X1+.05,1.62),(X0-.1,1.62)]
            nf=bm.faces.new([bm.verts.new((x,y,.0008)) for x,y in q]); nf.material_index=f.material_index
            for l in nf.loops: l[uv].uv=np.array([l.vert.co.x,l.vert.co.y,1])@K
        else:
            def reg(lo,hi): return [f for f in bm.faces if lo<f.calc_center_median().x<hi and f.calc_center_median().y>1.2 and f.calc_center_median().z<(H if n=='P_Walls' else 2.35)]
            def cut(co,no):
                g=[f for f in bm.faces if any(v.co.y>1.2 for v in f.verts)]; g=g+list({e for f in g for e in f.edges})+list({v for f in g for v in f.verts}); bmesh.ops.bisect_plane(bm,geom=g,plane_co=co,plane_no=no)
            W0=2.30; # a clean strip of wall used for both side walls
            for x in(X0,X1,W0-DZ,W0): cut((x,0,0),(1,0,0))
            if n=='P_Walls': cut((0,0,H),(0,0,1))
            strip=reg(W0-DZ,W0); strip=[f for f in strip if 1.25<f.calc_center_median().y<1.70]
            if n=='P_Wood_tile':
                E0=list({e for f in strip for e in f.edges}); V0=list({v for f in strip for v in f.verts})
                def wall(A,u,nr,cnt,sc):
                    for i in range(cnt):
                        d=bmesh.ops.duplicate(bm,geom=strip+E0+V0)['geom']
                        for v in d:
                            if isinstance(v,bmesh.types.BMVert):
                                t=(v.co.x-(W0-DZ)+i*DZ)*sc; dep=1.40-v.co.y; v.co=Vector((A[0]+u[0]*t+nr[0]*dep,A[1]+u[1]*t+nr[1]*dep,v.co.z))
                X,Y,X2,Y2=-1.66,1.60,6.35,6.40
                wall((X,Y2),(1,0),(0,-1),10,(X2-X)/(10*DZ)); wall((X,Y),(0,1),(1,0),6,(Y2-Y)/(6*DZ)); wall((X2,Y2),(0,-1),(-1,0),6,(Y2-Y)/(6*DZ)); wall((X2,Y),(-1,0),(0,1),7,(X2-X1)/(7*DZ)); wall((X0,Y),(-1,0),(0,1),1,(X0-X)/DZ)
            r=[f for f in reg(X0,X1) if f.calc_center_median().y<1.70]
            r=[f for f in r if f.calc_center_median().y<1.585]
            bmesh.ops.delete(bm,geom=r,context='FACES')
        bmesh.ops.recalc_face_normals(bm,faces=[f for f in bm.faces if n=='P_x'])
        bm.to_mesh(me); bm.free(); print('Z alcove',n)
def extra():
    "taps a bit to the right, the front door as its own thing"
    import bmesh
    o=bpy.data.objects['P_Taps']; M=o.matrix_world; o.data.transform(M); o.parent=None; o.matrix_world=Matrix(); o.data.transform(Matrix.Translation((.24,-.34,0)))
    o=bpy.data.objects['P_Doors']; M=o.matrix_world.copy(); d=o.copy(); d.data=o.data.copy(); bpy.context.scene.collection.objects.link(d); d.name='P_FrontDoor'; d.data.name='P_FrontDoor'
    for ob,side in((o,0),(d,1)):
        ob.data.transform(M); ob.parent=None; ob.matrix_world=Matrix(); bm=bmesh.new(); bm.from_mesh(ob.data); bmesh.ops.delete(bm,geom=[v for v in bm.verts if (v.co.x<0)!=bool(side)],context='VERTS'); bm.to_mesh(ob.data); bm.free(); print('Z door part',ob.name,len(ob.data.vertices))
def blinds():
    "half open, so that you can see the street"
    o=bpy.data.objects['P_Props']; M=o.matrix_world; I=M.inverted(); n=0; me=o.data; co=[M@v.co for v in me.vertices]
    par=list(range(len(co)))
    def f(a):
        while par[a]!=a: par[a]=par[par[a]]; a=par[a]
        return a
    for e in me.edges: par[f(e.vertices[0])]=f(e.vertices[1])
    g=defaultdict(list)
    for i in range(len(co)): g[f(i)].append(i)
    R=set()
    for ids in g.values():
        v=[co[i] for i in ids]; x0,x1=min(c.x for c in v),max(c.x for c in v); z0,z1=min(-c.y for c in v),max(-c.y for c in v); y1=max(c.z for c in v)
        left=x1<-1.60 and z0>1.35 and z1<4.1; back=z0>5.55 and z1<6.1
        if (left or back) and y1<3.0:
            top=2.24 if left else 2.84; n+=1; R.add((round(z0,1),round(z1,1)) if left else ('b',round(x0,1),round(x1,1)))
            for i in ids:
                c=co[i]
                if c.z<top: me.vertices[i].co=I@Vector((c.x,c.y,top-(top-c.z)*.46))
    print('Z blinds',n,sorted(R,key=str)[:30],[ (round(min(co[i].z for i in ids),2),round(max(co[i].z for i in ids),2)) for ids in g.values() if min(-co[i].y for i in ids)>5.5][:6])
def backroom():
    "opens the door behind the bar"
    for n,zlo in(('P_Doors',0),('P_Wood_tile',0),('P_Props',0),('P_material',0)):
        import bmesh
        o=bpy.data.objects[n]; M=o.matrix_world; bm=bmesh.new(); bm.from_mesh(o.data); bm.verts.ensure_lookup_table()
        seen=set(); kill=[]
        for v in bm.verts:
            if v in seen: continue
            st=[v]; comp=[]; seen.add(v)
            while st:
                a=st.pop(); comp.append(a)
                for e in a.link_edges:
                    b=e.other_vert(a)
                    if b not in seen: seen.add(b); st.append(b)
            c=[M@a.co for a in comp]; x0=min(p.x for p in c); z0=min(-p.y for p in c); z1=max(-p.y for p in c)
            if x0>6.70 and max(p.x for p in c)<6.84 and z0>-.6 and z1<.6: kill+=comp
            elif x0>6.45 and max(p.x for p in c)<7 and max(p.x for p in c)-x0<.13 and z1-z0<.13 and -.45<z0 and z1<.45 and 1.2<min(p.z for p in c)<1.9: kill+=comp; print('Z knob',n)
        bmesh.ops.delete(bm,geom=kill,context='VERTS'); bm.to_mesh(o.data); bm.free(); print('Z door',n,len(kill))
def cigar():
    new('glb/cigar.glb'); O=[bpy.data.objects[n] for n in('Cigar_Cigar1_0','Label3_Cigar1_0')]; bake(O)
    P=[v.co for v in O[0].data.vertices]; c=sum(P,Vector())/len(P); import numpy as np
    A=np.array([list(p-c) for p in P]); w,V=np.linalg.eigh(A.T@A); ax=Vector(V[:,2])
    L=[v.co for v in O[1].data.vertices]; lc=sum(L,Vector())/len(L)
    if (lc-c).dot(ax)>0: ax=-ax      # +Z = burning end, band near the mouth end
    R=ax.to_track_quat('Z','Y').to_matrix().to_4x4().inverted()
    for o in O: o.data.transform(R@Matrix.Translation(-c))
    lo,hi=ext(O); k=.15/(hi.z-lo.z)
    for o in O: o.data.transform(Matrix.Scale(k,4)@Matrix.Translation(Vector((-(lo.x+hi.x)/2,-(lo.y+hi.y)/2,-lo.z))))
    print('Z cigar',ext(O)); out('cigar',O)
def lathe(prof,name,seg=48,mat=None):
    me=bpy.data.meshes.new(name); V=[];F=[];U=[]
    for r,z in prof:
        for s in range(seg+1): a=2*math.pi*s/seg; V.append((r*math.cos(a),r*math.sin(a),z))
    n=seg+1
    for i in range(len(prof)-1):
        for s in range(seg): F.append((i*n+s,i*n+s+1,(i+1)*n+s+1,(i+1)*n+s))
    me.from_pydata(V,[],F); uv=me.uv_layers.new(); z0=min(p[1] for p in prof); z1=max(p[1] for p in prof)
    for l in me.loops: vi=l.vertex_index; uv.data[l.index].uv=((vi%n)/seg*2,(V[vi][2]-z0)/(z1-z0) if z1>z0 else 0)
    for p in me.polygons: p.use_smooth=True
    o=bpy.data.objects.new(name,me); bpy.context.scene.collection.objects.link(o); m=bpy.data.materials.new(name); me.materials.append(m); return o
def beer():
    new('glb/mug2.glb'); m=[o for o in bpy.data.objects if o.type=='MESH'][0]; bake([m]); m.name='glass'
    # the round part is centred on the axis found from the rim
    top=[v.co for v in m.data.vertices if v.co.z>.30]; cx=(min(p.x for p in top)+max(p.x for p in top))/2; cy=(min(p.y for p in top)+max(p.y for p in top))/2
    lo,hi=ext([m]); k=.165/(hi.z-lo.z); m.data.transform(Matrix.Scale(k,4)@Matrix.Translation(Vector((-cx,-cy,-lo.z))))
    for p in m.data.polygons: p.use_smooth=True
    # inner wall: smallest radius per height
    P=[v.co for v in m.data.vertices]
    def inner(z): 
        q=[math.hypot(p.x,p.y) for p in P if abs(p.z-z)<.006 and math.hypot(p.x,p.y)>.012]; return min(q) if q else None
    for z in [x*.01 for x in range(17)]: print('Z in',round(z,3),inner(z))
    R=lambda z:(inner(z) or .036)*.985
    zs=[.018+.006*i for i in range(20)]; prof=[(.001,.0165),(.02,.0168)]+[(min(R(z),.0410),z) for z in zs]
    b=lathe(prof,'beer')
    # real foam from the photo scan-like model
    bpy.ops.import_scene.gltf(filepath='glb/biere.glb'); bpy.context.view_layer.update()
    fo=[o for o in bpy.data.objects if o.type=='MESH' and o.data.materials and o.data.materials[0].name.startswith('Mousse')][0]; bake([fo]); fo.name='foam'
    lo,hi=ext([fo]); c=(lo+hi)/2; rr=R(.140)*1.0; s=rr/((hi.x-lo.x)/2)
    fo.data.transform(Matrix.Translation(Vector((0,0,.134)))@Matrix.Diagonal(Vector((s,s,.050/(hi.z-lo.z),1)))@Matrix.Translation(Vector((-c.x,-c.y,-lo.z))))
    print('Z foam',ext([fo]),'glass',ext([m]),len(fo.data.polygons)); out('beer',[m,b,fo])
def rbox(name,w,d,h,r,bev,mat):
    import bmesh
    bm=bmesh.new(); bmesh.ops.create_cube(bm,size=1); bmesh.ops.scale(bm,vec=(w,d,h),verts=bm.verts)
    bmesh.ops.bevel(bm,geom=[e for e in bm.edges if abs(e.verts[0].co.z-e.verts[1].co.z)>h*.5],offset=r,segments=6,profile=.5,affect='EDGES')
    te=[e for e in bm.edges if all(v.co.z>h*.49 for v in e.verts)]
    bmesh.ops.bevel(bm,geom=te,offset=bev,segments=4,profile=.5,affect='EDGES')
    me=bpy.data.meshes.new(name); bm.to_mesh(me); o=bpy.data.objects.new(name,me); bpy.context.scene.collection.objects.link(o)
    for p in me.polygons: p.use_smooth=True
    m=bpy.data.materials.new(mat); me.materials.append(m); 
    md=o.modifiers.new('n','WEIGHTED_NORMAL'); md.keep_sharp=True; md.weight=100
    return o
def deck():
    new(); O=[]
    pl=rbox('plate',.62,.082,.012,.012,.003,'plate'); O.append(pl)
    for n,x,w in(('dbl',-.225,.150),('feed',-.032,.222),('spin',.194,.214)):
        f=rbox('ring_'+n,w,.062,.010,.013,.0035,'ring'); f.location=(x,0,.009); O.append(f)
        c=rbox('cap_'+n,w-.016,.046,.016,.009,.005,'cap'); c.location=(x,0,.014); O.append(c)
    out('deck',O)
for a in sys.argv[1:]: globals()[a]()
