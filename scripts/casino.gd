class_name Casino
extends Node3D
## The hall behind the opening: carpet, damask, a card table, the fortune teller.
## The big machine, the shelves and the roulette table stand here too, but main.gd owns them.
const X0 := -1.66
const X1 := 6.35
const Z0 := -1.60
const Z1 := -6.40
const TOP := 3.0
const CEILING := 2 # render layer
const TABLE_AT := Vector3(2.75, 0.0, -3.55)
const WHEEL_AT := Vector3(5.52, 0.0, -3.30)
const SEER_AT := Vector3(-1.13, 0.0, -4.42)
var m
var seer: Node3D
var seer_l: OmniLight3D
var table_l: SpotLight3D
var on_table: Array = [] # things on the card table, hidden while the sheet is over it
var signs: Array = []
var teller := Seer.new()

func setup(main) -> void:
	m = main
	room()
	lights()
	things()

func room() -> void:
	var paper: Material = m.mat(Color(1.0, 0.82, 0.74), 0.75, 0, "damask_wall", 0.75, true)
	paper.normal_scale = 0.5
	var carpet: Material = m.mat(Color(0.72, 0.54, 0.52), 1.0, 0, "casino_carpet", 0.55, true)
	# these two pictures are 1.5 times as tall as wide
	paper.uv1_scale.y /= 1.517
	carpet.uv1_scale.z /= 1.517
	var wood: Material = m.mat(Color(0.34, 0.22, 0.16), 0.5, 0, "wood_table_worn", 1.1, true)
	var plank: Material = m.mat(Color(0.20, 0.135, 0.10), 0.7, 0, "wood_table_worn", 0.7)
	var gold: Material = m.old_metal(Color(0.66, 0.46, 0.18), 1.0, 2.2, true)
	var w := X1 - X0
	var d := Z0 - Z1
	var cx := (X0 + X1) / 2
	var cz := (Z0 + Z1) / 2
	m.box(Vector3(cx, -0.03, cz), Vector3(w + 0.2, 0.06, d + 0.1), carpet, self)
	m.box(Vector3(cx, TOP + 0.03, cz), Vector3(w + 0.2, 0.06, d + 0.2), plank, self).layers = CEILING
	m.box(Vector3(X0 - 0.04, TOP / 2, cz), Vector3(0.08, TOP, d), paper, self)
	m.box(Vector3(X1 + 0.04, TOP / 2, cz), Vector3(0.08, TOP, d), paper, self)
	m.box(Vector3(cx, TOP / 2, Z1 - 0.04), Vector3(w, TOP, 0.08), paper, self)
	m.box(Vector3((X0 - 1.22) / 2, TOP / 2, Z0 + 0.03), Vector3(-1.22 - X0, TOP, 0.06), paper, self)
	m.box(Vector3((X1 + 1.0) / 2, TOP / 2, Z0 + 0.03), Vector3(X1 - 1.0, TOP, 0.06), paper, self)
	m.box(Vector3(-0.11, (TOP + 2.44) / 2, Z0 + 0.03), Vector3(2.3, TOP - 2.44, 0.06), paper, self)
	# beams under the ceiling and a gold line where the paper starts
	for x in [-0.95, 0.95, 2.75, 4.55]:
		m.box(Vector3(x, TOP - 0.07, cz), Vector3(0.15, 0.14, d), wood, self)
	for z in [Z0 - 0.05, Z1 + 0.05]:
		m.box(Vector3(cx, TOP - 0.055, z), Vector3(w, 0.11, 0.10), wood, self)
		m.box(Vector3(cx, TOP - 0.125, z), Vector3(w, 0.018, 0.12), gold, self)
	for x in [X0 + 0.05, X1 - 0.05]:
		m.box(Vector3(x, TOP - 0.055, cz), Vector3(0.10, 0.11, d), wood, self)
		m.box(Vector3(x, TOP - 0.125, cz), Vector3(0.12, 0.018, d), gold, self)
	# a red runner to the big machine
	var red: Material = m.mat(Color(0.62, 0.07, 0.06), 1.0, 0, "hessian_230", 2.4, true)
	m.box(Vector3(0, 0.004, -3.45), Vector3(1.02, 0.010, 3.7), red, self)
	for s in [-1.0, 1.0]:
		m.box(Vector3(s * 0.485, 0.0055, -3.45), Vector3(0.028, 0.010, 3.7), m.mat(Color(0.55, 0.38, 0.13), 0.9, 0, "hessian_230", 3.0, true), self)
	# floor and walls you can bump into
	m.solid(Vector3(cx, -0.1, cz), Vector3(w + 1.0, 0.2, d + 1.0))
	m.wall_box(X0 - 0.6, X0 + 0.05, Z1 - 0.6, -1.45, 0, 4)
	m.wall_box(X1 - 0.05, X1 + 0.6, Z1 - 0.6, -1.45, 0, 4)
	m.wall_box(X0 - 0.6, X1 + 0.6, Z1 - 0.6, Z1 + 0.05, 0, 4)

