class_name Street
extends Node3D
## The street: real houses, lamps, parked cars, rain, and now and then somebody drives by.
## A cobbled road runs past the front window (x -11 to -4.6), another one starts at the corner (z 8.9 to 16).
var bar
var hotel: OmniLight3D
var passer: Node3D
var passer_l: SpotLight3D
var passer_t := 9.0
var passer_dir := 1.0

func setup(main) -> void:
	bar = main
	var noise := NoiseTexture2D.new()
	noise.width = 256
	noise.height = 256
	noise.seamless = true
	noise.generate_mipmaps = true
	noise.noise = FastNoiseLite.new()
	noise.noise.frequency = 0.016
	var road := wet_stone("patterned_cobblestone", 0.4, Color(0.60, 0.63, 0.72), 0.38, noise)
	for r in [[-11.0, -4.6, -52.0, 52.0], [-4.6, 45.0, 8.9, 16.0]]:
		ground(r, -0.30, road)
	var pave := wet_stone("rectangular_paving", 0.5, Color(0.72, 0.80, 0.95), 0.28, noise)
	for r in [[-4.6, -2.0, -52.0, 8.9], [-2.0, 45.0, 6.3, 8.9], [-14.5, -11.0, -52.0, 52.0], [-4.6, -2.0, 16.0, 52.0], [-2.0, 45.0, 16.0, 18.7]]:
		ground(r, -0.12, pave)
	# kerb stones, one metre each
	var kerbs: Array[Vector3] = []
	for k in 104:
		var z := -51.5 + k
		kerbs.append(Vector3(-11.0, 0, z))
		if z < 8.9 or z > 16.1:
			kerbs.append(Vector3(-4.6, 0, z))
	for k in 49:
		kerbs.append(Vector3(-4.02 + k, 1, 8.9))
		kerbs.append(Vector3(-4.02 + k, 1, 16.0))
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	var stone := BoxMesh.new()
	stone.size = Vector3(0.15, 0.24, 0.988)
	mm.mesh = stone
	mm.instance_count = kerbs.size()
	for i in kerbs.size():
		var turn := Basis(Vector3.UP, kerbs[i].y * PI / 2) * Basis(Vector3.BACK, sin(i * 7.7) * 0.02)
		mm.set_instance_transform(i, Transform3D(turn, Vector3(kerbs[i].x, -0.225 + sin(i * 3.1) * 0.005, kerbs[i].z)))
	var kerb := MultiMeshInstance3D.new()
	kerb.multimesh = mm
	kerb.material_override = bar.mat(Color(0.62, 0.66, 0.74), 0.6, 0, "plastered_wall_03", 0.9, true)
	kerb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(kerb)
	# two scanned fronts, side by side with whole houses from other places
	var side = bar.mat(Color(0.20, 0.19, 0.19), 0.9, 0, "plastered_wall_03", 0.25, true)
	for h in [["brno1", Vector3(-13.4, -0.1, 0.6), 90], ["brno2", Vector3(-13.4, -0.1, 15.13), 90], ["brno2", Vector3(-13.4, -0.1, -16.7), 90], ["brno1", Vector3(-13.4, -0.1, 46.2), 90], ["brno2", Vector3(28.1, -0.1, 18.6), 180]]:
		var n = bar.prop("houses:" + h[0], h[1], 1.0, h[2])
		for m in n.find_children("*", "MeshInstance3D", true, false) + ([n] if n is MeshInstance3D else []):
			m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			for i in m.mesh.get_surface_count():
				var o: BaseMaterial3D = m.mesh.surface_get_material(i)
				if o:
					o = o.duplicate()
					o.albedo_color = Color(0.50, 0.52, 0.60) if o.transparency == 0 else Color(0.02, 0.025, 0.035, 1)
					o.transparency = BaseMaterial3D.TRANSPARENCY_DISABLED
					o.metallic = 0.0
					o.roughness = 0.8
					m.set_surface_override_material(i, o)
		var big: bool = h[0] == "brno1"
		var q := MeshInstance3D.new()
		var qm := QuadMesh.new()
		qm.size = Vector2(16.309, 16.397) if big else Vector2(15.443, 10.577)
		q.mesh = qm
		var lm := StandardMaterial3D.new()
		lm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		lm.albedo_texture = load("res://assets/tex/lit_%s.png" % h[0])
		lm.albedo_color = Color(0.85, 0.80, 0.75)
		lm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		lm.alpha_scissor_threshold = 0.45
		q.material_override = lm
		q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var place := Transform3D(Basis(Vector3.UP, deg_to_rad(h[2])), h[1])
		q.transform = place * Transform3D(Basis.IDENTITY, Vector3(-0.555, 8.023, 0.26) if big else Vector3(-1.938, 5.368, -0.02))
		add_child(q)
		# the rest of the house behind the front
		var body = bar.box(Vector3.ZERO, Vector3(16.0, 14.9, 8.0) if big else Vector3(15.2, 9.5, 8.0), side)
		body.transform = place * Transform3D(Basis.IDENTITY, Vector3(-0.555, 7.45, -4.75) if big else Vector3(-1.938, 4.75, -5.0))
		body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	house("cityhouse", Vector3(-17.9, -0.22, -31.6), 90, 7)
	house("midwest", Vector3(-30.8, -0.12, -41.6), 90, 3)
	house("midwest", Vector3(-30.8, -0.12, 31.7), 90, 5)
	house("brickhouse", Vector3(3.84, -0.12, 24.5), 0, 0)
	house("cityhouse", Vector3(13.3, -0.22, 23.0), 180, 2)
	house("cityhouse", Vector3(2.5, -0.22, 39.5), -90, 4)
	house("cityhouse", Vector3(42.4, -0.22, 15.3), -90, 9)
	# both ends of the road
	house("brickhouse", Vector3(-7.8, -0.32, -57.8), 0, 0)
	house("factory", Vector3(-4.1, -0.32, 63.1), 0, 0)
	for l in [[Vector3(-4.35, -0.12, 3.7), 180.0], [Vector3(-4.35, -0.12, -5.0), 180.0], [Vector3(3.3, -0.12, 8.6), -90.0], [Vector3(12.5, -0.12, 8.6), -90.0], [Vector3(-4.35, -0.12, -18.0), 180.0], [Vector3(-4.35, -0.12, 22.0), 180.0]]:
		var p = bar.prop("streetlamp", l[0], 1.0, l[1])
		var tip: Vector3 = p.transform * Vector3(1.46, 4.55, 0)
		for m in p.find_children("*", "MeshInstance3D", true, false):
			m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			if m.name != "body":
				m.set_surface_override_material(0, bar.glow(Color(1.0, 0.72, 0.40), 5.0))
		var o = bar.omni(tip, Color(1.0, 0.70, 0.42), 6.5, 14.0)
		o.omni_attenuation = 1.3
		o.light_specular = 0.5
		if absf(l[0].z) > 15.0:
			continue
		o.light_specular = 0.2
		var s := SpotLight3D.new()
		s.position = tip
		s.rotation.x = -PI / 2
		s.light_color = Color(1.0, 0.68, 0.38)
		s.light_energy = 6.0
		s.spot_range = 9.0
		s.spot_angle = 66.0
		add_child(s)
	# light from the pizza shop
	bar.omni(Vector3(13.4, 2.6, 17.4), Color(1.0, 0.62, 0.34), 2.0, 5.5).light_specular = 0.6
	# what people leave on a street. y is the pavement
	for d in [
		["streetprops:dumpster", -12.85, -4.3, 90, 1.0], ["trashbag", -12.75, -2.95, 40, 1.15], ["trashbag", -12.95, -2.45, 200, 0.95], ["trashbag", -12.35, -2.75, 110, 0.85],
		["streetprops:bin", -12.95, 9.0, 20, 1.0], ["streetprops:bin", -12.9, 9.75, 130, 1.0], ["trashbag", -12.6, 10.35, 300, 1.0],
		["hydrant", -11.45, 6.3, 90, 0.15], ["hydrant", 9.6, 16.5, 180, 0.15],
		["streetprops:can", -4.25, 5.6, 0, 1.0], ["streetprops:can", -11.45, -1.2, 0, 1.0], ["streetprops:can", 7.4, 8.45, 0, 1.0],
		["streetprops:dumpster", 8.6, 17.95, 180, 1.0], ["trashbag", 7.2, 17.95, 20, 1.1], ["trashbag", 6.75, 17.7, 150, 0.9], ["streetprops:bin", 20.9, 17.9, 0, 1.0],
		["streetprops:light2", -11.4, 8.2, 0, 1.0], ["streetprops:light2", -4.2, 16.5, 90, 1.0]]:
		shade(bar.prop(d[0], Vector3(d[1], -0.12, d[2]), d[4], d[3]), Color(0.42, 0.43, 0.48), 0.5)
	# traffic lights where the roads meet
	stop_mat = null
	for d in [["streetprops:traffic", -11.35, 16.6, 180], ["streetprops:stop", -4.3, 17.3, 180]]:
		var n = bar.prop(d[0], Vector3(d[1], -0.12, d[2]), 1.0, d[3])
		shade(n, Color(0.42, 0.43, 0.48), 0.5)
		for m in n.find_children("*", "MeshInstance3D", true, false):
			if stop_mat == null:
				stop_mat = m.get_surface_override_material(0).duplicate()
				stop_mat.emission_enabled = true
				stop_mat.emission = Color.BLACK
				stop_mat.emission_operator = BaseMaterial3D.EMISSION_OP_ADD
				stop_mat.emission_energy_multiplier = 3.0
			m.set_surface_override_material(0, stop_mat)
	# the hotel sign on the other side
	var sg = bar.text3("H\nO\nT\nE\nL", Vector3(-11.95, 6.6, 3.2), 84, 200, Color(1.0, 0.13, 0.10), 0.0046, bar.hud.title_font)
	sg.shaded = false
	sg.outline_size = 0
	sg.render_priority = -1
	sg.line_spacing = -40
	sg.modulate = Color(2.2, 0.22, 0.16)
	hotel = bar.omni(Vector3(-11.4, 6.6, 3.2), Color(1.0, 0.12, 0.08), 6.0, 7.0)
	bar.box(Vector3(-12.08, 6.6, 3.2), Vector3(0.12, 5.4, 1.25), bar.mat(Color(0.03, 0.03, 0.035), 0.5)).rotation.y = deg_to_rad(-6)
	# parked for the night
	for c in [[-5.55, 0.55, 0, Color(0.35, 0.36, 0.42)], [-5.62, -6.4, 1, Color(0.42, 0.22, 0.20)], [-5.55, -12.9, 180, Color(0.22, 0.30, 0.38)], [-5.6, 25.4, 0, Color(0.30, 0.34, 0.30)],
		[7.0, 9.92, 90, Color(0.24, 0.32, 0.30)], [17.4, 9.9, 91, Color(0.40, 0.36, 0.30)], [2.4, 15.02, -90, Color(0.40, 0.21, 0.19)], [19.2, 15.0, -89, Color(0.30, 0.32, 0.40)]]:
		wet(bar.prop("car", Vector3(c[0], -0.30, c[1]), 1.0, c[2]), c[3])
	# somebody drives by
	passer = bar.prop("car", Vector3(-8.9, -0.30, -60), 1.0, 0)
	wet(passer)
	for s in [-0.62, 0.62]:
		var hl = bar.cyl(Vector3(s, 0.78, 2.84), 0.10, 0.03, bar.glow(Color(1.0, 0.95, 0.8), 7.0), passer)
		hl.rotation.x = PI / 2
		var tl = bar.cyl(Vector3(s, 0.80, -2.82), 0.06, 0.03, bar.glow(Color(1.0, 0.05, 0.03), 4.0), passer)
		tl.rotation.x = PI / 2
	passer_l = SpotLight3D.new()
	add_child(passer_l)
	passer_l.light_color = Color(0.95, 0.95, 1.0)
	passer_l.light_energy = 0.0
	passer_l.spot_range = 14.0
	passer_l.spot_angle = 38.0
	passer_l.shadow_enabled = true
	# what the wet stones mirror
	for r in [[Vector3(-7.8, 8.0, 0.0), Vector3(11.2, 16.9, 50.0)], [Vector3(14.0, 8.0, 12.4), Vector3(36.0, 16.9, 12.2)]]:
		var rp := ReflectionProbe.new()
		rp.position = r[0]
		rp.size = r[1]
		rp.origin_offset = Vector3(0, -5.6, 0)
		rp.box_projection = true
		rp.interior = true
		rp.ambient_mode = ReflectionProbe.AMBIENT_DISABLED
		rp.update_mode = ReflectionProbe.UPDATE_ONCE
		rp.max_distance = 60.0
		add_child(rp)
	# rain
	for r in [[Vector3(-6.6, 7.0, 1.5), Vector3(4.2, 0.2, 9.0)], [Vector3(3.5, 7.0, 10.5), Vector3(9.0, 0.2, 3.6)]]:
		var c := CPUParticles3D.new()
		c.amount = 420
		c.lifetime = 0.85
		c.preprocess = 1.0
		c.position = r[0]
		c.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
		c.emission_box_extents = r[1]
		c.direction = Vector3(0.05, -1, 0)
		c.spread = 1.0
		c.initial_velocity_min = 8.0
		c.initial_velocity_max = 9.5
		c.gravity = Vector3.ZERO
		var rm := QuadMesh.new()
		rm.size = Vector2(0.008, 0.42)
		var rmat := StandardMaterial3D.new()
		rmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		rmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		rmat.albedo_color = Color(0.75, 0.80, 0.90, 0.16)
		rmat.render_priority = -1
		rmat.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
		rm.material = rmat
		c.mesh = rm
		c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(c)

