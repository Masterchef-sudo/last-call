class_name Blackjack
extends Node3D
## The card table in the middle of the hall, with the dealer behind it. Rules (and the money) are in rules.gd,
## this file only shows the cards and takes your Hit, Stand and Double.
const TOP := 0.784
const CARD := Vector2(0.122, 0.177)
const YOU_Z := 0.25
const HOUSE_Z := -0.19
const STEP := 0.078
const SHOE := Vector3(-0.36, TOP, -0.22)
const BET_AT := Vector3(0.0, TOP, 0.07)
const ATLAS = preload("res://assets/tex/cards.png")
var m # main scene
var cover: Node3D
var you: Array = [] # card meshes on the table, in the order of g.bj_you
var house: Array = []
var chips: Node3D
var you_l: Label3D
var house_l: Label3D
var ui := HBoxContainer.new()
var bet_btns: Array = []
var deal_btn: Button
var hit_btn: Button
var stand_btn: Button
var double_btn: Button
var leave_btn: Button
var pick := 1 # which of the three bets
var hidden := false # her second card lies face down
var deck: Array = []

func setup(main) -> void:
	m = main
	for i in 9: # the deck, face down
		var c := _card(-1)
		c.position = SHOE + Vector3(0, 0.002 - 0.0012 * i, 0)
		add_child(c)
		deck.append(c)
	you_l = _label(Vector3(-0.19, TOP + 0.004, YOU_Z))
	house_l = _label(Vector3(-0.19, TOP + 0.004, HOUSE_Z))
	rail_l = _label(Vector3(-0.158, TOP + 0.0015, 0.02)) # inside the circle, between the two totals. No card and no chip lies there
	rail_l.text = "FIRST WIN\nTONIGHT\n+%d SPINS" % Rules.TABLE_SPINS
	rail_l.pixel_size = 0.00034
	rail_l.line_spacing = -14
	rail_l.outline_size = 0
	# the bet: the chips of the chip model without the cards that lie beside them
	chips = Node3D.new()
	chips.position = BET_AT
	chips.visible = false
	add_child(chips)
	var pile: Node3D = m.prop("chips:chips", Vector3(-0.045, 0, 0), 1.0, 0, chips)
	var none := StandardMaterial3D.new()
	none.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	none.albedo_color.a = 0.0
	for q in pile.find_children("*", "MeshInstance3D", true, false):
		for i in q.mesh.get_surface_count():
			if str(q.mesh.surface_get_material(i).resource_name).begins_with("Mat.1"):
				q.set_surface_override_material(i, none)
	cover = load("res://assets/models/tarp2.glb").instantiate()
	var cloth = m.mat(Color(0.6, 0.3, 0.26), 1.0, 0, "hessian_230", 2.2, true)
	cloth.cull_mode = BaseMaterial3D.CULL_DISABLED
	cloth.uv1_world_triplanar = false
	m.paint(cover, cloth)
	cover.scale = Vector3(0.98, 1.05, 1.85)
	add_child(cover)
	ui.alignment = BoxContainer.ALIGNMENT_CENTER
	ui.add_theme_constant_override("separation", 5)
	m.hud.put(ui, Rect2(110, 330, 420, 24), m.hud.root)
	for i in 3:
		var b: Button = m.hud.button("", func(): pick = i; m.play("chips", -12); refresh())
		ui.add_child(b)
		bet_btns.append(b)
	deal_btn = m.hud.button("Deal", deal)
	hit_btn = m.hud.button("Hit", hit)
	stand_btn = m.hud.button("Stand", stand)
	double_btn = m.hud.button("Double", double)
	leave_btn = m.hud.button("Leave (Esc)", func(): m.stand_up())
	for b in [deal_btn, hit_btn, stand_btn, double_btn, leave_btn]:
		ui.add_child(b)
	ui.hide()

func _card(k: int) -> MeshInstance3D:
	var q := MeshInstance3D.new()
	var p := PlaneMesh.new()
	p.size = CARD
	q.mesh = p
	var mt := StandardMaterial3D.new()
	mt.albedo_texture = ATLAS
	mt.albedo_color = Color(0.78, 0.76, 0.72) # the lamp above is strong
	mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	mt.roughness = 0.75
	mt.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	q.material_override = mt
	face(q, k)
	return q

## k < 0 shows the back.
func face(q: MeshInstance3D, k: int) -> void:
	var col := 0 if k < 0 else k % 13
	var row := 4 if k < 0 else k / 13
	q.material_override.uv1_scale = Vector3(1.0 / 13.0, 1.0 / 5.0, 1.0)
	q.material_override.uv1_offset = Vector3(col / 13.0, row / 5.0, 0.0)
	q.set_meta("k", k)