## Light on a wall picture or a thing. No shadow, so they are cheap.
func warm(p: Vector3, e: float, r: float, c := Color(1.0, 0.70, 0.40)) -> OmniLight3D:
	var l: OmniLight3D = m.omni(p, c, e, r)
	l.light_cull_mask = 0xFFFFF & ~CEILING # no round spots of light on the ceiling
	return l

func lights() -> void:
	# bare bulbs over the red runner, like the ones around the opening
	for z in [-2.05, -3.15, -4.25]:
		var b: Node3D = m.prop("lightbulb_01", Vector3(0, TOP - 0.02, z), 0.75, 0, self)
		b.rotation.x = PI
		m.bulb_glow(b)
		var sp := SpotLight3D.new()
		sp.position = Vector3(0, TOP - 0.14, z)
		sp.rotation.x = -PI / 2
		sp.light_color = Color(1.0, 0.74, 0.45)
		sp.light_energy = 4.2
		sp.spot_range = 3.6
		sp.spot_angle = 44.0
		sp.spot_angle_attenuation = 0.8
		add_child(sp)
	for p in [Vector3(-0.35, 2.55, -2.7), Vector3(-0.35, 2.55, -4.4), Vector3(1.9, 2.5, -5.4), Vector3(4.9, 2.5, -2.3)]:
		warm(p, 0.75, 3.4)
	warm(Vector3(2.5, 2.2, -2.1), 0.45, 2.0)
	# over the card table in the middle
	m.pendant(Vector3(TABLE_AT.x, TOP, TABLE_AT.z), 0.8, 2.2, 60.0, false)
	var s := SpotLight3D.new()
	s.position = TABLE_AT + Vector3(0, 2.12, 0)
	s.rotation.x = -PI / 2
	s.light_color = Color(1.0, 0.86, 0.62)
	s.light_energy = 7.0
	s.spot_range = 3.2
	s.spot_angle = 62.0
	s.spot_angle_attenuation = 0.6
	s.shadow_enabled = true
	s.shadow_bias = 0.02
	add_child(s)
	table_l = s
	for x in [-0.55, 0.55]:
		warm(TABLE_AT + Vector3(x, 1.62, 0), 0.8, 1.7, Color(1.0, 0.82, 0.55))
	m.pendant(Vector3(WHEEL_AT.x - 0.05, TOP, WHEEL_AT.z), 5.0, 2.6, 62.0)
	var rp := ReflectionProbe.new()
	rp.position = Vector3((X0 + X1) / 2, 1.6, (Z0 + Z1) / 2)
	rp.size = Vector3(X1 - X0 + 0.2, 3.2, Z0 - Z1 + 0.2)
	rp.interior = true
	rp.ambient_mode = ReflectionProbe.AMBIENT_DISABLED
	add_child(rp)

func neon(txt: String, p: Vector3, yaw: float, size: int, c: Color, px := 0.0021) -> Label3D:
	var l: Label3D = m.text3(txt, p, yaw, int(size * 1.25), c * 1.15, px, m.NEON_FONT, self)
	l.shaded = false
	l.outline_size = 14
	l.set_meta("c", c)
	m.light_neon(l, c, 1.0)
	return l

