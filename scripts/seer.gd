class_name Seer
extends Node3D
## The fortune teller. She sits behind the glass, moves her hands over the ball and looks at you.
## Between two nights three old tarot cards come up, all open. You take one, and it is the rule of the coming night.
## The card you took stays on the rail till morning. What the cards do is in rules.gd (FATES).
## Woman: Microsoft Rocketbox (MIT). Cards: Pamela Colman Smith, 1909.
const RAIL := Vector3(0.0, 1.112, 0.376) # everything here is in the measure of the cabinet
const CARD := Vector2(0.104, 0.178)
const GAP := 0.128
const BALL := Vector3(0.012, 1.262, 0.10)
signal chosen(id: String)
var m
var box: Node3D
var deal: Array = []
var cards: Array = []
var up := 0.0 # how far the cards are out
var busy := false
var dealing := false # a click makes the cards come faster
var words: Control # what the three cards do, under them on the screen
var woman: Node3D
var sk: Skeleton3D
var right: Limb
var left: Limb
var head_i := -1
var spine_i := -1
var head_rest: Basis
var look := Vector2.ZERO
var ball: MeshInstance3D
var ball_mat: StandardMaterial3D
var ball_l: OmniLight3D
var stir := 0.3
var round_ := 0 # an old deal stops when a new one starts

func setup(main, cabinet: Node3D) -> void:
	m = main
	box = cabinet
	box.add_child(self)
	sit_her()
	glass_ball()
	var brass: Material = m.mat(Color(0.62, 0.44, 0.18), 0.35, 0.9)
	m.box(RAIL + Vector3(0, -0.004, 0.012), Vector3(0.42, 0.022, 0.010), brass, self)
	m.box(RAIL + Vector3(0, -0.004, -0.012), Vector3(0.42, 0.022, 0.010), brass, self)
	m.box(RAIL + Vector3(0, -0.014, 0), Vector3(0.42, 0.010, 0.034), brass, self)
	for i in 3:
		cards.append(make_card(i))

func sit_her() -> void:
	woman = load("res://assets/models/seer.glb").instantiate()
	add_child(woman)
	woman.scale = Vector3.ONE * 0.80
	woman.position = Vector3(0, 0.335, -0.10)
	for q in woman.find_children("*", "MeshInstance3D", true, false):
		q.extra_cull_margin = 1.0
		for k in q.mesh.get_surface_count():
			var mt: BaseMaterial3D = q.mesh.surface_get_material(k).duplicate()
			mt.metallic = 0.0
			mt.metallic_specular = 0.35
			mt.roughness = 0.75
			if mt.resource_name.ends_with("hair"):
				mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
				mt.alpha_scissor_threshold = 0.45
				mt.cull_mode = BaseMaterial3D.CULL_DISABLED
			q.set_surface_override_material(k, mt)
	sk = woman.find_children("*", "Skeleton3D", true, false)[0]
	for a in woman.find_children("*", "AnimationPlayer", true, false):
		a.active = false
	right = Limb.new(sk, "R")
	left = Limb.new(sk, "L")
	head_i = sk.find_bone("Bip01 Head")
	spine_i = sk.find_bone("Bip01 Spine1")
	head_rest = sk.get_bone_global_rest(head_i).basis.orthonormalized()

func glass_ball() -> void:
	ball = MeshInstance3D.new()
	var s := SphereMesh.new()
	s.radius = 0.062
	s.height = 0.124
	s.radial_segments = 48
	s.rings = 24
	ball.mesh = s
	ball_mat = StandardMaterial3D.new()
	ball_mat.albedo_color = Color(0.50, 0.42, 0.62, 0.42)
	ball_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ball_mat.roughness = 0.03
	ball_mat.metallic_specular = 1.0
	ball_mat.rim_enabled = true
	ball_mat.rim = 0.7
	ball_mat.emission_enabled = true
	ball_mat.emission = Color(0.55, 0.36, 0.95)
	ball_mat.emission_energy_multiplier = 0.12
	ball.material_override = ball_mat
	ball.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ball.position = BALL
	add_child(ball)
	ball_l = OmniLight3D.new()
	ball_l.position = BALL + Vector3(0, 0.03, 0.03)
	ball_l.light_color = Color(0.80, 0.62, 1.0)
	ball_l.omni_range = 0.9
	ball_l.light_energy = 0.3
	add_child(ball_l)

