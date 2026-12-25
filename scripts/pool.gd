class_name Pool
extends Node3D
## The pool table. Pot the black ball in three shots. The balls are simple 2D physics on the cloth.
## Local axes: x across, z along the table.
const TOP := 0.803
const R := 0.0305
const W := 0.552
const L := 1.256
const POCKETS := [Vector2(0.575, 1.280), Vector2(-0.575, 1.280), Vector2(0.575, -1.280), Vector2(-0.575, -1.280), Vector2(0.600, 0.0), Vector2(-0.600, 0.0)]
const SHOTS := 3
const VMAX := 5.0
var m # main scene
var balls: Array = [] # {n: Node3D, p, v, on, id}
var cue: Node3D
var lamp: Node3D
var line: MeshInstance3D
var line2: MeshInstance3D
var ring: MeshInstance3D
var bar_bg: ColorRect
var bar_fg: ColorRect
var aim := Vector2(0, 1)
var power := 0.0
var charging := false
var charge_t := 0.0
var playing := false
var moving := false
var shots := 0
var stake := 0.0
var games := 2
var hit_wait := 0.0
signal done(won: bool)

func setup(main) -> void:
	m = main
	var t: Node3D = m.prop("pool:table", Vector3.ZERO, 1.0, 0, self)
	t.name = "Table"
	lamp = m.prop("pool:lamp", Vector3(0, 1.72, 0), 1.0, 0, self)
	for id in [16, 8, 1, 3, 6, 10, 13]:
		var n: Node3D = m.prop("pool:b%d" % id, Vector3.ZERO, 1.0, randf() * 360, self)
		balls.append({ "n": n, "p": Vector2.ZERO, "v": Vector2.ZERO, "on": true, "id": id })
	cue = m.prop("pool:cue", Vector3.ZERO, 1.0, 0, self)
	var gm := StandardMaterial3D.new()
	gm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	gm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	gm.albedo_color = Color(1.0, 0.95, 0.85, 0.38)
	line = m.box(Vector3.ZERO, Vector3.ONE, gm, self)
	line2 = m.box(Vector3.ZERO, Vector3.ONE, gm, self)
	ring = MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = R * 0.88
	tm.outer_radius = R
	tm.rings = 32
	tm.ring_segments = 6
	ring.mesh = tm
	ring.material_override = gm
	add_child(ring)
	for n in [line, line2, ring]:
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	bar_bg = ColorRect.new()
	bar_bg.color = Color(0.05, 0.03, 0.02, 0.8)
	bar_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.hud.put(bar_bg, Rect2(250, 336, 140, 8), m.hud.root)
	bar_fg = ColorRect.new()
	bar_fg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.hud.put(bar_fg, Rect2(251, 337, 0, 6), m.hud.root)
	rack()
	tools(false)

func price() -> float:
	return maxf(1.0, floorf(m.g.debt_for(m.g.night) * 0.10))

func tools(on: bool) -> void:
	for n in [line, line2, ring]:
		n.visible = on
	cue.visible = on
	bar_bg.visible = on
	bar_fg.visible = on

## White at one end, black somewhere in the other half, a few others in the way.
func rack() -> void:
	var used: Array = [Vector2(randf_range(-0.12, 0.12), L * 0.55)]
	used.append(Vector2(randf_range(-0.30, 0.30), randf_range(-0.80, -0.25)))
	while used.size() < balls.size():
		var p := Vector2(randf_range(-W + 0.08, W - 0.08), randf_range(-L + 0.10, 0.45))
		var ok := true
		for q in used:
			if p.distance_to(q) < 0.13:
				ok = false
		# never right on the line from white to black, that would be unfair
		if Geometry2D.get_closest_point_to_segment(p, used[0], used[1]).distance_to(p) < R * 2.4:
			ok = false
		if ok:
			used.append(p)
	for i in balls.size():
		balls[i].p = used[i]
		balls[i].v = Vector2.ZERO
		balls[i].on = true
		balls[i].n.visible = true
	show_balls()

