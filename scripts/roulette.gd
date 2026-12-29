class_name Roulette
extends Node3D
## The table in the back. Opens on night 2. Bets sit on "spots": a number, or red, black, even, odd, low, high, d1, d2, d3.
const TOP := 0.838
const BOARD := Vector2(1.02, 0.76)
const BX := 0.31
const ARM := Vector3(0.42, -0.62, -0.18) # where your shoulder is, seen from the camera
var m # main scene
var wheel: Node3D
var rotor: Node3D
var ball: MeshInstance3D
var cover: Node3D
var mark: MeshInstance3D
var win_mark: MeshInstance3D
var spots := {}
var bets := {}
var last := {}
var stacks: Array = []
var chip_i := 1 # the middle one: it is the smallest that brings the two spins
var ui := HBoxContainer.new()
var chip_btns: Array = []
var spin_btn: Button
var info: Label3D
var hist: Array = []
var hover_spot := ""
var spinning := false
var tt := 0.0
var from_a := 0.0
var pocket_a := 0.0
var ball_a := 0.0
var locked := true
var snd := AudioStreamPlayer.new()
signal stopped
const T := 10.5
var glow_pool: Array = []
var frame: Array = []
var cousin: Node3D

func setup(main) -> void:
	m = main
	var wood = m.mat(Color(1.0, 0.7, 0.5), 0.6, 0, "wood_table_worn", 1.2, true)
	var felt = m.mat(Color(0.06, 0.29, 0.17), 1.0, 0, "hessian_230", 3.0, true)
	var brass = m.mat(Color(0.85, 0.58, 0.22), 0.3, 0.7)
	m.box(Vector3(0, 0.79, 0), Vector3(1.78, 0.07, 0.94), wood, self)
	m.box(Vector3(0, 0.829, 0), Vector3(1.68, 0.012, 0.84), felt, self)
	var legs: Node3D = m.prop("WoodenTable_03", Vector3.ZERO, 1.0, 0, self)
	legs.scale = Vector3(1.30, 0.92, 1.55)
	m.paint(legs, m.mat(Color(0.34, 0.21, 0.145), 0.62, 0, "wood_table_worn", 1.1, true)) # it was a grey dresser under a casino table
	for z in [-0.445, 0.445]:
		m.box(Vector3(0, 0.84, z), Vector3(1.78, 0.03, 0.05), wood, self)
	for x in [-0.865, 0.865]:
		m.box(Vector3(x, 0.84, 0), Vector3(0.05, 0.03, 0.94), wood, self)
	var q := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = BOARD
	q.mesh = pm
	var bm := StandardMaterial3D.new()
	bm.albedo_texture = load("res://assets/tex/board.png")
	bm.roughness = 0.95
	bm.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	q.material_override = bm
	q.position = Vector3(BX, TOP, 0)
	add_child(q)
	wheel = load("res://assets/models/roulette.glb").instantiate()
	wheel.position = Vector3(-0.54, 0.83, 0)
	add_child(wheel)
	var wm := StandardMaterial3D.new()
	wm.albedo_texture = load("res://assets/tex/wheel.png")
	wm.roughness = 0.35
	wm.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	var shiny: StandardMaterial3D = m.mat(Color(0.75, 0.42, 0.25), 0.25, 0, "wood_table_worn", 2.0)
	shiny.uv1_world_triplanar = false
	for c in wheel.find_children("*", "MeshInstance3D", true, false):
		for i in c.mesh.get_surface_count():
			c.set_surface_override_material(i, { "Wood": shiny, "Wheel": wm, "Brass": brass }.get(c.mesh.surface_get_material(i).resource_name, brass))
	rotor = wheel.find_child("Rotor", true, false)
	ball = MeshInstance3D.new()
	var sp := SphereMesh.new()
	sp.radius = 0.0115
	sp.height = 0.023
	ball.mesh = sp
	ball.material_override = m.mat(Color(0.97, 0.96, 0.92), 0.15)
	wheel.add_child(ball)
	mark = _mark(Color(1.0, 0.85, 0.4, 0.35))
	win_mark = _mark(Color(1.0, 0.9, 0.3, 0.75))
	for i in 24:
		glow_pool.append(_mark(Color(1.0, 0.85, 0.4, 0.22)))
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color(1.0, 0.82, 0.25)
	gm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	for i in 4:
		var e: MeshInstance3D = m.box(Vector3.ZERO, Vector3.ONE, gm, self)
		e.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		e.visible = false
		frame.append(e)
	# a cousin runs the table
	cousin = Node3D.new()
	cousin.position = Vector3(-0.215, 0.835, -0.33)
	add_child(cousin)
	m.prop("street_rat", Vector3.ZERO, 3.6, 0, cousin)
	for sx in [-1, 1]:
		var bow: MeshInstance3D = m.cyl(Vector3(sx * 0.014, 0.05, 0.128), 0.012, 0.022, m.mat(Color(0.75, 0.05, 0.05), 0.6), cousin, 0.003)
		bow.rotation.z = sx * PI / 2
	# spots, in board cells (13 x 5)
	spots["0"] = Rect2(0, 0, 1, 3)
	for n in range(1, 37):
		spots[str(n)] = Rect2(1 + (n - 1) / 3, 2 - (n - 1) % 3, 1, 1)
	for i in 3:
		spots["d%d" % (i + 1)] = Rect2(1 + 4 * i, 3, 4, 1)
	var o := ["low", "even", "red", "black", "odd", "high"]
	for i in 6:
		spots[o[i]] = Rect2(1 + 2 * i, 4, 2, 1)
	info = Label3D.new()
	info.font = m.hud.f40
	info.font_size = 90
	info.pixel_size = 0.0009
	info.modulate = Color(1.0, 0.86, 0.5)
	info.outline_size = 18
	info.outline_modulate = Color(0.05, 0.02, 0.02)
	info.rotation.x = -PI / 2
	info.position = Vector3(-0.54, 0.842, 0.375)
	add_child(info)
	rail_l = Label3D.new()
	rail_l.text = "FIRST WIN TONIGHT: +%d SPINS" % Rules.TABLE_SPINS
	rail_l.font = m.hud.f40
	rail_l.font_size = 90
	rail_l.pixel_size = 0.00036
	rail_l.rotation.x = -PI / 2
	rail_l.position = Vector3(BX, 0.8375, 0.400)
	add_child(rail_l)
	cover = load("res://assets/models/tarp2.glb").instantiate()
	var cloth = m.mat(Color(0.6, 0.3, 0.26), 1.0, 0, "hessian_230", 2.2, true)
	cloth.cull_mode = BaseMaterial3D.CULL_DISABLED
	cloth.uv1_world_triplanar = false
	m.paint(cover, cloth)
	add_child(cover)
	snd.stream = load("res://assets/sfx/rwheel.ogg")
	snd.bus = "Sfx"
	snd.volume_db = -6
	add_child(snd)
	# buttons
	ui.alignment = BoxContainer.ALIGNMENT_CENTER
	ui.add_theme_constant_override("separation", 5)
	m.hud.put(ui, Rect2(130, 330, 380, 24), m.hud.root)
	for i in 3:
		var b: Button = m.hud.button("", func(): chip_i = i; m.play("chips", -12); refresh())
		ui.add_child(b)
		chip_btns.append(b)
	ui.add_child(m.hud.button("Same", repeat))
	ui.add_child(m.hud.button("Clear", clear))
	spin_btn = m.hud.button("Spin", spin)
	ui.add_child(spin_btn)
	ui.add_child(m.hud.button("Leave (Esc)", func(): m.stand_up()))
	ui.hide()

