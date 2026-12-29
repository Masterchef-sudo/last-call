extends "res://tools/tests/qa_base.gd"
## play: fps=30 lim=900
## Walks around with W A S D for half an hour of game time: nobody falls out of the world or gets stuck between the furniture,
## and everything that can be used is reached on foot (the other tests jump from place to place). play.sh <project> walk

const CELL := 0.2
var been := {} # places where the feet have been
var times := {} # how often
var rng := RandomNumberGenerator.new()

func cell(p: Vector3) -> Vector2i:
	return Vector2i(roundi(p.x / CELL), roundi(p.z / CELL))

func press_key(k: int, down: bool) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = k
	e.keycode = k
	e.pressed = down
	Input.parse_input_event(e)

func _ready() -> void:
	Engine.max_physics_steps_per_frame = 60
	var mins := float(OS.get_environment("QA_MINUTES")) if OS.get_environment("QA_MINUTES") != "" else 30.0
	rng.seed = int(OS.get_environment("QA_SEED")) if OS.get_environment("QA_SEED") != "" else 3
	wipe()
	await boot()
	await new_game()
	var g: Rules = m.g
	g.night = 3
	g.uncovered = ["still", "table", "cards"]
	g.trinkets = Rules.TRINKETS.keys().slice(0, 6)
	m.refresh()
	await w(0.5)
	var low := 9.0
	var high := -9.0
	var out := []
	var stuck := []
	var held := []
	var secs := 0.0
	var yaw := 0.0
	# the lane between the booths to the still, the clock and the jukebox is narrow: once there and once back on foot,
	# then the random walk begins at its end (with some seeds it never finds the lane by itself)
	var lane := []
	await w(3.0) # the first steps of a new game are shown to you
	for d in [PI, 0.0, PI]:
		if lane.is_empty(): m.player.place(Vector3(4.1, 0.05, 2.0), d)
		m.player.yaw = d
		press_key(KEY_W, true)
		await w(2.0)
		press_key(KEY_W, false)
		lane.append(snappedf(m.player.global_position.z, 0.1))
	ok("the lane to the corner is open, there and back", lane[0] > 4.2 and lane[1] < 2.0 and lane[2] > 4.2, lane)
	while secs < mins * 60.0:
		# mostly towards places where nobody was yet
		var best := 1e9
		for i in 12:
			var a := rng.randf() * TAU
			var old := 0.0 # the way that was walked least
			for d in [0.4, 0.8, 1.2, 1.6, 2.0]:
				old += times.get(cell(m.player.global_position + Vector3(-sin(a), 0, -cos(a)) * d), 0)
			if old < best:
				best = old
				yaw = a
		m.player.yaw = yaw
		m.player.pitch = 0.0
		var from: Vector3 = m.player.global_position
		var k: int = [KEY_W, KEY_W, KEY_W, KEY_A, KEY_D, KEY_S][rng.randi() % 6]
		if k != KEY_W: m.player.yaw = yaw + { KEY_A: -PI / 2, KEY_D: PI / 2, KEY_S: PI }[k]
		var run := rng.randf() < 0.4
		if run: press_key(KEY_SHIFT, true)
		press_key(k, true)
		var t := rng.randf_range(0.3, 1.6)
		var e := 0.0
		while e < t:
			await get_tree().process_frame
			e += get_process_delta_time()
			var p: Vector3 = m.player.global_position
			been[cell(p)] = p
			times[cell(p)] = times.get(cell(p), 0) + 1
			low = minf(low, p.y)
			high = maxf(high, p.y)
			if p.x < -2.2 or p.x > 7.2 or p.z < -6.8 or p.z > 6.4 or p.y < -0.2 or p.y > 1.2:
				if out.size() < 5: out.append(p)
				m.player.place(m.BAR_SPOT, 0.0)
		press_key(k, false)
		if run: press_key(KEY_SHIFT, false)
		secs += t
		if m.player.global_position.distance_to(from) < 0.02: # is there any way out of here?
			var free := false
			for a in 16:
				var p0: Vector3 = m.player.global_position
				m.player.yaw = a * TAU / 16
				press_key(KEY_W, true)
				await w(0.35)
				press_key(KEY_W, false)
				secs += 0.35
				if m.player.global_position.distance_to(p0) > 0.10:
					free = true
					break
			if not free:
				if m.player.enabled: stuck.append(m.player.global_position)
				else: held.append([m.busy, m.hud.speech.visible, m.hud.speech_n.text, m.hud.full.left(40), m.view, m.pause_ui.visible])
				m.player.place(m.BAR_SPOT, 0.0)
	ok("%.0f minutes on foot, %d places: nobody leaves the bar" % [mins, been.size()], out.is_empty(), out)
	ok("the floor holds: feet between 0 and 0.62", low > -0.05 and high < 0.70, [low, high])
	ok("nobody gets stuck", stuck.is_empty(), stuck)
	ok("the legs always listen while you walk", held.is_empty(), held)
	# what can be used from the places where a person can really stand
	if OS.get_environment("QA_ALL") != "":
		var xs := been.values().map(func(p): return [snappedf(p.x, 0.5), snappedf(p.z, 0.5)])
		var sq := {}
		for x in xs: sq[str(x)] = true
		print("     half metres: ", sq.keys())
	var no := []
	var n := 0
	for h in m.hots:
		if h.view != "walk" or h == m.nephew_hot or not is_instance_valid(h.area) or h.area.collision_layer == 0:
			continue
		n += 1
		var name_: String = h.title.call()
		var c: Vector3 = h.area.global_position
		var yes := false
		for k in been:
			var eye: Vector3 = been[k] + Vector3.UP * m.player.EYE
			if eye.distance_to(c) > 2.6: continue
			for off in [Vector3.ZERO, Vector3(0, 0.15, 0), Vector3(0, -0.15, 0), Vector3(0.12, 0, 0), Vector3(-0.12, 0, 0)]:
				var hit: Dictionary = m.ray_hot(eye, (c + off - eye).normalized())
				if hit and (hit.collider == h.area or h == m.sit and hit.collider.get_meta("h").view == "machine"):
					yes = true
					break
			if yes: break
		if not yes and not (h.has("still") and name_ == "WHAT IS THIS?") and h.area.collision_layer != 16: no.append(name_)
	ok("%d things: all of them can be used on foot" % n, no.is_empty() and n > 30, no)
	# from the bar to every seat and back, with the real keys
	for v in [["PLAY", "machine"], ["PLAY ROULETTE", "roulette"], ["PLAY BLACKJACK", "blackjack"]]:
		var h := hot(v[0])
		await aim(h)
		await use()
		await w(1.0)
		var sat: bool = m.view == v[1]
		await key(KEY_ESCAPE)
		await w(1.0)
		var p0: Vector3 = m.player.global_position
		var moved := 0.0
		for a in 8:
			m.player.yaw = a * TAU / 8
			press_key(KEY_W, true)
			await w(0.4)
			press_key(KEY_W, false)
			moved = maxf(moved, m.player.global_position.distance_to(p0))
		ok("sit down at %s, get up, walk on" % v[1], sat and m.view == "walk" and moved > 0.3, [sat, m.view, moved])
	wipe()
	done()