func make_card(i: int) -> Dictionary:
	var n := Node3D.new()
	n.position = Vector3((i - 1) * GAP, RAIL.y - CARD.y / 2, RAIL.z)
	add_child(n)
	var c := { "node": n, "open": false, "tex": null, "id": "" }
	for f in 2:
		var q := MeshInstance3D.new()
		var qm := QuadMesh.new()
		qm.size = CARD
		q.mesh = qm
		var mt := StandardMaterial3D.new()
		mt.roughness = 0.7
		mt.albedo_color = Color(0.92, 0.88, 0.80)
		mt.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		if f == 1:
			mt.albedo_texture = load("res://assets/tarot/back.jpg")
			q.rotation.y = PI
		else:
			c.tex = mt
		q.position.z = 0.0008 if f == 0 else -0.0008
		q.material_override = mt
		n.add_child(q)
	n.rotation.y = PI
	n.visible = false
	var h: Dictionary = m.hot(n, to_global(Vector3((i - 1) * GAP, RAIL.y + CARD.y / 2, RAIL.z)), Vector3(0.05, CARD.y, GAP * 0.94), "seer", func(): return Rules.FATES[cards[i].id][0] if cards[i].id != "" else "", func(): return Rules.FATES[cards[i].id][1] if cards[i].id != "" else "", func(): take(i))
	h.area.collision_layer = 0
	c["hot"] = h
	return c

func eye() -> Array:
	return [to_global(Vector3(0, 1.47, 1.24)), to_global(Vector3(0, 1.235, 0.25)), 48.0]

## What the box says when you walk past.
func tag() -> String:
	if m.g.event != "":
		return "Tonight: %s\n%s" % [Rules.FATES[m.g.event][0], Rules.FATES[m.g.event][1]]
	return "She reads when the night is paid." if m.g.night < 2 else "She is tired. Come back when the night is paid."

