class_name Tray
extends MultiMeshInstance3D
## The steel tray under the machine. Every win drops real coins in it and they stay there till the night is over.
const MOST := 340
const X := 0.270 # half of its width
const Z0 := 0.180 # the back wall, where the chute is
const Z1 := 0.300 # the edge
const CELL := 0.0150
var places: Array = [] # where every coin of the pile comes to rest
var there := 0 # coins in the tray, the flying ones too
var fly: Array = [] # [index, from, basis, age, time it takes]
var left := 0.0 # coins still to come out
var rate := 0.0
var show_l: OmniLight3D

func setup(mat: Material) -> void:
	var cm := CylinderMesh.new()
	cm.top_radius = 0.0160
	cm.bottom_radius = 0.0160
	cm.height = 0.0028
	cm.radial_segments = 20
	cm.rings = 0
	var gold: StandardMaterial3D = mat.duplicate() # there is not much to mirror down there, so less mirror and more gold
	gold.albedo_color = Color(1.0, 0.70, 0.27)
	gold.metallic = 0.72
	gold.roughness = 0.30
	gold.vertex_color_use_as_albedo = true
	cm.material = gold
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_colors = true
	multimesh.mesh = cm
	multimesh.instance_count = MOST
	multimesh.visible_instance_count = 0
	var r := RandomNumberGenerator.new()
	r.seed = 5
	for i in MOST: # old money: every coin has its own shade
		var k := r.randf_range(0.42, 1.0)
		multimesh.set_instance_color(i, Color(k, k * r.randf_range(0.86, 1.0), k * r.randf_range(0.72, 1.0)))
	custom_aabb = AABB(Vector3(-0.4, 0, 0), Vector3(0.8, 0.5, 0.5))
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	show_l = OmniLight3D.new()
	show_l.position = Vector3(0, 0.24, 0.27)
	show_l.light_color = Color(1.0, 0.76, 0.42)
	show_l.omni_range = 0.55
	show_l.light_energy = 0.12
	add_child(show_l)
	heap()

static func floor_at(z: float) -> float:
	return 0.0995 - (z - 0.18) * 0.105

## Drops all coins once, slowly rolling down to the lowest place next to them, and remembers where they lie.
func heap() -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 77
	var nx := int(2.0 * X / CELL)
	var nz := int((Z1 - Z0) / CELL)
	var h := []
	for i in nx * nz:
		h.append(0.0)
	for n in MOST:
		var cx := clampi(int(nx / 2.0 + r.randfn(0.0, 4.6)), 0, nx - 1)
		var cz := r.randi() % 2
		for step in 60:
			var best := Vector2i(cx, cz)
			var low: float = h[cz * nx + cx] - 0.0042
			for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(-1, 1)]:
				var q: Vector2i = Vector2i(cx, cz) + d
				if q.x < 0 or q.x >= nx or q.y < 0 or q.y >= nz:
					continue
				# no wall at the front, so the heap gets flat there
				var v: float = h[q.y * nx + q.x] + maxf(0.0, q.y - (nz - 3)) * 0.007
				if v < low:
					low = v
					best = q
			if best == Vector2i(cx, cz):
				break
			cx = best.x
			cz = best.y
		var x := -X + (cx + r.randf_range(0.15, 0.85)) * CELL
		var z := Z0 + (cz + r.randf_range(0.15, 0.85)) * CELL
		var l: float = h[cz * nx + maxi(0, cx - 1)]
		var g: float = h[cz * nx + mini(nx - 1, cx + 1)]
		var f: float = h[mini(nz - 1, cz + 1) * nx + cx]
		var tilt := Vector3(clampf((h[cz * nx + cx] - f) * 22.0, -0.5, 0.5) + r.randf_range(-0.1, 0.1), 0, clampf((g - l) * 14.0, -0.5, 0.5) + r.randf_range(-0.1, 0.1))
		places.append(Transform3D(Basis.from_euler(tilt) * Basis(Vector3.UP, r.randf() * TAU), Vector3(x, floor_at(z) + h[cz * nx + cx] + 0.002, z)))
		for a in [-1, 0, 1]:
			for b in [-1, 0, 1]:
				var q := Vector2i(cx + a, cz + b)
				if q.x >= 0 and q.x < nx and q.y >= 0 and q.y < nz:
					h[q.y * nx + q.x] += 0.0030 / (1.0 + absi(a) + absi(b))

## So many coins come out in this time.
func pour(n: int, secs: float) -> void:
	if there + n > MOST: # he empties it when it is full
		empty()
	left += minf(n, MOST)
	rate = maxf(rate, left / maxf(0.15, secs))

## Between two spins, when nobody looks: you took most of them.
func tidy() -> void:
	if there > 130 and left <= 0.0 and fly.is_empty():
		there = 45
		multimesh.visible_instance_count = there

func empty() -> void:
	there = 0
	left = 0.0
	fly.clear()
	multimesh.visible_instance_count = 0

func _process(dt: float) -> void:
	show_l.light_energy = lerpf(show_l.light_energy, 1.0 if left > 0.0 or fly.size() > 0 else (0.40 if there > 0 else 0.08), 1.0 - exp(-5.0 * dt))
	if left <= 0.0 and fly.is_empty():
		rate = 0.0
		return
	var was := int(ceilf(left))
	left = maxf(0.0, left - rate * dt)
	for k in was - int(ceilf(left)):
		if there >= MOST:
			left = 0.0
			break
		var b := Basis.from_euler(Vector3(randf() * TAU, randf() * TAU, randf() * TAU))
		fly.append([there, Vector3(randf_range(-0.08, 0.09), 0.168, 0.180), b, -randf() * 0.03, randf_range(0.24, 0.36)])
		multimesh.set_instance_transform(there, Transform3D(b, fly[-1][1]))
		there += 1
	multimesh.visible_instance_count = there
	for i in range(fly.size() - 1, -1, -1):
		var f: Array = fly[i]
		f[3] += dt
		var k := clampf(f[3] / f[4], 0.0, 1.0)
		var to: Transform3D = places[f[0]]
		var p: Vector3 = f[1].lerp(to.origin, k)
		p.y = lerpf(f[1].y, to.origin.y, k * k) + 0.03 * sin(k * PI)
		# one small jump when it lands
		var j := clampf((f[3] - f[4]) / 0.12, 0.0, 1.0)
		p.y += 0.012 * 4.0 * j * (1.0 - j)
		multimesh.set_instance_transform(f[0], Transform3D(f[2].slerp(to.basis.orthonormalized(), k * k), p))
		if j >= 1.0:
			multimesh.set_instance_transform(f[0], to)
			fly.remove_at(i)
