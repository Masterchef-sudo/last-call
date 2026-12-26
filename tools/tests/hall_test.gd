extends Node
## Drives the real game in the hall: slots, fortune teller, pool, leaving, night end, save and continue.
## godot --headless --path . res://tools/tests/hall_test.tscn     (do not give it "-- x": then nothing is saved)
## It writes to user://, so run it with its own HOME.
var m
var bad := 0
func w(s): await get_tree().create_timer(s).timeout
func ok(what: String, yes: bool, more = "") -> void:
	if not yes: bad += 1
	print("ok   " if yes else "FAIL ", what, "  ", more)
func click(down: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = down
	m._unhandled_input(e)
func quiet() -> void:
	for i in 200:
		if m.hud.speech.visible:
			m.hud.click(); m.hud.click()
		elif not m.busy: return
		await w(0.1)
func hot_at(t: String) -> Dictionary:
	for h in m.hots:
		if h.title.call() == t: return h
	return {}
func rest() -> void:
	for i in 400:
		if not m.pool.moving: return
		await w(0.05)
	ok("balls stop", false)
func game() -> void:
	m = load("res://main.tscn").instantiate()
	add_child(m)
	await w(0.6)

func _ready() -> void:
	await game()
	m.start_run()
	await w(1.5)
	await quiet()
	var g = m.g
	for k in m.hots: k.title.call(); k.desc.call()
	ok("arcades cannot be picked", hot_at("ARCADE").is_empty())
	# --- slots
	var sl := hot_at("OLD SLOT")
	g.cash = 0.0
	sl.act.call()
	ok("slot with no money", g.cash == 0.0 and Coins.left(g) == 10)
	g.cash = 1000.0
	sl.act.call(); sl.act.call()
	ok("slot is busy while it turns", Coins.left(g) == 9)
	await w(2.6)
	for i in 12:
		sl.act.call(); await w(2.6)
	ok("ten coins a night", Coins.left(g) == 0, sl.desc.call())
	var back := 0.0
	for i in 400000: back += Coins.roll(randf())[0]
	ok("slots pay back 90-95%", absf(back / 400000 - 0.925) < 0.02, back / 400000)
	var wrong := 0
	for x in Coins.TABLE + [[0, 0, ""]]:
		for i in 4000:
			var see := ""
			for k in Coins.stops(x[2]): see += Coins.STRIP[k]
			var pays := "3 bars" if see == "SSS" else "3 bells" if see == "BBB" else "3 plums" if see == "PPP" else "2 cherries" if see.begins_with("CC") and see != "CCC" else ""
			if pays != x[2] or (x[2] == "" and (see.count("C") > 1 or (see[0] == see[1] and see[1] == see[2]))): wrong += 1
	ok("drums show what is paid", wrong == 0, wrong)
	ok("three drums and a lever were cut out", m.find_children("*", "Casino", true, false)[0].slot_parts.all(func(q): return q[0].get_surface_count() == 1 and q[0].surface_get_array_len(0) > 30))
	# --- she
	g.cash = 0.0
	m.ask_seer()
	ok("fortune with no money", not m.seer_used)
	g.cash = 1000.0
	m.ask_seer()
	ok("fortune", m.seer_used and g.cash < 1000.0)
	var c0: float = g.cash
	m.ask_seer()
	ok("only once a night", g.cash == c0)
	# --- pool, with real clicks
	var p: Pool = m.pool
	g.cash = 0.0
	m.sit_pool()
	ok("pool with no money", m.view == "walk" and not p.playing and p.games == 2)
	g.cash = 100.0
	m.hovered = hot_at("POOL")
	m.guard_until = 0.0
	click(true)
	await get_tree().process_frame
	click(false)
	ok("sitting down does not hit the ball", m.view == "pool" and p.shots == 3 and p.playing, [m.view, p.shots])
	ok("stake is 10%", g.cash == 100.0 - p.price(), p.price())
	await w(1.0)
	click(true); await w(0.3); click(false)
	ok("a click hits the ball", p.shots == 2 and p.moving)
	m.stand_up()
	ok("leave while the balls move", m.view == "walk")
	await rest()
	if p.playing:
		var at: Array = p.balls.map(func(b): return b.p)
		m.sit_pool()
		ok("come back to the same game", p.shots == 2 and p.games == 1 and at == p.balls.map(func(b): return b.p))
	# --- Q from the table
	if not p.playing: p.playing = true
	if m.view != "pool": m.sit_pool()
	m.quick_till()
	await w(1.2)
	ok("Q puts the cue away", not p.cue.visible and p.lamp.visible and not p.bar_bg.visible)
	if m.hud.speech.visible: m.hud.choose(0)
	await w(0.5)
	# --- black and white in one shot
	p.playing = true; p.shots = 1; p.stake = 1.0
	c0 = g.cash
	p.balls[0].on = false; p.balls[1].on = false
	p.settle()
	ok("black and white together = lost", not p.playing and g.cash == c0)
	await w(2.0)
	ok("you stand up after the game", m.view == "walk")
	# --- win
	m.sit_pool()
	c0 = g.cash
	p.shots = 2
	p.balls[1].on = false
	p.settle()
	ok("win pays 2x", g.cash == c0 + p.stake * 2 and m.save.goals.has("shark") and m.save.goals.has("pool"))
	await w(2.0)
	m.sit_pool()
	ok("two games a night", m.view == "walk", hot_at("POOL").desc.call())
	# --- the night ends in the middle of a game
	p.games = 1
	g.cash = 1e6
	m.sit_pool()
	await w(1.0)
	p.shoot(Vector2(0, 1), 1.0)
	m.to_vince()
	g.night += 1
	m.reset_night_things()
	ok("new night, clean table", p.games == 2 and not p.playing and not p.moving and Coins.left(g) == 10 and not m.seer_used)
	await w(1.0)
	# --- quit in the middle, continue
	m.sit_pool()
	await w(0.8)
	p.shoot(Vector2(1, 0.1), 0.1)
	await rest()
	m.ask_seer()
	var was := [p.games, p.playing, p.shots, p.stake, m.seer_used, g.cash]
	m.queue_free()
	await w(0.5)
	await game()
	m.continue_run()
	await w(2.0)
	p = m.pool
	ok("save and continue", was == [p.games, p.playing, p.shots, p.stake, m.seer_used, m.g.cash], was)
	m.sit_pool()
	ok("the paid game goes on", m.view == "pool" and p.shots == was[2] and m.g.cash == was[5])
	# --- a win after the run is over must not bring the run back
	p.playing = true
	m.in_run = false
	m.drop_run()
	p.keep()
	ok("a dead run stays dead", not FileAccess.file_exists(m.RUN))
	m.panels.open_board("goals")
	await w(0.2)
	for id in Goals.LIST:
		var pic = Goals.LIST[id][2]
		if pic is String and Panels.ORDER.find(pic) < 0: ok("picture of " + id, false)
	print("DONE, failed: ", bad)
	get_tree().quit()