## Wet cobbles or paving, see wet_ground.gdshader. per_m = how many times the picture fits in a metre.
func wet_stone(tex: String, per_m: float, tint: Color, water: float, noise: Texture2D) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://scripts/wet_ground.gdshader")
	for k in [["dif", "Diffuse"], ["nrm", "nor_gl"], ["rgh", "Rough"]]:
		m.set_shader_parameter(k[0], load("res://assets/tex/%s_%s.jpg" % [tex, k[1]]))
	m.set_shader_parameter("noise", noise)
	m.set_shader_parameter("per_m", per_m)
	m.set_shader_parameter("tint", tint)
	m.set_shader_parameter("water", water)
	return m

## r = x0, x1, z0, z1
func ground(r: Array, y: float, m: Material) -> void:
	var n := MeshInstance3D.new()
	var p := PlaneMesh.new()
	p.size = Vector2(r[1] - r[0], r[3] - r[2])
	n.mesh = p
	n.material_override = m
	n.position = Vector3((r[0] + r[1]) / 2, y, (r[2] + r[3]) / 2)
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(n)

## Night colours for a thing that was made for daylight.
func shade(n: Node3D, col: Color, rough: float) -> void:
	for m in n.find_children("*", "MeshInstance3D", true, false):
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for i in m.mesh.get_surface_count():
			var o: BaseMaterial3D = m.mesh.surface_get_material(i).duplicate()
			o.albedo_color = col
			o.roughness = rough
			o.roughness_texture = null
			o.metallic = 0.0
			o.metallic_texture = null
			o.metallic_specular = 0.35
			o.emission_enabled = false
			o.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
			m.set_surface_override_material(i, o)

