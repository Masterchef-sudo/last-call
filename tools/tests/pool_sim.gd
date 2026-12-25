extends Node
## Plays many pool games with the real step() physics. Run: see the bottom of PIEZIMES "Ka testet":
## godot --headless --path . res://tools/tests/pool_sim.tscn -- 300
class Stub:
	class H:
		func note(_a, _b = 0): pass
		func bump(): pass
	class G:
		var cash := 100.0
		var drunk := 0
	var g := G.new()
	var hud := H.new()
	var view := "sim"
	var t := 0.0
	var in_run := false
	func play(_a, _b = 0, _c = 0): pass
	func goal(_a): pass
	func refresh(): pass
	func stand_up(): pass

var pool: Pool
var longest := 0.0
var both := 0
var none := 0

func _ready() -> void:
	var n := 200
	for a in OS.get_cmdline_user_args():
		if a.is_valid_int(): n = int(a)
	seed(7)
	pool = Pool.new()
	pool.set_process(false)
	add_child(pool)
	for id in [16, 8, 1, 3, 6, 10, 13]:
		var b := Node3D.new()
		pool.add_child(b)
		pool.balls.append({ "n": b, "p": Vector2.ZERO, "v": Vector2.ZERO, "on": true, "id": id })
	for k in ["cue", "line", "line2", "ring", "lamp"]:
		var x: Node3D = MeshInstance3D.new() if k.begins_with("line") or k == "ring" else Node3D.new()
		pool.add_child(x)
		pool.set(k, x)
	pool.bar_bg = ColorRect.new()
	pool.bar_fg = ColorRect.new()
	pool.add_child(pool.bar_bg)
	pool.add_child(pool.bar_fg)
	pool.m = Stub.new()
	#        name, aim error in radians, power error, plans
	for who in [["random", -1.0, 0.0], ["careless", 0.045, 0.30], ["decent -", 0.010, 0.12], ["decent", 0.007, 0.10], ["decent +", 0.005, 0.08], ["expert", 0.0025, 0.05], ["perfect", 0.0, 0.0]]:
		var wins := 0
		var first := 0
		var white := 0
		for i in n:
			pool.rack()
			pool.playing = true
			pool.shots = Pool.SHOTS
			pool.stake = 1.0
			pool.m.g.cash = 0.0
			while pool.playing:
				var s := plan(who)
				pool.shoot(s[0], s[1])
				var secs := 0.0
				while pool.moving and secs < 60.0:
					pool.step(0.002)
					secs += 0.002
				longest = maxf(longest, secs)
				if not pool.balls[0].on:
					white += 1
					if not pool.balls[1].on: both += 1
				pool.settle()
			if pool.m.g.cash > 0:
				wins += 1
				if pool.shots == Pool.SHOTS - 1: first += 1
		print("%-9s wins %5.1f%%  in one shot %4.1f%%  white potted %4.1f%%" % [who[0], 100.0 * wins / n, 100.0 * first / n, 100.0 * white / n], "  no plan ", none)
		none = 0
	print("longest shot %.1f s, black and white together %d" % [longest, both])
	get_tree().quit()

func free_path(a: Vector2, b: Vector2, skip: Array) -> bool:
	for i in pool.balls.size():
		if i in skip or not pool.balls[i].on: continue
		var p: Vector2 = pool.balls[i].p
		if Geometry2D.get_closest_point_to_segment(p, a, b).distance_to(p) < Pool.R * 2.02: return false
	return true

## The best pocket for the black ball: where the white ball has to be when it hits, and how straight that is.
func plan(who: Array) -> Array:
	if who[1] < 0: return [Vector2.from_angle(randf() * TAU), randf()]
	var w: Vector2 = pool.balls[0].p
	var b: Vector2 = pool.balls[1].p
	var best := -1.0
	var aim := (b - w).normalized()
	var pw := 0.35
	if who[0] == "careless": return [aim.rotated(randfn(0, who[1])), randf_range(0.2, 1.0)]
	for hole in Pool.POCKETS:
		# aim for the middle of the mouth, not for the hole behind it
		var q: Vector2 = Vector2(signf(hole.x) * (Pool.W - 0.040), signf(hole.y) * (Pool.L - 0.040)) if absf(hole.y) > 0.01 else hole
		var d: Vector2 = (q - b).normalized()
		var gh: Vector2 = b - d * Pool.R * 2
		if absf(gh.x) > Pool.W - Pool.R or absf(gh.y) > Pool.L - Pool.R: continue
		var cut: float = d.dot((gh - w).normalized())
		if cut < 0.2 or not free_path(w, gh, [0, 1]) or not free_path(b, q, [0, 1]): continue
		# the middle pockets do not take balls that come along the rail
		if absf(q.y) < 0.01 and absf(d.x) < 0.5: continue
		var sc: float = cut / (0.3 + b.distance_to(q)) / (0.3 + w.distance_to(gh))
		if sc > best:
			best = sc
			aim = (gh - w).normalized()
			pw = clampf((0.9 + 1.1 * (w.distance_to(gh) + b.distance_to(q) / cut)) / Pool.VMAX, 0.15, 1.0)
	if best < 0: none += 1
	return [aim.rotated(randfn(0, who[1])), clampf(pw + randfn(0, who[2]), 0.05, 1.0)]