func _mark(c: Color) -> MeshInstance3D:
	var q := MeshInstance3D.new()
	var p := PlaneMesh.new()
	p.size = Vector2.ONE
	q.mesh = p
	var mm := StandardMaterial3D.new()
	mm.albedo_color = c
	mm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	q.material_override = mm
	q.visible = false
	add_child(q)
	return q

func put_mark(q: MeshInstance3D, spot: String, y: float) -> void:
	q.visible = spot != ""
	if spot == "":
		return
	var c := center(spot)
	var r: Rect2 = spots[spot]
	q.position = Vector3(c.x, TOP + y, c.y)
	q.scale = Vector3(r.size.x * BOARD.x / 13.0, 1, r.size.y * BOARD.y / 5.0)

func center(spot: String) -> Vector2:
	var p: Vector2 = (spots[spot] as Rect2).get_center()
	return Vector2(BX - BOARD.x / 2 + p.x * BOARD.x / 13.0, -BOARD.y / 2 + p.y * BOARD.y / 5.0)

func chip(i: int) -> float:
	return m.g.chip(i)

## Gold words on the felt. They go dark when the two spins are taken.
var rail_l: Label3D
func rail() -> void:
	rail_l.visible = m.g.roulette_open()
	rail_l.text = "FIRST WIN WITH %s: +%d SPINS" % [Hud.money(chip(1)), Rules.TABLE_SPINS]
	rail_l.modulate = Color(0.30, 0.25, 0.17) if m.g.first_win.has("roulette") else Color(0.95, 0.74, 0.36)

