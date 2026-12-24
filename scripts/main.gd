extends Node3D
## Scene, input and night flow. Numbers live in rules.gd.

const VIEWS := {
	"title": [Vector3(0.55, 1.5, 2.1), Vector3(-1.35, 1.38, -0.9), 60.0],
	"machine": [Vector3(0.0, 1.5, 0.36), Vector3(0.0, 1.33, -1.0), 54.0],
	"roulette": [Vector3(0.88, 1.86, 2.95), Vector3(1.70, 0.84, 2.95), 56.0],
	"wheel": [Vector3(1.28, 1.52, 2.42), Vector3(1.74, 0.86, 2.41), 48.0],
	"spin": [Vector3(0.0, 1.47, 0.22), Vector3(0.0, 1.37, -1.0), 51.0],
}
const LINE_COL := [Color("ffd23a"), Color("4fd1ff"), Color("7dff6a"), Color("ff7ad0"), Color("ff8a3a")]
const GOODS := {
	"beer": ["BEER", "+1 spin.  Drunk +1.  Each one costs more."],
	"vodka": ["VODKA", "Next win +1x.  Drunk +2.  Each one costs more."],
	"smokes": ["SMOKES", "3 cigarettes. Smoke one to spin a single reel again."],
	"cigar": ["CIGAR", "Next spin is a sure win.  Health -3"],
	"lime": ["WET LIME", "Health +3.  Drunk -3"],
}
const PROP := {
	"wedge": ["lemon", 1.7], "poison": ["drain_cleaner", 0.95], "bull": ["bull_head", 0.42], "nag": ["horse_head", 0.45],
	"goblet": ["brass_goblets:brass_goblet_01", 0.75], "ashtray": ["wooden_bowl_01", 0.6], "duck": ["rubber_duck_toy", 0.6], "pot": ["brass_pot_01", 0.6],
	"lighter": ["vintage_lighter", 2.6], "bucket": ["wooden_bucket_01", 0.45], "trap": ["mousetrap", 1.9], "watch": ["pocket_watch", 2.4],
	"gnome": ["garden_gnome", 0.42], "alarm": ["alarm_clock_01", 1.3], "lens": ["magnifying_glass_01", 0.75], "bust": ["marble_bust_01", 0.42], "bulb": ["lightbulb_01", 1.8],
	"apple": ["food_apple_01", 1.6], "can": ["metal_jerrycan", 0.42], "boombox": ["boombox", 0.36], "chest": ["treasure_chest", 0.23], "elephant": ["carved_wooden_elephant", 1.7],
	"jug": ["metal_jug", 0.62], "cheese": ["CheeseBox_01", 1.0], "lion": ["lion_head", 0.42], "bread": ["croissant", 1.1], "cake": ["strawberry_chocolate_cake", 0.95], "glasses": ["round_spectacles", 1.3],
	"tape": ["cassette_player", 0.8], "cheat": ["gamepad", 0.5], "medkit": ["medical_box", 0.42], "book": ["book_encyclopedia_set_01", 0.75], "stallion": ["horse_statue_01", 0.9],
}

var g := Rules.new()
var hud := Hud.new()
var cam := Camera3D.new()
var post: ShaderMaterial
var view := "title"
var player := Player.new()
var walk_t := 1.0
var walk_from: Transform3D
var walk_fov := 62.0
var picking := false
var panels := Panels.new()
var suitcase: Node3D
var suit_hot := {}
var vince_hot := {}
var fast := false
var last_told := false
var held := 0.0
var run_cheese := 0
var tv := TvShow.new()
var deed: Array = []
var level_l: Label
var cont_btn: Button
var locked_mat: StandardMaterial3D
var rou := Roulette.new()
var pay_icons: Array = []
var new_sym := -1
var tv_on := false
var tv_i := 0
var tv_light: OmniLight3D
var tv_label: Label3D
var tv_screen: MeshInstance3D
const TV_POS := Vector3(2.127, 1.959, 2.947)
var clock_node: Node3D
var knocks := 0
var darts: Array = []
var dart_n := 0
var nephew_hot := {}
var nephew_caught := false
var late_told := false
var xmas := false
var gfx_btn: Button
var full_btn: Button
var vince_btn: Button
var nod := 0.0
var drawer_z := 0.0
var drawer_tw: Tween
var tarp_moving := false
var still_jug: Node3D
var bub_t := 5.0
var tarp: Node3D
var tarp_home: Transform3D
var still_fx: Array = []
var till_label: Label3D
var till_sign: Label3D
var till_light: OmniLight3D
var till_rang := false
var env: Environment
var cfg := { "master": 0.8, "sfx": 0.9, "music": 0.7, "mouse": 0.5, "gfx": 2, "full": true, "vince": 1 }
var fps_t := 0.0
var fps_n := 0
var fps_wait := 6.0
var talk_bag: Array = []
var said := {}
var chat_wait := 0.0
var guest_node: Node3D
var guest_hot := {}
var win_seq := 0
var offer_hots: Array = []
signal picked(id: String)
var sit := {}
var hl_idle: ShaderMaterial
var hl_hot: ShaderMaterial
var cells: Array = []
var pops: Array = []
var pop_tw := {}
var line_lamps: Array = []
var deck := {}
var nudge_l: Label3D
var led_t := ""
var idle_t := 0.0
var carry: Node3D
var till_hot := {}
var board_l: Label3D
var stock_nodes: Array = []
var stock_key := []
var own_key := []
var own_hots: Array = []
var stock_hots: Array = []
var radio_list: Array = []
var radio_i := 0
var radio_gap := 2.0
var radio_on := true
var win_run := 0
var stuck_t := 0.0
var fan_blades: Node3D
var nephew: Node3D
var nephew_t := 6.0
var drawer: Node3D
var pot: Node3D
var machine_root: Node3D
var vince_yaw := 0.0
var busy := true
var in_run := false
var hots: Array = []
var hovered = null
var hover_reel := -1
var reels: Array[Reel] = []
var symmat: Array = []
var lever: Node3D
var led: Label3D
var pay_labels: Array = []
var bulbs: Array = []
var bulb_mat_on: StandardMaterial3D
var bulb_mat_off: StandardMaterial3D
var bulb_mode := 0
var rat: Node3D
var rat_home: Transform3D
var rat_talk := 0.0
var goods := {}
var price_tags := {}
var offer_nodes: Array = []
var trinket_nodes: Array = []
var bottle_nodes: Array = []
var line_marks: Array = []
var fire_light: OmniLight3D
var neon_light: OmniLight3D
var neon: Label3D
var coins: CPUParticles3D
var drops: CPUParticles3D
var sfx := {}
var players: Array[AudioStreamPlayer] = []
var pi := 0
var music := AudioStreamPlayer.new()
var crowd := AudioStreamPlayer.new()
var spin_snd := AudioStreamPlayer.new()
var bub := AudioStreamPlayer3D.new()
var heart := AudioStreamPlayer.new()
var t := 0.0
var drunk_vis := 0.0
var shake := 0.0
var cam_tw: Tween
var title_ui := Control.new()
var pause_ui := Control.new()
var save := { "best": 0, "keep": "", "asc": 0, "cheese": 0, "perks": {}, "owner": false, "kit": "regular", "kits": ["regular"], "seen": [], "wins": 0 }
var tried_smoke_hint := false
var auto := false
var guard_until := 0.0
var ball_mat: StandardMaterial3D

# ---------------------------------------------------------------- setup

func _ready() -> void:
	auto = OS.get_cmdline_user_args().size() > 0
	g.rng.randomize()
	load_save()
	setup_audio()
	hl_idle = overlay(0.17)
	hl_hot = overlay(0.34)
	build_room()
	build_machine()
	build_bar()
	build_still()
	build_extras()
	add_child(cam)
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	cam.near = 0.03
	add_child(player)
	player.place(Vector3(0.7, 0.02, 1.7), 0.35)
	player.stepped.connect(func(): play("step%d" % randi_range(1, 5), -17, randf_range(0.9, 1.05)))
	set_view("title", 0.0)
	var pl := CanvasLayer.new()
	pl.layer = 5
	add_child(pl)
	var cr := ColorRect.new()
	cr.size = Vector2(640, 360)
	cr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	post = ShaderMaterial.new()
	post.shader = load("res://scripts/post.gdshader")
	cr.material = post
	pl.add_child(cr)
	add_child(hud)
	hud.g = g
	hud.blip = func(who): squeak() if who.begins_with("VINCE") else play("click", -14, 0.55)
	hud.stats.hide()
	build_title()
	hud.root.add_child(panels)
	panels.setup(self)
	build_pause()
	refresh()

func load_save() -> void:
	if FileAccess.file_exists("user://save.json"):
		var d = JSON.parse_string(FileAccess.get_file_as_string("user://save.json"))
		if d is Dictionary:
			save.merge(d, true)
			if save.get("cfg") is Dictionary:
				cfg.merge(save.cfg, true)

func store_save() -> void:
	if auto:
		return
	save["cfg"] = cfg
	var f := FileAccess.open("user://save.json", FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(save))

func setup_audio() -> void:
	for n in ["spin", "stop", "payout", "coins", "squeak1", "squeak2", "inhale", "sizzle", "register", "fall", "heart", "cough", "drop", "glass", "lighter", "swallow1", "swallow2", "swallow3", "pop", "slosh", "lever", "click", "coin1", "coin4", "coin9", "step1", "step2", "step3", "step4", "step5", "whoosh", "creak", "cards", "chips", "dart", "knock"]:
		sfx[n] = load("res://assets/sfx/%s.ogg" % n)
	AudioServer.add_bus(1)
	AudioServer.set_bus_name(1, "Sfx")
	for i in 12:
		var p := AudioStreamPlayer.new()
		p.bus = "Sfx"
		add_child(p)
		players.append(p)
	AudioServer.add_bus(2)
	AudioServer.set_bus_name(2, "Music")
	var lp := AudioEffectLowPassFilter.new()
	lp.cutoff_hz = 9000
	AudioServer.add_bus_effect(2, lp)
	for a in [[crowd, "crowd", -22.0]]:
		var s: AudioStreamOggVorbis = load("res://assets/sfx/%s.ogg" % a[1])
		s.loop = true
		a[0].stream = s
		a[0].volume_db = a[2]
		a[0].bus = "Music"
		add_child(a[0])
		a[0].play()
	# the radio: old records, far away, with quiet between them
	AudioServer.add_bus(3)
	AudioServer.set_bus_name(3, "Radio")
	AudioServer.set_bus_send(3, "Music")
	var rv := AudioEffectReverb.new()
	rv.room_size = 0.35
	rv.wet = 0.12
	rv.dry = 0.95
	AudioServer.add_bus_effect(3, rv)
	music.bus = "Radio"
	music.volume_db = -17.0
	add_child(music)
	music.finished.connect(func(): radio_gap = randf_range(35.0, 80.0))
	sfx["spin"].loop = true
	spin_snd.stream = sfx["spin"]
	spin_snd.volume_db = -13
	spin_snd.bus = "Sfx"
	add_child(spin_snd)
	sfx["heart"].loop = true
	heart.stream = sfx["heart"]
	heart.volume_db = -4
	heart.bus = "Sfx"
	add_child(heart)
	bub.stream = sfx["drop"]
	bub.bus = "Sfx"
	bub.volume_db = -14
	bub.max_distance = 3.5
	bub.unit_size = 1.0
	bub.position = Vector3(2.1, 1, 0.4)
	add_child(bub)

func play(n: String, db := -6.0, pitch := 1.0) -> void:
	var p := players[pi]
	pi = (pi + 1) % players.size()
	p.stream = sfx[n]
	p.volume_db = db
	p.pitch_scale = pitch * randf_range(0.97, 1.03)
	p.play()

func squeak() -> void:
	rat_talk = 0.25
	if randf() < 0.5:
		play("squeak1", -17, randf_range(0.6, 0.85))

# ---------------------------------------------------------------- building helpers

