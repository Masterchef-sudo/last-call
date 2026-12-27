class_name OldSlot
extends Node3D
## An old one-coin slot. Lever, three paper reels, coins in the cup. You sit down in front of it.
const LINE := deg_to_rad(-12.0) # where the arrows on the glass point
const LAMP := 0.40
const COIN_IN := Vector3(-0.036, 0.785, 0.075) # the ring on top
const CUP := Vector3(-0.036, 0.277, 0.153) # the little window under the reels
var m
var i := 0
var reels: Array = []
var stop := [2, 6, 3]
var lever: Node3D
var plain := Node3D.new() # nothing to draw a line around: your hand is on the lever anyway
var lamp: OmniLight3D
var turning := false
var win_l: Label3D
var cup: Array = []
var shake := 0.0

func setup(main, n: int, light: OmniLight3D) -> void:
	m = main
	i = n
	lamp = light
	var s: Node3D = load("res://assets/models/oldslot.glb").instantiate()
	add_child(s)
	lever = s.find_child("lever", true, false)
	add_child(plain)
	for r in 3:
		reels.append(s.find_child("reel%d" % r, true, false))
		stop[r] = randi() % 20
		reels[r].rotation.x = LINE - Coins.angle(r, stop[r])
		for k in reels[r].mesh.get_surface_count():
			var pm: BaseMaterial3D = reels[r].mesh.surface_get_material(k).duplicate()
			pm.emission_enabled = true # a lamp behind the glass
			pm.emission_texture = pm.albedo_texture
			pm.emission = Color(1.0, 0.90, 0.72)
			pm.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
			pm.emission_energy_multiplier = 0.6
			pm.metallic = 0.0
			reels[r].set_surface_override_material(k, pm)
	for q in s.find_children("*", "MeshInstance3D", true, false):
		q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if q.name == "body" else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	win_l = m.text3("", Vector3(-0.036, 0.212, 0.200), 0, 90, Color("f0c558"), 0.00062, m.hud.f40, self)
	win_l.shaded = false
	win_l.outline_size = 22
	win_l.outline_modulate = Color(0.07, 0.03, 0.02)
	win_l.no_depth_test = false

func knob() -> Vector3:
	return lever.global_transform * Vector3(0.052, 0.292, 0.232)

const HOLD := Vector3(0.008, 0.045, 0.10)
static var HAND := Limb.hand(Vector3(-0.12, -0.35, -1.0), Vector3(-0.35, -1.0, 0.1))

func hold(secs: float) -> void:
	m.me.rest_on(func(): return knob() + HOLD, HAND)
	m.me.jobs["R"].left = secs

func title() -> String:
	return "PULL" if Coins.left(m.g) > 0 else "NO MORE COINS"

func desc() -> String:
	var n := Coins.left(m.g)
	return "Come back tomorrow." if n <= 0 else "%d coins left tonight" % n

