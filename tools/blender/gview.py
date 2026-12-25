import bpy,sys
from mathutils import Vector
for f in sys.argv[1:]:
    bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.gltf(filepath=f'/home/claude/game/assets/models/{f}.glb'); S=bpy.context.scene; S.render.engine='CYCLES'; S.cycles.samples=10; S.cycles.use_denoising=False; S.render.resolution_x=400; S.render.resolution_y=480
    w=bpy.data.worlds.new('w'); S.world=w; w.use_nodes=True; w.node_tree.nodes['Background'].inputs[0].default_value=(.7,.65,.6,1)
    l=bpy.data.lights.new('l','AREA'); l.energy=60; o=bpy.data.objects.new('l',l); o.location=(-1,-2,2.6); o.rotation_euler=(Vector((0,0,1.2))-o.location).to_track_quat('-Z','Y').to_euler(); S.collection.objects.link(o)
    cam=bpy.data.objects.new('c',bpy.data.cameras.new('c')); S.collection.objects.link(cam); S.camera=cam
    for n,p in(('a',(0,-2.2,1.5)),('b',(-1.5,-1.5,1.7))): cam.location=p; cam.rotation_euler=(Vector((0,0,1.15))-Vector(p)).to_track_quat('-Z','Y').to_euler(); S.render.filepath=f'r/{f}_{n}.png'; bpy.ops.render.render(write_still=True)
