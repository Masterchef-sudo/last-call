class_name Casino
extends Node3D
## The hall behind the opening: carpet, damask, the pool table, old slots, arcade boxes, a card table.
## The big machine, the shelves and the roulette table stand here too, but main.gd owns them.
const X0 := -1.66
const X1 := 6.35
const Z0 := -1.60
const Z1 := -6.40
const TOP := 3.0
const CEILING := 2 # render layer
const POOL_AT := Vector3(2.75, 0.0, -3.55)
const WHEEL_AT := Vector3(5.52, 0.0, -3.30)
const CARDS_AT := Vector3(5.10, 0.0, -5.38)
const SEER_AT := Vector3(-1.13, 0.0, -4.42)
var m
var pool := Pool.new()
var seer: Node3D
var seer_l: OmniLight3D
var pool_l: SpotLight3D
var screens: Array = []
var signs: Array = []
var slot_on := [false, false, false]
var drums := [] # for each old slot: three drums and the lever
var slot_parts := [] # the pieces of its model: [mesh, where it turns], body first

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
	var wood: Material = m.mat(Color(0.34, 0.22, 0.16), 0.5, 0, "wood_table_worn", 1.1)
	var plank: Material = m.mat(Color(0.20, 0.135, 0.10), 0.7, 0, "wood_table_worn", 0.7)
	var gold: Material = m.mat(Color(0.62, 0.44, 0.18), 0.38, 0.85)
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
	pool_l = s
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
	l.outline_size = 9
	l.set_meta("c", c)
	m.light_neon(l, c, 1.0)
	return l

func things() -> void:
	add_child(pool)
	pool.position = POOL_AT
	pool.rotation.y = PI / 2
	pool.setup(m)
	m.solid(POOL_AT + Vector3(0, 0.45, 0), Vector3(2.94, 0.9, 1.50))
	var ph: Dictionary = m.hot(pool.get_node("Table"), POOL_AT + Vector3(0, 0.75, 0), Vector3(2.9, 0.5, 1.46), "walk", func(): return "POOL", func(): return pool_text(), m.sit_pool)
	ph["price"] = func(): return [pool.price(), m.g.cash >= pool.price()] if pool.games > 0 and not pool.playing else []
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
		var sl: Node3D = m.prop("vslot:vslot", Vector3(x, 0.532, Z1 + 0.36), 1.0, 0, self)
		drums.append(cut_slot(sl))
		m.prop("cstool:cstool", Vector3(x + [0.05, -0.04, 0.10][i], 0, Z1 + 1.02 + [0.0, 0.10, -0.03][i]), 0.86, [10, 80, 200][i], self)
		m.wall_box(x - 0.33, x + 0.33, Z1, Z1 + 0.62, 0, 1.5)
		m.solid(Vector3(x, 0.35, Z1 + 1.04), Vector3(0.36, 0.7, 0.36))
		var sw: OmniLight3D = warm(Vector3(x, 1.75, Z1 + 0.62), 0.55, 1.1)
		var sh: Dictionary = m.hot(sl, Vector3(x, 0.95, Z1 + 0.36), Vector3(0.62, 0.95, 0.5), "walk", func(): return "OLD SLOT", func(): return slot_text(), func(): old_slot(i, sl, sw))
		sh["price"] = func(): return [Coins.price(m.g), m.g.cash >= Coins.price(m.g)] if Coins.left(m.g) > 0 else []
	# arcade boxes on the left
	for a in [["arcade1:arcade1", Vector3(X0 + 0.50, 0, -2.52), 90.0, Color(0.35, 0.75, 1.0)], ["arcade3:arcade3", Vector3(X0 + 0.42, 0, -3.42), 90.0, Color(1.0, 0.45, 0.85)]]:
		var n: Node3D = m.prop(a[0], a[1], 1.0, a[2], self)
		m.solid(a[1] + Vector3(0, 0.95, 0), Vector3(0.86, 1.9, 0.76))
		var l: OmniLight3D = warm(a[1] + Vector3(0.52, 1.35, 0), 0.5, 1.3, a[3])
		screens.append(l)
		if a[0].begins_with("arcade1"):
			dim(n, "BodyLateral", Color(0.30, 0.24, 0.36))
	# she knows the future
	seer = m.prop("fortune:fortune", SEER_AT, 0.98, 90, self)
	seer_sign()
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

func pool_text() -> String:
	if pool.playing:
		return "Your game is not over"
	if pool.games <= 0:
		return "Closed until tomorrow"
	return "Pot the black ball in 3 shots.\nWin = %s" % Hud.money(pool.price() * 2)

func slot_text() -> String:
	var n := Coins.left(m.g)
	return "No more coins today" if n <= 0 else "One coin, one spin.  %d left tonight" % n

## The drums and the lever are cut out of the slot model itself, so they can turn.
const DRUM_Y := 0.4949
const DRUM_Z := -0.0446
const DRUM_X := [-0.0991, -0.0348, 0.0285]
const DRUM_0 := [82.0, 82.0, -1.4]
const LEVER_AT := Vector3(0.2, 0.352, -0.045)

## Which piece a triangle belongs to: 0 body, 1 to 3 drums, 4 lever.
func part_of(a: Vector3, b: Vector3, c: Vector3) -> int:
	var lo := a.min(b).min(c)
	var hi := a.max(b).max(c)
	if lo.x > 0.1885 and lo.y > 0.28:
		return 4
	for i in 3:
		if absf(lo.x - DRUM_X[i]) < 0.031 and absf(hi.x - DRUM_X[i]) < 0.031:
			var on := true
			for v in [a, b, c]:
				on = on and absf(Vector2(v.y - DRUM_Y, v.z - DRUM_Z).length() - 0.1268) < 0.0015
			if on:
				return 1 + i
	return 0