func _label(at: Vector3) -> Label3D:
	var l := Label3D.new()
	l.font = m.hud.f40
	l.font_size = 90
	l.pixel_size = 0.0008
	l.modulate = Color(1.0, 0.86, 0.5)
	l.outline_size = 24
	l.outline_modulate = Color(0.05, 0.02, 0.02)
	l.rotation.x = -PI / 2
	l.position = at
	add_child(l)
	return l

## Gold words printed on the felt. They go dark when the two spins are taken.
var rail_l: Label3D
func rail() -> void:
	rail_l.visible = m.g.cards_open()
	var sum := "WITH " + Hud.money(m.g.bj_chip(1))
	rail_l.text = "FIRST WIN\n%s\n+%d SPINS" % [sum, Rules.TABLE_SPINS]
	rail_l.pixel_size = 0.00032 * minf(1.0, 11.0 / sum.length())
	rail_l.modulate = Color(0.30, 0.25, 0.17) if m.g.first_win.has("cards") else Color(0.95, 0.74, 0.36)

func refresh() -> void:
	var live: bool = m.g.bj_live()
	for i in 3:
		bet_btns[i].add_theme_color_override("font_color", Hud.GOLD if i == pick else Hud.CREAM)
		bet_btns[i].text = ("[ %s ]" if i == pick else "%s") % Hud.money(m.g.bj_chip(i))
		bet_btns[i].visible = not live
	deal_btn.text = "Deal %s  (%d left)" % [Hud.money(minf(m.g.bj_chip(pick), floorf(m.g.cash))), m.g.hands]
	deal_btn.visible = not live
	leave_btn.visible = not live
	hit_btn.visible = live
	stand_btn.visible = live
	double_btn.visible = m.g.bj_can_double()
	totals()
	if not live and m.g.next_mult > 1.0: # the bonus works here too
		deal_btn.text = "Deal %s, win %s  (%d left)" % [Hud.money(minf(m.g.bj_chip(pick), floorf(m.g.cash))), Hud.times(m.g.next_mult), m.g.hands]

func totals() -> void:
	you_l.text = _sum(m.g.bj_you.slice(0, you.size()))
	house_l.text = _sum(m.g.bj_dealer.slice(0, 1 if hidden else house.size()))

func _sum(c: Array) -> String:
	return "" if c.is_empty() else str(Rules.bj_total(c)[0])

func sit() -> void:
	refresh()
	ui.show()

## Getting up in the middle of a hand: you stand, and the money is paid at once.
func leave() -> void:
	if m.g.bj_live():
		var r: Dictionary = m.g.bj_finish()
		m.hud.note("You stand up.  %s" % result(r), 4.0)
		if r.done:
			m.bet_win()
		m.keep_run()
	clear()
	ui.hide()

func clear() -> void:
	for c in you + house:
		c.queue_free()
	you.clear()
	house.clear()
	chips.visible = false
	hidden = false
	you_l.text = ""
	house_l.text = ""

func slot(row: Array, i: int, z: float) -> Vector3:
	return Vector3((i - 0.5) * STEP, TOP + 0.0016 * (i + 1), z)

## One card slides out of the deck.
func give(row: Array, k: int, z: float, down := false) -> void:
	var c := _card(-1 if down else k)
	c.position = SHOE + Vector3(0, 0.004, 0)
	c.rotation.y = 0.9
	add_child(c)
	var i := row.size()
	row.append(c)
	m.play("cards", -10, randf_range(0.95, 1.1))
	var tw := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.tween_property(c, "position", slot(row, i, z), 0.24 * (0.4 if m.auto else 1.0))
	tw.tween_property(c, "rotation:y", randf_range(-0.04, 0.04), 0.24 * (0.4 if m.auto else 1.0))
	await m.wait(0.3)

func turn(c: MeshInstance3D, k: int) -> void:
	var t := 0.14 * (0.4 if m.auto else 1.0)
	var tw := create_tween()
	tw.tween_property(c, "scale:x", 0.02, t)
	tw.tween_callback(face.bind(c, k))
	tw.tween_property(c, "scale:x", 1.0, t)
	m.play("cards", -12, 1.2)
	await tw.finished