func things() -> void:
	# she knows the future
	seer = m.prop("fortune:fortune", SEER_AT, 0.98, 90, self)
	seer_sign()
	m.solid(SEER_AT + Vector3(0, 1.0, 0), Vector3(0.98, 2.0, 0.92))
	seer_l = warm(SEER_AT + Vector3(0.62, 1.35, 0), 0.6, 1.3, Color(0.75, 0.35, 1.0))
	var fh: Dictionary = m.hot(seer, SEER_AT + Vector3(0, 1.0, 0), Vector3(1.0, 2.0, 0.92), "walk", func(): return "FORTUNE TELLER", func(): return "Take one of three cards" if not m.seer_used else "She sleeps. Come back tomorrow.", sit_seer)
	fh["price"] = func(): return [m.seer_price(), m.g.cash >= m.seer_price()] if not m.seer_used and teller.deal.is_empty() else []
	teller.setup(m, seer)
	m.views["seer"] = teller.eye()
	# the card table, in the middle of the hall. The dealer stands behind it (people.gd), blackjack.gd deals.
	m.prop("poker:poker", TABLE_AT, 0.94, 20, self)
	m.solid(TABLE_AT + Vector3(0, 0.4, 0), Vector3(1.5, 0.8, 1.5))
	for i in 2:
		var an: float = [-0.62, 4.5][i]
		on_table.append(m.prop("chips:chips", TABLE_AT + Vector3(cos(an) * 0.52, 0.782, sin(an) * 0.52), 1.0, i * 130, self))
	for i in 3:
		var an: float = [0.15, 1.57, 3.0][i]
		m.prop("cstool:cstool", TABLE_AT + Vector3(cos(an) * 1.0, 0, sin(an) * 0.98), 0.86, i * 77, self)
	on_table.append(m.prop("ashtray2", TABLE_AT + Vector3(-0.56, 0.782, 0.14), 1.0, 40, self))
	on_table.append(m.prop("bottles:B9", TABLE_AT + Vector3(-0.60, 0.782, -0.16), 0.95, 10, self))
	on_table.append(m.prop("shot", TABLE_AT + Vector3(0.58, 0.782, 0.12), 1.0, 0, self))
	# a record player on a barrel
	m.prop("wine_barrel_01", Vector3(5.95, 0, -2.02), 0.95, 0, self)
	m.prop("gramophone:gramophone", Vector3(5.95, 0.796, -2.02), 1.0, -140, self) # on the lid of the barrel
	m.solid(Vector3(5.95, 0.6, -2.02), Vector3(0.6, 1.2, 0.6))
	# velvet ropes on both sides of the big machine
	for s in [-1.0, 1.0]:
		m.prop("rope", Vector3(s * 0.93, 0, -5.15), 0.92, 90, self)
		m.solid(Vector3(s * 0.93, 0.4, -5.8), Vector3(0.12, 0.8, 1.5))
	# neon and pictures
	signs.append(neon("CASINO", Vector3(0.0, 2.66, Z1 + 0.06), 0, 128, Color(1.0, 0.20, 0.12), 0.0024))
	warm(Vector3(0.0, 2.5, Z1 + 0.5), 1.3, 2.6, Color(1.0, 0.16, 0.10))
	suits()
	m.poster("glace", Vector3(X1 - 0.005, 2.35, -4.45), -90, 0.72)
	m.poster("avril", Vector3(X0 + 0.005, 2.42, -5.45), 90, 0.66)
	m.poster("moulin", Vector3(2.95, 1.62, Z0 - 0.078), 180, 0.78)
	m.poster("bruant", Vector3(4.15, 1.62, Z0 - 0.078), 180, 0.78)
	# the panels stand out 7 cm from the wall, so these two hang in front of them
	warm(Vector3(3.55, 2.15, Z0 - 0.75), 0.7, 1.7)
	warm(Vector3(X1 - 0.5, 2.45, -4.45), 0.6, 1.3)
	warm(Vector3(4.55, 2.45, Z1 + 0.5), 0.6, 1.3)
	m.poster("champ", Vector3(4.55, 2.40, Z1 + 0.004), 0, 0.70)
	for x in [2.55, 3.55, 4.55]:
		m.prop("cstool:cstool", Vector3(x, 0, Z0 - 0.32), 0.80, x * 90, self)
		m.solid(Vector3(x, 0.35, Z0 - 0.30), Vector3(0.36, 0.7, 0.36))