## Splits the model once, then gives this slot its own drums and lever.
func cut_slot(n: Node3D) -> Array:
	var q: MeshInstance3D = n.find_children("*", "MeshInstance3D", true, false)[0]
	if slot_parts.is_empty():
		var src: Array = q.mesh.surface_get_arrays(0)
		var pts: PackedVector3Array = src[Mesh.ARRAY_VERTEX]
		var idx: PackedInt32Array = src[Mesh.ARRAY_INDEX]
		var sets := []
		for k in 5:
			sets.append(PackedInt32Array())
		for t in range(0, idx.size(), 3):
			var k := part_of(pts[idx[t]], pts[idx[t + 1]], pts[idx[t + 2]])
			for e in 3:
				sets[k].append(idx[t + e])
		for k in 5:
			var arr := src.duplicate()
			var at := Vector3.ZERO if k == 0 else (LEVER_AT if k == 4 else Vector3(DRUM_X[k - 1], DRUM_Y, DRUM_Z))
			var moved := pts.duplicate()
			for v in moved.size():
				moved[v] -= at
			arr[Mesh.ARRAY_VERTEX] = moved
			arr[Mesh.ARRAY_INDEX] = sets[k]
			var st := SurfaceTool.new()
			st.create_from_arrays(arr)
			st.deindex()
			st.index()
			st.set_material(q.mesh.surface_get_material(0))
			slot_parts.append([st.commit(), at])
	var out := []
	for k in range(1, 5):
		var d := MeshInstance3D.new()
		d.mesh = slot_parts[k][0]
		d.position = slot_parts[k][1]
		d.layers = q.layers
		q.add_child(d)
		out.append(d)
	q.mesh = slot_parts[0][0]
	for c in 3:
		out[c].rotation.x = drum_angle(c, randi() % 20)
	return out

## How far drum c is turned when picture k of the strip is on the line.
func drum_angle(c: int, k: int) -> float:
	return deg_to_rad(DRUM_0[c] + 18.0 * (k + 0.5) - 6.0)

## One press: a coin in, the lever, the drums stop one by one, the answer. The lamp over it blinks when it pays.
func old_slot(i: int, _n: Node3D, lamp: OmniLight3D) -> void:
	if slot_on[i] or m.busy or m.picking or not m.in_run:
		return
	var g = m.g
	if Coins.left(g) <= 0:
		m.await_guard("No more coins today.")
		return
	var bet := Coins.price(g)
	if g.cash < bet:
		m.await_guard("You need %s." % Hud.money(bet))
		return
	slot_on[i] = true
	var got := Coins.pull(g)
	var stop := Coins.stops(got[1])
	m.play("coin1", -8)
	m.play("lever", -12, 1.25)
	m.refresh()
	pool.keep()
	var arm := create_tween().set_trans(Tween.TRANS_SINE)
	arm.tween_property(drums[i][3], "rotation:x", 0.75, 0.16)
	arm.tween_property(drums[i][3], "rotation:x", 0.0, 0.4).set_ease(Tween.EASE_OUT)
	await get_tree().create_timer(0.14).timeout
	# two alike: the last drum keeps you waiting
	var near: bool = Coins.STRIP[stop[0]] == Coins.STRIP[stop[1]]
	for c in 3:
		var d: MeshInstance3D = drums[i][c]
		var from: float = fposmod(d.rotation.x, TAU)
		var to: float = drum_angle(c, stop[c])
		while to < from + TAU * (1.6 + 0.8 * c):
			to += TAU
		if c == 2 and near:
			to += TAU
		d.rotation.x = from
		var secs: float = 0.75 + 0.32 * c + (0.65 if c == 2 and near else 0.0)
		var tw := create_tween()
		tw.tween_property(d, "rotation:x", to + 0.05, secs).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_callback(func(): m.play("stop", -14, 1.3))
		tw.tween_property(d, "rotation:x", to, 0.12).set_trans(Tween.TRANS_SINE)
		if c == 2:
			await tw.finished
	slot_on[i] = false
	if g != m.g or not m.in_run:
		return
	if got[0] == 0:
		m.hud.note("Nothing.", 1.4)
		return
	g.cash += bet * got[0]
	m.hud.note("%s!  +%s" % [got[1].capitalize(), Hud.money(bet * got[0])], 2.4)
	m.hud.bump()
	m.play("coins" if got[0] >= 10 else "coin4", -8)
	m.refresh()
	pool.keep()
	var bl := create_tween()
	for k in mini(8, 1 + int(got[0])):
		bl.tween_property(lamp, "light_energy", 1.6, 0.07)
		bl.tween_property(lamp, "light_energy", 0.55, 0.12)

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
	for i in screens.size():
		screens[i].light_energy = 0.45 + 0.12 * sin(t * (3.1 + i)) + (0.10 if fmod(t + i * 1.7, 4.0) < 0.12 else 0.0)
	# while you play the lamp is out of the way and all of its light falls on the cloth
	pool_l.light_energy = lerpf(pool_l.light_energy, 3.2 if m.view == "pool" else 7.0, 0.1)
	for i in signs.size():
		m.light_neon(signs[i], signs[i].get_meta("c"), 1.0 + (0.6 * float(int(t * 5.0 + i) % 2) if m.party_t > 0.0 and not m.cfg.calm else 0.0))
	seer_l.light_energy = 0.55 + 0.25 * sin(t * 1.3)