func show_deal(ids: Array) -> void:
	round_ += 1
	var my := round_
	deal = ids.duplicate()
	stir = 1.0
	busy = true
	dealing = true
	hide_cards()
	m.play("whoosh", -14, 0.55)
	await m.wait(1.1)
	if my != round_:
		return
	for i in deal.size():
		put(i, deal[i])
		var n: Node3D = cards[i].node
		n.rotation = Vector3(0, PI, 0)
		n.position = Vector3((i - 1) * GAP, RAIL.y - CARD.y / 2 - 0.02, RAIL.z)
		var tw := create_tween()
		tw.tween_property(n, "position:y", RAIL.y + CARD.y / 2 - 0.006, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_delay(0.14 * i)
		m.play("cards", -12, 0.9 + 0.1 * i)
	await m.wait(0.85)
	for i in deal.size():
		if my != round_:
			return
		flip(i)
		await m.wait(0.28)
	if my != round_:
		return
	stir = 0.45
	busy = false
	dealing = false
	m.fast = false
	m.busy = false
	for i in deal.size():
		cards[i].hot.area.collision_layer = 1
	tell()

func put(i: int, id: String) -> void:
	var c: Dictionary = cards[i]
	c.open = false
	c.id = id
	c.tex.albedo_texture = load("res://assets/tarot/%s.jpg" % id)
	c.node.visible = true

func hide_cards() -> void:
	for c in cards:
		c.hot.area.collision_layer = 0
		c.node.visible = false
	if words:
		words.queue_free()
		words = null

## Name and rule of all three at once: you compare them, you do not hunt for them with the mouse.
func tell() -> void:
	var h: Hud = m.hud
	words = Control.new()
	words.size = Vector2(640, 360)
	words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.root.add_child(words)
	h.root.move_child(words, 1)
	for i in 2: # the cabinet behind the words is lit
		h.paper(Rect2(60, 278, 520, 46), words)
	for i in deal.size():
		var d: Array = Rules.FATES[deal[i]]
		var r := Rect2(62 + i * 174, 270, 168, 58)
		h.card_button(r, words, take.bind(i))
		for x in [["%d  %s" % [i + 1, d[0]], 12, Hud.GOLD, h.f40, 3, 18], [d[1], 13, Hud.INK, null, 21, 36]]:
			var l := h.label(x[1], x[2], x[3])
			l.text = x[0]
			l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			h.put(l, Rect2(r.position + Vector2(6, x[4]), Vector2(r.size.x - 12, x[5])), words, HORIZONTAL_ALIGNMENT_CENTER)
	h.fade_in(words)

func flip(i: int) -> void:
	var c: Dictionary = cards[i]
	if c.open:
		return
	c.open = true
	m.play("cards", -8, 1.15)
	var tw := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(c.node, "position:z", RAIL.z + 0.055, 0.12)
	tw.tween_property(c.node, "rotation:y", 0.0, 0.34)
	tw.tween_property(c.node, "position:z", RAIL.z, 0.14)

func take(i: int) -> void:
	if busy or m.busy or not m.g.reading or i < 0 or i >= deal.size():
		return
	busy = true
	m.busy = true
	var my := round_
	for c in cards:
		c.hot.area.collision_layer = 0
	if words:
		words.queue_free()
		words = null
	var id: String = deal[i]
	deal = []
	m.g.take_fate(id)
	m.save_run()
	m.hud.tip("", "")
	var n: Node3D = cards[i].node
	m.me.grab(func(): return n.global_position + Vector3(0, -0.10, 0) + global_basis.z * 0.10, Limb.hand((-global_basis.z + Vector3(0, 0.75, 0)).normalized(), -global_basis.x), "pinch", 1.3, "R", 9.0)
	await m.wait(0.3)
	stir = 1.0
	for k in 3:
		if k != i:
			put_away(k)
	var tw := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(n, "position", Vector3((i - 1) * 0.05, RAIL.y + 0.17, RAIL.z + 0.22), 0.45)
	tw.tween_interval(0.5)
	tw.tween_property(n, "position", Vector3(0, RAIL.y + CARD.y / 2 - 0.006, RAIL.z), 0.45)
	m.play("bell", -14, 0.7)
	await m.wait(1.5)
	if my != round_:
		return
	stir = 0.3
	busy = false
	chosen.emit(id)

func put_away(i: int) -> void:
	var n: Node3D = cards[i].node
	var tw := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tw.tween_property(n, "position:y", RAIL.y - CARD.y / 2 - 0.02, 0.35)
	tw.tween_callback(func(): n.visible = false)

## A new night or a loaded game: the card of tonight stands on the rail.
func reset() -> void:
	round_ += 1
	busy = false
	dealing = false
	deal = []
	stir = 0.3
	hide_cards()
	if m.in_run and Rules.FATES.has(m.g.event):
		put(1, m.g.event)
		cards[1].open = true
		cards[1].node.rotation = Vector3.ZERO
		cards[1].node.position = Vector3(0, RAIL.y + CARD.y / 2 - 0.006, RAIL.z)

func live(t: float) -> void:
	var on: bool = m.in_run and m.cam.global_position.z < -1.4
	if not on:
		return
	var sleeps: bool = m.in_run and not m.g.reading and not busy and m.g.night > 1
	var dt := minf(get_process_delta_time(), 0.05)
	# breathing and a slow lean
	sk.set_bone_pose_rotation(spine_i, sk.get_bone_rest(spine_i).basis.get_rotation_quaternion() * Quaternion(Vector3(0, 0, 1), 0.012 * sin(t * 1.4)))
	var to: Vector3 = to_local(m.cam.global_position) - Vector3(0, 1.62, -0.1)
	var want := Vector2(clampf(atan2(to.x, to.z), -0.75, 0.75), clampf(atan2(to.y, Vector2(to.x, to.z).length()), -0.35, 0.3))
	if sleeps:
		want = Vector2(0.12, -0.62)
	elif stir > 0.8 or fmod(t, 9.0) > 6.8 and m.view != "seer":
		want = Vector2(0.0, -0.42) # she looks into the ball
	look = look.lerp(want, 1.0 - exp(-3.5 * dt))
	var b := Basis(Vector3.UP, look.x) * Basis(Vector3.RIGHT, -look.y + sin(t * 1.1) * 0.015) * Basis(Vector3.BACK, sin(t * 0.7) * 0.03) 
	var inv := sk.global_basis.orthonormalized().inverse() * global_basis.orthonormalized()
	var par := sk.get_bone_global_pose(sk.get_bone_parent(head_i)).basis.orthonormalized()
	sk.set_bone_pose_rotation(head_i, (par.inverse() * (inv * b * inv.inverse()) * head_rest).orthonormalized().get_rotation_quaternion())
	# the hands go round the ball, faster when she works
	for s in [-1.0, 1.0]:
		var limb: Limb = left if s > 0.0 else right
		var a: float = t * (0.8 + 1.6 * stir) + (0.0 if s > 0.0 else 1.3)
		var p := BALL + Vector3(s * (0.125 + 0.014 * sin(a)), 0.035 + 0.030 * cos(a * 0.9), -0.075 + 0.030 * sin(a * 1.2))
		var aim := Vector3(-s * 0.45, -0.05 + 0.1 * sin(a), 1.0)
		if sleeps:
			p = Vector3(s * 0.15, 1.165, 0.02)
			aim = Vector3(-s * 0.5, -0.1, 1.0)
		var palm := Vector3(-s, -0.75, 0.1) if not sleeps else Vector3.DOWN
		limb.solve(to_global(p), Limb.hand(global_basis * aim, global_basis * palm), global_basis * Vector3(s * 0.9, -0.6, -0.4))
		limb.curl("rest", 1.0)
	var e := 0.05 if sleeps else 0.25 + 0.9 * stir + 0.12 * sin(t * 2.3) * (0.4 + stir)
	ball_mat.emission_energy_multiplier = lerpf(ball_mat.emission_energy_multiplier, e, 1.0 - exp(-4.0 * dt))
	ball_l.light_energy = ball_mat.emission_energy_multiplier * 1.1