func total() -> float:
	var s := 0.0
	for k in bets:
		s += bets[k]
	return s

func refresh() -> void:
	m.g.staked = total()
	for i in 3:
		chip_btns[i].text = ("[ %s ]" if i == chip_i else "%s") % Hud.money(chip(i)) # the same sign as at the card table
		chip_btns[i].add_theme_color_override("font_color", Hud.GOLD if i == chip_i else Hud.INK)
	spin_btn.text = "Spin (%d)" % m.g.balls
	for s in stacks:
		s.queue_free()
	stacks.clear()
	for k in bets:
		var c := center(k)
		var h := Node3D.new()
		h.position = Vector3(c.x, TOP, c.y)
		add_child(h)
		var n := clampi(int(ceil(sqrt(bets[k] / float(chip(0))))), 1, 7)
		for i in n:
			var cc: MeshInstance3D = m.cyl(Vector3(0, 0.004 + i * 0.0075, 0), 0.024, 0.007, m.mat([Color(0.8, 0.12, 0.1), Color(0.95, 0.9, 0.8)][i % 2], 0.4), h)
			cc.name = "c%d" % i
		var l := Label3D.new()
		l.text = Hud.money(bets[k])
		l.font = m.hud.f40
		l.font_size = 80
		l.pixel_size = 0.0006
		l.outline_size = 22
		l.outline_modulate = Color(0.05, 0.02, 0.02)
		l.rotation.x = -PI / 2
		l.position = Vector3(0, n * 0.0075 + 0.012, 0.0)
		h.add_child(l)
		stacks.append(h)

func sit() -> void:
	win_mark.visible = false
	refresh()
	ui.show()

func leave() -> void:
	clear()
	ui.hide()
	outline("")

func clear() -> void:
	if spinning:
		return
	m.g.cash += total()
	bets.clear()
	refresh()

func add(spot: String, amount: float) -> void:
	amount = minf(amount, minf(m.g.cash, m.g.table_max() - total()))
	if amount <= 0:
		m.await_guard("Table limit is %s." % Hud.money(m.g.table_max()) if m.g.cash > 0 else "No money left.")
		return
	m.g.cash -= amount
	bets[spot] = bets.get(spot, 0) + amount
	m.play("chips", -8, 1.1)
	refresh()

func repeat() -> void:
	if spinning or last.is_empty():
		return
	clear()
	for k in last:
		if m.g.cash > 0 and total() < m.g.table_max():
			add(k, last[k])

func click() -> void:
	if not spinning and hover_spot != "":
		win_mark.visible = false
		var was := total()
		add(hover_spot, chip(chip_i))
		if total() > was: # your hand puts it there
			var c := center(hover_spot)
			m.me.tap(to_global(Vector3(c.x, TOP + 0.02, c.y)), "pinch", 0.34, "R", ARM)

func label(spot: String) -> String:
	if spot == "0":
		return "THE RAT (0)"
	return { "low": "1 TO 18", "high": "19 TO 36", "d1": "1 TO 12", "d2": "13 TO 24", "d3": "25 TO 36" }.get(spot, spot.to_upper())