func show_balls() -> void:
	for b in balls:
		if b.on:
			b.n.position = Vector3(b.p.x, TOP + R, b.p.y)

func sit() -> void:
	lamp.visible = false
	if not playing:
		stake = minf(price(), m.g.cash)
		m.g.cash -= stake
		games -= 1
		shots = SHOTS
		playing = true
		m.play("coin4", -8)
		rack()
	tools(not moving)

func leave() -> void:
	lamp.visible = true
	charging = false
	tools(false)

func new_night() -> void:
	games = 2
	playing = false
	moving = false
	rack()

func point(from: Vector3, dir: Vector3) -> void:
	if moving or not playing or charging:
		return
	var inv := global_transform.affine_inverse()
	var hit = Plane(Vector3.UP, TOP + R).intersects_ray(inv * from, inv.basis * dir)
	if hit:
		var d: Vector2 = Vector2(hit.x, hit.z) - balls[0].p
		if d.length() > 0.02:
			aim = d.normalized()

func press() -> void:
	if playing and not moving:
		charging = true
		charge_t = 0.0

func release() -> void:
	if charging:
		charging = false
		shoot(aim, power)

func shoot(d: Vector2, p: float) -> void:
	if not playing or moving:
		return
	shots -= 1
	moving = true
	tools(false)
	# a drunk hand is not a steady hand
	d = d.rotated(randfn(0.0, 0.006 * m.g.drunk))
	balls[0].v = d.normalized() * lerpf(0.5, VMAX, p)
	m.play("ball", lerpf(-14, -4, p), 0.8)

func _process(dt: float) -> void:
	if moving:
		var left := dt
		while left > 0.0:
			var h := minf(left, 0.002)
			left -= h
			step(h)
		show_balls()
		if not moving:
			settle()
	elif playing and m.view == "pool":
		if charging:
			charge_t += dt
			# goes up and down until you let go
			power = 1.0 - absf(1.0 - fmod(charge_t / 0.9, 2.0))
		else:
			power = 0.0
		draw_aim()

func step(h: float) -> void:
	hit_wait -= h
	var any := false
	for b in balls:
		if not b.on or b.v == Vector2.ZERO:
			continue
		any = true
		var s: float = b.v.length()
		var ns: float = maxf(0.0, s - (0.16 + 0.42 * s) * h)
		b.v = b.v * (ns / s) if ns > 0.012 else Vector2.ZERO
		var d: Vector2 = b.v * h
		b.p += d
		if d != Vector2.ZERO:
			var ax := Vector3(d.y, 0, -d.x).normalized()
			b.n.global_basis = Basis((global_basis * ax).normalized(), d.length() / R) * b.n.global_basis
		var near := 9.0
		for q in POCKETS:
			near = minf(near, b.p.distance_to(q))
		if near < 0.058:
			b.on = false
			b.v = Vector2.ZERO
			drop(b)
			continue
		if near > 0.088:
			if absf(b.p.x) > W - R:
				b.p.x = signf(b.p.x) * (W - R)
				bounce(b, Vector2(-signf(b.p.x), 0))
			if absf(b.p.y) > L - R:
				b.p.y = signf(b.p.y) * (L - R)
				bounce(b, Vector2(0, -signf(b.p.y)))
		elif absf(b.p.x) > W + 0.06 or absf(b.p.y) > L + 0.06:
			b.p = b.p.clamp(Vector2(-W - 0.06, -L - 0.06), Vector2(W + 0.06, L + 0.06))
			b.v *= -0.3
	for i in balls.size():
		for j in range(i + 1, balls.size()):
			var a: Dictionary = balls[i]
			var c: Dictionary = balls[j]
			if not a.on or not c.on:
				continue
			var d: Vector2 = c.p - a.p
			var l := d.length()
			if l >= R * 2 or l < 0.00001:
				continue
			var n := d / l
			var push := (R * 2 - l) * 0.5
			a.p -= n * push
			c.p += n * push
			var rel: float = (a.v - c.v).dot(n)
			if rel > 0:
				a.v -= n * rel * 0.97
				c.v += n * rel * 0.97
				if hit_wait < 0.0:
					hit_wait = 0.03
					m.play("ball", lerpf(-26, -5, clampf(rel / 2.5, 0, 1)), randf_range(0.95, 1.08))
	if not any:
		moving = false