func mat(col: Color, rough := 0.8, metal := 0.0, tex := "", scale3 := 1.0, normal := false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	m.metallic = metal
	if tex != "":
		m.albedo_texture = load("res://assets/tex/%s_Diffuse.jpg" % tex)
		m.uv1_triplanar = true
		m.uv1_world_triplanar = true
		m.uv1_scale = Vector3.ONE * scale3
		if normal:
			m.normal_enabled = true
			m.normal_texture = load("res://assets/tex/%s_nor_gl.jpg" % tex)
			m.roughness_texture = load("res://assets/tex/%s_Rough.jpg" % tex)
	return m

func glow(col: Color, e := 2.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.emission_enabled = true
	m.emission = col
	m.emission_energy_multiplier = e
	return m

func glass(col: Color, a := 0.45) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(col, a)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.roughness = 0.08
	m.metallic = 0.3
	m.metallic_specular = 0.9
	m.rim_enabled = true
	m.rim = 0.7
	return m

func box(pos: Vector3, size: Vector3, m: Material, parent: Node3D = self) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = size
	n.mesh = b
	n.material_override = m
	n.position = pos
	parent.add_child(n)
	return n

func cyl(pos: Vector3, r: float, h: float, m: Material, parent: Node3D = self, r2 := -1.0) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.bottom_radius = r
	c.top_radius = r if r2 < 0 else r2
	c.height = h
	c.radial_segments = 20
	n.mesh = c
	n.material_override = m
	n.position = pos
	parent.add_child(n)
	return n

## "file" or "file:node" for packs with more than one object inside.
func prop(id: String, pos: Vector3, s := 1.0, yaw := 0.0, parent: Node3D = self) -> Node3D:
	var parts := id.split(":")
	var sc: Node3D = load("res://assets/models/%s.glb" % parts[0]).instantiate()
	var holder := Node3D.new()
	if parts.size() > 1:
		var n: Node3D = sc.find_child(parts[1], true, false)
		n.owner = null
		n.get_parent().remove_child(n)
		n.position = Vector3.ZERO
		holder.add_child(n)
		sc.free()
	else:
		holder.add_child(sc)
	holder.position = pos
	holder.scale = Vector3.ONE * s
	holder.rotation.y = deg_to_rad(yaw)
	parent.add_child(holder)
	return holder

func paint(n: Node, m: Material) -> void:
	for c in n.find_children("*", "MeshInstance3D", true, false):
		c.material_override = m

func text3(txt: String, pos: Vector3, yaw: float, size: int, col: Color, px := 0.001, font: Font = null) -> Label3D:
	var l := Label3D.new()
	l.text = txt
	l.font = font if font else hud.f20
	l.font_size = size
	l.pixel_size = px
	l.outline_size = 0
	l.modulate = col
	l.position = pos
	l.rotation.y = deg_to_rad(yaw)
	l.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	add_child(l)
	return l

## A piece of paper with ink on it.
func note3(txt: String, pos: Vector3, yaw: float, w: float, h: float, size: int, font: Font = null, col := Hud.INK, parent: Node3D = self) -> Label3D:
	var b := Node3D.new()
	b.position = pos
	b.rotation.y = deg_to_rad(yaw)
	parent.add_child(b)
	var q := MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.size = Vector2(w, h)
	q.mesh = qm
	var pm := StandardMaterial3D.new()
	pm.albedo_texture = Hud.PAPER
	pm.albedo_color = Color(0.92, 0.9, 0.86)
	pm.uv1_scale = Vector3(minf(1.0, w * 1.2), minf(1.0, h * 2.0), 1)
	pm.uv1_offset = Vector3(randf() * 0.4, randf() * 0.4, 0)
	pm.roughness = 1.0
	pm.cull_mode = BaseMaterial3D.CULL_DISABLED
	q.material_override = pm
	b.add_child(q)
	var l := Label3D.new()
	l.text = txt
	l.font = font if font else hud.f20
	l.font_size = size
	l.pixel_size = 0.0005
	l.outline_size = 0
	l.modulate = col
	l.position.z = 0.002
	l.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	b.add_child(l)
	return l

func omni(pos: Vector3, col: Color, e: float, r: float, shadow := false) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.position = pos
	l.light_color = col
	l.light_energy = e
	l.omni_range = r
	l.shadow_enabled = shadow
	l.shadow_bias = 0.04
	add_child(l)
	return l

func hot(node: Node3D, center: Vector3, size: Vector3, v: String, title: Callable, desc: Callable, act: Callable) -> Dictionary:
	var a := Area3D.new()
	var c := CollisionShape3D.new()
	var s := BoxShape3D.new()
	s.size = size
	c.shape = s
	a.add_child(c)
	a.position = center
	add_child(a)
	var h := { "node": node, "area": a, "view": v, "title": title, "desc": desc, "act": act, "scale": node.scale if node else Vector3.ONE }
	a.set_meta("h", h)
	hots.append(h)
	if node:
		shine(node, hl_idle)
	return h

func overlay(k: float) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://scripts/highlight.gdshader")
	m.set_shader_parameter("strength", k)
	return m

func shine(n: Node, m: Material) -> void:
	if n is MeshInstance3D:
		n.material_overlay = m
	for c in n.find_children("*", "MeshInstance3D", true, false):
		c.material_overlay = m

func solid(pos: Vector3, size: Vector3) -> void:
	var b := StaticBody3D.new()
	var c := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = size
	c.shape = sh
	b.add_child(c)
	b.position = pos
	add_child(b)

func smoke_fx(pos: Vector3, amount: int, size: float, alpha: float, rise := 0.18) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.amount = amount
	p.lifetime = 4.0
	p.preprocess = 4.0
	p.direction = Vector3.UP
	p.spread = 12
	p.gravity = Vector3(0.02, 0.02, 0)
	p.initial_velocity_min = rise * 0.7
	p.initial_velocity_max = rise
	p.scale_amount_min = size * 0.6
	p.scale_amount_max = size
	var cu := Curve.new()
	cu.add_point(Vector2(0, 0.15))
	cu.add_point(Vector2(1, 1))
	p.scale_amount_curve = cu
	var gr := Gradient.new()
	gr.set_color(0, Color(0.8, 0.75, 0.7, alpha))
	gr.set_color(1, Color(0.8, 0.75, 0.7, 0))
	p.color_ramp = gr
	var q := QuadMesh.new()
	var m := StandardMaterial3D.new()
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.vertex_color_use_as_albedo = true
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.billboard_keep_scale = true
	var gt := GradientTexture2D.new()
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.5)
	gt.fill_to = Vector2(0.5, 0.0)
	var g2 := Gradient.new()
	g2.set_color(0, Color.WHITE)
	g2.set_color(1, Color(1, 1, 1, 0))
	gt.gradient = g2
	m.albedo_texture = gt
	q.material = m
	p.mesh = q
	p.position = pos
	add_child(p)
	return p

# ---------------------------------------------------------------- the bar

func build_room() -> void:
	env = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.02, 0.015, 0.015)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.55, 0.45, 0.5)
	env.ambient_light_energy = 0.55
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.glow_enabled = true
	env.glow_intensity = 0.4
	env.glow_bloom = 0.04
	env.glow_hdr_threshold = 0.95
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	env.ssao_enabled = true
	env.ssao_radius = 0.6
	env.ssao_intensity = 2.2
	env.volumetric_fog_enabled = true
	env.volumetric_fog_density = 0.02
	env.volumetric_fog_albedo = Color(0.9, 0.8, 0.7)
	env.volumetric_fog_length = 9.0
	env.volumetric_fog_ambient_inject = 0.15
	var wood := mat(Color(1.0, 0.72, 0.55), 0.8, 0, "dark_paneled_wood", 0.9, true)
	var wall := mat(Color(0.42, 0.52, 0.42), 1.0, 0, "plastered_wall_03", 0.6, true)
	var brick := mat(Color(1.0, 0.8, 0.7), 1.0, 0, "brick_wall_10", 0.8, true)
	var floor_m := mat(Color(0.8, 0.62, 0.5), 0.85, 0, "old_wood_floor", 0.8, true)
	box(Vector3(0, -0.05, 1.7), Vector3(5.4, 0.1, 6.6), floor_m)
	box(Vector3(0, 2.8, 1.7), Vector3(5.4, 0.1, 6.6), mat(Color(0.35, 0.28, 0.24), 0.9, 0, "old_wood_floor", 0.6, true))
	for zz in [[-1.5, -1.52, 1.0], [4.95, 4.97, -1.0]]:
		box(Vector3(0, 0.6, zz[0]), Vector3(5.4, 1.2, 0.1), wood)
		box(Vector3(0, 2.0, zz[1]), Vector3(5.4, 1.7, 0.1), wall)
		box(Vector3(0, 1.21, zz[0] + 0.06 * zz[2]), Vector3(5.4, 0.05, 0.06), wood)
	box(Vector3(-2.72, 1.4, 1.7), Vector3(0.1, 2.9, 6.6), wood)
	box(Vector3(2.72, 1.4, 1.7), Vector3(0.1, 2.9, 6.6), brick)
	for x in [-1.8, 0.0, 1.8]:
		box(Vector3(x, 2.68, 1.7), Vector3(0.16, 0.16, 6.5), mat(Color(0.5, 0.36, 0.28), 0.8, 0, "wood_table_worn", 1.0, true))
	solid(Vector3(0, -0.1, 1.7), Vector3(6, 0.2, 7))
	solid(Vector3(0, 1, -1.5), Vector3(6, 3, 0.1)); solid(Vector3(0, 1, 4.95), Vector3(6, 3, 0.1))
	solid(Vector3(-2.7, 1, 1.7), Vector3(0.1, 3, 7)); solid(Vector3(2.7, 1, 1.7), Vector3(0.1, 3, 7))
	# stuff on the back wall
	prop("dartboard", Vector3(-1.45, 1.55, -1.44), 1.0)
	prop("fancy_picture_frame_01", Vector3(1.45, 1.55, -1.45), 1.0)
	prop("wine_barrel_01", Vector3(-1.3, 0, -1.02), 1.0, 30)
	solid(Vector3(-1.3, 0.5, -1.02), Vector3(0.75, 1, 0.75))
	prop("wooden_crate_01", Vector3(1.4, 0, -1.15), 1.0, 10)
	prop("wooden_crate_01", Vector3(1.45, 0.36, -1.17), 0.9, -14)
	solid(Vector3(1.4, 0.4, -1.15), Vector3(0.9, 0.9, 0.5))
	prop("old_tyre", Vector3(2.4, 0.3, -1.25), 1.0, -50)
	for st in [Vector3(-1.32, 0, 1.15), Vector3(-1.34, 0, -0.45)]:
		prop("bar_chair_round_01", st, 1.0, 20)
		solid(st + Vector3(0, 0.4, 0), Vector3(0.36, 0.8, 0.36))
	# the back half of the room
	prop("bar_chair_round_01", Vector3(0.95, 0, 4.1), 0.85, 50)
	solid(Vector3(0.95, 0.4, 4.1), Vector3(0.36, 0.8, 0.36))
	solid(Vector3(1.75, 0.5, 2.95), Vector3(0.96, 1.0, 1.8))
	prop("Sofa_01", Vector3(-2.2, 0, 3.5), 1.0, 90)
	solid(Vector3(-2.2, 0.4, 3.5), Vector3(0.75, 0.8, 1.6))
	clock_node = prop("vintage_grandfather_clock_01", Vector3(2.4, 0, 1.45), 0.95, -90)
	solid(Vector3(2.4, 1, 1.45), Vector3(0.5, 2, 0.65))
	prop("Television_01", Vector3(2.3, 1.75, 3.0), 0.8, -90)
	box(Vector3(2.42, 1.73, 3.0), Vector3(0.5, 0.04, 0.6), wood)
	prop("metal_trash_can", Vector3(-0.95, 0, 4.55), 0.8, 30)
	prop("trashbag", Vector3(-1.5, 0, 4.55), 0.9, 70)
	solid(Vector3(-1.2, 0.4, 4.55), Vector3(1.1, 0.8, 0.5))
	prop("WetFloorSign_01", Vector3(-0.6, 0, 3.7), 1.0, 25)
	prop("hanging_picture_frame_02", Vector3(-1.75, 1.75, 4.88), 1.0, 180)
	box(Vector3(0.1, 0.006, 2.2), Vector3(1.5, 0.012, 2.3), mat(Color(0.62, 0.3, 0.26), 1.0, 0, "dirty_carpet", 0.9, true))
	# the door
	box(Vector3(0.35, 1.05, 4.88), Vector3(0.95, 2.1, 0.06), mat(Color(0.5, 0.2, 0.15), 0.8, 0, "wood_table_worn", 1.1, true))
	for dx in [-0.53, 0.53]:
		box(Vector3(0.35 + dx, 1.07, 4.87), Vector3(0.1, 2.2, 0.1), wood)
	box(Vector3(0.35, 2.17, 4.87), Vector3(1.16, 0.1, 0.1), wood)
	cyl(Vector3(0.72, 1.0, 4.82), 0.03, 0.05, mat(Color(0.85, 0.58, 0.22), 0.3, 0.7)).rotation.x = PI / 2
	var ex := text3("EXIT (AFTER YOU PAY)", Vector3(0.35, 2.34, 4.85), 180, 90, Color(0.5, 1.6, 0.6), 0.0013, hud.f20)
	ex.shaded = false
	omni(Vector3(0.35, 2.2, 4.4), Color(0.4, 1.0, 0.5), 0.35, 1.4)
	hot(null, Vector3(0.35, 1.0, 4.8), Vector3(1.0, 2.0, 0.2), "walk", func(): return "THE DOOR", func(): return "Locked. Vince has the key. Vince has everything.", knock)
	omni(Vector3(1.75, 1.95, 2.95), Color(1.0, 0.78, 0.55), 2.0, 3.4, true)
	cyl(Vector3(1.75, 2.25, 2.95), 0.2, 0.14, mat(Color(0.12, 0.2, 0.15), 0.4, 0.5), self, 0.05)
	cyl(Vector3(1.75, 2.5, 2.95), 0.006, 0.55, mat(Color(0.05, 0.05, 0.05)), self)
	omni(Vector3(1.85, 1.95, 3.0), Color(0.5, 0.65, 1.0), 0.4, 1.8)
	omni(Vector3(-1.9, 1.9, 3.5), Color(1.0, 0.65, 0.4), 1.2, 2.8)
	var fan := prop("ceiling_fan", Vector3(0.0, 2.22, 2.2), 0.9)
	fan_blades = fan.find_child("ceiling_fan_blades", true, false)
	# dust in the light
	var dust := smoke_fx(Vector3(0, 1.4, 0.8), 40, 0.012, 0.5, 0.03)
	dust.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	dust.emission_box_extents = Vector3(2.2, 1.0, 2.2)
	dust.spread = 180
	dust.lifetime = 9
	dust.gravity = Vector3.ZERO
	# the nephew
	nephew = Node3D.new()
	add_child(nephew)
	prop("street_rat", Vector3.ZERO, 3.2, 0, nephew)
	nephew.position = Vector3(-9, 0, 0)
	# lamp over the machine
	omni(Vector3(0.0, 2.45, -0.1), Color(1.0, 0.8, 0.58), 2.4, 5.0, true)
	cyl(Vector3(0, 2.62, -0.1), 0.17, 0.12, mat(Color(0.12, 0.2, 0.15), 0.4, 0.5), self, 0.05)

func build_machine() -> void:
	var root := Node3D.new()
	root.position = Vector3(0, 0.72, -1.12)
	add_child(root)
	machine_root = root
	solid(Vector3(0, 1, -1.12), Vector3(1.05, 2, 0.6))
	box(Vector3(0, 0.35, -1.12), Vector3(1.02, 0.7, 0.56), mat(Color(0.9, 0.6, 0.45), 0.5, 0, "dark_paneled_wood", 1.3, true))
	var mesh: Node3D = load("res://assets/models/machine.glb").instantiate()
	root.add_child(mesh)
	var red := mat(Color(0.62, 0.07, 0.05), 0.32, 0.25)
	red.roughness_texture = load("res://assets/tex/plastered_wall_03_Diffuse.jpg")
	red.uv1_triplanar = true
	red.uv1_scale = Vector3.ONE * 1.4
	red.clearcoat_enabled = true
	var chrome := mat(Color(0.75, 0.72, 0.68), 0.28, 0.75)
	var brass := mat(Color(0.85, 0.58, 0.22), 0.35, 0.7)
	bulb_mat_on = glow(Color(1.0, 0.75, 0.35), 2.2)
	bulb_mat_off = mat(Color(0.35, 0.2, 0.1), 0.3)
	ball_mat = mat(Color(1.0, 0.72, 0.05), 0.12, 0.0)
	ball_mat.emission_enabled = true
	ball_mat.emission = Color(1.0, 0.55, 0.0)
	ball_mat.clearcoat_enabled = true
	var table := { "Paint": red, "Chrome": chrome, "Brass": brass, "Dark": mat(Color(0.04, 0.03, 0.03), 0.6), "Cream": mat(Color(0.93, 0.85, 0.66), 0.7), "Ball": ball_mat, "Bulb": bulb_mat_on }
	for m in mesh.find_children("*", "MeshInstance3D", true, false):
		for i in m.mesh.get_surface_count():
			var nm: String = m.mesh.surface_get_material(i).resource_name
			m.set_surface_override_material(i, table.get(nm, red))
		if m.name.begins_with("Bulb"):
			bulbs.append(m)
	locked_mat = mat(Color(0.16, 0.1, 0.08), 0.9)
	lever = mesh.find_child("Lever", true, false)
	# reels
	var tex: Texture2D = load("res://assets/tex/symbols.png")
	for i in 10:
		var sm := StandardMaterial3D.new()
		sm.albedo_texture = tex
		sm.uv1_scale = Vector3(1 / 10.0, 1, 1)
		sm.uv1_offset = Vector3(i / 10.0, 0, 0)
		sm.albedo_color = Color(0.8, 0.78, 0.76)
		sm.roughness = 0.75
		sm.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		symmat.append(sm)
	box(Vector3(0, 0.69, -0.1), Vector3(0.6, 0.62, 0.01), table["Dark"], root)
	for c in 3:
		var r := Reel.new()
		r.position = Vector3((c - 1) * 0.187, 0.69, -0.095)
		root.add_child(r)
		r.setup(symmat, 0.172)
		reels.append(r)
		for row in 3:
			r.set_sym(row, g.grid[c][row])
	var rl := omni(root.position + Vector3(0, 0.92, 0.42), Color(1.0, 0.92, 0.78), 0.2, 0.9)
	rl.omni_attenuation = 0.7
	led = text3("", root.position + Vector3(0, 1.035, 0.232), 0, 80, Color(1.9, 0.42, 0.16), 0.001, load("res://assets/fonts/Dseg.ttf"))
	led.shaded = false
	text3("VINCE'S LUCK", root.position + Vector3(0, 1.165, 0.232), 0, 50, Color(1.0, 0.86, 0.6), 0.001, hud.title_font)
	# pay table
	for i in 10:
		var x := -0.238 + (i % 5) * 0.119
		var py := 0.373 if i < 5 else 0.299
		var q := MeshInstance3D.new()
		var qm := QuadMesh.new()
		qm.size = Vector2(0.056, 0.056)
		q.mesh = qm
		q.position = Vector3(x - 0.028, py, 0.232)
		root.add_child(q)
		pay_icons.append(q)
		pay_labels.append(text3("", root.position + Vector3(x + 0.03, py, 0.232), 0, 24, Hud.INK, 0.001, hud.f20))
	coins = CPUParticles3D.new()
	coins.emitting = false
	coins.one_shot = true
	coins.amount = 24
	coins.explosiveness = 0.35
	coins.lifetime = 1.1
	coins.direction = Vector3(0, 0.7, 1)
	coins.spread = 28
	coins.initial_velocity_min = 0.7
	coins.initial_velocity_max = 1.5
	coins.gravity = Vector3(0, -4.5, 0)
	coins.angular_velocity_min = -500
	coins.angular_velocity_max = 500
	coins.particle_flag_rotate_y = true
	var cm := CylinderMesh.new()
	cm.top_radius = 0.02
	cm.bottom_radius = 0.02
	cm.height = 0.005
	cm.radial_segments = 10
	cm.material = mat(Color(1.0, 0.74, 0.25), 0.3, 0.6)
	coins.mesh = cm
	coins.position = root.position + Vector3(0, 0.62, 0.3)
	add_child(coins)
	# win lines, cell frames and price pops
	var fr := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	for x in 64:
		for y in 64:
			var e: int = mini(mini(x, 63 - x), mini(y, 63 - y))
			fr.set_pixel(x, y, Color(1, 1, 1, 1.0 if e >= 2 and e < 6 else (0.03 if e >= 6 else 0.0)))
	var ft := ImageTexture.create_from_image(fr)
	for c in 3:
		var col := []
		for row in 3:
			var q := MeshInstance3D.new()
			var qm := QuadMesh.new()
			qm.size = Vector2(0.172, 0.146)
			q.mesh = qm
			var m := glow(Color.WHITE, 1.6)
			m.albedo_texture = ft
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			q.material_override = m
			q.position = Vector3((c - 1) * 0.187, 0.69 + (1 - row) * 0.146, 0.236)
			q.visible = false
			root.add_child(q)
			col.append(q)
		cells.append(col)
	for li in 5:
		var l: Array = Rules.LINES[li]
		var ya: float = (1 - l[0][1]) * 0.15
		var yb: float = (1 - l[2][1]) * 0.15
		var bar := box(root.position + Vector3(0, 0.69 + (ya + yb) / 2, 0.242), Vector3(Vector2(0.6, yb - ya).length(), 0.006, 0.006), glow(LINE_COL[li], 1.3))
		bar.rotation.z = atan2(yb - ya, 0.6)
		bar.visible = false
		line_marks.append(bar)
		# numbered lamps on both sides of the window show the 5 lines
		var pair := []
		for sd in [-1, 1]:
			var ly: float = [0.15, 0.0, -0.15, 0.195, -0.195][li]
			if sd == 1 and li >= 3:
				ly = -ly
			var lamp := cyl(Vector3(sd * 0.327, 0.69 + ly, 0.247), 0.017 if li < 3 else 0.013, 0.012, mat(LINE_COL[li].darkened(0.6), 0.3), root)
			lamp.rotation.x = PI / 2
			pair.append(lamp)
		line_lamps.append(pair)
	for i in 6:
		var pl := text3("", Vector3.ZERO, 0, 110, Color.WHITE, 0.001, hud.f40)
		pl.shaded = false
		pl.outline_size = 34
		pl.outline_modulate = Color(0.08, 0.02, 0.01)
		pl.render_priority = 5
		pl.outline_render_priority = 4
		pl.no_depth_test = true
		pops.append(pl)
	# trinket shelves
	for sx in [-0.78, 1.0]:
		for y in [1.18, 1.52, 1.86]:
			box(Vector3(sx, y, -1.33), Vector3(0.36, 0.025, 0.22), mat(Color(0.8, 0.55, 0.4), 0.6, 0, "wood_table_worn", 1.5))
	hot(lever, root.position + Vector3(0.60, 0.9, 0), Vector3(0.24, 0.75, 0.3), "machine", func(): return "PULL THE LEVER", func(): return "SPACE. You have %d left." % g.spins if g.spins > 0 else "No spins left. Go to the bar.", pull)
	omni(Vector3(-0.8, 1.75, -0.8), Color(1.0, 0.8, 0.6), 0.3, 0.9)
	omni(Vector3(0.9, 1.75, -0.8), Color(1.0, 0.8, 0.6), 0.2, 0.9)
	sit = hot(null, Vector3(0, 1.35, -1.05), Vector3(1.4, 1.5, 0.7), "walk", func(): return "SIT AT THE MACHINE", func(): return "%d spin%s left" % [g.spins, "" if g.spins == 1 else "s"], sit_down)
	sit.area.collision_layer = 8
	build_deck(root)