## Hearts, spades, diamonds and clubs in red and warm white light.
func suits() -> void:
	var n: Node3D = m.prop("suits:suits", Vector3(2.55, 2.12, Z1 + 0.04), 0.075, 0, self)
	var i := 0
	for q in n.find_children("*", "MeshInstance3D", true, false):
		q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for k in q.mesh.get_surface_count():
			q.set_surface_override_material(k, m.glow(Color(1.0, 0.10, 0.06) if k % 2 == 1 else Color(1.0, 0.72, 0.36), 2.2))
		i += 1
	warm(Vector3(2.55, 2.2, Z1 + 0.4), 0.7, 1.8, Color(1.0, 0.40, 0.22))

func sit_seer() -> void:
	if m.busy or m.picking or not m.in_run or m.view != "walk":
		return
	m.set_view("seer", 0.6)

## The same thing with a darker paint on one part of it.
func dim(n: Node3D, part: String, c: Color) -> void:
	for q in n.find_children("*", "MeshInstance3D", true, false):
		for k in q.mesh.get_surface_count():
			var o: Material = q.mesh.surface_get_material(k)
			if o is BaseMaterial3D and o.resource_name == part:
				o = o.duplicate()
				o.albedo_color = c
				q.set_surface_override_material(k, o)

## Her glass without the old name on it, and a painted tin sign with the new one.
func seer_sign() -> void:
	for q in seer.find_children("*", "MeshInstance3D", true, false):
		for k in q.mesh.get_surface_count():
			var o: Material = q.mesh.surface_get_material(k)
			if o is BaseMaterial3D and o.resource_name == "Glass":
				o = o.duplicate()
				o.albedo_texture = load("res://assets/tex/seer_glass.png")
				o.emission_texture = load("res://assets/tex/seer_glow.jpg")
				q.set_surface_override_material(k, o)
	var b := Node3D.new()
	b.transform = Transform3D(Basis(Vector3(0, 0, 1), 0.012), Vector3(0, 1.83, 0.405))
	seer.add_child(b)
	var tin := StandardMaterial3D.new()
	tin.albedo_texture = load("res://assets/tex/sign_seer.png")
	tin.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	tin.roughness = 0.5
	tin.metallic = 0.15
	tin.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	var qm := QuadMesh.new()
	qm.size = Vector2(0.72, 0.196)
	# a few thin layers give the tin an edge
	for k in 4:
		var q := MeshInstance3D.new()
		q.mesh = qm
		q.material_override = tin
		q.position.z = -0.0015 * k
		b.add_child(q)
	var brass: Material = m.mat(Color(0.62, 0.44, 0.18), 0.35, 0.9)
	for sx in [-0.335, 0.335]:
		var sc: MeshInstance3D = m.cyl(Vector3(sx, 0, 0.001), 0.007, 0.006, brass, b)
		sc.rotation.x = PI / 2

func live(t: float) -> void:
	for i in signs.size():
		m.light_neon(signs[i], signs[i].get_meta("c"), 1.0 + (0.6 * float(int(t * 5.0 + i) % 2) if m.party_t > 0.0 and not m.cfg.calm else 0.0))
	seer_l.light_energy = 0.55 + 0.25 * sin(t * 1.3)
	teller.live(t)

# ---------------------------------------------------------------- what was done in the hall tonight

## Lives in g.stats, because that is saved.
static func note_book(g) -> Dictionary:
	var d: Dictionary = g.stats.get("hall", {})
	if d.get("night", 0) != g.night:
		d = { "night": g.night }
	g.stats["hall"] = d
	return d

func new_night() -> void:
	var d: Dictionary = m.g.stats.get("hall", {})
	if d.get("night", 0) == m.g.night:
		m.seer_used = d.get("seer", false)

func keep() -> void:
	if not m.in_run or m.picking or m.run_over:
		return
	note_book(m.g)["seer"] = m.seer_used
	m.save_run()