## A whole house. Some of its own windows are lit: the same panes again with a light behind them.
func house(id: String, at: Vector3, yaw: float, dice: int) -> void:
	var n = bar.prop(id, at, 1.0, yaw)
	shade(n, {"brickhouse": Color(0.62, 0.60, 0.68), "cityhouse": Color(0.62, 0.62, 0.70), "midwest": Color(0.62, 0.60, 0.66), "factory": Color(0.50, 0.50, 0.58)}[id], 0.8)
	for m in n.find_children("*", "MeshInstance3D", true, false):
		if id == "brickhouse":
			var o: BaseMaterial3D = m.get_surface_override_material(2)
			o.emission_enabled = true
			o.emission = Color.BLACK
			o.emission_texture = load("res://assets/tex/lit_brick.png")
			o.emission_energy_multiplier = 1.0
		elif id == "cityhouse":
			# its own lawn and yard are not needed here
			for i in [2, 5]:
				var o: BaseMaterial3D = m.get_surface_override_material(i)
				o.albedo_color.a = 0.0
				o.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
			lit_panes(m, 4, "lit_city", Rect2(0.0, 0.38, 0.16, 0.275), 2.0, 2.79, dice)
			if yaw == 180:
				lit_panes(m, 4, "lit_city", Rect2(0.0, 0.0, 0.40, 0.27), 0.0, 100.0, -1)
		elif id == "midwest":
			lit_panes(m, 0, "lit_midwest", Rect2(0.39, 0.06, 0.30, 0.945), -0.9, 2.9, dice)