## The button shelf: DOUBLE on the left, a nudge button under every reel, a coin slot on the right.
func build_deck(root: Node3D) -> void:
	var red := mat(Color(0.5, 0.06, 0.045), 0.35, 0.25)
	red.clearcoat_enabled = true
	var chrome := mat(Color(0.75, 0.72, 0.68), 0.28, 0.75)
	var brass := mat(Color(0.85, 0.58, 0.22), 0.35, 0.7)
	var d := Node3D.new()
	d.position = Vector3(0, 0.205, 0.30)
	d.rotation.x = 0.42
	root.add_child(d)
	box(Vector3(0, -0.02, 0), Vector3(0.90, 0.04, 0.15), red, d)
	box(Vector3(0, 0.001, 0), Vector3(0.86, 0.004, 0.125), chrome, d)
	for i in 3:
		var key := "n%d" % i
		deck[key] = push_button(d, Vector3((i - 1) * 0.187, 0.01, 0.0), Vector3(0.105, 0.024, 0.062), Color(0.95, 0.62, 0.12), "NUDGE", 38)
		var ci := i
		hot(null, root.position + d.transform * Vector3((i - 1) * 0.187, 0.02, 0), Vector3(0.14, 0.07, 0.10), "machine", func(): return "NUDGE" if g.nudges > 0 else "NO NUDGES LEFT", func(): return "This reel drops one step.  %d left tonight" % g.nudges if g.nudges > 0 else "The machine grows more if you feed it.", func(): nudge(ci))
	deck.dbl = push_button(d, Vector3(-0.355, 0.012, 0.0), Vector3(0.115, 0.03, 0.085), Color(0.85, 0.08, 0.05), "DOUBLE", 38)
	hot(null, root.position + d.transform * Vector3(-0.355, 0.02, 0), Vector3(0.14, 0.08, 0.11), "machine", func(): return "DOUBLE OR NOTHING" if g.can_double() else "DOUBLE", func(): return "%s more, or lose %s.  Fair coin." % [Hud.money(g.last_win), Hud.money(g.last_win)] if g.can_double() else "Lights up after a win.", double_up)
	# coin slot
	brass.emission_enabled = true
	brass.emission = Color(1.0, 0.6, 0.15)
	brass.emission_energy_multiplier = 0.0
	deck.slot = brass
	box(Vector3(0.355, 0.02, 0.0), Vector3(0.12, 0.05, 0.09), brass, d)
	box(Vector3(0.355, 0.0465, -0.012), Vector3(0.055, 0.004, 0.008), mat(Color(0.01, 0.01, 0.01), 1.0), d)
	var fl := Label3D.new()
	fl.font = hud.f40
	fl.font_size = 34
	fl.pixel_size = 0.0005
	fl.outline_size = 0
	fl.modulate = Hud.INK
	fl.position = Vector3(0.355, 0.0465, 0.022)
	fl.rotation.x = -PI / 2
	d.add_child(fl)
	deck.feed = fl
	hot(null, root.position + d.transform * Vector3(0.355, 0.03, 0), Vector3(0.14, 0.09, 0.12), "machine", func(): return "FEED THE MACHINE  %s" % Hud.money(g.feed_cost()), func(): return "Next: %s" % Rules.FEED_TEXT[g.feed_id(g.fed)][1].to_lower(), feed)

func push_button(p: Node3D, at: Vector3, size: Vector3, col: Color, txt: String, fs: int) -> Dictionary:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = 0.25
	m.clearcoat_enabled = true
	m.emission_enabled = true
	m.emission = col
	m.emission_energy_multiplier = 0.0
	box(at - Vector3(0, 0.006, 0), Vector3(size.x + 0.014, 0.012, size.z + 0.014), mat(Color(0.05, 0.04, 0.04), 0.5), p)
	var b := box(at, size, m, p)
	var l := Label3D.new()
	l.text = txt
	l.font = hud.f40
	l.font_size = fs
	l.pixel_size = 0.0005
	l.outline_size = 0
	l.modulate = Hud.INK if col.g > 0.4 else Hud.CREAM
	l.position = Vector3(0, size.y / 2 + 0.001, 0)
	l.rotation.x = -PI / 2
	b.add_child(l)
	return { "node": b, "mat": m, "y": at.y, "label": l }

