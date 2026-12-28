class_name Toss
extends Node3D
## One coin from your hand into a slot. If you are drunk you may miss: it hits the box, falls and rolls away.
const R := 0.013
var m
var mesh: CylinderMesh
var mat: StandardMaterial3D
var lost: Array = [] # coins on the floor: { node, hot, worth }

func setup(main) -> void:
	m = main
	mesh = CylinderMesh.new()
	mesh.top_radius = R
	mesh.bottom_radius = R
	mesh.height = 0.0022
	mesh.radial_segments = 28
	mat = m.mat(Color(0.86, 0.62, 0.22), 0.3, 0.95)

## How often you miss. Nothing up to two drinks, then more and more.
static func miss(drunk: int) -> float:
	return clampf((drunk - 2) * 0.13, 0.0, 0.7)

func coin(p: Vector3) -> MeshInstance3D:
	var c := MeshInstance3D.new()
	c.mesh = mesh
	c.material_override = mat
	c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(c)
	c.global_position = p
	return c

## True when it went in. `out` is the direction away from the box, `worth` the money on it.
func throw(slot: Vector3, out: Vector3, worth: float) -> bool:
	var drunk: int = m.g.drunk
	var bad: bool = randf() < miss(drunk) if m.force_miss < 0 else m.force_miss == 1
	m.force_miss = -1
	var side := Vector3.UP.cross(out).normalized() # to your right
	# the hand comes from the right, so it does not cover the box
	var hold := slot + out * (0.05 if drunk <= 2 else 0.11) + side * (0.02 if drunk <= 2 else 0.10) + Vector3(0, 0.01 if drunk <= 2 else 0.05, 0)
	var dir := (-side * 0.85 - out * 0.45 + Vector3(0, -0.12, 0)).normalized()
	m.me.grab(hold - dir * 0.165, Limb.hand(dir, (Vector3.DOWN * 0.8 - out * 0.5).normalized()), "pinch", 0.75, "R", 12.0)
	await m.wait(0.38)
	if not is_inside_tree():
		return false
	var c := coin(hold)
	c.global_basis = Basis(side, -out, Vector3.UP).orthonormalized()
	if drunk <= 2:
		var t0 := create_tween()
		t0.tween_property(c, "global_position", slot - out * 0.02, 0.22).set_trans(Tween.TRANS_SINE)
		await t0.finished
		c.queue_free()
		m.play("coin4", -6)
		return true
	# a throw: a small arc through the air
	var aim := slot
	if bad:
		aim += side * [-1.0, 1.0][randi() % 2] * randf_range(0.05, 0.12) + Vector3.UP * randf_range(-0.05, 0.07)
	m.play("whoosh", -20, 1.8)
	var fly := create_tween()
	fly.tween_method(func(k: float):
		c.global_position = hold.lerp(aim, k) + Vector3(0, 0.05 * sin(k * PI), 0)
		c.global_basis = Basis(side, k * 9.0) * Basis(side, -out, Vector3.UP).orthonormalized(), 0.0, 1.0, 0.30)
	await fly.finished
	if not bad:
		c.queue_free()
		m.play("coin4", -6)
		return true
	m.play("coin1", -4, 1.15)
	# it bounces off the box, falls on the floor, jumps twice and rolls
	var from := aim + out * 0.012
	var way: float = [-1.0, 1.0][randi() % 2] # not under the stool, so you can see it
	var land := Vector3(aim.x, 0.012, aim.z) + out * randf_range(0.34, 0.42) + side * way * randf_range(0.10, 0.18)
	var end := land + out * randf_range(0.05, 0.25) + side * way * randf_range(0.18, 0.24)
	var fall := create_tween()
	var spin := func(k: float, a: Vector3, b: Vector3, h: float):
		c.global_position = a.lerp(b, k) + Vector3(0, h * 4.0 * k * (1.0 - k), 0)
		c.rotate_object_local(Vector3.RIGHT, 0.4)
	fall.tween_method(func(k: float): # a real fall gets faster
		c.global_position = Vector3(lerpf(from.x, land.x, k), lerpf(from.y, land.y, k * k), lerpf(from.z, land.z, k))
		c.rotate_object_local(Vector3.RIGHT, 0.35), 0.0, 1.0, 0.42)
	fall.tween_callback(func(): m.play("coin1", -6, 0.95))
	fall.tween_method(spin.bind(land, land.lerp(end, 0.4), 0.09), 0.0, 1.0, 0.26)
	fall.tween_callback(func(): m.play("coin1", -10, 1.1))
	fall.tween_method(spin.bind(land.lerp(end, 0.4), land.lerp(end, 0.65), 0.03), 0.0, 1.0, 0.15)
	fall.tween_callback(func(): m.play("coin1", -15, 1.2))
	fall.tween_property(c, "global_position", Vector3(end.x, 0.0065, end.z), 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	fall.parallel().tween_property(c, "global_basis", Basis(Vector3.UP, randf() * TAU), 0.45)
	await fall.finished
	drop(c, worth)
	return false

## The coin lies there until you pick it up.
func drop(c: Node3D, worth: float) -> void:
	var it := { "node": c, "worth": worth }
	var act := func(): pick(it)
	var h: Dictionary = m.hot(c, Vector3.ZERO, Vector3(0.20, 0.10, 0.20), "walk", func(): return "YOUR COIN", func(): return "Pick it up.  %s" % Hud.money(worth), act)
	h.area.global_position = c.global_position + Vector3(0, 0.05, 0)
	it["hot"] = h
	lost.append(it)
	note()

## How much lies on the floor. It is saved, so closing the game does not eat it.
func note() -> void:
	var sum := 0.0
	for it in lost:
		sum += it.worth
	Casino.note_book(m.g)["floor"] = sum

## After "Continue" the coins are in your pocket again.
func found_later(g) -> void:
	var d: Dictionary = g.stats.get("hall", {})
	g.cash += float(d.get("floor", 0.0))
	d["floor"] = 0.0

func pick(it: Dictionary) -> void:
	if not lost.has(it):
		return
	m.me.tap(it.node.global_position, "pinch", 0.35)
	m.g.cash += it.worth
	m.play("coin1", -8)
	m.hud.bump()
	m.refresh()
	forget(it)
	note()
	m.hall.keep()

func forget(it: Dictionary) -> void:
	lost.erase(it)
	m.drop_hot(it.hot)
	it.node.queue_free()

## Vince sweeps the floor when the night is over. What he finds is yours.
func clear(give := false) -> void:
	for it in lost.duplicate():
		if give:
			m.g.cash += it.worth
		forget(it)
	if give:
		note()
