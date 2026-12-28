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
func aim(p: Vector3) -> String:
	var r: Dictionary = m.ray_hot(m.cam.global_position, (p - m.cam.global_position).normalized())
	if r.is_empty(): return "-"
	var h: Dictionary = r.collider.get_meta("h")
	return h.title.call() if h.view == m.view else "wrong view"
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
	var one: OldSlot = m.hall.slots[0]
	for i in 3:
		m.player.place(Vector3(1.67 + i * 0.8, 0.02, -4.75), 0.0)
		m.set_view("walk", 0.0)
		for pitch in [0.0, -0.1, -0.3, -0.45, -0.6]:
			m.player.pitch = pitch
			await get_tree().process_frame
			await get_tree().process_frame
			await get_tree().physics_frame
			ok("you can click old slot %d, pitch %.2f" % [i, pitch], aim(m.cam.global_position - m.cam.global_basis.z) == "OLD SLOT", aim(m.cam.global_position - m.cam.global_basis.z))
	sl.act.call()
	ok("you sit down at the old slot", m.view == "old0")
	await w(1.0)
	ok("the lever can be clicked", aim(one.knob()) in ["PULL", "NO MORE COINS"], aim(one.knob()))
	g.cash = 0.0
	one.pull()
	ok("slot with no money", g.cash == 0.0 and Coins.left(g) == Coins.PULLS)
	var bad_show := 0
	for want in [20, 16, 12, 8, 4, 2, 0]:
		for k in 300:
			var s: Array = Coins.stops(want)
			if Coins.pays(Coins.STRIP_A[s[0]], Coins.STRIP_A[s[1]], Coins.STRIP_B[s[2]]) != want: bad_show += 1
	ok("the reels always show what is paid", bad_show == 0, bad_show)
	for want in [0, 2, 8, 20]:
		g.cash = 1000.0
		var bet := Coins.price(g)
		Coins.force = want
		one.pull(); one.pull()
		for i in 200:
			if not one.turning: break
			await w(0.05)
		await w(1.8)
		var st: Array = one.stop
		ok("slot pays %dx, once, and shows it" % want, is_equal_approx(g.cash, 1000.0 - bet + bet * want) and Coins.pays(Coins.STRIP_A[st[0]], Coins.STRIP_A[st[1]], Coins.STRIP_B[st[2]]) == want, g.cash)
		for r in 3: ok("reel %d stands on its picture" % r, absf(wrapf(one.reels[r].rotation.x - (OldSlot.LINE - Coins.angle(r, st[r])), -PI, PI)) < 0.01)
	Pool.note_book(g)["coins"] = Coins.PULLS
	one.pull()
	ok("no coins after %d" % Coins.PULLS, not one.turning and Coins.left(g) == 0)
	var back := 0.0
	for i in 400000: back += Coins.roll(randf())
	ok("slots pay back 88-96%", absf(back / 400000 - 0.92) < 0.04, back / 400000)
	# drunk hand
	Pool.note_book(g)["coins"] = 0
	g.drunk = 6; g.cash = 100.0
	m.force_miss = 1
	one.pull()
	await w(4.0)
	ok("a missed coin lies on the floor", m.toss.lost.size() == 1 and g.cash < 100.0 and Coins.left(g) == Coins.PULLS and not one.turning)
	m.stand_up()
	ok("stand up from the slot", m.view == "walk")
	if m.toss.lost.size() > 0: m.toss.lost[0].hot.act.call()
	ok("pick the coin up", g.cash == 100.0 and m.toss.lost.is_empty())
	g.drunk = 0
	# --- she
	var she: Seer = m.hall.teller
	hot_at("FORTUNE TELLER").act.call()
	ok("in front of her", m.view == "seer")
	g.cash = 0.0
	she.ask()
	ok("fortune with no money", not m.seer_used and she.deal.is_empty())
	g.cash = 1000.0
	g.drunk = 6
	m.force_miss = 1
	she.ask()
	await w(4.0)
	ok("drunk: the coin misses her", she.deal.is_empty() and not m.seer_used and m.toss.lost.size() == 1 and not m.busy)
	m.toss.clear()
	g.drunk = 0
	she.ask()
	await w(5.0)
	for i in 3: ok("card %d can be clicked" % i, aim(she.cards[i].node.global_position) == she.card_title(i), aim(she.cards[i].node.global_position))
	ok("three cards, one open", she.deal.size() == 3 and she.cards[0].open and not she.cards[1].open and not m.busy, she.deal)
	var c0: float = g.cash
	she.ask()
	ok("no second coin", g.cash == c0)
	for id in Seer.CARDS:
		for x in 12:
			if not m.busy: break
			await w(0.5)
		m.seer_used = false
		Pool.note_book(g)["deal"] = [id, "hermit", "fool"]
		she.reset()
		await w(0.4)
		g.debt = 500.0; g.health = 3; g.drunk = 4; g.next_mult = 1.0; g.sure_win = false; g.cash = 100.0
		Pool.note_book(g)["paid"] = 7.0
		var was := [g.spins, g.cigs, g.bottles.size()]
		she.take(0)
		var good := false
		match id:
			"fool": good = g.cash == 107.0 and not m.seer_used
			"magician": good = g.cigs == was[1] + 5
			"priestess": good = g.next_mult == 4.0
			"empress": good = g.health == g.health_max and g.drunk == 0
			"chariot": good = g.spins == was[0] + 3
			"strength": good = g.blessed == g.night
			"hermit": good = g.cash > 100.0
			"fortune": good = g.sure_win
			"justice": good = g.debt == 400.0
			"death": good = g.health == 2 and g.next_mult == 6.0
			"moon": good = g.bottles.size() == was[2] + 2
			"tower": good = g.spins == was[0] + 6 and g.debt > 500.0
		ok("card " + id, good)
		await w(5.0)
		if id == "fool":
			# the cards wait for a click, however long it takes
			await w(4.0)
			ok("the cards stay until you click", she.showing and she.cards.all(func(c): return c.node.visible and c.open), [she.showing, she.cards.map(func(c): return c.open)])
			ok("a card can still be read", she.card_text(1) != "" and she.card_title(2) != "CLOSED CARD", [she.card_title(2), she.card_text(1)])
		var click := InputEventMouseButton.new()
		click.button_index = MOUSE_BUTTON_LEFT
		click.pressed = true
		m._unhandled_input(click)
		await w(1.5)
		if id == "fool":
			ok("a click puts them away", not she.showing and not m.busy and she.cards.all(func(c): return not c.node.visible))
	ok("she sleeps after a card", m.seer_used and not m.busy)
	g.blessed = 0; g.sure_win = false; g.next_mult = 1.0; g.drunk = 0
	m.stand_up()
	ok("leave her", m.view == "walk")
	# --- the night ends while the reels turn
	Pool.note_book(g)["coins"] = 0
	g.cash = 1000.0
	var seen := Coins.price(g)
	Coins.force = 20
	one.pull()
	await w(1.2)
	ok("the prize is already yours, but not shown", g.cash == 1000.0 + 19 * seen and m.hud.held == 20 * seen, [g.cash, m.hud.held])
	m.picking = true
	g.night += 1
	g.stats["hall"] = { "night": g.night }
	await w(6.0)
	ok("a slot does not write into the next night", not g.stats.hall.has("games") and g.cash == 1000.0 + 19 * seen and m.hud.held == 0.0, g.stats.hall)
	m.picking = false
	g.night -= 1
	g.stats["hall"] = { "night": g.night }
	# coins on the floor
	g.cash = 50.0
	m.toss.drop(m.toss.coin(Vector3(1, 0.01, -4)), 7.0)
	ok("the floor is in the notebook", Pool.note_book(g).floor == 7.0)
	m.toss.found_later(g)
	ok("the floor money comes back", g.cash == 57.0 and Pool.note_book(g).floor == 0.0)
	m.toss.clear(true)
	ok("the night sweeps the floor", g.cash == 64.0 and m.toss.lost.is_empty())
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
	ok("new night, clean table", p.games == 2 and not p.playing and not p.moving and Coins.left(g) == Coins.PULLS and not m.seer_used)
	await w(1.0)
	# --- quit in the middle, continue
	m.sit_pool()
	await w(0.8)
	p.shoot(Vector2(1, 0.1), 0.1)
	await rest()
	m.stand_up()
	await w(1.0)
	m.seer_used = false
	Pool.note_book(g)["deal"] = ["moon", "tower", "hermit"]
	p.keep()
	m.save_run()
	var was := [p.games, p.playing, p.shots, p.stake, m.seer_used, g.cash]
	m.queue_free()
	await w(0.5)
	await game()
	m.continue_run()
	await w(2.0)
	p = m.pool
	ok("the cards still lie there", m.hall.teller.deal == ["moon", "tower", "hermit"])
	ok("save and continue", was == [p.games, p.playing, p.shots, p.stake, m.seer_used, m.g.cash], was)
	m.sit_pool()
	ok("the paid game goes on", m.view == "pool" and p.shots == was[2] and m.g.cash == was[5])
	# --- a win after the run is over must not bring the run back
	p.playing = true
	m.drop_run()
	m.run_over = true
	p.keep()
	ok("a dead run stays dead", not FileAccess.file_exists(m.RUN))
	m.panels.open_board("goals")
	await w(0.2)
	for id in Goals.LIST:
		var pic = Goals.LIST[id][2]
		if pic is String and Panels.ORDER.find(pic) < 0: ok("picture of " + id, false)
	print("DONE, failed: ", bad)
	get_tree().quit()