func press_anim(key: String) -> void:
	var b: Dictionary = deck[key]
	play("click", -4, 0.8)
	var tw := create_tween()
	tw.tween_property(b.node, "position:y", b.y - 0.012, 0.05)
	tw.tween_property(b.node, "position:y", b.y, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func build_bar() -> void:
	var top := mat(Color(1.0, 0.72, 0.5), 0.28, 0, "wood_table_worn", 1.2, true)
	var front := mat(Color(0.9, 0.6, 0.45), 0.5, 0, "dark_paneled_wood", 1.3, true)
	box(Vector3(-1.98, 0.5, 0.1), Vector3(0.5, 1.0, 3.2), front)
	box(Vector3(-1.95, 1.03, 0.1), Vector3(0.66, 0.06, 3.3), top)
	solid(Vector3(-1.98, 1.0, 0.1), Vector3(0.62, 2.0, 3.3))
	var bm := mat(Color(0.85, 0.58, 0.22), 0.3, 0.7)
	var rail := cyl(Vector3(-1.6, 0.98, 0.1), 0.02, 3.2, bm)
	rail.rotation.x = PI / 2
	# back shelves with bottles
	var kinds := ["glassware:BotellaCerveza", "glassware:BotellaChampan", "glassware:BotellaVino", "glassware:BotellaWiskey"]
	var labels := [mat(Color(0.8, 0.7, 0.5)), mat(Color(0.5, 0.1, 0.08)), mat(Color(0.15, 0.2, 0.3)), mat(Color(0.75, 0.55, 0.2))]
	var cols := [Color(0.35, 0.16, 0.05), Color(0.08, 0.28, 0.12), Color(0.12, 0.3, 0.1), Color(0.65, 0.3, 0.06), Color(0.2, 0.3, 0.35)]
	var rs := RandomNumberGenerator.new()
	rs.seed = 4
	for y in [1.42, 1.86]:
		box(Vector3(-2.56, y - 0.015, 0.1), Vector3(0.24, 0.03, 2.9), top)
		var z := -1.2
		while z < 1.45:
			if not (y < 1.8 and absf(z - 0.12) < 0.32):
				var k: String = kinds[rs.randi() % kinds.size()]
				var b := prop(k, Vector3(-2.55, y, z), 1.0, rs.randf() * 360)
				if k.begins_with("glassware"):
					paint(b, glass(cols[rs.randi() % cols.size()], 0.8))
					var lr := 0.034 if k.ends_with("Cerveza") else 0.0445
					cyl(Vector3(0, 0.085 if k.ends_with("Cerveza") else 0.1, 0), lr, 0.06, labels[rs.randi() % 4], b)
			z += rs.randf_range(0.105, 0.17)
	neon = text3("LAST CALL", Vector3(-2.62, 2.36, 0.12), 90, 128, Color(1.0, 0.16, 0.2), 0.002, hud.title_font)
	neon.shaded = false
	neon.outline_size = 10
	neon.outline_modulate = Color(0.35, 0.0, 0.03)
	neon_light = omni(Vector3(-2.2, 2.25, 0.12), Color(1.0, 0.2, 0.18), 0.8, 2.4)
	omni(Vector3(-1.5, 2.0, 0.15), Color(1.0, 0.8, 0.58), 1.3, 2.6, true)
	# Vince
	box(Vector3(-2.18, 1.105, 0.12), Vector3(0.36, 0.09, 0.52), top)
	rat = Node3D.new()
	add_child(rat)
	rat.position = Vector3(-2.27, 1.15, 0.12)
	rat.rotation.y = deg_to_rad(82)
	var v := Node3D.new()
	v.scale = Vector3.ONE * 1.5
	v.rotation.x = deg_to_rad(-9)
	rat.add_child(v)
	prop("street_rat", Vector3(0, 0, 0), 9.0, 0, v)
	shine(v, hl_idle)
	var hat := prop("fishermans_hat", Vector3(0.012, 0.235, 0.165), 0.56, 0, v)
	hat.rotation = Vector3(-0.12, 0, -0.16)
	var day := Time.get_date_dict_from_system()
	xmas = (day.month == 12 and day.day >= 20) or (day.month == 1 and day.day <= 6)
	if xmas:
		hat.visible = false
		var sh := Node3D.new()
		sh.position = Vector3(0.012, 0.235, 0.16)
		sh.rotation = Vector3(-0.25, 0, -0.2)
		v.add_child(sh)
		var red := mat(Color(0.75, 0.05, 0.05), 1.0, 0, "hessian_230", 6.0, true)
		var fur := mat(Color(0.95, 0.93, 0.9), 1.0)
		cyl(Vector3(0, 0.055, 0), 0.062, 0.11, red, sh, 0.022)
		var tip := cyl(Vector3(0.022, 0.118, 0), 0.023, 0.06, red, sh, 0.006)
		tip.rotation.z = -1.0
		var tor := MeshInstance3D.new()
		var tm := TorusMesh.new()
		tm.inner_radius = 0.05
		tm.outer_radius = 0.078
		tor.mesh = tm
		tor.material_override = fur
		sh.add_child(tor)
		var pom := MeshInstance3D.new()
		var ps := SphereMesh.new()
		ps.radius = 0.019
		ps.height = 0.038
		pom.mesh = ps
		pom.material_override = fur
		pom.position = Vector3(0.05, 0.13, 0)
		sh.add_child(pom)
	var cig := cyl(Vector3(0.035, 0.092, 0.375), 0.006, 0.085, mat(Color(0.95, 0.92, 0.85)), v)
	cig.rotation = Vector3(1.35, 0.45, 0)
	cyl(Vector3(0, 0.045, 0), 0.0064, 0.008, glow(Color(1, 0.35, 0.08), 3.0), cig)
	smoke_fx(Vector3(-1.62, 1.38, 0.05), 7, 0.1, 0.13, 0.12)
	omni(Vector3(-1.2, 1.62, 0.42), Color(1.0, 0.88, 0.7), 0.75, 1.3)
	rat_home = rat.transform
	vince_hot = hot(rat, Vector3(-2.1, 1.33, 0.12), Vector3(0.4, 0.36, 0.34), "walk", func(): return "TALK TO VINCE" if not picking else "TAKE %s INSTEAD" % Hud.money(skip_cash()), func(): return "He owns the bar. And you." if not picking else "Nothing you like? Take the money.", talk)
	suitcase = prop("vintage_suitcase", Vector3(-2.06, 1.06, 1.34), 0.62, 90)
	suit_hot = hot(suitcase, Vector3(-2.08, 1.24, 1.34), Vector3(0.36, 0.44, 0.5), "walk", func(): return "SHOW ME SOMETHING ELSE  %s" % ("free" if g.reroll_price() == 0 else Hud.money(g.reroll_price())), func(): return "Vince packs these away and takes out three others.", reroll)
	note3("FOR SALE", Vector3(-2.19, 1.40, 1.34), 90, 0.30, 0.085, 100, hud.f40)
	omni(Vector3(-1.6, 1.7, 1.35), Color(1.0, 0.86, 0.66), 0.7, 1.3)
	# goods
	var zs := { "beer": 0.86, "vodka": 0.63, "smokes": 0.44, "cigar": -0.2, "lime": -0.4 }
	for k in zs:
		var n := Node3D.new()
		n.position = Vector3(-1.75, 1.06, zs[k])
		add_child(n)
		match k:
			"beer":
				paint(prop("glassware:Chop", Vector3.ZERO, 1.0, 180, n), glass(Color(0.9, 0.9, 0.85), 0.3))
				cyl(Vector3(0.0, 0.066, 0.012), 0.047, 0.115, mat(Color(0.9, 0.5, 0.08), 0.2), n)
				cyl(Vector3(0.0, 0.137, 0.012), 0.05, 0.03, mat(Color(0.98, 0.94, 0.85), 0.9), n)
			"vodka":
				paint(prop("shot", Vector3.ZERO, 1.0, 0, n), glass(Color(0.85, 0.92, 1.0), 0.4))
				var b := prop("glassware:BotellaWiskey", Vector3(-0.13, 0, 0.04), 0.95, 0, n)
				paint(b, glass(Color(0.7, 0.85, 0.95), 0.4))
				box(Vector3(-0.088, 0.09, 0.04), Vector3(0.002, 0.08, 0.055), mat(Color(0.8, 0.12, 0.1)), n)
			"smokes":
				prop("cigarette_pack", Vector3.ZERO, 1.5, 70, n)
			"cigar":
				prop("cigarette_case", Vector3(-0.02, 0, 0), 0.9, 90, n)
				var c := cyl(Vector3(0.05, 0.016, 0), 0.013, 0.15, mat(Color(0.3, 0.15, 0.07), 0.9), n)
				c.rotation.x = PI / 2
				var c2 := cyl(Vector3(0.05, 0.016, 0.03), 0.0138, 0.018, mat(Color(0.85, 0.6, 0.15), 0.4, 0.5), n)
				c2.rotation.x = PI / 2
			"lime":
				prop("food_lime_01", Vector3(0, 0, 0.02), 1.15, 0, n)
				prop("food_lime_01", Vector3(0.02, 0, -0.06), 1.0, 80, n)
		goods[k] = n
		var tag := note3("", Vector3(-1.632, 1.095, zs[k]), 90, 0.085, 0.045, 70, hud.hand)
		price_tags[k] = tag
		hot(n, n.position + Vector3(0, 0.09, 0), Vector3(0.2, 0.22, 0.17), "walk", func(): return "%s  %s" % [GOODS[k][0], Hud.money(g.price(k))], func(): return good_desc(k), func(): buy(k))
	var reg := prop("CashRegister_01", Vector3(-1.93, 1.06, -0.92), 0.85, 62)
	box(Vector3(-1.93, 1.066, -0.92), Vector3(0.6, 0.012, 0.62), mat(Color(0.75, 0.12, 0.1), 0.9))
	till_sign = note3("PAY HERE", Vector3(-1.93, 1.80, -0.92), 62, 0.46, 0.24, 128, hud.f40)
	till_sign.position.y = 0.04
	till_label = Label3D.new()
	till_label.font = hud.hand
	till_label.font_size = 150
	till_label.pixel_size = 0.0005
	till_label.outline_size = 0
	till_label.position = Vector3(0, -0.055, 0.002)
	till_sign.get_parent().add_child(till_label)
	for sx in [-0.18, 0.18]:
		cyl(Vector3(sx, 0.52, 0), 0.002, 0.82, mat(Color(0.2, 0.16, 0.12), 1.0), till_sign.get_parent())
	till_light = omni(Vector3(-1.6, 1.85, -0.75), Color(1.0, 0.75, 0.35), 1.0, 1.5)
	drawer = reg.find_child("*drawer*", true, false)
	if drawer:
		drawer_z = drawer.position.z
	till_hot = hot(reg, Vector3(-1.9, 1.45, -0.92), Vector3(0.75, 1.1, 0.75), "walk", func(): return ("THE TILL  -  %s LEFT TO PAY" % Hud.money(g.debt)) if g.debt > 0 else "END THE NIGHT", func(): return pay_desc(), pay)

func build_still() -> void:
	var stove := prop("barrel_stove", Vector3(2.15, 0, 0.42), 1.0, -90)
	pot = prop("brass_pot_01", Vector3(2.15, 0.84, 0.42), 1.35, 0)
	solid(Vector3(2.2, 1, 0.05), Vector3(0.75, 2, 1.4))
	var cop := mat(Color(0.85, 0.42, 0.22), 0.3, 0.75)
	cyl(Vector3(2.15, 1.27, 0.42), 0.17, 0.12, cop, self, 0.04)
	var coil: Node3D = load("res://assets/models/coil.glb").instantiate()
	coil.position = Vector3(2.15, 0.62, -0.33)
	coil.rotation.y = deg_to_rad(90)
	add_child(coil)
	paint(coil, cop)
	var tub := prop("wooden_bucket_01", Vector3(2.15, 0.36, -0.33), 1.25, 0)
	tub.position.y = 0.3
	box(Vector3(2.15, 0.15, -0.33), Vector3(0.5, 0.3, 0.5), mat(Color(0.7, 0.5, 0.4), 0.8, 0, "wood_table_worn", 1.4))
	var jug := prop("jug_01", Vector3(1.78, 0.0, -0.33), 1.25, 90)
	fire_light = omni(Vector3(1.72, 0.45, 0.42), Color(1.0, 0.42, 0.1), 1.6, 2.2)
	omni(Vector3(1.6, 2.2, -0.1), Color(1.0, 0.82, 0.6), 1.5, 3.2, true)
	box(Vector3(2.55, 1.40, -0.2), Vector3(0.24, 0.03, 1.5), mat(Color(0.9, 0.65, 0.45), 0.6, 0, "wood_table_worn", 1.4))
	still_fx.append(smoke_fx(Vector3(2.15, 1.35, 0.42), 10, 0.35, 0.16, 0.22))
	drops = CPUParticles3D.new()
	drops.amount = 2
	drops.lifetime = 0.5
	drops.gravity = Vector3(0, -3, 0)
	drops.initial_velocity_max = 0.0
	var sp := SphereMesh.new()
	sp.radius = 0.009
	sp.height = 0.022
	sp.radial_segments = 6
	sp.rings = 3
	sp.material = glow(Color(0.75, 0.9, 1.0), 0.6)
	drops.mesh = sp
	drops.position = Vector3(1.77, 0.56, -0.18)
	add_child(drops)
	tarp = Node3D.new()
	add_child(tarp)
	var tm: Node3D = load("res://assets/models/tarp.glb").instantiate()
	tarp.add_child(tm)
	tm.scale = Vector3(1.0, 1.06, 1.0)
	var cloth := mat(Color(0.75, 0.68, 0.55), 1.0, 0, "hessian_230", 2.2, true)
	cloth.cull_mode = BaseMaterial3D.CULL_DISABLED
	cloth.uv1_world_triplanar = false
	paint(tm, cloth)
	tarp.position = Vector3(2.15, 0.0, 0.05)
	tarp_home = tarp.transform
	var th := hot(tarp, Vector3(2.1, 0.7, 0.05), Vector3(1.0, 1.5, 1.6), "walk", func(): return "SOMETHING UNDER A SHEET", func(): return "Click to pull it off." if g.night >= 2 else "Tied down. Tomorrow.", pull_still)
	th.area.collision_layer = 16
	var still_tx := func(): return "Next bottle %d%%.  %d more tonight." % [int(g.drip * 100), g.mash] if g.mash > 0 else "Empty. It fills up tomorrow."
	hot(stove, Vector3(2.15, 0.7, 0.42), Vector3(0.6, 1.4, 0.6), "walk", func(): return "YOUR STILL", still_tx, func(): hud.note(still_tx.call()))["still"] = true
	still_jug = jug
	hot(jug, Vector3(2.0, 0.4, -0.33), Vector3(0.7, 0.9, 0.6), "walk", func(): return "YOUR STILL", still_tx, func(): hud.note(still_tx.call()))["still"] = true
	hot(null, Vector3(2.45, 1.58, -0.2), Vector3(0.3, 0.4, 1.5), "walk", func(): return "TAKE A BOTTLE" if g.bottles.size() > 0 and carry == null else ("PUT IT BACK" if carry else "EMPTY SHELF"), func(): return "Moonshine. Drink it, or give it to somebody." if g.bottles.size() > 0 else "Bottles from the still end up here.", take_bottle)["still"] = true

# ---------------------------------------------------------------- roulette and secrets

const RUN := "user://run.dat"
const TV := ["He has been spinning since 1987. We are all very proud.", "That is my cousin. Nine hours. He is winning.", "I put my nephew's college in this. He is not going to college.", "I feel attacked by my own TV.", "My law firm. We lost every case. We still got paid."]

func build_extras() -> void:
	add_child(rou)
	rou.position = Vector3(1.75, 0, 2.95)
	rou.rotation.y = -PI / 2
	rou.setup(self)
	var rh := hot(null, Vector3(1.7, 0.6, 2.95), Vector3(1.1, 1.2, 1.9), "walk", func(): return "PLAY ROULETTE" if g.roulette_open() else "ANOTHER SHEET", func(): return ("%d spins left tonight" % g.balls) if g.roulette_open() else ("Click to pull it off." if g.night >= 3 else "Something round under it. Night 3."), func():
		if g.roulette_open():
			sit_roulette()
		else:
			pull_table())
	rh.area.collision_layer = 8
	# TV
	tv_light = omni(Vector3(1.95, 1.95, 3.0), Color(0.6, 0.8, 1.0), 0.0, 2.0)
	tv_label = text3("", Vector3(2.04, 2.26, 3.0), -90, 50, Color(0.7, 0.9, 1.4), 0.0011, hud.f40)
	tv_label.shaded = false
	hot(null, Vector3(2.25, 1.95, 3.0), Vector3(0.5, 0.45, 0.55), "walk", func(): return "OLD TV", func(): return "Click to change the channel.", func():
		tv_on = true
		tv.show_channel(tv_i)
		tv_screen.visible = true
		tv_label.text = "CH %d  %s" % [tv_i % TV.size() + 1, TvShow.NAMES[tv_i % TV.size()]]
		play("click", -6, 0.7)
		bark(TV[tv_i % TV.size()])
		tv_i += 1)
	add_child(tv)
	tv.setup(hud.f40)
	tv.play = play
	tv_screen = MeshInstance3D.new()
	var tq := QuadMesh.new()
	tq.size = Vector2(0.298, 0.226)
	tv_screen.mesh = tq
	var tmat := StandardMaterial3D.new()
	tmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	tmat.albedo_texture = tv.get_texture()
	tv_screen.material_override = tmat
	tv_screen.position = TV_POS
	tv_screen.rotation.y = -PI / 2
	tv_screen.visible = false
	add_child(tv_screen)
	# the deed: five pieces, one for every time you walk out
	box(Vector3(-0.86, 2.24, -1.455), Vector3(0.66, 0.42, 0.02), mat(Color(0.7, 0.45, 0.3), 0.6, 0, "wood_table_worn", 1.5))
	box(Vector3(-0.86, 2.24, -1.443), Vector3(0.6, 0.36, 0.004), mat(Color(0.08, 0.06, 0.05), 1.0))
	for i in 5:
		var pc := Node3D.new()
		pc.position = Vector3(-1.1 + i * 0.12, 2.24, -1.436)
		pc.rotation.z = [0.02, -0.03, 0.025, -0.015, 0.03][i]
		add_child(pc)
		box(Vector3.ZERO, Vector3(0.114, 0.33, 0.004), mat(Color(0.93, 0.84, 0.62), 1.0, 0, "plastered_wall_03", 1.5), pc)
		var dl := Label3D.new()
		dl.text = ["D", "E", "E", "D", "*"][i]
		dl.font = hud.title_font
		dl.font_size = 100
		dl.pixel_size = 0.001
		dl.outline_size = 0
		dl.modulate = Color(0.35, 0.08, 0.05)
		dl.position = Vector3(0, 0.03, 0.004)
		pc.add_child(dl)
		deed.append(pc)
	hot(null, Vector3(-0.86, 2.24, -1.42), Vector3(0.66, 0.42, 0.06), "walk", func(): return "DEED TO THE BAR  %d OF %d" % [mini(int(save.asc), 5), Rules.PIECES], func(): return "Walk out after night 5 to win a piece.\nAll five pieces and the bar is yours.", func(): bark("Do not look at that. It is sentimental. And legally binding."))
	# clock shows the real time
	hot(null, Vector3(2.4, 1.1, 1.45), Vector3(0.5, 2.1, 0.6), "walk", func(): return "GRANDFATHER CLOCK", func(): return "It is always right. That is the scary part.", func():
		var n := Time.get_time_dict_from_system()
		play("lever", -10, 0.5)
		var c := "Go to sleep." if n.hour < 6 else ("Early for a drink." if n.hour < 12 else ("Someone thinks you are at work." if n.hour < 18 else "Good hour for bad ideas."))
		bark("%02d:%02d. %s" % [n.hour, n.minute, c], "CLOCK"))
	guest_hot = hot(null, Vector3(-1.95, 0.85, 3.5), Vector3(0.8, 0.95, 0.9), "walk", func(): return Rules.GUESTS[g.guest.id][0] if g.guest.size() > 0 else "THE SOFA", func(): return ("Click to hear the deal." if not g.guest.done else "Nothing more tonight.") if g.guest.size() > 0 else "Somebody will sit here later. They always do.", meet_guest)
	# the blackboard: what is special tonight
	prop("standing_chalkboard_01", Vector3(0.98, 0, -0.62), 0.72, -12)
	solid(Vector3(0.98, 0.5, -0.66), Vector3(0.6, 1.0, 0.4))
	board_l = text3("", Vector3(0.98, 0.72, -0.47), -12, 60, Color(0.86, 0.85, 0.80), 0.0009, hud.hand)
	board_l.rotation.x = -0.2
	board_l.line_spacing = -8
	hot(null, Vector3(0.98, 0.6, -0.55), Vector3(0.6, 1.0, 0.3), "walk", func(): return "TONIGHT", func(): return board_text(), func(): pass)
	# the radio
	prop("boombox", Vector3(1.45, 0.70, -1.12), 0.55, -12)
	hot(null, Vector3(1.45, 0.86, -1.1), Vector3(0.45, 0.36, 0.3), "walk", func(): return "RADIO", func(): return "Click: turn it off." if radio_on and music.playing else "Click: next record.", use_radio)
	# darts
	hot(null, Vector3(-1.45, 1.55, -1.42), Vector3(0.5, 0.5, 0.08), "walk", func(): return "DARTS", func(): return "%d left tonight. Bullseye pays." % (3 - dart_n) if dart_n < 3 else "No darts left tonight.", throw_dart)
	# nephew
	nephew_hot = hot(nephew, Vector3(-9, 0.1, 0), Vector3(0.5, 0.35, 0.5), "walk", func(): return "VINCE'S NEPHEW", func(): return "Fast. Catch him." if not nephew_caught else "He has nothing left.", catch_nephew)

func throw_dart() -> void:
	if dart_n >= 3:
		await_guard("Vince brings the darts back tomorrow.")
		return
	dart_n += 1
	var d := Node3D.new()
	add_child(d)
	cyl(Vector3(0, 0, 0.035), 0.004, 0.07, mat(Color(0.8, 0.65, 0.3), 0.3, 0.7), d).rotation.x = PI / 2
	cyl(Vector3(0, 0, 0.09), 0.012, 0.045, mat([Color(0.8, 0.1, 0.1), Color(0.1, 0.4, 0.8), Color(0.9, 0.8, 0.2)][dart_n - 1], 0.8), d, 0.002).rotation.x = -PI / 2
	d.position = cam.global_position - cam.global_basis.z * 0.3 - cam.global_basis.y * 0.12
	var spread := 0.09 + 0.012 * g.drunk
	var off := Vector2(g.rng.randfn(0, spread), g.rng.randfn(0, spread))
	var hit := Vector3(-1.45 + off.x, 1.55 + off.y, -1.39)
	darts.append(d)
	play("whoosh", -14, 1.6)
	var tw := create_tween()
	tw.tween_property(d, "position", hit, 0.22)
	await tw.finished
	play("dart", -4)
	if off.length() < 0.028:
		var prize := roundf(10 * g.night_scale())
		g.cash += prize
		hud.bump()
		play("payout", -8)
		bark("Bullseye?! That was MY lucky wall. Fine. %s." % Hud.money(prize))
	elif off.length() > 0.225:
		bark("You missed the wall? You hit the wall. You missed the BOARD.")
	else:
		chat(["Close. To something.", "My nephew throws better. He has no thumbs.", "That is a number. Probably."][randi() % 3])

func knock() -> void:
	knocks += 1
	play("knock", -4)
	if knocks == 7:
		g.cigs += 1
		bark("...occupied. Take this and go away.  (+1 smoke)", "THE DOOR")
	elif knocks > 7:
		bark("I said OCCUPIED.", "THE DOOR")
	elif knocks == 4:
		bark("...", "THE DOOR")

func catch_nephew() -> void:
	if nephew_caught:
		return
	nephew_caught = true
	play("squeak2", -8, 1.5)
	g.cash += roundf(4 * g.night_scale())
	play("coin1", -6)
	hud.bump()
	bark("Hey! He dropped %s. That is his college money. He is not going." % Hud.money(4 * g.night_scale()))

# ---------------------------------------------------------------- menus

func build_title() -> void:
	title_ui.size = Vector2(640, 360)
	title_ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.root.add_child(title_ui)
	# a handbill on the left, the bar stays visible on the right
	hud.paper(Rect2(36, 20, 214, 320), title_ui)
	hud.rule(Rect2(44, 27, 198, 2), title_ui)
	hud.rule(Rect2(44, 31, 198, 1), title_ui)
	for w in [["LAST", 36], ["CALL", 72]]:
		var a := hud.label(44, Hud.INK, hud.title_font)
		a.text = w[0]
		hud.put(a, Rect2(36, w[1], 214, 44), title_ui, HORIZONTAL_ALIGNMENT_CENTER)
	hud.cut("rat", Rect2(78, 122, 130, 48), title_ui)
	var b := hud.label(12, Hud.INK)
	b.text = "You owe money to a rat."
	hud.put(b, Rect2(36, 172, 214, 18), title_ui, HORIZONTAL_ALIGNMENT_CENTER)
	level_l = hud.label(11, Hud.RED)
	hud.put(level_l, Rect2(40, 187, 206, 18), title_ui, HORIZONTAL_ALIGNMENT_CENTER)
	cont_btn = hud.button("Continue", continue_run)
	hud.put(cont_btn, Rect2(78, 208, 130, 18), title_ui)
	hud.put(hud.button("New run", func(): panels.open_board("who")), Rect2(78, 229, 130, 18), title_ui)
	hud.put(hud.button("Cheese board", func(): panels.open_board("up")), Rect2(78, 250, 130, 18), title_ui)
	hud.put(hud.button("Settings", toggle_pause), Rect2(78, 271, 130, 18), title_ui)
	hud.put(hud.button("Leave", func(): get_tree().quit()), Rect2(78, 292, 130, 18), title_ui)
	var d := hud.label(10, Hud.FADED)
	d.name = "best"
	hud.put(d, Rect2(36, 317, 214, 16), title_ui, HORIZONTAL_ALIGNMENT_CENTER)
	title_refresh()

func title_refresh() -> void:
	cont_btn.visible = FileAccess.file_exists(RUN)
	show_deed()
	level_l.text = "You own the bar." if save.owner else ("Deed %d of 5.  %s" % [int(save.asc), Rules.LEVELS[mini(int(save.asc), 4)]] if int(save.asc) > 0 else "")
	var s := ""
	if int(save.best) > 0:
		s = "best: night %d" % int(save.best)
	if float(save.get("top", 0)) > 0:
		s += ",  %s in one spin" % Hud.money(float(save.top))
	title_ui.get_node("best").text = s

func build_pause() -> void:
	pause_ui.size = Vector2(640, 360)
	hud.root.add_child(pause_ui)
	var bg := ColorRect.new()
	bg.color = Color(0.03, 0.02, 0.018, 0.72)
	hud.put(bg, Rect2(0, 0, 640, 360), pause_ui)
	hud.paper(Rect2(150, 14, 340, 332), pause_ui)
	hud.rule(Rect2(158, 21, 324, 2), pause_ui)
	hud.rule(Rect2(158, 25, 324, 1), pause_ui)
	var a := hud.label(26, Hud.INK, hud.title_font)
	a.text = "Settings"
	hud.put(a, Rect2(0, 34, 640, 36), pause_ui, HORIZONTAL_ALIGNMENT_CENTER)
	var y := 84
	for o in [["master", "All sound"], ["sfx", "Effects"], ["music", "Radio"], ["mouse", "Mouse speed"]]:
		var key: String = o[0]
		var l := hud.label(20, Hud.INK)
		l.text = o[1]
		hud.put(l, Rect2(170, y, 110, 22), pause_ui)
		var v := hud.label(20, Hud.INK)
		v.text = "%d%%" % int(round(cfg[key] * 100))
		hud.put(v, Rect2(444, y, 50, 22), pause_ui)
		var s := HSlider.new()
		s.max_value = 1.0
		s.step = 0.05
		s.focus_mode = Control.FOCUS_NONE
		s.value = cfg[key]
		var bar := StyleBoxFlat.new()
		bar.bg_color = Color("cbbd9b")
		bar.content_margin_top = 5
		bar.content_margin_bottom = 5
		bar.set_corner_radius_all(3)
		var fill: StyleBoxFlat = bar.duplicate()
		fill.bg_color = Hud.INK
		s.add_theme_stylebox_override("slider", bar)
		s.add_theme_stylebox_override("grabber_area", fill)
		s.add_theme_stylebox_override("grabber_area_highlight", fill)
		hud.put(s, Rect2(284, y - 3, 150, 22), pause_ui)
		s.value_changed.connect(func(x):
			cfg[key] = x
			v.text = "%d%%" % int(round(x * 100))
			apply_cfg())
		s.drag_ended.connect(func(_c):
			play("coin1", -8)
			store_save())
		y += 28
	gfx_btn = hud.button("", func():
		cfg.gfx = (int(cfg.gfx) + 1) % 3
		apply_cfg()
		store_save())
	hud.put(gfx_btn, Rect2(170, 206, 145, 24), pause_ui)
	full_btn = hud.button("", func():
		cfg.full = not cfg.full
		apply_cfg(true)
		store_save())
	hud.put(full_btn, Rect2(325, 206, 145, 24), pause_ui)
	vince_btn = hud.button("", func():
		cfg.vince = (int(cfg.vince) + 1) % 3
		apply_cfg()
		store_save())
	hud.put(vince_btn, Rect2(170, 236, 300, 24), pause_ui)
	hud.put(hud.button("Back", toggle_pause), Rect2(170, 270, 300, 28), pause_ui)
	hud.put(hud.button("Quit game", func(): get_tree().quit()), Rect2(170, 304, 300, 28), pause_ui)
	pause_ui.hide()
	apply_cfg(true)

func apply_cfg(window := false) -> void:
	for i in 3:
		var v: float = cfg[["master", "sfx", "music"][i]]
		AudioServer.set_bus_volume_db(i, linear_to_db(maxf(v * v, 0.00001)))
		AudioServer.set_bus_mute(i, v <= 0.0)
	player.sens = lerpf(0.0006, 0.0042, cfg.mouse)
	var q := int(cfg.gfx)
	env.ssao_enabled = q >= 1
	env.volumetric_fog_enabled = q >= 2
	env.glow_enabled = true
	get_viewport().msaa_3d = [Viewport.MSAA_DISABLED, Viewport.MSAA_2X, Viewport.MSAA_4X][q]
	get_viewport().scaling_3d_scale = [0.75, 1.0, 1.0][q]
	RenderingServer.positional_soft_shadow_filter_set_quality([RenderingServer.SHADOW_QUALITY_HARD, RenderingServer.SHADOW_QUALITY_SOFT_LOW, RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM][q])
	gfx_btn.text = "Graphics: " + ["low", "medium", "high"][q]
	vince_btn.text = "Vince talks: " + ["only when you ask", "a little", "a lot"][int(cfg.vince)]
	full_btn.text = "Full screen: " + ("on" if cfg.full else "off")
	if window and not auto:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if cfg.full else DisplayServer.WINDOW_MODE_MAXIMIZED)