func deal() -> void:
	var g: Rules = m.g
	if m.busy or g.bj_live():
		return
	if g.passed:
		m.await_guard("You passed out. Pay Vince.")
		return
	if g.hands <= 0:
		m.await_guard("The table is closed until tomorrow.")
		return
	if g.cash < 1:
		m.await_guard("No money left.")
		return
	m.busy = true
	clear()
	if not g.bj_deal(g.bj_chip(pick)):
		m.busy = false
		return
	m.unsaved = true
	m.refresh()
	chips.visible = true
	chips.scale = Vector3.ONE * [0.7, 0.95, 1.2][pick]
	m.play("chips", -8, 1.0)
	ui.hide()
	hidden = true
	for i in 2:
		await give(you, g.bj_you[i], YOU_Z)
		totals()
		await give(house, g.bj_dealer[i], HOUSE_Z, i == 1)
		totals()
	m.busy = false
	if g.bj_over():
		await settle()
	elif m.view == "blackjack":
		ui.show()
		refresh()

func hit() -> void:
	var g: Rules = m.g
	if m.busy or not g.bj_live() or g.bj_over():
		return
	m.busy = true
	g.bj_hit()
	m.unsaved = true
	await give(you, g.bj_you[-1], YOU_Z)
	refresh()
	m.busy = false
	if g.bj_live() and g.bj_over():
		await settle()

func stand() -> void:
	if m.busy or not m.g.bj_live():
		return
	await settle()

func double() -> void:
	var g: Rules = m.g
	if m.busy or not g.bj_can_double():
		return
	m.busy = true
	g.bj_double()
	m.unsaved = true
	chips.scale *= 1.3
	m.play("chips", -8, 0.9)
	m.refresh()
	await give(you, g.bj_you[-1], YOU_Z)
	totals()
	m.busy = false
	await settle()

## Her card turns, she draws, the money moves.
func settle() -> void:
	var g: Rules = m.g
	m.busy = true
	ui.hide()
	await m.wait(0.3)
	if house.size() > 1:
		await turn(house[1], g.bj_dealer[1])
	hidden = false
	totals()
	if g.bj_live():
		g.bj_dealer_play()
		while house.size() < g.bj_dealer.size():
			await m.wait(0.3)
			await give(house, g.bj_dealer[house.size()], HOUSE_Z)
			totals()
	var mine: int = Rules.bj_total(g.bj_you)[0]
	var natural := Rules.bj_natural(g.bj_you)
	var r: Dictionary = g.bj_end()
	await m.wait(0.3)
	if not r.is_empty():
		var word := "BUST" if mine > 21 else ("PUSH" if r.back == r.bet else ("BLACKJACK" if natural and r.back > r.bet else ("YOU WIN" if r.back > r.bet else "DEALER WINS")))
		big_text(word, Color("ffd84a") if r.back > r.bet else (Color("f4ead0") if r.back == r.bet else Color("ff6a50")))
		if r.spins > 0:
			m.spins_show(r.spins)
		if r.done:
			m.bet_win()
		if r.back > r.bet:
			m.coins.position = to_global(Vector3(0, 1.0, 0.1))
			m.coins.amount = 40
			m.coins.restart()
			m.play("payout" if natural or r.bonus > 0 else "coin4", 0 if natural or r.bonus > 0 else -5)
			if natural:
				m.play("win_low", -3)
			m.hud.bump()
		else: # lost, or the same: the chips move
			m.play("chips", -8 if r.back <= 0 else -14, 0.7)
		m.hud.note(result(r))
		chips.visible = r.back > 0
	await m.wait(1.0)
	m.coins.position = m.machine_root.position + Vector3(0, 0.62, 0.3)
	m.busy = false
	m.refresh()
	m.keep_run()
	if m.view == "blackjack":
		ui.show()
		refresh()

func result(r: Dictionary) -> String:
	if r.back > r.bet:
		return "+%s" % Hud.money(r.back - r.bet + r.bonus) + (",  with your bonus" if r.bonus > 0 else "") + (",  +%d spins" % r.spins if r.spins > 0 else "")
	if r.back == r.bet:
		return "You get your %s back." % Hud.money(r.bet)
	if r.elephant > 0:
		return "Lost. Lucky Elephant: +%s back." % Hud.money(r.elephant)
	return "Lost %s." % Hud.money(r.bet)

func big_text(txt: String, col: Color) -> void:
	var l := Label3D.new()
	l.text = txt
	l.font = m.hud.f40
	l.font_size = 140
	l.pixel_size = 0.001
	l.modulate = col
	l.outline_size = 36
	l.outline_modulate = Color(0.06, 0.02, 0.02)
	l.no_depth_test = true
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.position = Vector3(0, 1.22, -0.55) # behind the dealer's cards, they must stay readable
	l.scale = Vector3.ONE * 0.1
	add_child(l)
	var tw := create_tween()
	tw.tween_property(l, "scale", Vector3.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(1.3)
	tw.tween_property(l, "modulate:a", 0.0, 0.35)
	tw.parallel().tween_property(l, "outline_modulate:a", 0.0, 0.35)
	tw.tween_callback(l.queue_free)
