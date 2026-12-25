import bpy,sys
from mathutils import Vector
bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.gltf(filepath='/home/claude/game/assets/models/pub.glb')
S=bpy.context.scene; S.render.engine='CYCLES'; S.cycles.samples=6; S.cycles.use_denoising=False; S.render.resolution_x=640; S.render.resolution_y=400
w=bpy.data.worlds.new('w'); S.world=w; w.use_nodes=True; w.node_tree.nodes['Background'].inputs[0].default_value=(.3,.3,.3,1)
for p,e in(((0,-1,3),60),((4,-1.5,2.7),50),((0,1.6,2.2),14),((1,4,2.6),50),((4.5,4,2.6),50)):
    l=bpy.data.lights.new('l','POINT'); l.energy=e; o=bpy.data.objects.new('l',l); o.location=p; S.collection.objects.link(o)
cam=bpy.data.objects.new('c',bpy.data.cameras.new('c')); cam.data.lens=22; cam.data.clip_start=.02; S.collection.objects.link(cam); S.camera=cam
for n,p,t in(('a',(.3,-1.4,1.6),(.6,6,1.2)),('b',(5.8,2.0,2.0),(-.5,5.6,1.1)),('c',(3.55,-.4,2.25),(4.9,-1.7,1.8)),('d',(-1.3,6.0,1.7),(4,1.8,1.3))):
    cam.location=p; cam.rotation_euler=(Vector(t)-Vector(p)).to_track_quat('-Z','Y').to_euler(); S.render.filepath=f'/tmp/s/v_{n}.png'; bpy.ops.render.render(write_still=True)
