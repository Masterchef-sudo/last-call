class_name Casino
extends Node3D
## The hall behind the opening: carpet, damask, the pool table, old slots, arcade boxes, a card table.
## The big machine, the shelves and the roulette table stand here too, but main.gd owns them.
const X0 := -1.66
const X1 := 6.35
const Z0 := -1.60
const Z1 := -6.40
const TOP := 3.0
const POOL_AT := Vector3(2.75, 0.0, -3.55)
const WHEEL_AT := Vector3(5.52, 0.0, -3.30)
const CARDS_AT := Vector3(5.10, 0.0, -5.38)
const SEER_AT := Vector3(-1.13, 0.0, -4.42)
var m
var pool := Pool.new()
var seer: Node3D
var seer_l: OmniLight3D
var screens: Array = []
var signs: Array = []

func setup(main) -> void:
	m = main
	room()
	lights()
	things()

func room() -> void:
	var paper: Material = m.mat(Color(0.62, 0.50, 0.48), 0.75, 0, "damask_wall", 0.75, true)
	var carpet: Material = m.mat(Color(0.62, 0.46, 0.46), 1.0, 0, "casino_carpet", 0.55, true)
	var wood: Material = m.mat(Color(0.34, 0.22, 0.16), 0.5, 0, "wood_table_worn", 1.1)
	var plank: Material = m.mat(Color(0.20, 0.135, 0.10), 0.7, 0, "wood_table_worn", 0.7)
	var gold: Material = m.mat(Color(0.62, 0.44, 0.18), 0.38, 0.85)
	var w := X1 - X0
	var d := Z0 - Z1
	var cx := (X0 + X1) / 2
	var cz := (Z0 + Z1) / 2
	m.box(Vector3(cx, -0.03, cz), Vector3(w + 0.2, 0.06, d + 0.1), carpet, self)
	m.box(Vector3(cx, TOP + 0.03, cz), Vector3(w + 0.2, 0.06, d + 0.2), plank, self)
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
	var red: Material = m.mat(Color(0.40, 0.045, 0.045), 1.0, 0, "hessian_230", 2.4, true)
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
	return m.omni(p, c, e, r)

func lights() -> void:
	for p in [Vector3(-0.35, 2.55, -2.7), Vector3(-0.35, 2.55, -4.4), Vector3(1.9, 2.5, -5.4), Vector3(4.9, 2.5, -2.3)]:
		warm(p, 0.75, 3.4)
	warm(Vector3(2.5, 2.2, -2.1), 0.45, 2.0)
	# over the pool table
	var s := SpotLight3D.new()
	s.position = POOL_AT + Vector3(0, 2.12, 0)
	s.rotation.x = -PI / 2
	s.light_color = Color(1.0, 0.86, 0.62)
	s.light_energy = 7.0
	s.spot_range = 3.2
	s.spot_angle = 62.0
	s.spot_angle_attenuation = 0.6
	s.shadow_enabled = true
	s.shadow_bias = 0.02
	add_child(s)
	for x in [-0.55, 0.55]:
		warm(POOL_AT + Vector3(x, 1.62, 0), 0.8, 1.7, Color(1.0, 0.82, 0.55))
	m.pendant(Vector3(WHEEL_AT.x - 0.05, TOP, WHEEL_AT.z), 5.0, 2.6, 62.0)
	m.pendant(Vector3(CARDS_AT.x, TOP, CARDS_AT.z), 4.4, 2.6, 60.0, false)
	var rp := ReflectionProbe.new()
	rp.position = Vector3((X0 + X1) / 2, 1.6, (Z0 + Z1) / 2)
	rp.size = Vector3(X1 - X0 + 0.2, 3.2, Z0 - Z1 + 0.2)
	rp.interior = true
	rp.ambient_mode = ReflectionProbe.AMBIENT_DISABLED
	add_child(rp)

func neon(txt: String, p: Vector3, yaw: float, size: int, c: Color, px := 0.0021) -> Label3D:
	var l: Label3D = m.text3(txt, p, yaw, size, c * 1.15, px, m.hud.title_font, self)
	l.shaded = false
	l.outline_size = 8
	l.outline_modulate = Color(c.r * 0.3, c.g * 0.3, c.b * 0.3)
	return l