## Copies the window panes that the dice picks out of a house and gives them light. floor_y and step = where the floors are.
func lit_panes(m: MeshInstance3D, surf: int, tex: String, part: Rect2, floor_y: float, step: float, dice: int) -> void:
	var a := m.mesh.surface_get_arrays(surf)
	var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var nr: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
	var uv: PackedVector2Array = a[Mesh.ARRAY_TEX_UV]
	var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var some := false
	for i in range(0, ix.size(), 3):
		var mid := (uv[ix[i]] + uv[ix[i + 1]] + uv[ix[i + 2]]) / 3.0
		if not part.has_point(mid.posmod(1.0)):
			continue
		var p0 := v[ix[i]]
		var p1 := v[ix[i + 1]]
		var p2 := v[ix[i + 2]]
		if (p1 - p0).cross(p2 - p0).length() < 0.2:
			continue
		var c := (p0.min(p1).min(p2) + p0.max(p1).max(p2)) / 2.0
		var nn := nr[ix[i]].round()
		if dice >= 0 and hash([dice, int(nn.x), int(nn.z), roundi((c.x * nn.z - c.z * nn.x) * 2.0), floori((c.y - floor_y) / step)]) % 100 > 24:
			continue
		some = true
		for k in 3:
			st.set_normal(nr[ix[i + k]])
			st.set_uv(uv[ix[i + k]])
			st.add_vertex(v[ix[i + k]] + nr[ix[i + k]] * 0.012)
	if not some:
		return
	var n := MeshInstance3D.new()
	n.mesh = st.commit()
	var o: BaseMaterial3D = m.get_surface_override_material(surf).duplicate()
	o.emission_enabled = true
	o.emission = Color.BLACK
	o.emission_texture = load("res://assets/tex/%s.png" % tex)
	o.emission_energy_multiplier = 1.0
	n.material_override = o
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.add_child(n)

