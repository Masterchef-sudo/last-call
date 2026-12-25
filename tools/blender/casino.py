import bpy,sys,math
exec(open('street.py').read().split('# houses')[0])
def center(M,k,kz=None,rot=0,base=True):
    lo,hi=ext(M); T=Matrix.Rotation(math.radians(rot),4,'Z')@Matrix.Diagonal(Vector((k,k,kz or k,1)))@Matrix.Translation(Vector((-(lo.x+hi.x)/2,-(lo.y+hi.y)/2,-lo.z if base else -(lo.z+hi.z)/2)))
    for o in M: o.data.transform(T)
def simple(f,name,k,px=1024,poly=12000,rot=0,drop=()):
    reset(); M=imp(f)
    for o in list(M):
        if any(d in o.name for d in drop): M.remove(o); bpy.data.objects.remove(o)
    center(M,k,rot=rot); tot=sum(len(o.data.polygons) for o in M)
    for o in M: dec(o,max(200,int(len(o.data.polygons)*min(1,poly/tot))))
    if len({m.name for o in M for m in o.data.materials})<=14: join(M,name)
    shrink(px); out(name); print('Z',name,[round(x,2) for v in ext([o for o in bpy.data.objects if o.type=='MESH']) for x in v])
def pool():
    reset(); M=imp('pt4'); K,KZ=.40,.325
    T=Matrix.Diagonal(Vector((K,K,KZ,1))); balls=[];lamp=[];cue=[];table=[]
    for o in M:
        n=o.name
        if n.startswith('Ground'): bpy.data.objects.remove(o)
        elif n.startswith('pool_ball'): balls.append(o)
        elif 'light' in n or 'lamp' in n or n.startswith(('pCylinder45','pCylinder46','polySurface69')): lamp.append(o)
        elif 'stick' in n or n.startswith(('polySurface62','polySurface65')): cue.append(o)
        else: table.append(o)
    # one cue: the one that stands upright
    keep=[]
    for o in cue:
        P=[v.co for v in o.data.vertices]; 
        print('Z cue?',o.name,ext([o]))
        if min(p.x for p in P)>.85 and max(p.x for p in P)<1.0 and max(p.y for p in P)<-3.4: keep.append(o)
        else: bpy.data.objects.remove(o)
    for o in table: o.data.transform(T)
    t=join(table,'table'); print('Z table',ext([t]))
    for o in balls:
        lo,hi=ext([o]); c=(lo+hi)/2; r=(hi.z-lo.z)/2; o.data.transform(Matrix.Scale(.0305/r,4)@Matrix.Translation(-c)); num=o.name.split('_')[2]; o.name='b'+num; o.data.name='b'+num; dec(o,900)
    lo,hi=ext(lamp); 
    for o in lamp: o.data.transform(Matrix.Diagonal(Vector((K,K,.36,1)))@Matrix.Translation(Vector((-(lo.x+hi.x)/2,-(lo.y+hi.y)/2,-lo.z))))
    l=join(lamp,'lamp'); print('Z lamp',ext([l]))
    # cue along +Z from the tip
    lo,hi=ext(keep); P=[v.co for o in keep for v in o.data.vertices]; top=max(P,key=lambda p:p.z); bot=min(P,key=lambda p:p.z); d=(bot-top); q=d.rotation_difference(Vector((0,0,1))).to_matrix().to_4x4()
    for o in keep: o.data.transform(Matrix.Scale(1.45/d.length,4)@q@Matrix.Translation(-top))
    c=join(keep,'cue'); print('Z cue',ext([c])); shrink(512); out('pool')
def rope():
    reset(); M=imp('rope'); print('Z',[ (o.name,ext([o])) for o in M]); lo,hi=ext(M); k=1.0/(hi.z-lo.z)
    for o in M: o.data.transform(Matrix.Scale(k,4)@Matrix.Translation(Vector((-lo.x-.3,-(lo.y+hi.y)/2,-lo.z))))
    M[0].name='stand'; M[1].name='rope'; out('rope'); print('Z rope',ext([M[0]]),ext([M[1]]))
def props():
    reset(); M=imp('props')
    for o,n in zip(M,'can basket1 basket2 lampold dumpster bin light2 stop sign traffic'.split()):
        lo,hi=ext([o]); o.data.transform(Matrix.Translation(Vector((-(lo.x+hi.x)/2,-(lo.y+hi.y)/2,-lo.z)))); o.name=n; o.data.name=n; print('Z',n,ext([o]))
    shrink(1024); out('streetprops')
for a in sys.argv[1:]:
    if a in globals() and callable(globals()[a]): globals()[a]()
    elif a=='hat': simple('fedora','fedora',1.0)
    elif a=='rest':
        simple('pokert','poker',.0105,poly=7000); simple('pokert2','blackjack',.0145); simple('vslot','vslot',.00105); simple('chips','chips',.030,poly=9000); simple('arcade1','arcade1',.0100,poly=14000); simple('arcade3','arcade3',1.0); simple('fortune','fortune',.00148,poly=14000)
        simple('cstool','cstool',.0093,poly=3000); simple('gramo','gramophone',.55,poly=8000); simple('suits','suits',1.0,poly=5000); simple('fedora','fedora',1.0); simple('hydrant','hydrant',1.0,px=512)
        simple('brickb','brickhouse',2.0); simple('cityapt','cityhouse',215,poly=14000); simple('midwest','midwest',.012); simple('factory','factory',1.0,drop=('FACTORY11',))