func things() -> void:
	add_child(pool)
	pool.position = POOL_AT
	pool.rotation.y = PI / 2
	pool.setup(m)
	m.solid(POOL_AT + Vector3(0, 0.45, 0), Vector3(2.94, 0.9, 1.50))
	var ph: Dictionary = m.hot(pool.get_node("Table"), POOL_AT + Vector3(0, 0.75, 0), Vector3(2.9, 0.5, 1.46), "walk", func(): return "POOL", func(): return pool_text(), m.sit_pool)
	ph["price"] = func(): return [pool.price() if not pool.playing else 0.0, m.g.cash >= pool.price() or pool.playing] if pool.games > 0 or pool.playing else []
	# cues on the wall by the opening
	var wood: Material = m.mat(Color(0.30, 0.19, 0.13), 0.45, 0, "wood_table_worn", 1.6)
	var rack := Vector3(1.62, 1.18, Z0 - 0.06)
	for y in [-0.62, 0.36]:
		m.box(rack + Vector3(0, y, 0), Vector3(0.62, 0.07, 0.09), wood, self)
	for i in 5:
		if i == 3:
			continue
		var c: Node3D = m.prop("pool:cue", rack + Vector3(-0.24 + i * 0.12, 0.84, -0.055), 1.0, i * 70, self)
		c.rotation.x = PI
	# old slots on small tables along the back wall
	for i in 3:
		var x := 1.62 + i * 0.80
		var tb: Node3D = m.prop("small_wooden_table_01", Vector3(x, 0, Z1 + 0.36), 1.0, 0, self)
		tb.scale = Vector3(1.0, 1.0, 1.15)
		m.prop("vslot:vslot", Vector3(x, 0.532, Z1 + 0.36), 1.0, 0, self)
		m.prop("cstool:cstool", Vector3(x + [0.05, -0.04, 0.10][i], 0, Z1 + 1.02 + [0.0, 0.10, -0.03][i]), 0.86, [10, 80, 200][i], self)
		m.wall_box(x - 0.33, x + 0.33, Z1, Z1 + 0.62, 0, 1.5)
		m.solid(Vector3(x, 0.35, Z1 + 1.04), Vector3(0.36, 0.7, 0.36))
		warm(Vector3(x, 1.75, Z1 + 0.62), 0.35, 1.0)
	m.hot(null, Vector3(2.42, 0.95, Z1 + 0.36), Vector3(2.2, 0.95, 0.5), "walk", func(): return "OLD SLOTS", func(): return "They eat coins. Nothing else.", func(): m.play("lever", -10, 0.8))
	# arcade boxes on the left
	for a in [["arcade1:arcade1", Vector3(X0 + 0.50, 0, -2.52), 90.0, Color(0.35, 0.75, 1.0)], ["arcade3:arcade3", Vector3(X0 + 0.42, 0, -3.42), 90.0, Color(1.0, 0.45, 0.85)]]:
		var n: Node3D = m.prop(a[0], a[1], 1.0, a[2], self)
		m.solid(a[1] + Vector3(0, 0.95, 0), Vector3(0.86, 1.9, 0.76))
		var l: OmniLight3D = warm(a[1] + Vector3(0.52, 1.35, 0), 0.5, 1.3, a[3])
		screens.append(l)
		m.hot(n, a[1] + Vector3(0, 0.95, 0), Vector3(0.88, 1.8, 0.74), "walk", func(): return "ARCADE", func(): return "Out of order", func(): m.play("knock", -10, 1.3))
	# she knows the future
	seer = m.prop("fortune:fortune", SEER_AT, 0.98, 90, self)
	m.solid(SEER_AT + Vector3(0, 1.0, 0), Vector3(0.98, 2.0, 0.92))
	seer_l = warm(SEER_AT + Vector3(0.62, 1.35, 0), 0.6, 1.3, Color(0.75, 0.35, 1.0))
	var fh: Dictionary = m.hot(seer, SEER_AT + Vector3(0, 1.0, 0), Vector3(1.0, 2.0, 0.92), "walk", func(): return "FORTUNE TELLER", func(): return "One answer a night" if not m.seer_used else "She sleeps. Come back tomorrow.", m.ask_seer)
	fh["price"] = func(): return [m.seer_price(), m.g.cash >= m.seer_price()] if not m.seer_used else []
	# the card table
	m.prop("poker:poker", CARDS_AT, 0.94, 20, self)
	m.solid(CARDS_AT + Vector3(0, 0.4, 0), Vector3(1.25, 0.8, 1.25))
	for i in 3:
		var an: float = [0.5, 2.2, 4.0][i]
		m.prop("chips:chips", CARDS_AT + Vector3(cos(an) * 0.40, 0.782, sin(an) * 0.40), 1.0, i * 130, self)
	for i in 4:
		var an: float = [0.35, 1.95, 3.35, 5.0][i]
		var at := CARDS_AT + Vector3(cos(an) * 1.0, 0, sin(an) * 0.98)
		if at.z > Z1 + 0.25:
			m.prop("cstool:cstool", at, 0.86, i * 77, self)
	m.prop("ashtray2", CARDS_AT + Vector3(0.05, 0.782, 0.12), 1.0, 40, self)
	m.prop("bottles:B9", CARDS_AT + Vector3(-0.52, 0.782, -0.18), 0.95, 10, self)
	m.prop("shot", CARDS_AT + Vector3(0.40, 0.782, -0.30), 1.0, 0, self)
	# a record player on a barrel
	m.prop("wine_barrel_01", Vector3(5.95, 0, -2.02), 0.95, 0, self)
	m.prop("gramophone:gramophone", Vector3(5.95, 0.90, -2.02), 1.0, -140, self)
	m.solid(Vector3(5.95, 0.6, -2.02), Vector3(0.6, 1.2, 0.6))
	# velvet ropes on both sides of the big machine
	for s in [-1.0, 1.0]:
		m.prop("rope", Vector3(s * 0.93, 0, -5.15), 0.92, 90, self)
		m.solid(Vector3(s * 0.93, 0.4, -5.8), Vector3(0.12, 0.8, 1.5))
	# neon and pictures
	signs.append(neon("CASINO", Vector3(0.0, 2.66, Z1 + 0.06), 0, 128, Color(1.0, 0.20, 0.12), 0.0024))
	warm(Vector3(0.0, 2.5, Z1 + 0.5), 1.3, 2.6, Color(1.0, 0.16, 0.10))
	signs.append(neon("POOL", Vector3(2.95, 2.45, Z0 - 0.02), 180, 110, Color(0.20, 1.0, 0.45), 0.0021))
	warm(Vector3(2.95, 2.4, Z0 - 0.35), 0.8, 1.8, Color(0.15, 1.0, 0.40))
	suits()
	m.poster("glace", Vector3(X1 - 0.005, 2.35, -4.45), -90, 0.72)
	m.poster("avril", Vector3(X0 + 0.005, 2.42, -5.45), 90, 0.66)
	m.poster("moulin", Vector3(3.05, 1.62, Z0 - 0.004), 180, 0.78)
	m.poster("bruant", Vector3(4.05, 1.62, Z0 - 0.004), 180, 0.78)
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
			q.set_surface_override_material(k, m.glow(Color(1.0, 0.10, 0.06) if k % 2 == 0 else Color(1.0, 0.72, 0.36), 2.2))
		i += 1
	warm(Vector3(2.55, 2.2, Z1 + 0.4), 0.7, 1.8, Color(1.0, 0.40, 0.22))

func pool_text() -> String:
	if pool.playing:
		return "Your game is not over"
	if pool.games <= 0:
		return "Closed until tomorrow"
	return "Pot the black ball in 3 shots.\nWin = %s" % Hud.money(minf(pool.price(), m.g.cash) * 2)

func live(t: float) -> void:
	for i in screens.size():
		screens[i].light_energy = 0.45 + 0.12 * sin(t * (3.1 + i)) + (0.10 if fmod(t + i * 1.7, 4.0) < 0.12 else 0.0)
	seer_l.light_energy = 0.55 + 0.25 * sin(t * 1.3)