## If the game runs badly at the start, it lowers the graphics by itself.
func watch_fps(dt: float) -> void:
	if fps_n >= 2 or auto or pause_ui.visible or not DisplayServer.window_is_focused():
		return
	fps_wait -= dt
	if fps_wait > 0:
		return
	fps_t += dt
	if fps_t > 5.0:
		fps_t = 0.0
		fps_n += 1
		if Engine.get_frames_per_second() < 50 and int(cfg.gfx) > 0:
			cfg.gfx = int(cfg.gfx) - 1
			apply_cfg()
			store_save()
			fps_wait = 2.0

func toggle_pause() -> void:
	pause_ui.visible = not pause_ui.visible

# ---------------------------------------------------------------- flow

func set_view(v: String, time := 0.55) -> void:
	view = v
	if cam_tw:
		cam_tw.kill()
	if v == "walk":
		walk_from = cam.global_transform
		walk_fov = cam.fov
		walk_t = 0.0 if time > 0 else 1.0
		cam_tw = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
		cam_tw.tween_property(self, "walk_t", 1.0, maxf(time, 0.01))
		return
	var d: Array = VIEWS[v]
	var tr := Transform3D(Basis.IDENTITY, d[0]).looking_at(d[1])
	if time <= 0:
		cam.transform = tr
		cam.fov = d[2]
		return
	cam_tw = create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	cam_tw.tween_property(cam, "position", d[0], time)
	cam_tw.tween_property(cam, "quaternion", tr.basis.get_rotation_quaternion(), time)
	cam_tw.tween_property(cam, "fov", d[2], time)

func sit_down() -> void:
	if busy or picking or not in_run or view != "walk":
		return
	play("creak", -12)
	set_view("machine")

func sit_roulette() -> void:
	if busy or picking or not in_run or view != "walk":
		return
	play("creak", -12)
	set_view("roulette", 0.8)
	rou.sit()

func stand_up() -> void:
	if busy or not view in ["machine", "roulette"]:
		return
	leave_seat()
	play("creak", -14, 1.1)

func leave_seat() -> void:
	if view == "roulette":
		rou.leave()
		player.place(Vector3(0.7, 0.02, 2.95), -PI / 2)
	else:
		player.place(Vector3(0, 0.02, 0.15), 0.0)
	set_view("walk")

func to_vince() -> void:
	if view != "walk":
		leave_seat()
	player.face(Vector3(-2.0, 1.38, 0.12))

func vince(text: String) -> void:
	await hud.say("VINCE", text)

func bark(text: String, who := "VINCE") -> void:
	hud.bark(text, who)
	if who == "VINCE":
		squeak()

## Small talk nobody asked for. Rare on purpose, and off if the player wants.
func chat(text: String, chance := 1.0) -> void:
	if int(cfg.vince) == 0 or g.asleep or hud.bark_t > 0.0 or randf() > chance * (1.0 if int(cfg.vince) == 2 else 0.5) or t < chat_wait:
		return
	chat_wait = t + (12.0 if int(cfg.vince) == 2 else 40.0)
	bark(text)

func save_run() -> void:
	if auto:
		return
	var f := FileAccess.open(RUN, FileAccess.WRITE)
	if f:
		f.store_var({ "g": g.dump(), "cheese": run_cheese })

func drop_run() -> void:
	if FileAccess.file_exists(RUN) and not auto:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(RUN))

func continue_run() -> void:
	var f := FileAccess.open(RUN, FileAccess.READ)
	var d = f.get_var() if f else null
	if f:
		f.close()
	if not d is Dictionary:
		drop_run()
		title_refresh()
		return
	title_ui.hide()
	g = Rules.new()
	g.rng.randomize()
	g.restore(d.g)
	run_cheese = int(d.cheese)
	hud.g = g
	hud.shown_cash = g.cash
	reset_night_things()
	in_run = true
	refresh()
	hud.stats.show()
	player.place(Vector3(-0.35, 0.02, 0.9), 0.5)
	set_view("walk", 1.2)
	await wait(1.2)
	hud.night_card("Night %d" % g.night, [["Still owed: %s" % Hud.money(g.debt), Hud.CREAM]])
	show_guest(false)
	busy = false

func reset_night_things() -> void:
	dart_n = 0
	nephew_caught = false
	till_rang = false
	for d in darts:
		d.queue_free()
	darts.clear()

const SONGS := ["r_muscle", "r_coffee", "r_perfect", "r_tomcat", "r_saloon", "r_london", "r_kingporter", "r_shreveport"]
const SONG_NAMES := { "r_muscle": "Fats Waller - Muscle Shoals Blues, 1922", "r_coffee": "somebody at the piano", "r_perfect": "Jelly Roll Morton - Perfect Rag, 1924", "r_tomcat": "King Oliver and Jelly Roll Morton - Tom Cat, 1924", "r_saloon": "somebody drunk at the piano", "r_london": "Jelly Roll Morton - London Blues, 1924", "r_kingporter": "King Oliver and Jelly Roll Morton - King Porter, 1924", "r_shreveport": "Jelly Roll Morton - Shreveport Stomp, 1924" }

## Shuffled, never the same record twice in a row, and it stays quiet for a while after each one.
func radio(dt: float) -> void:
	if not radio_on or music.playing or not in_run:
		return
	radio_gap -= dt
	if radio_gap <= 0.0:
		next_song()

func next_song() -> void:
	if radio_i >= radio_list.size():
		var last: String = radio_list[-1] if radio_list.size() > 0 else ""
		radio_list = SONGS.duplicate()
		radio_list.shuffle()
		if radio_list[0] == last:
			radio_list.push_back(radio_list.pop_front())
		radio_i = 0
	var n: String = radio_list[radio_i]
	radio_i += 1
	music.stream = load("res://assets/sfx/%s.ogg" % n)
	music.volume_db = -30.0
	music.play()
	create_tween().tween_property(music, "volume_db", -17.0, 3.0)
	radio_gap = 60.0

func use_radio() -> void:
	play("click", -6, 0.8)
	if radio_on and music.playing:
		radio_on = false
		music.stop()
		hud.note("Radio off.")
	else:
		radio_on = true
		next_song()
		hud.note(SONG_NAMES[radio_list[radio_i - 1]], 4.5)

func start_run() -> void:
	drop_run()
	drop_bottle()
	win_run = 0
	radio_gap = 4.0
	title_ui.hide()
	g = Rules.new()
	g.rng.randomize()
	g.setup(mini(int(save.asc), 4), save.perks, save.kit)
	hud.g = g
	hud.shown_cash = g.cash
	run_cheese = 0
	tried_smoke_hint = false
	if save.keep != "":
		g.trinkets.append(save.keep)
		save.keep = ""
		store_save()
	in_run = true
	knocks = 0
	dart_n = 0
	nephew_caught = false
	new_sym = -1
	said.clear()
	show_guest(false)
	late_told = false
	for ic in pay_icons:
		ic.scale = Vector3.ONE
	rou.hist.clear()
	rou.info.text = ""
	rou.last.clear()
	g.start_night()
	reset_night_things()
	save_run()
	refresh()
	hud.stats.show()
	player.place(Vector3(-0.35, 0.02, 0.9), 0.5)
	player.face(Vector3(-2.0, 1.38, 0.12), 0.01)
	set_view("walk", 1.3)
	await wait(1.3)
	var lv := mini(int(save.asc), 4)
	if save.owner:
		await vince("Welcome back, boss. You still owe me %s, boss." % Hud.money(g.debt))
	elif lv > 0:
		await vince("You again. %d of 5 pieces of my deed. New rule: %s." % [lv, Rules.LEVELS[lv].to_lower()])
	else:
		await vince("You owe me %s. I want it before last call. The machine is there. The till is here. That is the whole job." % Hud.money(g.debt))
	if xmas:
		g.cigs += 1
	night_news()
	led_t = "PULL ME"
	hud.bark_hint("WASD and mouse. Click to use things.")
	busy = false

## Everything new tonight on one card. Nobody has to click through it.
func night_news() -> void:
	new_sym = Rules.FROM.find(g.night) if g.night > 1 else -1
	for ic in pay_icons:
		ic.scale = Vector3.ONE
	var rows := [["You owe %s" % Hud.money(g.debt), Hud.CREAM]]
	if g.night == 1 and int(save.asc) == 0 and not save.owner:
		rows.append(["Three in a row pays. Three rats steal.", Hud.CREAM])
	if xmas and g.night == 1:
		rows.append(["Merry Christmas. +1 smoke", Hud.CREAM])
	if g.event != "":
		rows.append([Rules.EVENTS[g.event][0].capitalize() + ":", Hud.GOLD])
		rows.append([Rules.EVENTS[g.event][1], Hud.CREAM])
	if new_sym >= 0:
		rows.append([{ Rules.HAT: "New: the SUN counts as anything.", Rules.DUCK: "New: two DUCKS give a free spin.", Rules.WATCH: "New: a WATCH in view adds +1x.", Rules.CUP: "New: the CROWN. The biggest prize." }[new_sym], Color("8fd0ff")])
	if g.night == 2 and not g.still_open() or g.night == 3 and not g.roulette_open():
		rows.append(["There is something under the sheet.", Hud.CREAM])
	hud.night_card("Night %d" % g.night, rows)

func next_night() -> void:
	g.start_night()
	tarp_moving = false
	save_run()
	reset_night_things()
	show_guest(false)
	refresh()
	night_news()
	till_rang = false
	busy = false

func pull_sheet(sheet: Node3D, look: Vector3, off: Vector3) -> void:
	sheet.visible = true
	player.face(look, 0.8)
	await wait(0.9)
	play("whoosh", -6)
	var home := sheet.transform
	var tw := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(sheet, "position", home.origin + off, 1.1)
	tw.tween_property(sheet, "rotation", Vector3(-0.9, 0.3, 0.4), 1.1)
	tw.tween_property(sheet, "scale", Vector3(0.7, 0.25, 0.5), 1.1)
	await tw.finished
	sheet.visible = false
	sheet.transform = home

func pull_still() -> void:
	if busy or tarp_moving:
		return
	if g.night < 2:
		await_guard("It is tied down. Tomorrow.")
		return
	busy = true
	tarp_moving = true
	await pull_sheet(tarp, Vector3(2.15, 0.9, 0.05), Vector3(-0.2, 1.7, 1.6))
	tarp_moving = false
	g.uncovered.append("still")
	save_run()
	refresh()
	hud.note("A still. It works by itself. Take the bottles from the shelf.", 7.0)
	busy = false

func pull_table() -> void:
	if busy or tarp_moving:
		return
	if g.night < 3:
		await_guard("It is tied down. Night 3.")
		return
	busy = true
	tarp_moving = true
	await pull_sheet(rou.cover, Vector3(1.75, 0.8, 2.95), Vector3(0.0, 1.5, 0.3))
	tarp_moving = false
	g.uncovered.append("table")
	save_run()
	refresh()
	hud.note("ROULETTE. %d spins a night. RAT is the zero." % g.balls, 7.0)
	busy = false

# ---------------------------------------------------------------- people on the sofa

const GUEST_PROP := { "duck": ["rubber_duck_toy", 50], "head": ["marble_bust_01", 90], "horse": ["horse_head", 90], "gnome": ["garden_gnome", 90], "lion": ["lion_head", 90], "bull": ["bull_head", 90], "elephant": ["carved_wooden_elephant", 145] }

func bounds(n: Node3D) -> AABB:
	var out := AABB()
	var first := true
	for c in n.find_children("*", "MeshInstance3D", true, false):
		var b: AABB = n.global_transform.affine_inverse() * c.global_transform * c.get_aabb()
		out = b if first else out.merge(b)
		first = false
	return out