## Finds the spot under the mouse.
func hover(from: Vector3, dir: Vector3) -> String:
	var o := to_local(from)
	var d := (global_transform.basis.inverse() * dir)
	hover_spot = ""
	if d.y < 0 and not spinning:
		var p := o + d * ((TOP - o.y) / d.y)
		var u := Vector2((p.x - BX + BOARD.x / 2) / BOARD.x * 13.0, (p.z + BOARD.y / 2) / BOARD.y * 5.0)
		for k in spots:
			if (spots[k] as Rect2).has_point(u):
				hover_spot = k
				break
	outline(hover_spot)
	return hover_spot

## Gold frame around the spot, soft light on every number it covers.
func outline(spot: String) -> void:
	for e in frame:
		e.visible = spot != ""
	for g2 in glow_pool:
		g2.visible = false
	if spot == "":
		return
	var c := center(spot)
	var r: Rect2 = spots[spot]
	var hx := r.size.x * BOARD.x / 26.0
	var hz := r.size.y * BOARD.y / 10.0
	var w := 0.0065
	var y := TOP + 0.004
	for i in 2:
		var sg := -1.0 if i == 0 else 1.0
		frame[i].position = Vector3(c.x, y, c.y + sg * hz)
		frame[i].scale = Vector3(hx * 2 + w, 0.004, w)
		frame[i + 2].position = Vector3(c.x + sg * hx, y, c.y)
		frame[i + 2].scale = Vector3(w, 0.004, hz * 2 + w)
	var k := 0
	for n in range(0, 37):
		if Rules.bet_wins(spot, n) and k < glow_pool.size():
			put_mark(glow_pool[k], str(n), 0.0025)
			k += 1


var owed := {} # what the ball will bring (Rules.ball_result), known before you see it

func spin() -> void:
	if spinning or m.busy:
		return
	if m.g.balls <= 0:
		m.await_guard("Table is closed until tomorrow.")
		return
	if total() == 0:
		m.await_guard("Put some chips down first.")
		return
	m.busy = true
	m.g.balls -= 1
	last = bets.duplicate()
	refresh()
	var n: int = m.g.rng.randi_range(0, 36)
	pocket_a = Rules.WHEEL.find(n) * TAU / 37.0
	owed = m.g.ball_result(bets, n)
	m.unsaved = true
	tt = 0.0
	spinning = true
	locked = false
	outline("")
	m.play("cards", -10)
	ui.hide()
	snd.play()
	m.me.tap(wheel.global_position + global_basis * Vector3(0.16, 0.10, 0.16), "flat", 0.5, "R", ARM)
	m.set_view("wheel", 1.6)
	m.chat(["No more bets. No more hope.", "Round and round. Like my nephew.", "Do not blow on the ball. It is a health thing."][randi() % 3])
	await stopped
	# the answer comes at once, while you still look at the wheel. The money right after it.
	var res := owed
	var win: float = res.back + res.bonus
	for k in bets:
		if String(k).is_valid_int() and Rules.bet_wins(k, n):
			m.goal("number")
	hist.push_front("RAT" if n == 0 else str(n))
	hist = hist.slice(0, 7)
	info.text = "  ".join(hist)
	var cn := "RAT" if n == 0 else "%d %s" % [n, "RED" if Rules.RED.has(n) else "BLACK"]
	big_text(cn, Color("ff6a50") if Rules.RED.has(n) else (Color("7dff8a") if n == 0 else Color("f4ead0")), Vector3(-0.54, 1.06, -0.10), 0.62)
	m.play("coin9" if win > 0 else "stop_last", -14 if win > 0 else -8, 1.1)
	put_mark(win_mark, str(n), 0.003)
	await m.wait(0.75)
	spinning = false
	m.set_view("roulette", 0.7)
	await m.wait(0.55)
	if win > 0:
		big_text("+%s" % Hud.money(win), Color("ffd84a"), Vector3(BX, 0.98, 0.12), 1.3)
		m.coins.position = to_global(Vector3(BX, 1.0, 0.0))
		m.coins.amount = 40
		m.coins.restart()
	m.g.ball_pay(res)
	owed = {}
	if n == 0 and win == 0:
		m.play("squeak2", -8, 0.8)
		m.hud.note("RAT. You lose it all.")
	elif win > 0:
		var straight: bool = res.back >= res.stake * 30.0 # one number
		m.play("payout" if win > total() * 2 else "coin4", 0 if straight or res.bonus > 0.0 else -5)
		if straight:
			m.play("win_low", -1)
			m.party(1.8, "clap")
		m.hud.bump()
		m.hud.note("%s.  +%s%s%s" % [label(str(n)), Hud.money(win), ",  with your bonus" if res.bonus > 0.0 else "", ",  +%d spins" % res.spins if res.spins > 0 else ""], 4.0)
	else:
		m.play("chips", -8, 0.7)
		m.hud.note("%s.  Lost." % label(str(n)))
	if res.elephant > 0:
		m.hud.note("Lucky Elephant: +%s back." % Hud.money(res.elephant))
	if res.spins > 0:
		m.spins_show(res.spins)
	if res.bet:
		m.bet_win()
	var idx := 0
	for s in stacks:
		var won: bool = Rules.bet_wins(bets.keys()[idx], n)
		idx += 1
		var tw := create_tween()
		tw.tween_property(s, "position", Vector3(s.position.x, TOP, 0.62 if won else -0.42), 0.7).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT).set_delay(0.05 * idx)
	bets.clear()
	await m.wait(0.95)
	m.fast = false
	m.coins.position = m.machine_root.position + Vector3(0, 0.62, 0.3)
	ui.visible = m.view == "roulette"
	refresh()
	m.busy = false
	m.keep_run() # like the machine: a finished ball is in the file

