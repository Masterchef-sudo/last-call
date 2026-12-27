extends Node
## Renders assets/tex/goods.png from the game's own models. Run it as a scene script with xvfb.
func _ready():
	var m = load("res://main.tscn").instantiate(); m.base = Transform3D.IDENTITY # never in the tree: only its prop() is used
	var vp := SubViewport.new(); vp.size = Vector2i(384, 384); vp.transparent_bg = true; vp.own_world_3d = true; vp.msaa_3d = Viewport.MSAA_4X
	add_child(vp)
	var cam := Camera3D.new(); cam.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; vp.add_child(cam); cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color(0, 0, 0, 0); e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color(1.0, 0.92, 0.82); e.ambient_light_energy = 0.7; cam.environment = e
	for d in [[Vector3(-0.6, -0.8, -0.9), 1.6], [Vector3(0.9, -0.3, -0.4), 0.7]]:
		var l := DirectionalLight3D.new(); vp.add_child(l); l.look_at_from_position(Vector3.ZERO, d[0]); l.light_energy = d[1]; l.light_color = Color(1.0, 0.9, 0.75)
	var out := Image.create(192 * 6, 192, false, Image.FORMAT_RGBA8)
	var i := 0
	for k in ["beer", "vodka", "smokes", "cigar", "lime", "shine"]:
		if k != "beer":
			var n: Node3D = Node3D.new()
			vp.add_child(n)
			match k:
				"vodka": m.prop("vodka", Vector3.ZERO, 1.0, 180, n)
				"smokes": m.prop("cigarette_pack", Vector3.ZERO, 1.0, 25, n)
				"cigar": m.prop("cigar", Vector3.ZERO, 1.0, 0, n).rotation = Vector3(0.2, 0.5, 0.9)
				"lime": m.prop("food_lime_01", Vector3.ZERO, 1.0, 30, n)
				"shine": m.prop("bottles:B13", Vector3.ZERO, 1.0, 20, n)
			await get_tree().process_frame
			var b := AABB(); var first := true
			for q in n.find_children("*", "MeshInstance3D", true, false):
				var t: AABB = q.global_transform * q.get_aabb()
				b = t if first else b.merge(t); first = false
			cam.size = b.size.length() * { "vodka": 0.92, "smokes": 0.95, "cigar": 0.90, "lime": 0.72, "shine": 0.90 }[k]
			cam.look_at_from_position(b.get_center() + Vector3(0, 0.35, 1.0).normalized() * 3.0, b.get_center())
			vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
			for f in 12: await RenderingServer.frame_post_draw
			var im := vp.get_texture().get_image(); im.convert(Image.FORMAT_RGBA8); im.resize(192, 192, Image.INTERPOLATE_LANCZOS)
			out.blit_rect(im, Rect2i(0, 0, 192, 192), Vector2i(i * 192, 0))
			n.free()
		else:
			var im: Image = load("res://assets/tex/menu.png").get_image(); im.decompress(); im.clear_mipmaps(); im.convert(Image.FORMAT_RGBA8)
			out.blit_rect(im, Rect2i(0, 384, 192, 192), Vector2i.ZERO)
		i += 1
	out.save_png("res://assets/tex/goods.png")
	get_tree().quit()