func pull() -> void:
	if turning or m.busy or not m.in_run:
		return
	var g = m.g
	if Coins.left(g) <= 0:
		m.await_guard("No more coins today.")
		return
	var bet := Coins.price(g)
	if g.cash < bet:
		m.await_guard("You need %s." % Hud.money(bet))
		return
	turning = true
	clear_cup()
	win_l.text = ""
	# coin in. A drunk hand may drop it on the floor
	g.cash -= bet
	m.refresh()
	var is_in: bool = await m.toss.throw(to_global(COIN_IN), global_basis.z.normalized(), bet)
	if g != m.g or not m.in_run:
		turning = false
		return
	if not is_in:
		turning = false
		m.hud.note("You missed. The coin is on the floor.", 2.5)
		m.pool.keep()
		return
	g.cash += bet # Coins.pull takes it now
	var got := Coins.pull(g)
	# the prize is yours at once, so nothing can lose it. The screen shows it when the reels stand still
	var prize := bet * got
	g.cash += prize
	m.hud.held += prize
	m.pool.keep()
	# lever down, reels start when it is at the bottom
	if m.view == "old%d" % i:
		hold(1.25)
	await m.wait(0.26)
	m.play("lever", -5, 1.1)
	var tw := create_tween()
	tw.tween_property(lever, "rotation:x", 1.05, 0.30).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tw.tween_property(lever, "rotation:x", 0.0, 0.62).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_delay(0.06)
	await m.wait(0.30)
	shake = 1.0
	stop = Coins.stops(got)
	var last: Tween
	for r in 3:
		var a: float = fposmod(reels[r].rotation.x, TAU)
		reels[r].rotation.x = a
		var end: float = LINE - Coins.angle(r, stop[r])
		while end < a + TAU * (2.6 + r * 1.35):
			end += TAU
		var secs: float = 0.75 + r * 0.48
		# the last reel waits a little longer when the first two already look good
		if r == 2 and tempting():
			end += TAU
			secs += 0.75
		last = create_tween()
		last.tween_property(reels[r], "rotation:x", end + 0.075, secs).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		last.tween_callback(func(): m.play("stop", -9, 1.25 + 0.08 * r))
		last.tween_property(reels[r], "rotation:x", end, 0.13).set_trans(Tween.TRANS_SINE)
	await last.finished
	if not is_inside_tree():
		return
	turning = false
	if g != m.g:
		return
	m.hud.held = maxf(0.0, m.hud.held - prize)
	if got == 0 or not m.in_run:
		return
	await pay(prize, got)

func tempting() -> bool:
	var a: int = Coins.STRIP_A[stop[0]]
	return a == Coins.STRIP_A[stop[1]] and a != Coins.LEMON

func pay(sum: float, times: int) -> void:
	var n := mini(4 + times, 22)
	var bl := create_tween()
	for k in mini(10, 2 + times):
		bl.tween_property(lamp, "light_energy", 1.5, 0.06)
		bl.tween_property(lamp, "light_energy", LAMP, 0.10)
	win_l.scale = Vector3.ONE * 0.3
	create_tween().tween_property(win_l, "scale", Vector3.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if times >= 12:
		m.play("payout", -8)
		m.shake = maxf(m.shake, 0.35)
	for k in n:
		win_l.text = "+%s" % Hud.money(maxf(1.0, roundf(sum * (k + 1) / n)))
		fall(k)
		if k % 2 == 0 or n < 8:
			m.play("coin1", -11, randf_range(0.9, 1.15) + 0.02 * k)
		await get_tree().create_timer(0.055 if times < 12 else 0.075).timeout
		if not is_inside_tree():
			return
	win_l.text = "+%s" % Hud.money(sum)
	m.hud.bump()
	m.refresh()

## One coin drops into the little window under the reels and stays there.
func fall(k: int) -> void:
	var c: MeshInstance3D = m.toss.coin(to_global(CUP + Vector3(randf_range(-0.025, 0.025), 0.075, 0)))
	cup.append(c)
	var at := to_global(CUP + Vector3(([-0.028, 0.002, 0.029][k % 3]) + randf_range(-0.005, 0.005), 0.0034 * (k / 3), randf_range(-0.003, 0.004)))
	var flat := Basis.from_euler(Vector3(randf_range(0.0, 0.22), randf() * TAU, randf_range(-0.12, 0.12)))
	c.global_basis = Basis.from_euler(Vector3(randf() * TAU, 0, randf() * TAU))
	var tw := c.create_tween().set_parallel()
	tw.tween_property(c, "global_position", at, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_property(c, "global_basis", flat, 0.16)

func clear_cup() -> void:
	for c in cup:
		if is_instance_valid(c):
			c.queue_free()
	cup.clear()

func live(t: float) -> void:
	shake = maxf(0.0, shake - 0.02)
	rotation.z = sin(t * 70.0) * 0.0022 * shake