## A click while the ball rolls: it goes on just before it drops, picture and sound together.
func hurry() -> void:
	if not spinning:
		return
	if tt < T * 0.52:
		tt = T * 0.52
		snd.seek(tt)
	m.fast = true

func big_text(txt: String, col: Color, at: Vector3, sz: float) -> void:
	var l := Label3D.new()
	l.text = txt
	l.font = m.hud.f40
	l.font_size = 150
	l.pixel_size = 0.001
	l.modulate = col
	l.outline_size = 36
	l.outline_modulate = Color(0.06, 0.02, 0.02)
	l.no_depth_test = true
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.position = at
	l.scale = Vector3.ONE * 0.1
	add_child(l)
	var tw := create_tween()
	tw.tween_property(l, "scale", Vector3.ONE * sz, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(1.5)
	tw.tween_property(l, "modulate:a", 0.0, 0.4)
	tw.parallel().tween_property(l, "outline_modulate:a", 0.0, 0.4)
	tw.tween_callback(l.queue_free)

func _process(dt: float) -> void:
	if rotor == null:
		return
	rotor.rotation.y += dt * (lerpf(1.7, 0.45, minf(tt / T, 1.0)) if spinning else 0.25)
	if cousin:
		var tm := Time.get_ticks_msec() * 0.001
		cousin.scale.y = 1.0 + sin(tm * 3.1) * 0.02
		cousin.rotation.y = lerp_angle(cousin.rotation.y, (-0.9 + sin(tm * 9.0) * 0.05) if spinning else sin(tm * 0.7) * 0.3 + 0.3, 1.0 - exp(-4.0 * dt))
	win_mark.material_override.albedo_color.a = 0.45 + 0.3 * sin(Time.get_ticks_msec() * 0.008)
	var r := 0.147
	var y := 0.030
	if spinning:
		tt += dt
		var u := minf(tt / T, 1.0)
		# relative to the rotor: many turns, then it drops, hops over a few pockets and settles
		ball_a = pocket_a + TAU * 13.0 * pow(1.0 - u, 2.6)
		var drop := smoothstep(0.55, 0.74, u)
		r = lerpf(0.262, 0.147, drop)
		var fade := clampf((0.95 - u) / 0.28, 0.0, 1.0)
		# the knocks are in rwheel.ogg at the moments when hop is 0, see tools/roulette_sound.py
		var hop := absf(cos((u - 0.67) * 46.0)) * fade * smoothstep(0.62, 0.68, u)
		y = lerpf(0.083, 0.030, drop) + hop * 0.03 * fade
		if u >= 1.0 and not locked:
			locked = true
			stopped.emit()
	else:
		ball_a = pocket_a
	var a := ball_a - rotor.rotation.y
	ball.position = Vector3(sin(a) * r, y, -cos(a) * r)