func show_guest(arrive := true) -> void:
	if guest_node:
		guest_node.queue_free()
		guest_node = null
	if g.guest.is_empty() or not in_run:
		return
	var gp: Array = GUEST_PROP[g.guest.id]
	guest_node = Node3D.new()
	add_child(guest_node)
	var p := prop(gp[0], Vector3.ZERO, 1.0, gp[1], guest_node)
	var b := bounds(guest_node)
	p.scale = Vector3.ONE * (0.72 / maxf(b.size.y, maxf(b.size.x, b.size.z) * 0.75))
	b = bounds(guest_node)
	p.position -= Vector3(b.get_center().x, b.position.y, b.get_center().z)
	guest_node.position = Vector3(-2.02, 0.44, 3.5)
	shine(guest_node, hl_idle)
	guest_hot.node = guest_node
	if arrive:
		play("creak", -10, 0.9)
		play("coin9", -12, 0.7)
		var s := guest_node.scale
		guest_node.scale = s * 0.05
		create_tween().tween_property(guest_node, "scale", s, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		hud.note("%s sat down on the sofa." % Rules.GUESTS[g.guest.id][0], 4.5)

func meet_guest() -> void:
	if busy or g.guest.is_empty() or picking:
		return
	busy = true
	player.face(Vector3(-2.0, 0.85, 3.5))
	var gd: Array = Rules.GUESTS[g.guest.id]
	if g.guest.done:
		hud.note("%s has nothing more for you." % gd[0])
		busy = false
		return
	if g.guest.id == "bull":
		await hud.say(gd[0], "%s\nBring him a bottle in your hand. He pays three times the price." % gd[2][g.guest.line])
		busy = false
		return
	var d := g.guest_deal()
	var r := await hud.ask(gd[0], "%s\n%s" % [gd[2][g.guest.line], d[0]], ["NO", d[1]] if d[2] else ["NO", "CAN NOT:  " + d[1]])
	if r == 1:
		if d[2]:
			var had: String = g.guest.x if g.guest.id == "gnome" else ""
			hud.note(g.take_deal(), 5.0)
			if had != "":
				found(had)
			play("register", -8)
			hud.bump()
			save_run()
		else:
			play("click", -4, 0.6)
	refresh()
	busy = false

func wait(s: float) -> void:
	await get_tree().create_timer(s * (0.5 if auto else (0.45 if fast else 1.0))).timeout

func pull() -> void:
	if busy or not in_run:
		return
	if view != "machine":
		if hovered == sit:
			sit_down()
		return
	if g.spins <= 0:
		play("click", -4, 0.7)
		led_t = "NO SPINS"
		return
	busy = true
	clear_lines()
	play("lever", -3)
	var tw := create_tween()
	tw.tween_property(lever, "rotation:x", 1.35, 0.32).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_callback(func(): shake = 0.35)
	tw.tween_property(lever, "rotation:x", 0.0, 0.8).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	set_view("spin", 0.9)
	fast = Input.is_physical_key_pressed(KEY_SPACE) and held > 0.35
	last_told = false
	if g.bet_lost():
		hud.note("You lost the bet.")
	g.spin()
	led_t = "..."
	bulb_mode = 1
	spin_snd.play()
	for c in 3:
		reels[c].start(g.grid[c], (10 + c * 4) if fast else (17 + c * 8), 36.0 if fast else 32.0)
	for c in 3:
		if c == 2 and tease():
			heart.play()
			bulb_mode = 2
			reels[2].slow(0.42, 6)
		if reels[c].spinning:
			await reels[c].landed
			stop_fx()
	heart.stop()
	spin_snd.stop()
	await wait(0.15)
	await resolve(-1)

func tease() -> bool:
	for l in Rules.LINES:
		var a: int = g.grid[0][l[0][1]]
		var b2: int = g.grid[1][l[1][1]]
		if a == Rules.HAT:
			a = b2
		if b2 == Rules.HAT:
			b2 = a
		if a in [Rules.BOTTLE, Rules.BULL, Rules.SEVEN, Rules.CUP, Rules.HAT] and a == b2:
			return true
	return false

func stop_fx() -> void:
	play("stop", -7, randf_range(0.9, 1.05))
	shake = maxf(shake, 0.25)

func clear_lines() -> void:
	win_seq += 1
	for l in line_marks:
		l.visible = false
	for c in cells:
		for q in c:
			q.visible = false
	for p in pops:
		p.text = ""

func resolve(col: int) -> void:
	var before := g.cash
	var res := g.settle(col)
	var after := g.cash
	if res.total > 0:
		g.cash = before
		var n := 0
		for l in res.lines:
			await show_line(l, n)
			n += 1
		g.cash = after
		# combos roll over the display, one after another, faster and higher
		var cn := 0
		for c in res.combos:
			led_t = c[0]
			play("coin9", -7, 0.9 + cn * 0.14)
			shake = minf(0.8, 0.2 + 0.12 * cn)
			await wait(0.34)
			led_t = Hud.times(c[1])
			play("coin4", -6, 1.0 + cn * 0.14)
			await wait(0.34)
			cn += 1
		win_run += 1
		var size: float = res.total / maxf(1.0, g.debt_for(g.night))
		var big: bool = size >= 0.35 or res.jackpot > 0.0
		if res.jackpot > 0.0:
			await jackpot_show(res.jackpot)
		g.cash = before
		await count_up(res.total, clampf(0.35 + size * 1.6, 0.35, 1.9))
		g.cash = after
		hud.bump()
		if g.limited:
			hud.note("House limit. One spin can not pay more than %s tonight." % Hud.money(g.limit()))
		if big:
			play("payout", -5)
			chat(Lines.BIG[randi() % Lines.BIG.size()].replace("%d", str(g.night)))
			shake = 0.8
			var tw := create_tween()
			tw.tween_method(func(v): post.set_shader_parameter("flash", v), 0.8, 0.0, 0.7)
			await wait(0.9)
		else:
			await wait(0.12)
	elif res.stolen > 0:
		win_run = 0
		await show_line([res.rat_line, Rules.RAT, -res.stolen], 0)
		led_t = "-%s" % Hud.money(res.stolen)
		play("squeak2", -8, 0.8)
		shake = 0.8
		await wait(0.9)
	elif res.extra > 0:
		led_t = "+%s" % Hud.money(res.extra)
		play("coin1", -9)
		await wait(0.2)
	else:
		win_run = 0
		led_t = ["NOTHING", "AGAIN", "NOPE"][randi() % 3] if g.near_miss() < 0 else "SO CLOSE"
		await wait(0.1)
	if res.has("again"):
		var c2: int = res.again
		hud.note("Dead Man's Glasses: reel %d spins again." % (c2 + 1))
		await wait(0.8)
		clear_lines()
		g.free_reel(c2)
		reels[c2].start(g.grid[c2], 24, 30.0)
		await reels[c2].landed
		stop_fx()
		await wait(0.15)
		await resolve(c2)
		return
	if res.dare:
		dare_win()
	if res.has("idea"):
		play("click", -4, 1.4)
		hud.note("Bright Idea: that spin did not count.")
	if res.spins > 0:
		play("coin9", -5, 1.2)
		pop(4, "+%d SPIN%s" % [res.spins, "" if res.spins == 1 else "S"], Vector3(0, 0.86, 0.34), Color("8fd0ff"), 0.9)
		await wait(0.7)
	bulb_mode = 0
	idle_t = t + 2.2
	refresh()
	set_view("machine", 0.6)
	if res.bet > 0:
		play("coin9", -4, 1.3)
		hud.note("You won the bet. +%s" % Hud.money(res.bet))
		hud.bump()
	if res.stolen > 0:
		hud.note("Three rats took %s. It goes into the jackpot." % Hud.money(res.stolen))
		chat(Lines.CUT[randi() % Lines.CUT.size()], 0.6)
	elif res.total == 0 and g.near_miss() >= 0 and not tried_smoke_hint and not auto:
		tried_smoke_hint = true
		hud.note("One off! Click a reel to smoke and spin it again. Or nudge it.", 7.0)
	if col < 0 and g.guest_due():
		show_guest()
	if res.total == 0 and g.drunk >= 5 and col < 0 and g.rng.randf() < 0.45:
		await machine_talks()
	if g.saved_by_box():
		play("pop", -4)
		refresh()
		hud.note("You died for a second. The first aid box is empty now.", 5.0)
	if g.health <= 0:
		await lose(true)
		return
	if g.spins == 0 and not last_told:
		last_told = true
		led_t = "LAST CALL"
		if g.debt <= 0:
			hud.note("LAST CALL. You are paid up. [Q] go home.", 6.0)
		elif g.cash >= g.debt:
			hud.note("LAST CALL. You have the money. [Q] pay.", 6.0)
		else:
			hud.note("LAST CALL. You are %s short. Beer gives a spin. The sofa may help." % Hud.money(g.debt - g.cash), 8.0)
	busy = false

## The money ticks up on the display and coins fall. Bigger wins tick longer and higher.
func count_up(total: float, secs: float) -> void:
	bulb_mode = 3
	coins.amount = 6 + int(70.0 * clampf(secs / 1.9, 0.05, 1.0))
	coins.restart()
	var start := g.cash
	var dur := secs * (0.45 if fast else 1.0) * (0.3 if auto else 1.0)
	var e := 0.0
	var tick := 0.0
	while e < dur:
		var dt := get_process_delta_time()
		e += dt
		tick -= dt
		var k := minf(1.0, e / dur)
		k = 1.0 - pow(1.0 - k, 2.0)
		led_t = Hud.money(total * k)
		g.cash = start + total * k
		if tick <= 0.0:
			tick = 0.055
			play("coin1", -13, 0.9 + k * 0.7 + minf(0.4, win_run * 0.05))
		await get_tree().process_frame
	led_t = Hud.money(total)

func jackpot_show(v: float) -> void:
	for i in 6:
		led_t = "JACKPOT" if i % 2 == 0 else Hud.money(v)
		play("register", -8, 0.9 + i * 0.08)
		bulb_mode = 2 + i % 2
		shake = 0.6
		await wait(0.24)

## The red button. The last win goes on a coin flip.
func double_up() -> void:
	if busy or view != "machine":
		return
	if not g.can_double():
		await_guard("Win something first." if g.last_win <= 0.0 else "Not this one.")
		return
	busy = true
	clear_lines()
	press_anim("dbl")
	bulb_mode = 2
	var gap := 0.06
	for i in 11:
		led_t = ["DOUBLE", "NOTHING"][i % 2]
		play("stop", -12, 1.0 + (i % 2) * 0.25)
		await wait(gap)
		gap *= 1.17
	var had := g.last_win
	var won := g.double_up()
	led_t = "DOUBLE" if won else "NOTHING"
	if won:
		var after := g.cash
		g.cash -= had
		play("coins", -8)
		await count_up(had * 2.0, 0.6)
		g.cash = after
		shake = 0.5
	else:
		play("squeak2", -10, 0.6)
		win_run = 0
		await wait(0.5)
	hud.bump()
	bulb_mode = 0
	idle_t = t + 2.5
	refresh()
	busy = false

## Lights one winning line: lamps, line, frames and its price.
func show_line(l: Array, n: int) -> void:
	var li := Rules.LINES.find(l[0])
	var col: Color = LINE_COL[li] if l[2] >= 0 else Color("ff3a2a")
	var bar: MeshInstance3D = line_marks[li]
	bar.material_override.albedo_color = col
	bar.material_override.emission = col
	bar.visible = true
	bar.scale = Vector3(0.01, 2.5, 1)
	var tw := create_tween().set_parallel()
	tw.tween_property(bar, "scale", Vector3.ONE, 0.22).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	play("coin4" if l[2] >= 0 else "squeak1", -6, 1.0 + n * 0.12)
	for lamp in line_lamps[li]:
		lamp.material_override = glow(col, 1.8)
		get_tree().create_timer(1.8).timeout.connect(func(): lamp.material_override = mat(LINE_COL[li].darkened(0.6), 0.3))
	for i in 3:
		var q: MeshInstance3D = cells[l[0][i][0]][l[0][i][1]]
		q.material_override.albedo_color = col
		q.visible = true
		q.scale = Vector3.ONE * 1.35
		tw.tween_property(q, "scale", Vector3.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_delay(i * 0.05)
	var y: float = 0.69 + (1 - l[0][2][1]) * 0.146
	pop(n % 5, ("+%s" if l[2] >= 0 else "-%s") % Hud.money(absf(l[2])), Vector3(0.187, y, 0.30), col.lightened(0.35), 0.75)
	led_t = "3 X %s" % Rules.NAMES[l[1]]
	await wait(0.26)

func pop(i: int, txt: String, at: Vector3, col: Color, size: float) -> void:
	var p: Label3D = pops[i]
	var seq := win_seq
	p.text = txt
	p.modulate = col
	p.position = machine_root.position + at
	p.scale = Vector3.ONE * 0.2
	if pop_tw.has(i):
		pop_tw[i].kill()
	var tw := create_tween()
	pop_tw[i] = tw
	tw.tween_property(p, "scale", Vector3.ONE * size, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(p, "position:y", p.position.y + 0.03, 1.4)
	tw.tween_callback(func(): if seq == win_seq: p.text = "")

func dare_win() -> void:
	save.cheese = int(save.cheese) + 2
	run_cheese += 2
	store_save()
	hud.bump()
	play("coin9", -4, 1.3)
	hud.note("DARE DONE.  +%s and 2 cheese" % Hud.money(g.dare_prize()), 4.5)

func dare_note(what: String, n := 1) -> void:
	if g.note(what, n):
		dare_win()

func smoke(c: int) -> void:
	if busy or not g.spun_once or g.cigs <= 0:
		return
	if g.health <= 1 and g.free_smokes <= 0:
		if await_guard("That one would kill you."):
			return
	busy = true
	clear_lines()
	play("lighter", -2)
	var c3 := cyl(Vector3(0.09, -0.09, -0.22), 0.004, 0.06, mat(Color(0.95, 0.92, 0.85)), cam)
	c3.rotation = Vector3(1.2, 0.3, 0)
	var em := cyl(Vector3(0, 0.031, 0), 0.0042, 0.006, glow(Color(1, 0.35, 0.08), 3.0), c3)
	em.name = "ember"
	await wait(0.35)
	play("sizzle", -10)
	play("inhale", -10)
	var tw := create_tween()
	c3.position = Vector3(0.16, -0.22, -0.26)
	tw.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(c3, "position", Vector3(0.02, -0.055, -0.16), 0.55)
	await wait(0.7)
	var puff := smoke_fx(Vector3.ZERO, 14, 0.12, 0.3, 0.15)
	puff.one_shot = true
	puff.preprocess = 0
	puff.lifetime = 2.0
	puff.explosiveness = 0.7
	puff.reparent(cam)
	puff.position = Vector3(0, -0.08, -0.3)
	var tw2 := create_tween()
	tw2.tween_property(c3, "position", Vector3(0.16, -0.26, -0.24), 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw2.tween_callback(c3.queue_free)
	get_tree().create_timer(3.0).timeout.connect(puff.queue_free)
	g.smoke_reel(c)
	dare_note("smoke")
	if g.health <= 4:
		play("cough", -6)
	spin_snd.play()
	bulb_mode = 1
	reels[c].start(g.grid[c], 24, 26.0)
	await reels[c].landed
	spin_snd.stop()
	stop_fx()
	await wait(0.15)
	await resolve(c)

func await_guard(msg: String) -> bool:
	hud.tip("NO", msg)
	guard_until = t + 1.6
	play("click", -4, 0.6)
	return true

func machine_talks() -> void:
	var cash_deal := roundf(g.debt_for(g.night) * 0.2)
	var deals := [
		["You look thirsty. Give me 2 of your health. I add +2x to your next win.", "TAKE IT", func(): g.health -= 2; g.add_mult(2.0)],
		["I can give you 3 more spins. The rat will want 25% more. Our secret.", "3 SPINS", func(): g.spins += 3; g.debt += ceilf(g.debt_for(g.night) * 0.25)],
		["%s, right now. But your next spin is dead. Promise." % Hud.money(cash_deal), "TAKE IT", func(): g.cash += cash_deal; g.dead_spin = true],
		["Heads, I double what you have. Up to a point. Tails, I keep half. I never lie to drunk people.", "FLIP", flip],
	]
	var d: Array = deals[g.rng.randi() % deals.size()]
	bulb_mode = 2
	led_t = "HEY. YOU."
	var r := await hud.ask("THE MACHINE", d[0], ["NO", d[1]])
	if r == 1:
		play("chips", -6)
		await d[2].call()
	else:
		play("click", -6, 0.7)
	led_t = "GOOD BOY" if r == 1 else "COWARD"
	bulb_mode = 0
	refresh()

func flip() -> void:
	play("coin9", -3, 0.8)
	led_t = "..."
	await wait(0.9)
	if g.rng.randf() < 0.5:
		g.cash += minf(g.cash, g.debt_for(g.night))
		play("payout", -5)
		coins.restart()
		await hud.say("THE MACHINE", "Heads. Look at you.")
	else:
		g.cash = floorf(g.cash / 2.0)
		play("squeak2", -10, 0.5)
		await hud.say("THE MACHINE", "Tails. Told you I never lie.")

func feed() -> void:
	if busy or picking or not in_run:
		return
	if g.cash < g.feed_cost():
		await_guard("It wants %s." % Hud.money(g.feed_cost()))
		return
	busy = true
	var id := g.feed_id(g.fed)
	g.feed()
	for i in 5:
		play("coin1", -8, 1.0 + i * 0.12)
		await wait(0.07)
	play("swallow1", -6, 0.6)
	shake = 0.35
	bulb_mode = 3
	led_t = "MMM"
	await wait(0.45)
	led_t = Rules.FEED_TEXT[id][0]
	hud.note(Rules.FEED_TEXT[id][1], 4.0)
	play("payout", -12, 1.3)
	await wait(0.8)
	bulb_mode = 0
	idle_t = t + 2.0
	save_run()
	refresh()
	busy = false

func nudge(c: int) -> void:
	if busy or not g.spun_once:
		return
	if g.nudges <= 0:
		await_guard("No nudges left tonight.")
		return
	busy = true
	clear_lines()
	press_anim("n%d" % c)
	g.nudge(c)
	play("lever", -6, 1.3)
	shake = 0.3
	reels[c].nudge(g.grid[c])
	await reels[c].landed
	stop_fx()
	await wait(0.15)
	await resolve(c)

func good_desc(k: String) -> String:
	if k == "cigar" and g.cigar_used:
		return "Only one a night."
	if k == "lime" and g.lime_used:
		return "Only one a night."
	var d: String = GOODS[k][1]
	if k == "beer" and g.has("goblet"):
		d = "+2 spins.  Drunk +1.  Each one costs more."
	if k in ["beer", "vodka"] and g.drunk + (1 if k == "beer" else 2) >= g.blackout_at():
		d += "   YOU WILL BLACK OUT"
	return d

func buy(k: String) -> void:
	if busy:
		return
	if not g.can_buy(k):
		await_guard("You are short." if g.cash < g.price(k) else "Only one a night.")
		return
	if k == "cigar" and g.health <= 3:
		await_guard("That one would kill you.")
		return
	busy = true
	play("register", -12)
	var out := g.buy(k)
	if k in ["beer", "vodka", "lime"]:
		await gulp(goods[k], k != "lime")
	elif k == "cigar":
		play("lighter", -3)
		await wait(0.4)
		play("sizzle", -8)
		play("cough", -8)
	else:
		play("cards", -4)
	refresh()
	respawn(goods[k])
	chat(Lines.BUY[k][randi() % Lines.BUY[k].size()], 0.35)
	if out:
		await blackout()
	elif k in ["beer", "vodka"]:
		dare_note("drunk", g.drunk)
	busy = false

func respawn(n: Node3D) -> void:
	var y := 1.06
	n.position.y = y + 0.14
	n.scale = Vector3.ONE * 0.6
	var tw := create_tween().set_parallel()
	tw.tween_property(n, "position:y", y, 0.4).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	tw.tween_property(n, "scale", Vector3.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func gulp(node: Node3D, liquid := true) -> void:
	var c: Node3D = node.duplicate()
	cam.add_child(c)
	shine(c, null)
	c.rotation = Vector3.ZERO
	c.scale = Vector3.ONE * 0.8
	c.position = Vector3(0.12, -0.42, -0.42)
	c.rotation = Vector3(-0.25, 0, -0.2)
	if liquid:
		play("glass", -8)
	var tw := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(c, "position", Vector3(0, -0.17, -0.27), 0.45)
	tw.parallel().tween_property(c, "rotation", Vector3(0.25, 0, 0), 0.45)
	tw.tween_property(c, "rotation:x", 1.25, 0.75)
	tw.parallel().tween_property(c, "position", Vector3(0, -0.12, -0.23), 0.75)
	tw.parallel().tween_callback(func(): play("swallow%d" % (randi() % 3 + 1), -5)).set_delay(0.2)
	tw.parallel().tween_callback(func(): play("swallow%d" % (randi() % 3 + 1), -5)).set_delay(0.5)
	tw.tween_property(c, "position", Vector3(0.12, -0.55, -0.35), 0.4)
	tw.parallel().tween_property(c, "rotation", Vector3(0, 0, -0.3), 0.4)
	await tw.finished
	c.queue_free()

func blackout() -> void:
	play("fall", -2)
	var tw := create_tween()
	tw.tween_method(func(v): post.set_shader_parameter("dark", v), 0.0, 1.0, 0.5)
	await tw.finished
	await wait(0.7)
	await hud.say("...", Lines.BLACKOUT[randi() % Lines.BLACKOUT.size()])
	var tw2 := create_tween()
	tw2.tween_method(func(v): post.set_shader_parameter("dark", v), 1.0, 0.0, 0.8)
	refresh()

## You carry one bottle in your hand and use it on things in the bar.
func take_bottle() -> void:
	if busy or picking:
		return
	if carry:
		drop_bottle()
		play("glass", -10)
		refresh()
		return
	if g.bottles.is_empty():
		return
	play("glass", -8)
	carry = prop("glassware:BotellaWiskey", Vector3(0.17, -0.30, -0.42), 0.9, 20, cam)
	paint(carry, glass(Color(0.75, 0.9, 1.0), 0.5))
	carry.rotation = Vector3(0.1, 0.4, -0.12)
	refresh()

func drop_bottle() -> void:
	if carry:
		carry.queue_free()
		carry = null

## What the bottle does to the thing you look at. Empty = nothing.
func bottle_on(h) -> String:
	if h == null:
		return ""
	if h == sit: return "pour"
	if h == vince_hot and not g.asleep: return "vince"
	if h == guest_hot and g.guest.size() > 0 and g.guest.id == "bull" and not g.guest.done: return "bull"
	if h == till_hot: return "sell"
	return ""

func bottle_tip(what: String) -> Array:
	match what:
		"pour": return ["POUR IT INTO THE MACHINE", "A drunk machine matches more often. 5 spins."]
		"vince": return ["GIVE IT TO VINCE", "He sleeps till morning. No stealing, and his things cost 40% less."]
		"bull": return ["GIVE IT TO THE BULL", "He pays three times the price."]
		"sell": return ["SELL IT  %s" % Hud.money(g.bottle_value(g.bottles[g.oldest()][0])), "Older bottles cost more."]
	return ["", ""]

func use_bottle(what: String) -> void:
	if busy or carry == null or g.bottles.is_empty():
		return
	busy = true
	var b := carry
	carry = null
	match what:
		"drink":
			var tw := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			play("pop", -4)
			tw.tween_property(b, "position", Vector3(0.0, -0.16, -0.26), 0.4)
			tw.parallel().tween_property(b, "rotation", Vector3(1.9, 0, 0), 0.6)
			for i in 3:
				tw.tween_callback(func(): play("swallow%d" % (i + 1), -5))
				tw.tween_interval(0.28)
			tw.tween_property(b, "position", Vector3(0.2, -0.6, -0.3), 0.35)
			await tw.finished
			b.queue_free()
			var out := g.drink_bottle()
			refresh()
			if out:
				await blackout()
			else:
				hud.note("Next win +3x.")
				dare_note("drunk", g.drunk)
		"sell":
			b.queue_free()
			var v := g.sell_bottle()
			play("register", -6)
			open_drawer()
			hud.bump()
			hud.note("+%s" % Hud.money(v))
		"bull":
			b.queue_free()
			play("swallow2", -4, 0.6)
			hud.note(g.take_deal())
			play("register", -8)
			hud.bump()
		"pour", "vince":
			var tw2 := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			play("pop", -4)
			tw2.tween_property(b, "position", Vector3(0.05, -0.05, -0.5), 0.35)
			tw2.parallel().tween_property(b, "rotation", Vector3(-1.9, 0, 0.3), 0.45)
			tw2.tween_callback(func(): play("slosh", -5))
			tw2.tween_interval(0.7)
			await tw2.finished
			b.queue_free()
			if what == "pour":
				g.pour_bottle()
				shake = 0.5
				hud.note("The machine burps. 5 lucky spins.", 4.0)
			else:
				g.serve_vince()
				play("swallow1", -5, 1.3)
				hud.note("Good night, Vince.", 4.0)
	save_run()
	refresh()
	busy = false

func skip_cash() -> float:
	return maxf(4, floorf(g.debt_for(g.night) * 0.2))

func reroll() -> void:
	if busy or picking:
		return
	if not g.reroll():
		await_guard("You need %s." % Hud.money(g.reroll_price()))
		return
	play("cards", -4)
	play("lever", -12, 1.4)
	refresh()

func buy_stock(id: String) -> void:
	if busy or picking:
		return
	if g.trinkets.size() >= g.slots():
		await_guard("Your shelf is full. Sell something from it.")
		return
	if not g.buy_item(id):
		await_guard("You need %s." % Hud.money(g.item_price(id)))
		return
	found(id)
	play("register", -8)
	play("chips", -6)
	hud.bump()
	hud.note("%s. It stands by the machine now." % Rules.TRINKETS[id][0].capitalize())
	save_run()
	refresh()

func sell_own(id: String) -> void:
	if busy or picking and g.trinkets.size() < g.slots():
		return
	busy = true
	var r := await hud.ask(Rules.TRINKETS[id][0], "%s\nSell it for %s?" % [Rules.TRINKETS[id][1], Hud.money(g.sell_price(id))], ["KEEP IT", "SELL IT"])
	if r == 1:
		g.sell_item(id)
		play("register", -10, 1.1)
		hud.bump()
		save_run()
	refresh()
	busy = false

func thing_text(id: String, with_combo := true) -> String:
	var s := two_lines(Rules.TRINKETS[id][1])
	var fin := g.finishes(id)
	if with_combo and fin.size() > 0:
		s += "\n" + two_lines("With your %s:  %s" % [Rules.TRINKETS[Rules.COMBOS[fin[0]][2] if Rules.COMBOS[fin[0]][1] == id else Rules.COMBOS[fin[0]][1]][0].to_lower(), Rules.COMBOS[fin[0]][3]])
	return s

func board_text() -> String:
	var a := []
	if g.event != "":
		a.append(Rules.EVENTS[g.event][1])
	if g.dare != "":
		a.append("Dare: %s%s" % [Rules.DARES[g.dare][0].to_lower(), "  (done)" if g.dare_done else ""])
	return "\n".join(a)

func talk() -> void:
	if picking:
		picked.emit("")
		return
	if busy:
		return
	busy = true
	to_vince()
	if g.asleep:
		hud.note("Zzz. He smiles. It is worse.")
		busy = false
		return
	var now := Time.get_time_dict_from_system()
	if not late_told and now.hour < 6:
		late_told = true
		await vince("It is %02d:%02d. Not in the game. Where you are. Go to sleep. After you pay." % [now.hour, now.minute])
		busy = false
		return
	# first something about you, then the old stories
	for s in Lines.about(g):
		var key: String = s.left(18)
		if not said.has(key):
			said[key] = true
			await vince(s)
			busy = false
			return
	if talk_bag.is_empty():
		talk_bag = Lines.TALK.duplicate()
		talk_bag.shuffle()
	await vince(talk_bag.pop_back())
	busy = false

func pay_desc() -> String:
	if g.debt <= 0:
		return "You are paid up." + ("  Tip for %d unused spins: %s" % [g.spins, Hud.money(g.tip())] if g.spins > 0 else "")
	if g.cash >= g.debt:
		return "You have enough. Click to pay."
	return "Put in what you have. Money in the till is safe from rats."

## [Q] walks you to the till from anywhere.
func quick_till() -> void:
	if busy or picking or not in_run or view == "title":
		return
	busy = true
	if view == "roulette":
		rou.leave()
	player.place(Vector3(-0.95, 0.02, -0.3), 0.9)
	player.face(Vector3(-1.93, 1.4, -0.92), 0.01)
	set_view("walk", 0.7)
	await wait(0.7)
	busy = false
	pay()

func pay() -> void:
	if busy or picking:
		return
	busy = true
	if view == "walk":
		player.face(Vector3(-1.93, 1.4, -0.92), 0.35)
	if g.debt > 0 and g.spins <= 0 and g.cash < g.debt and g.perk("mercy") > 0 and not g.mercy_used:
		g.mercy_used = true
		g.spins += 3
		await vince("Short again. Listen. I had a good cheese today. 3 more spins. Do not tell anyone I have a heart.")
		busy = false
		return
	if g.debt > 0:
		var broke := g.spins <= 0 and g.cash < g.debt
		var opts := ["WAIT"]
		if broke:
			opts.append("GIVE UP")
		elif g.cash >= g.debt:
			opts.append("PAY %s" % Hud.money(g.debt))
		elif g.cash > 1:
			opts.append("PUT IN HALF")
			opts.append("PUT IN ALL")
		var txt := "Pay all %s?" % Hud.money(g.debt)
		if broke:
			txt = "You are %s short and out of spins. Sell something, buy a beer for one more spin, or ask on the sofa." % Hud.money(g.debt - g.cash)
		elif g.cash < g.debt:
			txt = "You can pay in pieces. Nobody can steal what is in the till."
		var r := await hud.ask("THE TILL", txt, opts)
		if r == 0:
			busy = false
			return
		if broke:
			await lose(false)
			return
		var before := g.debt
		g.pay(g.debt if g.cash >= g.debt else (g.cash if r == 2 else floorf(g.cash / 2.0)))
		play("register", -3)
		open_drawer()
		hud.bump()
		hud.note("%s in. %s" % [Hud.money(before - g.debt), "You are square." if g.debt == 0 else "%s to go." % Hud.money(g.debt)])
		if g.debt == 0 and g.spins >= 3:
			dare_note("early")
		refresh()
		await wait(0.9)
		if g.debt > 0:
			busy = false
			return
	if g.spins > 0:
		var r2 := await hud.ask("THE TILL", "Paid. You still have %d spins. Keep playing, or go home now and get %s for them." % [g.spins, Hud.money(g.tip())], ["KEEP PLAYING", "END THE NIGHT"])
		if r2 == 0:
			busy = false
			return
	await night_over()

func open_drawer() -> void:
	if drawer == null:
		return
	if drawer_tw:
		drawer_tw.kill()
	drawer_tw = create_tween().set_trans(Tween.TRANS_SINE)
	drawer_tw.tween_property(drawer, "position:z", drawer_z + 0.2, 0.35).set_ease(Tween.EASE_OUT)
	drawer_tw.tween_interval(0.7)
	drawer_tw.tween_property(drawer, "position:z", drawer_z, 0.45).set_ease(Tween.EASE_IN_OUT)

func night_over() -> void:
	if g.bought.get("beer", 0) + g.bought.get("vodka", 0) == 0:
		dare_note("dry")
	to_vince()
	g.cash += g.tip()
	run_cheese += g.night
	save.cheese = int(save.cheese) + g.night
	save.best = maxi(int(save.best), g.night)
	store_save()
	if g.night >= Rules.LAST_NIGHT:
		await wait(0.6)
		if not g.deed_done:
			g.deed_done = true
			await win_deed()
			var r := await hud.ask("ENDLESS", "The piece is yours, whatever happens now. Go home, or stay and see how big the numbers get? The debt grows faster every night.", ["GO HOME", "KEEP GOING"])
			if r == 0:
				await walk_out()
				return
		else:
			var r3 := await hud.ask("ENDLESS", "Night %d paid. Tomorrow you owe %s." % [g.night, Hud.money(g.debt_for(g.night + 1))], ["GO HOME", "KEEP GOING"])
			if r3 == 0:
				await walk_out()
				return
	drop_bottle()
	g.end_night()
	await pick_trinket()
	next_night()

func two_lines(t: String) -> String:
	if t.length() < 44:
		return t
	var i := t.rfind(" ", 44)
	return t.left(i) + "\n" + t.substr(i + 1)

func found(id: String) -> void:
	if not save.seen.has(id):
		save.seen.append(id)
		store_save()

func pick_trinket() -> void:
	picking = true
	refresh()
	for k in goods:
		goods[k].visible = false
		price_tags[k].get_parent().visible = false
	var z := 0.62
	var of := g.offers()
	var gap := 0.5 if of.size() < 4 else 0.36
	for o in of:
		var n := prop(PROP[o][0], Vector3(-1.76, 1.06, z), PROP[o][1] * 1.25, 70)
		offer_nodes.append(n)
		var h := hot(n, Vector3(-1.76, 1.17, z), Vector3(0.3, 0.32, 0.36), "walk", func(): return "TAKE: %s" % Rules.TRINKETS[o][0], func(): return thing_text(o), func():
			if g.trinkets.size() >= g.slots():
				await_guard("Your shelf is full. Sell something from it first.")
			else:
				picked.emit(o))
		h["offer"] = true
		offer_hots.append(h)
		respawn2(n)
		z -= gap
	picking = true
	busy = false
	hud.bark_hint("Paid. Take one thing from the bar, or ask Vince for cash.")
	var id: String = await picked
	busy = true
	picking = false
	hovered = null
	if id == "":
		g.cash += skip_cash()
		hud.bump()
	else:
		g.gain(id)
		found(id)
	hud.bark_t = 0.0
	play("chips", -3)
	for h in offer_hots:
		hots.erase(h)
		h.area.queue_free()
	offer_hots.clear()
	for n in offer_nodes:
		n.queue_free()
	offer_nodes.clear()
	for k in goods:
		goods[k].visible = true
		price_tags[k].get_parent().visible = true
		respawn(goods[k])
	refresh()

func respawn2(n: Node3D) -> void:
	var s := n.scale
	n.scale = s * 0.1
	create_tween().tween_property(n, "scale", s, 0.5).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)

func win_deed() -> void:
	save.wins = int(save.wins) + 1
	var bonus := 10 + 5 * mini(int(save.asc), 4)
	run_cheese += bonus
	save.cheese = int(save.cheese) + bonus
	var first := int(save.asc) < Rules.PIECES
	if first:
		save.asc = int(save.asc) + 1
	store_save()
	show_deed(true)
	player.face(Vector3(-0.86, 2.2, -1.44), 0.8)
	await wait(1.6)
	if first and int(save.asc) >= Rules.PIECES:
		save.owner = true
		store_save()
		await vince("Five pieces. So. It is yours. The bar. The machine. The smell.")
		await vince("You know how I got this place? I owed money to the guy before me. He was a badger. Nice hat.")
		await vince("Here is the hat. You stand behind the bar now. I would like a beer. I will pay you later.")

func walk_out() -> void:
	drop_run()
	await finish("YOU OWN THE BAR" if save.owner else "YOU WALKED OUT", "Night %d. %s in your pocket and %d of 5 pieces of the deed." % [g.night, Hud.money(g.cash), mini(int(save.asc), 5)])

func show_deed(pop_last := false) -> void:
	for i in deed.size():
		deed[i].visible = i < int(save.asc)
	var k := int(save.asc) - 1
	if pop_last and k >= 0 and k < deed.size():
		play("payout", -6)
		deed[k].scale = Vector3.ONE * 2.2
		create_tween().tween_property(deed[k], "scale", Vector3.ONE, 0.8).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func lose(died: bool) -> void:
	save.best = maxi(int(save.best), g.night - 1)
	if died:
		play("cough", -2)
		heart.play()
		await wait(1.2)
		heart.stop()
	else:
		to_vince()
		await vince(Lines.LOST[randi() % Lines.LOST.size()])
	drop_run()
	if g.trinkets.size() > 0:
		var pick := g.trinkets.slice(-3)
		var opts := []
		for x in pick:
			opts.append(Rules.TRINKETS[x][0])
		var r := await hud.ask("...", "You can hide one thing in your pocket. It will be there next time.", opts)
		save.keep = pick[r]
	store_save()
	await finish("YOUR LUNGS QUIT FIRST" if died else ("THE NUMBERS WON" if g.night > 5 else "BAR IS CLOSED"), "Night %d. You won %s and still owed %s." % [g.night, Hud.money(g.total_won), Hud.money(maxf(0, g.debt - g.cash))])

func finish(a: String, b: String) -> void:
	save.top = maxf(float(save.get("top", 0.0)), g.stats.best)
	store_save()
	play("fall", -6)
	in_run = false
	drop_bottle()
	hud.stats.hide()
	var tw := create_tween()
	tw.tween_method(func(v): post.set_shader_parameter("dark", v), 0.0, 0.93, 0.7)
	await tw.finished
	var u := Control.new()
	u.size = Vector2(640, 360)
	u.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.root.add_child(u)
	hud.paper(Rect2(130, 84, 380, 186), u)
	hud.rule(Rect2(138, 91, 364, 2), u)
	hud.rule(Rect2(138, 95, 364, 1), u)
	var y := 100
	for x in [[a, 24, Hud.INK, hud.title_font, 36], [b, 12, Hud.INK, null, 20], ["Best spin %s.   %d spins, %d drinks, %d smokes." % [Hud.money(g.stats.best), g.stats.spins, g.stats.drinks, g.stats.smokes], 12, Hud.FADED, null, 22], ["+%d cheese for the cheese board" % run_cheese, 13, Hud.RED, null, 24]]:
		var l := hud.label(x[1], x[2], x[3])
		l.text = x[0]
		hud.put(l, Rect2(130, y, 380, x[4]), u, HORIZONTAL_ALIGNMENT_CENTER)
		y += x[4]
	hud.put(hud.button("Back to the bar", func(): hud.chosen.emit(0)), Rect2(250, 230, 140, 22), u)
	await hud.chosen
	u.queue_free()
	g = Rules.new()
	hud.g = g
	refresh()
	post.set_shader_parameter("dark", 0.0)
	busy = true
	set_view("title", 0.0)
	title_refresh()
	title_ui.show()

# ---------------------------------------------------------------- refresh and per-frame

func refresh() -> void:
	if not tarp_moving:
		tarp.visible = not g.still_open()
		tarp.transform = tarp_home
		rou.cover.visible = not g.roulette_open()
	still_jug.visible = g.still_open()
	for f in still_fx:
		f.emitting = g.still_open()
	for i in 10:
		var known: bool = Rules.FROM[i] <= g.night
		pay_icons[i].material_override = symmat[i] if known else locked_mat
		var v: float = Rules.PAY[i]
		if i == Rules.LEMON and g.has("wedge"):
			v *= 2
		if i == Rules.RAT and g.has("poison"):
			v = 25
		var tx := short(v * g.pay_scale() * pow(2.0, g.mod("over")))
		if not known:
			tx = "?"
		elif i == Rules.RAT and v == 0:
			tx = "-30%"
		elif i == Rules.HAT:
			tx = "ANY"
		elif i == Rules.DUCK:
			tx = "SPIN"
		elif i == Rules.WATCH:
			tx = "+1X"
		pay_labels[i].text = tx
	for k in price_tags:
		price_tags[k].text = Hud.money(g.price(k)) if not ((k == "cigar" and g.cigar_used) or (k == "lime" and g.lime_used)) else "gone"
		price_tags[k].modulate = Hud.INK if g.can_buy(k) else Hud.RED
	refresh_things()
	board_l.text = ""
	if in_run:
		var bt := []
		if g.event != "":
			bt.append(Rules.EVENTS[g.event][0].capitalize())
		if g.dare != "":
			bt.append("Dare: " + Rules.DARES[g.dare][0].to_lower() + ("  - done" if g.dare_done else ""))
		board_l.text = "\n\n".join(bt.map(func(x): return Hud.fold(x, 17)))
	for n in bottle_nodes:
		n.queue_free()
	bottle_nodes.clear()
	for i in mini(12, g.bottles.size() - (1 if carry else 0)):
		var b := prop("glassware:BotellaWiskey", Vector3(2.52, 1.415, 0.12 - i * 0.1), 1.0, 0)
		paint(b, glass(Color(0.75, 0.9, 1.0).lerp(Color(1.0, 0.7, 0.3), minf(1, g.bottles[i][0] * 0.35)), 0.5))
		bottle_nodes.append(b)

## The three things for sale stand on the bar, the things you own stand on the shelves by the machine.
func refresh_things() -> void:
	var sk := g.stock.duplicate()
	sk.append(picking or not in_run)
	sk.append(g.cash >= 0 and g.asleep)
	if sk != stock_key:
		stock_key = sk
		for n in stock_nodes:
			n.queue_free()
		stock_nodes.clear()
		for h in stock_hots:
			hots.erase(h)
			h.area.queue_free()
		stock_hots.clear()
		if in_run and not picking:
			for i in g.stock.size():
				var id: String = g.stock[i]
				var z := 1.08 + i * 0.235
				var n := prop(PROP[id][0], Vector3(-1.80, 1.06, z), PROP[id][1] * 0.95, 70)
				stock_nodes.append(n)
				var tag := note3("", Vector3(-1.632, 1.095, z), 90, 0.085, 0.045, 70, hud.hand)
				tag.set_meta("id", id)
				stock_nodes.append(tag.get_parent())
				stock_hots.append(hot(n, Vector3(-1.78, 1.17, z), Vector3(0.26, 0.28, 0.21), "walk", func(): return "%s  %s" % [Rules.TRINKETS[id][0], Hud.money(g.item_price(id))], func(): return thing_text(id), func(): buy_stock(id)))
				respawn2(n)
	for n in stock_nodes:
		if n.get_child_count() > 1 and n.get_child(1) is Label3D:
			var l: Label3D = n.get_child(1)
			var id: String = l.get_meta("id")
			l.text = Hud.money(g.item_price(id))
			l.modulate = Hud.INK if g.cash >= g.item_price(id) else Hud.RED
	if own_key != g.trinkets:
		own_key = g.trinkets.duplicate()
		for n in trinket_nodes:
			n.queue_free()
		trinket_nodes.clear()
		for h in own_hots:
			hots.erase(h)
			h.area.queue_free()
		own_hots.clear()
		for i in mini(12, g.trinkets.size()):
			var id: String = g.trinkets[i]
			var side := -0.78 if i % 4 < 2 else 1.0
			var y: float = [1.195, 1.535, 1.875][(i / 4) % 3]
			var at := Vector3(side + (-0.08 if i % 2 == 0 else 0.09), y, -1.32)
			var n := prop(PROP[id][0], at, PROP[id][1] * 0.72, 15)
			trinket_nodes.append(n)
			var h := hot(n, at + Vector3(0, 0.1, 0.03), Vector3(0.16, 0.24, 0.2), "walk", func(): return Rules.TRINKETS[id][0], func(): return own_text(id), func(): sell_own(id))
			h["own"] = true
			own_hots.append(h)

func own_text(id: String) -> String:
	var s := two_lines(Rules.TRINKETS[id][1])
	for c in g.combos():
		if Rules.COMBOS[c][1] == id or Rules.COMBOS[c][2] == id:
			s += "\n" + two_lines("%s:  %s" % [Rules.COMBOS[c][0].capitalize(), Rules.COMBOS[c][3]])
	return s

func short(v: float) -> String:
	if v >= 1000 and v < 1000000:
		return "$%sK" % String.num(v / 1000, 1 if v < 10000 else 0)
	return Hud.money(v)

func _unhandled_input(e: InputEvent) -> void:
	if e.is_action_pressed("ui_cancel"):
		if panels.visible:
			panels.close()
			return
		toggle_pause()
		return
	if pause_ui.visible or panels.visible:
		return
	if e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		if view == "walk" and (not busy or not hud.speech.visible):
			player.look(e.screen_relative)
	elif e is InputEventMouseButton and e.pressed:
		if e.button_index == MOUSE_BUTTON_LEFT:
			use()
		elif e.button_index == MOUSE_BUTTON_RIGHT:
			if carry and view == "walk":
				use_bottle("drink")
			else:
				stand_up()
	elif e is InputEventKey and e.pressed and not e.echo:
		match e.physical_keycode:
			KEY_E:
				if view in ["machine", "roulette"] and not hud.speech.visible:
					stand_up()
				else:
					use()
			KEY_SPACE, KEY_ENTER:
				if hud.speech.visible:
					hud.click()
				elif title_ui.visible:
					if not panels.visible:
						panels.open_board("who")
				elif view == "roulette":
					rou.spin()
				else:
					pull()
			KEY_Q:
				if not hud.speech.visible:
					quick_till()
			KEY_1, KEY_2, KEY_3, KEY_4:
				if hud.speech.visible:
					hud.choose(e.physical_keycode - KEY_1)
				elif view == "machine" and e.physical_keycode < KEY_4:
					nudge(e.physical_keycode - KEY_1)
			KEY_F:
				if view == "machine" and not hud.speech.visible:
					feed()
			KEY_W, KEY_A, KEY_S, KEY_D, KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT:
				stand_up()
			KEY_F11:
				cfg.full = not cfg.full
				apply_cfg(true)

func use() -> void:
	if hud.speech.visible:
		hud.click()
	elif busy:
		return
	elif view == "roulette":
		rou.click()
	elif carry and hovered != null and not hovered.has("still"):
		var what := bottle_on(hovered)
		if what != "":
			use_bottle(what)
		else:
			hud.note("Not with a bottle in your hand.", 1.6)
	elif hovered != null:
		hovered.act.call()
	elif hover_reel >= 0:
		smoke(hover_reel)

func update_hover() -> void:
	var h = null
	var hud_own = null
	hover_reel = -1
	if not busy and not hud.speech.visible and not pause_ui.visible and not panels.visible and (view == "walk" or get_viewport().gui_get_hovered_control() == null):
		var m := get_viewport().get_mouse_position() if view != "walk" else Vector2(get_viewport().get_visible_rect().size / 2)
		var from := cam.global_position
		var dir := cam.project_ray_normal(m)
		var q := PhysicsRayQueryParameters3D.create(from, from + dir * (2.3 if view == "walk" else 6.0))
		q.collision_mask = 1 | ((8 if g.still_open() else 24) if view == "walk" else 0)
		q.collide_with_areas = true
		q.collide_with_bodies = false
		var r := get_world_3d().direct_space_state.intersect_ray(q)
		if view == "roulette":
			rou.hover(from, dir)
		elif r:
			var rh: Dictionary = r.collider.get_meta("h")
			if view == "walk" and rh.view == "machine":
				rh = sit
			if view == "machine" and rh.has("own"):
				hud_own = rh
			if rh.has("still") and not g.still_open():
				rh = { "view": "" }
			if rh.view == view and (not picking or rh.has("offer") or rh == vince_hot or rh.has("own")) and in_run:
				h = rh
		elif view == "machine" and g.spun_once:
			var hit = Plane(Vector3(0, 0, 1), -0.89).intersects_ray(from, dir)
			if hit and absf(hit.y - 1.41) < 0.22 and absf(hit.x) < 0.28:
				hover_reel = clampi(int(floor((hit.x + 0.28) / 0.187)), 0, 2)
	if h != hovered:
		if hovered and is_instance_valid(hovered.node):
			shine(hovered.node, hl_idle)
		hovered = h
		if h:
			play("click", -22, 1.3)
			if h.node:
				shine(h.node, hl_hot)
	if t < guard_until and not busy:
		pass
	elif busy:
		hud.tip("", "")
	elif carry and hovered and bottle_on(hovered) != "":
		var bt := bottle_tip(bottle_on(hovered))
		hud.tip(bt[0], bt[1])
	elif hovered:
		hud.tip(hovered.title.call(), hovered.desc.call())
	elif hud_own != null:
		hud.tip(hud_own.title.call(), hud_own.desc.call())
	elif view == "roulette" and rou.hover_spot != "":
		hud.tip("%s  pays %d to 1" % [rou.label(rou.hover_spot), Rules.bet_pays(rou.hover_spot) - 1], "Bet %s.  Limit %s." % [Hud.money(rou.chip(rou.chip_i)), Hud.money(g.table_max())])
	elif hover_reel >= 0:
		if g.cigs > 0:
			hud.tip("SMOKE ONE", "This reel spins again.  " + ("Health -1" if g.free_smokes <= 0 else "This one does not hurt."))
		else:
			hud.tip("NO SMOKES", "The bar sells them.")
	else:
		hud.tip("", "")
	Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if hovered or hover_reel >= 0 else Input.CURSOR_ARROW)

func _process(dt: float) -> void:
	t += dt
	var sp: bool = hud.speech.visible or panels.visible
	var want_mouse := Input.MOUSE_MODE_CAPTURED if view == "walk" and in_run and not pause_ui.visible and not panels.visible and not (sp and not hud.waiting) else Input.MOUSE_MODE_VISIBLE
	if Input.mouse_mode != want_mouse and not auto:
		Input.mouse_mode = want_mouse
	player.enabled = view == "walk" and in_run and not busy and not sp and not pause_ui.visible and walk_t > 0.6
	player.drunk = drunk_vis
	if view == "walk":
		var hd := player.head(dt)
		cam.global_transform = hd if walk_t >= 1.0 else walk_from.interpolate_with(hd, walk_t)
		cam.fov = lerpf(walk_fov, 68.0, walk_t)
	hud.cross.visible = view == "walk" and in_run and not sp
	hud.cross_hot = hovered != null
	hud.tip_side = view in ["machine", "spin"]
	hud.set_hint(objective())
	update_hover()
	life(dt)
	watch_fps(dt)
	# hold SPACE to keep spinning, faster
	held = held + dt if Input.is_physical_key_pressed(KEY_SPACE) and view in ["machine", "spin"] and not sp else 0.0
	if held > 0.5 and not busy and view == "machine" and g.spins > 0 and not pause_ui.visible:
		pull()
	if in_run and not pause_ui.visible and not sp:
		if g.tick(dt):
			hud.note("A bottle of moonshine is ready.")
			play("drop", -4)
			play("glass", -14)
			refresh()
	drops.emitting = g.mash > 0 and g.still_open()
	machine_lights()
	# one quiet blip now and then, only heard near the still
	bub_t -= dt
	if bub_t < 0.0:
		bub_t = randf_range(6.0, 14.0)
		if in_run and g.still_open() and g.mash > 0:
			bub.pitch_scale = randf_range(0.55, 0.8)
			bub.play()
	# drunk look
	drunk_vis = lerpf(drunk_vis, minf(1.0, g.drunk / 10.0), dt * 1.5)
	post.set_shader_parameter("drunk", drunk_vis)
	music.pitch_scale = 1.0 - drunk_vis * 0.08 + sin(t * 0.8) * 0.015 * drunk_vis
	radio(dt)
	# safety net: nothing takes this long, so if the game waits for something that never comes, let go
	stuck_t = stuck_t + dt if in_run and busy and not sp and not picking and not pause_ui.visible else 0.0
	if stuck_t > 25.0:
		stuck_t = 0.0
		busy = false
		spin_snd.stop()
		heart.stop()
		refresh()
	(AudioServer.get_bus_effect(2, 0) as AudioEffectLowPassFilter).cutoff_hz = lerpf(9000, 1400, drunk_vis)
	# camera life
	shake = move_toward(shake, 0.0, dt * 1.6)
	var sway := 0.0015 + drunk_vis * 0.018
	cam.h_offset = sin(t * 0.9) * sway + randf_range(-1, 1) * shake * 0.006
	cam.v_offset = cos(t * 0.7) * sway * 0.7 + randf_range(-1, 1) * shake * 0.006
	# lights
	fire_light.light_energy = lerpf(fire_light.light_energy, (0.9 + sin(t * 11) * 0.2 + sin(t * 23) * 0.15) * float(g.still_open()), dt * 3)
	var off := fmod(t, 9.0) > 8.8 or (fmod(t, 9.0) > 8.5 and fmod(t, 9.0) < 8.6)
	neon_light.light_energy = 0.15 if off else 0.8
	neon.modulate = Color(0.4, 0.08, 0.1) if off else Color(1.0, 0.2, 0.22)
	for i in bulbs.size():
		var on := true
		match bulb_mode:
			0: on = (i + int(t * 2.0)) % 3 != 0
			1: on = (i + int(t * (10.0 + 3.0 * mini(win_run, 6)))) % 4 == 0
			2: on = int(t * 7.0) % 2 == 0
			3: on = (i + int(t * 12.0)) % 2 == 0
		bulbs[i].set_surface_override_material(0, bulb_mat_on if on else bulb_mat_off)
	# Vince breathes, watches you, nods when he talks
	rat_talk = maxf(0, rat_talk - dt)
	var to := cam.global_position - rat_home.origin
	var ty := clampf(wrapf(atan2(to.x, to.z) - deg_to_rad(82), -PI, PI), -0.6, 0.6) if view != "title" else 0.0
	vince_yaw = lerp_angle(vince_yaw, ty, 1.0 - exp(-3.0 * dt))
	rat.transform = rat_home
	rat.rotation.y += vince_yaw
	rat.scale = Vector3(1, 1 + sin(t * 2.6) * 0.014, 1)
	rat.rotation.x = sin(t * 0.9) * 0.02
	if g.asleep:
		rat.rotation.z += 0.5
		rat.position.y -= 0.02
	nod = lerpf(nod, 1.0 if rat_talk > 0 else 0.0, 1.0 - exp(-10.0 * dt))
	rat.rotation.z += sin(t * 19) * 0.03 * nod
	rat.position.y += (0.5 - 0.5 * cos(t * 19)) * 0.012 * nod

## Display, button lamps and the coin slot.
func machine_lights() -> void:
	if in_run and view == "machine" and not busy and t > idle_t:
		# resting display: what your next win is worth, or the jackpot
		var say := "JACKPOT" if fmod(t, 5.0) < 1.6 else Hud.money(g.jackpot)
		if g.spins <= 0:
			say = "LAST CALL"
		elif g.sure_win and fmod(t, 5.0) > 3.4:
			say = "SURE WIN"
		elif g.next_mult > 1.0 and fmod(t, 5.0) > 3.4:
			say = "NEXT %s" % Hud.times(g.next_mult)
		led_t = say
	# this font has no real space and no real point width
	led.text = led_t.replace(" ", "!")
	var n := maxf(1.0, led_t.replace(".", "").length())
	led.pixel_size = minf(0.0009, 0.50 / (n * 67.0))
	var sit_now := view in ["machine", "spin"] and in_run
	for i in 3:
		deck["n%d" % i].mat.emission_energy_multiplier = 0.45 if sit_now and g.nudges > 0 and g.spun_once and not busy else 0.0
	deck.dbl.mat.emission_energy_multiplier = (1.0 + sin(t * 9.0)) * 0.9 if sit_now and g.can_double() and not busy else 0.0
	deck.feed.text = "FEED %s" % Hud.money(g.feed_cost())
	deck.feed.pixel_size = minf(0.0006, 0.0074 / maxf(9.0, deck.feed.text.length()))
	deck.slot.emission_energy_multiplier = (0.5 + 0.5 * sin(t * 4.0)) * 0.55 if in_run and g.cash >= g.feed_cost() else 0.0

func objective() -> String:
	if not in_run:
		return ""
	if picking:
		return ""
	if view == "roulette":
		return ""
	if carry:
		return "right click: drink it"
	if view == "machine":
		if g.night == 1 and g.used < 2:
			return "space: pull     E: stand up"
		return "Q: pay Vince" if g.cash >= g.debt and g.debt > 0 else ""
	if g.debt <= 0:
		return "Q: go home"
	if g.cash >= g.debt:
		return "Q: pay Vince"
	if g.spins <= 0:
		return "Q: go to the till"
	if g.guest.size() > 0 and not g.guest.done:
		return "%s is waiting on the sofa" % Rules.GUESTS[g.guest.id][0].capitalize()
	return ""

## Small things that move so the bar feels alive.
func life(dt: float) -> void:
	nephew_hot.area.position = nephew.position + Vector3(0, 0.12, 0)
	tv_light.light_energy = (0.7 + 0.3 * sin(t * 13.0) * sin(t * 5.1)) if tv_on else 0.0
	if new_sym >= 0:
		pay_icons[new_sym].scale = Vector3.ONE * (1.0 + 0.12 * sin(t * 5.0))
	var ready_pay: bool = in_run and g.cash >= g.debt
	var pulse := 0.5 + 0.5 * sin(t * (5.0 if ready_pay else 1.8))
	till_label.text = (Hud.money(g.debt) if g.debt > 0 else "paid") if in_run else ""
	till_label.modulate = Color("2f6b35") if ready_pay else Hud.RED
	till_sign.text = "PAY HERE" if g.debt > 0 else "GO HOME"
	till_sign.get_parent().rotation.z = sin(t * 1.3) * 0.012
	till_light.light_color = Color(0.45, 1.0, 0.5) if ready_pay else Color(1.0, 0.75, 0.35)
	till_light.light_energy = 0.8 + pulse * (1.4 if ready_pay else 0.4)
	if ready_pay and g.debt > 0 and not till_rang and not busy:
		till_rang = true
		play("register", -14, 1.15)
	if fan_blades:
		fan_blades.rotate_y(dt * 2.4)
	ball_mat.emission_energy_multiplier = (0.35 + 0.35 * sin(t * 4.0)) if view == "machine" and not busy and g.spins > 0 else 0.12
	machine_root.rotation.z = sin(t * 55) * 0.0018 if spin_snd.playing else 0.0
	if pot:
		pot.rotation.z = sin(t * 31) * 0.006 * float(g.mash > 0 and g.still_open())
		pot.position.y = 0.84 + absf(sin(t * 15)) * 0.002 * float(g.mash > 0 and g.still_open())
	for c in cells:
		for q in c:
			if q.visible:
				q.material_override.emission_energy_multiplier = 1.4 + sin(t * 9.0)
	# the nephew runs past now and then
	nephew_t -= dt
	if nephew_t < 0.0:
		nephew_t = randf_range(35, 70)
		var flip := randf() < 0.5
		var a := Vector3(-1.5, 0, 4.2) if flip else Vector3(2.5, 0, 1.95)
		var b := Vector3(2.5, 0, 0.95) if flip else Vector3(-1.45, 0, 1.6)
		nephew.position = a
		nephew.look_at_from_position(a, b, Vector3.UP, true)
		var tw := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tw.tween_property(nephew, "position", a.lerp(b, 0.45), 1.0)
		tw.tween_interval(randf_range(0.4, 1.2))
		tw.tween_property(nephew, "position", b, 1.1)
		tw.tween_callback(func(): nephew.position = Vector3(-9, 0, 0))
	if nephew.position.x > -5:
		nephew.position.y = absf(sin(t * 22)) * 0.012
