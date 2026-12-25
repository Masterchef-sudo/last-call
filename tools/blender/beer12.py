import bpy,math,random,sys
from mathutils import Vector,Matrix
random.seed(4); bpy.ops.wm.read_factory_settings(use_empty=True); S=bpy.context.scene; C=S.collection
def mat(n):
    m=bpy.data.materials.new(n); m.use_nodes=True; return m,m.node_tree.nodes,m.node_tree.links
def lathe(P,name,m,seg=128):
    V=[];F=[]
    for r,z in P:
        for s in range(seg): a=2*math.pi*s/seg; V.append((r*math.cos(a),r*math.sin(a),z))
    for i in range(len(P)-1):
        for s in range(seg): t=(s+1)%seg; F.append((i*seg+s,i*seg+t,(i+1)*seg+t,(i+1)*seg+s))
    me=bpy.data.meshes.new(name); me.from_pydata(V,[],F); 
    for p in me.polygons: p.use_smooth=True
    o=bpy.data.objects.new(name,me); C.objects.link(o); me.materials.append(m); return o
H=.150
def R(z): # classic pint with the bulge under the rim
    t=z/H; r=.0310+.0098*t; r+=.0036*math.exp(-((z-.116)/.0085)**2); return r
g,n,l=mat('glass'); b=n['Principled BSDF']; b.inputs['Transmission Weight'].default_value=1; b.inputs['Roughness'].default_value=0; b.inputs['IOR'].default_value=1.5; b.inputs['Base Color'].default_value=(.97,.985,.98,1)
zs=[i*H/70 for i in range(71)]; out=[(0.0001,0),(.027,0.0),(.0302,.0012)]+[(R(z),z) for z in zs if z>.003]; inn=[(R(z)-.0024,z) for z in reversed(zs) if z>.011]+[(.022,.0102),(.0001,.0095)]
rim=[(R(H)-.0004,H+.0009),(R(H)-.0012,H+.0012),(R(H)-.0020,H+.0009)]; lathe(out+rim+inn,'glass',g)
TOP=.1235
be,n,l=mat('beer'); b=n['Principled BSDF']; b.inputs['Transmission Weight'].default_value=1; b.inputs['Roughness'].default_value=0; b.inputs['IOR'].default_value=1.34; va=n.new('ShaderNodeVolumeAbsorption'); va.inputs['Color'].default_value=(1.0,.47,.030,1); va.inputs['Density'].default_value=23; l.new(va.outputs[0],n['Material Output'].inputs['Volume'])
ov=.0003; lathe([(.0001,.0093),(.022,.0100)]+[(R(z)-.0024+ov,z) for z in zs if .0112<z<TOP]+[(R(TOP)-.0024+ov,TOP),(.0001,TOP)],'beer',be)
# foam
fo,n,l=mat('foam'); b=n['Principled BSDF']; b.inputs['Base Color'].default_value=(.93,.84,.66,1); b.inputs['Roughness'].default_value=.75; b.inputs['Subsurface Weight'].default_value=.55; b.inputs['Subsurface Radius'].default_value=(.006,.004,.002); b.inputs['Subsurface Scale'].default_value=1.0
tc=n.new('ShaderNodeTexCoord'); v1=n.new('ShaderNodeTexVoronoi'); v1.inputs['Scale'].default_value=620; v2=n.new('ShaderNodeTexVoronoi'); v2.inputs['Scale'].default_value=230; mx=n.new('ShaderNodeMath'); mx.operation='ADD'; bu=n.new('ShaderNodeBump'); bu.inputs['Strength'].default_value=.55; bu.inputs['Distance'].default_value=.0009
l.new(tc.outputs['Object'],v1.inputs['Vector']); l.new(tc.outputs['Object'],v2.inputs['Vector']); l.new(v1.outputs[0],mx.inputs[0]); l.new(v2.outputs[0],mx.inputs[1]); l.new(mx.outputs[0],bu.inputs['Height']); l.new(bu.outputs[0],b.inputs['Normal'])
P=[(.0001,TOP-.0002)]+[(R(TOP)-.0024+ov,TOP-.0002)]+[(R(z)-.0024+ov,z) for z in zs if TOP<z<H]+[(R(H)-.0006,H+.0022),(R(H)+.0004,H+.0048),(R(H)-.0004,H+.0078),(R(H)-.0040,H+.0108)]+[((R(H)-.0040)*(1-k/9),H+.0108+.0042*math.sin(k/9*math.pi/2)) for k in range(1,9)]+[(.0001,H+.0152)]
f=lathe(P,'foam',fo,160)
from mathutils import noise
for v in f.data.vertices:
    if v.co.z>H+.001: q=v.co*70; d=noise.noise(q)*.0022+noise.noise(q*3)*.0009; v.co+=Vector((v.co.x*8,v.co.y*8,.8)).normalized()*d
    elif abs(v.co.z-TOP)<.0004: v.co.z+=noise.noise(v.co*110)*.0011