func bounce(b: Dictionary, n: Vector2) -> void:
	var into: float = b.v.dot(n)
	if into < 0:
		b.v -= n * into * 1.74
		if absf(into) > 0.25:
			m.play("knock", lerpf(-30, -16, clampf(absf(into) / 3.0, 0, 1)), 1.9)

func drop(b: Dictionary) -> void:
	m.play("pocket", -7, randf_range(0.95, 1.1))
	var n: Node3D = b.n
	var tw := create_tween()
	tw.tween_property(n, "position:y", TOP - 0.10, 0.12)
	tw.tween_callback(func(): n.visible = b.on)

func settle() -> void:
	if not balls[0].on:
		end(false, "White ball gone. You lose.")
	elif not balls[1].on:
		end(true, "Black ball in! +%s" % Hud.money(stake * 2))
	elif shots <= 0:
		end(false, "No shots left. You lose.")
	else:
		tools(m.view == "pool")

func end(won: bool, txt: String) -> void:
	playing = false
	if won:
		m.g.cash += stake * 2
		m.hud.bump()
		m.play("payout", -8)
		m.goal("pool")
		if shots == SHOTS - 1:
			m.goal("shark")
	else:
		m.play("click", -4, 0.6)
	m.hud.note(txt, 4.0)
	m.refresh()
	done.emit(won)
	await get_tree().create_timer(1.6).timeout
	if m.view == "pool" and not playing:
		m.stand_up()

## The thin line: where the white ball goes and where the first ball it touches goes.
func draw_aim() -> void:
	var o: Vector2 = balls[0].p
	var d := aim
	if m.g.drunk > 2:
		d = d.rotated(sin(m.t * 1.7) * 0.006 * m.g.drunk)
	var best := 9.0
	var who = null
	for b in balls.slice(1):
		if not b.on:
			continue
		var f: Vector2 = b.p - o
		var al := f.dot(d)
		var side := absf(f.cross(d))
		if al > 0 and side < R * 2:
			var k := al - sqrt(4 * R * R - side * side)
			if k < best:
				best = k
				who = b
	var wall := 9.0
	if absf(d.x) > 0.0001:
		wall = minf(wall, (signf(d.x) * (W - R) - o.x) / d.x)
	if absf(d.y) > 0.0001:
		wall = minf(wall, (signf(d.y) * (L - R) - o.y) / d.y)
	if wall < best:
		best = wall
		who = null
	var e := o + d * best
	strip(line, o + d * R, e - d * R)
	ring.position = Vector3(e.x, TOP + R, e.y)
	line2.visible = who != null
	if who:
		var n2: Vector2 = (who.p - e).normalized()
		strip(line2, who.p + n2 * R, who.p + n2 * (R + 0.16))
	var back := R + 0.02 + power * 0.22
	var tip := o - d * back
	cue.position = Vector3(tip.x, TOP + R + 0.012, tip.y)
	cue.basis = Basis(Vector3.UP, atan2(-d.x, -d.y)) * Basis(Vector3.RIGHT, PI / 2 - 0.075)
	bar_fg.size.x = 138.0 * power
	bar_fg.color = Color("d9a441").lerp(Color("d8432c"), power)

func strip(n: MeshInstance3D, a: Vector2, b: Vector2) -> void:
	var l := maxf(0.001, a.distance_to(b))
	n.position = Vector3((a.x + b.x) / 2, TOP + R, (a.y + b.y) / 2)
	n.basis = Basis(Vector3.UP, atan2(b.x - a.x, b.y - a.y)) * Basis.from_scale(Vector3(0.0035, 0.001, l))