func wet(car: Node3D, col := Color(0.35, 0.36, 0.42)) -> void:
	for m in car.find_children("*", "MeshInstance3D", true, false):
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for i in m.mesh.get_surface_count():
			var o: BaseMaterial3D = m.mesh.surface_get_material(i).duplicate()
			o.albedo_color = col
			o.roughness = 0.3
			o.transparency = BaseMaterial3D.TRANSPARENCY_DISABLED
			m.set_surface_override_material(i, o)

const STOP_RED := preload("res://assets/tex/stop_red.png")
const STOP_GREEN := preload("res://assets/tex/stop_green.png")
var stop_mat: BaseMaterial3D

## One car every half a minute or so. Its light runs over the walls through the blinds.
func live(dt: float, t: float) -> void:
	hotel.light_energy = 6.0 if fmod(t, 11.0) > 0.35 or int(t * 24.0) % 3 == 0 or bar.cfg.calm else 1.0
	stop_mat.emission_texture = STOP_RED if fmod(t, 26.0) < 13.0 else STOP_GREEN
	passer_t -= dt
	if passer_t < 0.0:
		passer_t = randf_range(24.0, 48.0)
		passer_dir = 1.0 if randf() < 0.5 else -1.0
		passer.position = Vector3(-8.9 if passer_dir > 0 else -7.4, -0.30, -48.0 * passer_dir)
		passer.rotation.y = 0.0 if passer_dir > 0 else PI
	passer.visible = absf(passer.position.z) < 49.0
	if passer.visible:
		passer.position.z += passer_dir * 8.5 * dt
		var z := passer.position.z
		passer_l.light_energy = 9.0 * smoothstep(11.0, 5.0, absf(z - 1.0))
		passer_l.visible = passer_l.light_energy > 0.05
		passer_l.look_at_from_position(Vector3(passer.position.x + 1.4, 1.5, z), Vector3(0.6, 1.5, 1.6 + (z - 1.6) * 0.15))
	else:
		passer_l.visible = false