# bubbles in the beer, under the foam more of them
ai,n,l=mat('air'); b=n['Principled BSDF']; b.inputs['Transmission Weight'].default_value=1; b.inputs['Roughness'].default_value=0; b.inputs['IOR'].default_value=.75
bpy.ops.mesh.primitive_uv_sphere_add(segments=12,ring_count=8,radius=1); sp=bpy.context.object; sp.data.materials.append(ai)
for p in sp.data.polygons: p.use_smooth=True
def ball(c,r,src=sp,m=None):
    o=bpy.data.objects.new('b',src.data); C.objects.link(o); o.location=c; o.scale=(r,r,r); return o
for st in range(17):
    a=random.random()*6.28; rr=random.uniform(.3,.93); z=.012+random.random()*.02
    while z<TOP-.002: ball(((R(z)-.0032)*rr*math.cos(a)+random.gauss(0,.0003),(R(z)-.0032)*rr*math.sin(a)+random.gauss(0,.0003),z),random.uniform(.00022,.0005)); z+=random.uniform(.0025,.010)
for i in range(260): a=random.random()*6.28; z=TOP-abs(random.gauss(0,.006))-.0004; r=(R(z)-.0030)*math.sqrt(random.uniform(.5,1)); ball((r*math.cos(a),r*math.sin(a),z),random.uniform(.0002,.0007))
# cold glass: drops outside
wa,n,l=mat('water'); b=n['Principled BSDF']; b.inputs['Transmission Weight'].default_value=1; b.inputs['Roughness'].default_value=0; b.inputs['IOR'].default_value=1.33
bpy.ops.mesh.primitive_uv_sphere_add(segments=14,ring_count=8,radius=1); wp=bpy.context.object; wp.data.materials.append(wa); wp.location=(9,9,9); sp.location=(9,9,9)
for p in wp.data.polygons: p.use_smooth=True
for i in range(430):
    a=random.random()*6.28; z=random.uniform(.008,.128); s=random.choice([.00025,.0003,.0004,.0005,.0007,.0010]); o=ball((R(z)*math.cos(a),R(z)*math.sin(a),z),s,wp); o.scale=(s*.55,s,s*random.uniform(1,1.5)); o.rotation_euler=(0,0,a)
# the bar around it: only seen through the glass
def plane(sz,loc,rot,col,em=0,rough=.4,cam=False):
    bpy.ops.mesh.primitive_plane_add(size=1,location=loc,rotation=rot); o=bpy.context.object; o.scale=(sz[0],sz[1],1); m,n,l=mat('p'); b=n['Principled BSDF']; b.inputs['Base Color'].default_value=(*col,1); b.inputs['Roughness'].default_value=rough
    if em: b.inputs['Emission Color'].default_value=(*col,1); b.inputs['Emission Strength'].default_value=em
    o.data.materials.append(m); o.visible_camera=cam; return o
E_=0
plane((3,3),(0,0,-.0005),(0,0,0),(.30,.19,.07),0,.45)
piv=bpy.data.objects.new('piv',None); C.objects.link(piv)
back=plane((3,1.6),(0,1.0,.55),(math.pi/2,0,0),(.20,.09,.035),1.1)
for x,z,w,h,c,e in((-.50,.62,.16,.30,(1,.66,.32),14),(.42,.50,.10,.42,(1,.60,.28),10),(.05,.80,.5,.05,(1,.75,.45),12),(-.15,.30,.05,.12,(.8,.10,.05),3),(.25,.22,.06,.16,(.7,.4,.1),2)): plane((w,h),(x,.96,z),(math.pi/2,0,0),c,e)
def area(p,e,s,c):
    li=bpy.data.lights.new('l','AREA'); li.energy=e; li.size=s; li.color=c; o=bpy.data.objects.new('l',li); o.location=p; o.rotation_euler=(Vector((0,0,.08))-Vector(p)).to_track_quat('-Z','Y').to_euler(); C.objects.link(o); o.visible_camera=False
area((-.45,-.55,.75),7,.16,(1,.80,.56)); area((.55,.35,.5),6,.12,(1,.70,.40)); area((0,.15,.95),6,.25,(1,.82,.6)); area((.5,-.6,.25),1.2,.4,(1,.6,.35))
w=bpy.data.worlds.new('w'); S.world=w; w.use_nodes=True; w.node_tree.nodes['Background'].inputs[0].default_value=(.045,.026,.015,1)
S.render.engine='CYCLES'; S.cycles.samples=int(sys.argv[2]); S.cycles.use_denoising=False; S.cycles.max_bounces=18; S.cycles.transmission_bounces=16; S.cycles.transparent_max_bounces=16; S.cycles.sample_clamp_indirect=4; S.cycles.caustics_refractive=True; S.render.film_transparent=True; S.view_settings.view_transform='Standard'
cam=bpy.data.objects.new('c',bpy.data.cameras.new('c')); cam.data.clip_start=.01; C.objects.link(cam); S.camera=cam; S.render.resolution_x=int(sys.argv[3]); S.render.resolution_y=int(int(sys.argv[3])*1.875); cam.data.type='ORTHO'; cam.data.ortho_scale=.200; 
for k in sys.argv[4:]:
    k=int(k); p=math.radians(k); c=Vector((0,0,.0805)); d=Vector((0,-math.cos(p),math.sin(p))); cam.location=c+d*1.0; cam.rotation_euler=(-d).to_track_quat('-Z','Y').to_euler(); S.render.filepath=f'{sys.argv[1]}/beer_{k:02d}.png'; bpy.ops.render.render(write_still=True)
