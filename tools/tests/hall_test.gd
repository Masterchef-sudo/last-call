extends Node
## Drives the real game in the hall: fortune teller, coins on the floor, night end, save and continue.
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
	for name in ["POOL", "OLD SLOT", "ARCADE"]:
		ok("%s is gone" % name, hot_at(name).is_empty())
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
	var before: float = g.cash
	if m.toss.lost.size() > 0: m.toss.lost[0].hot.act.call()
	ok("pick the coin up", g.cash > before and m.toss.lost.is_empty())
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
		Casino.note_book(g)["deal"] = [id, "hermit", "fool"]
		she.reset()
		await w(0.4)
		g.debt = 500.0; g.health = 3; g.drunk = 4; g.next_mult = 1.0; g.sure_win = false; g.cash = 100.0
		Casino.note_book(g)["paid"] = 7.0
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
	# coins on the floor
	g.cash = 50.0
	m.toss.drop(m.toss.coin(Vector3(1, 0.01, -4)), 7.0)
	ok("the floor is in the notebook", Casino.note_book(g).floor == 7.0)
	m.toss.found_later(g)
	ok("the floor money comes back", g.cash == 57.0 and Casino.note_book(g).floor == 0.0)
	m.toss.clear(true)
	ok("the night sweeps the floor", g.cash == 64.0 and m.toss.lost.is_empty())
	# --- quit in the middle, continue
	m.seer_used = false
	Casino.note_book(g)["deal"] = ["moon", "tower", "hermit"]
	m.hall.keep()
	m.save_run()
	var was := [m.seer_used, g.cash]
	m.queue_free()
	await w(0.5)
	await game()
	m.continue_run()
	await w(2.0)
	ok("the cards still lie there", m.hall.teller.deal == ["moon", "tower", "hermit"])
	ok("save and continue", was == [m.seer_used, m.g.cash], was)
	# --- a win after the run is over must not bring the run back
	m.drop_run()
	m.run_over = true
	m.hall.keep()
	ok("a dead run stays dead", not FileAccess.file_exists(m.RUN))
	m.panels.open_board("goals")
	await w(0.2)
	for id in Goals.LIST:
		var pic = Goals.LIST[id][2]
		if pic is String and Panels.ORDER.find(pic) < 0: ok("picture of " + id, false)
	print("DONE, failed: ", bad)
	get_tree().quit()
