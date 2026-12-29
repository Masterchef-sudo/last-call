extends Node
## play: fps=60 lim=400
## How long things take for a real player (seconds): spins by result, paying, buying, sitting down. play.sh <project> pace
var m
func w(s): await get_tree().create_timer(s).timeout
func free_() -> void:
	for i in 600:
		if m.hud.speech.visible: m.hud.click(); m.hud.click()
		elif not m.busy: return
		await get_tree().process_frame
func _ready() -> void:
	m = load("res://main.tscn").instantiate()
	add_child(m)
	await w(0.8)
	m.start_run()
	await w(3.0)
	await free_()
	m.auto = false
	m.cfg.vince = 0
	var g = m.g
	var by := {}
	for i in 90:
		reset(g)
		m.set_view("machine", 0.0)
		await get_tree().process_frame
		m.busy = false
		var t0: float = m.t
		var c0: float = g.total_won
		m.pull()
		var stop := 0.0
		while m.busy:
			if stop == 0.0 and not m.reels.any(func(r): return r.spinning) and m.t - t0 > 0.6: stop = m.t - t0
			await get_tree().process_frame
		var won: float = g.total_won - c0
		var k := "lose" if won <= 0 else ("small" if won < g.debt_for(2) * 0.1 else ("medium" if won < g.debt_for(2) * 0.5 else "big"))
		if not by.has(k): by[k] = []
		by[k].append([stop, m.t - t0])
	for k in by:
		var a := 0.0; var b := 0.0
		for x in by[k]: a += x[0]; b += x[1]
		var most: float = { "lose": 2.6, "small": 3.4, "medium": 4.8, "big": 8.0 }[k]
		print("PASS " if b / by[k].size() < most else "FAIL ", "a spin that ends with %s takes at most %.1f s" % [k, most])
		print("PACE %-12s n %3d   last reel stops at %.2f   next spin possible at %.2f" % [k, by[k].size(), a / by[k].size(), b / by[k].size()])
	# space held down
	var e := InputEventKey.new()
	e.physical_keycode = KEY_SPACE; e.keycode = KEY_SPACE; e.pressed = true
	Input.parse_input_event(e)
	var n0: int = g.stats.spins
	var t1: float = m.t
	var cam0: Vector3 = m.cam.position
	var path := 0.0
	while m.t - t1 < 60.0:
		reset(g)
		await get_tree().process_frame
		path += m.cam.position.distance_to(cam0)
		cam0 = m.cam.position
	print("PASS " if g.stats.spins - n0 in range(38, 70) else "FAIL ", "Space held down: 38 to 70 spins a minute")
	print("PACE held: %d spins a minute, the camera travels %.1f m" % [g.stats.spins - n0, path])
	print("DONE")
	get_tree().quit()
func reset(g) -> void:
	g.spins = 8; g.cash = 50.0; g.debt = 300.0; g.used = 0; g.drunk = 0; g.cigs = 2; g.night = 2; g.jackpot = 5.0; g.reading = false; g.event = "strength"
	m.bell_rang = true
