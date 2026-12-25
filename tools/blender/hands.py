import bpy,sys
from mathutils import Vector
bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.gltf(filepath=sys.argv[-1])
A=[a for a in bpy.data.objects if a.type=='ARMATURE'][0]; S=bpy.context.scene; bpy.context.view_layer.update()
print('Z',[b.name for b in A.pose.bones if any(k in b.name for k in('Finger','Thumb','Wrist','Cup','Elbow','Shoulder','Pinky','Index'))])
S.render.engine='CYCLES'; S.cycles.samples=10; S.cycles.use_denoising=False; S.render.resolution_x=600; S.render.resolution_y=460
w=bpy.data.worlds.new('w'); S.world=w; w.use_nodes=True; w.node_tree.nodes['Background'].inputs[0].default_value=(1.2,1.2,1.2,1)
l=bpy.data.lights.new('l','AREA'); l.energy=60; l.size=.6; o=bpy.data.objects.new('l',l); S.collection.objects.link(o); o.location=(-.6,-1.2,2); 
g=lambda n:(A.matrix_world@A.pose.bones[n].matrix).translation
r,q=g('Wrist_R_081'),g('Wrist_L_0109'); c=(r+q)/2; print('Z wrists',r,q); o.rotation_euler=(c-o.location).to_track_quat('-Z','Y').to_euler()
cam=bpy.data.objects.new('c',bpy.data.cameras.new('c')); cam.data.clip_start=.01; cam.data.lens=40; S.collection.objects.link(cam); S.camera=cam
for n,p in(('a',(0,-.8,.35)),('b',(0,-.45,.75)),('c',(-.75,-.35,.4)),('d',(.75,-.35,.4))):
    cam.location=c+Vector(p); cam.rotation_euler=(c+Vector((0,-.05,0))-cam.location).to_track_quat('-Z','Y').to_euler(); S.render.filepath=f'/tmp/s/h_{n}.png'; bpy.ops.render.render(write_still=True)
