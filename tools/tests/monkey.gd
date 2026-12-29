extends "res://tools/tests/qa_base.gd"
## play: fps=20 lim=3300
## A player who presses anything, at any time: keys, buttons, things in the bar, menus, quit to menu, close the window, Continue.
## It must never get stuck, never see an error, and no number may break. play.sh <project> monkey
## Other seeds: QA_SEEDS=5,6,7 QA_STEPS=500 play.sh ...   A seed with an odd number gets money every night, an even one lives on what it wins.

var rng := RandomNumberGenerator.new()
var trace: Array = [] # the last things it did
var cov := {} # what really happened in the game
var was := {}
var steps := 0
var seed_ := 0
var said := {} # one line for each kind of fault in a seed
var longest_wait := 0.0
var waiting_t := 0.0
var net := 0 # how often the game had to free itself after 25 seconds
var stuck_before := 0.0
var rich_night := -1
var on := false
var games := 0
var best_night := 0

const MUST := ["spin", "double", "upgrade", "smoke", "drink", "buy item", "sell item", "restock", "ball", "hand", "her card", "night paid", "menu and continue", "closed and continue", "sheet pulled"] # the rare things have their own tests

func did(what: String) -> void:
	cov[what] = cov.get(what, 0) + 1

func fault(kind: String, why: String) -> void:
	if said.has(kind):
		said[kind] += 1
		return
	said[kind] = 1
	ok("seed %d: %s" % [seed_, kind], false, why + "  | " + where())
	print("     last steps: ", " > ".join(trace.slice(-24)))

func where() -> String:
	if m == null:
		return "no game"
	var g: Rules = m.g
	return "step %d night %d cash %s debt %s spins %d balls %d hands %d glass %d/%d items %d/%d view %s busy %s picking %s speech %s '%s' in_run %s" % [steps, g.night, g.cash, g.debt, g.spins, g.balls, g.hands, g.drunk, g.blackout_at(), g.trinkets.size(), g.slots(), m.view, m.busy, m.picking, m.hud.speech.visible, m.hud.speech_n.text, m.in_run]

# ---------------------------------------------------------------- watching

func _process(dt: float) -> void:
	if not on or m == null:
		return
	watch(dt)

func watch(dt: float) -> void:
	var g: Rules = m.g
	# numbers
	for k in ["cash", "debt", "jackpot", "next_mult", "last_win", "total_won"]:
		var v: float = g.get(k)
		if is_nan(v) or is_inf(v):
			fault("number is broken: " + k, str(v))
		elif v < -0.001:
			fault("number below zero: " + k, str(v))
	for k in ["spins", "balls", "hands", "cigs", "drunk", "mash", "slosh", "free_smokes", "bj_bet", "pledge", "staked"]:
		if g.get(k) < 0:
			fault("number below zero: " + k, str(g.get(k)))
	if g.trinkets.size() > g.slots():
		fault("more items than slots", str(g.trinkets))
	for i in g.trinkets.size():
		if g.trinkets.find(g.trinkets[i]) != i:
			fault("the same item twice", str(g.trinkets))
	if g.drunk > g.blackout_at() or g.drunk == g.blackout_at() and not g.passed:
		fault("glass over the top and still awake", "")
	if g.free_tonight > Rules.FREE_MAX:
		fault("more free spins than the most", str(g.free_tonight))
	if g.next_mult > Rules.MAX_MULT:
		fault("next win over the most", str(g.next_mult))
	if m.in_run and not m.picking and m.rou.total() > g.table_max() + 0.001:
		fault("more chips than the table takes", str(m.rou.total()))
	if g.met.size() > 3 or g.first_win.size() > 2:
		fault("more than one job or first win a night", str([g.met, g.first_win]))
	if g.reading and g.fates.size() != 3:
		fault("not three cards", str(g.fates))
	if m.in_run and g.night > 1 and not g.reading and not m.picking and not m.busy and not Rules.FATES.has(g.event):
		fault("a night without a card", str(g.event))
	# is there anything to do?
	var free: bool = not m.busy or m.picking or m.hud.speech.visible or m.pause_ui.visible or m.panels.visible or m.title_ui.visible or not m.in_run and buttons_on_end()
	waiting_t = 0.0 if free else waiting_t + dt
	longest_wait = maxf(longest_wait, waiting_t)
	if waiting_t > 20.0:
		fault("20 seconds and nothing can be done", "")
	if stuck_before > 24.5 and m.stuck_t == 0.0 and not m.hud.speech.visible and not m.picking and not m.pause_ui.visible:
		net += 1
		fault("the safety net after 25 seconds had to free the game", "")
	stuck_before = m.stuck_t
	# what happened
	var now := { "spin": g.stats.spins, "smoke": g.stats.smokes, "drink": g.stats.drinks, "upgrade": g.fed, "restock": g.rerolls, "double": g.doubles, "ball": -g.balls, "hand": -g.hands, "items": g.trinkets.size(), "bottles": g.bottles.size(), "her card": int(g.event != ""), "met": g.met.duplicate(), "first": g.first_win.size(), "pledge": int(g.pledge > 0), "sheets": g.uncovered.size(), "passed": int(g.passed), "night": g.night, "run": g.get_instance_id(), "picking": m.picking }
	if was.get("run") == now.run:
		for k in ["spin", "smoke", "drink", "upgrade", "restock", "double", "ball", "hand", "her card"]:
			if now[k] > was[k] and now.night == was.night: did(k)
		for x in now.met:
			if not was.met.has(x): did(x)
		if now.first > was.first: did("spins from a table")
		if now.pledge > was.pledge: did("Vince's bet")
		if now.sheets > was.sheets: did("sheet pulled")
		if now.passed > was.passed: did("passed out")
		if now.night > was.night: did("night paid" if g.ledger.size() > 0 and g.ledger[-1].paid else "deal with Vince")
		if now.items > was.items: did("take gift" if was.picking else "buy item")
		if now.items < was.items: did("sell item")
		if now.bottles < was.bottles: did("bottle used")
		if was.picking and not now.picking and now.items == was.items: did("money for gift")
	was = now
	best_night = maxi(best_night, g.night)

func buttons_on_end() -> bool:
	return m.hud.root.get_children().any(func(c): return c.visible and c.get_children().any(func(b): return b is Button and b.text == "Play again"))

# ---------------------------------------------------------------- doing

func any(a: Array) -> Variant:
	return a[rng.randi() % a.size()]

func chance(p: float) -> bool:
	return rng.randf() < p

func note(s: String) -> void:
	trace.append(s)
	if OS.get_environment("QA_ALL") != "": print(seed_, " ", steps, " ", s)

const KEYS := { "Space": KEY_SPACE, "Enter": KEY_ENTER, "E": KEY_E, "Q": KEY_Q, "F": KEY_F, "Esc": KEY_ESCAPE, "1": KEY_1, "2": KEY_2, "3": KEY_3, "4": KEY_4, "W": KEY_W, "S": KEY_S, "M": KEY_M, "Down": KEY_DOWN, "F1": KEY_F1 }

func tap(n: String, hold := 0.0) -> void:
	note(n if hold == 0.0 else "%s for %.1f s" % [n, hold])
	await key(KEYS[n], hold)

## Buttons it must not touch: they end the test or change the window.
func pushable() -> Array:
	return buttons().filter(func(b): return not word(b) in ["Quit", "Quit game", "Test mode", "Main menu"] and not word(b).begins_with("Full screen"))

func push_any() -> void:
	var l := pushable()
	if l.is_empty():
		return
	var b: Button = any(l)
	note("[%s]" % word(b))
	await click_at(b)

func step() -> void:
	steps += 1
	if m == null:
		await frame()
		return
	var g: Rules = m.g
	if m.in_run and g.night != rich_night and seed_ % 3 == 0 and not m.busy and not m.picking and not g.reading:
		g.drunk = maxi(g.drunk, g.blackout_at() - 3) # every third seed is a drunk
		if seed_ % 2 == 0: rich_night = g.night
	if g.drunk >= g.blackout_at() - 4 and m.view == "walk" and not m.busy and not m.picking and not m.hud.speech.visible and m.in_run and chance(0.08):
		await go_to(m.goods_hots.beer, "a beer")
	if m.in_run and seed_ % 2 == 1 and g.night != rich_night and not m.busy and not m.picking and not g.reading:
		rich_night = g.night
		g.cash += ceilf(g.debt * rng.randf_range(0.6, 1.8))
		m.refresh()
	if chance(0.06):
		await tap(any(KEYS.keys()))
	elif chance(0.012) and m.in_run:
		await by_menu()
	elif chance(0.010) and m.in_run:
		await by_close()
	elif m.hud.speech.visible:
		if m.hud.waiting:
			if chance(0.25): await use_note()
			else: await tap(any(["Space", "Esc", "E"]))
		elif chance(0.75):
			await push_any()
		else:
			await tap(any(["1", "2", "3", "Esc", "Q", "Space", "W"]))
	elif m.pause_ui.visible or m.panels.visible or m.test.visible:
		if chance(0.5): await push_any()
		else: await tap("Esc")
	elif m.title_ui.visible or not m.in_run:
		if chance(0.8): await push_any()
		else: await tap(any(["Down", "Enter", "Space"]))
	elif g.reading and not m.picking:
		if chance(0.5): await tap(any(["1", "2", "3", "Space", "Esc", "E", "Q", "W", "F"]))
		elif chance(0.5) and m.hall.teller.deal.size() == 3: await at_thing(m.hall.teller.cards[rng.randi() % 3].node, "a card")
		else: await push_any()
	elif m.busy and not m.picking:
		if chance(0.35): await use_note()
		else: await w(rng.randf_range(0.05, 0.8))
	elif m.view == "walk":
		await walk()
	elif m.view == "machine":
		await machine()
	elif m.view in ["roulette", "blackjack", "seer"]:
		await table()
	await w(rng.randf_range(0.02, 0.35))

func use_note() -> void:
	note("click")
	await use()

func go_to(h: Dictionary, name_: String) -> void:
	if await aim(h):
		note("use " + name_)
		await use()
	else:
		note("cannot reach " + name_)

func walk() -> void:
	var g: Rules = m.g
	if m.picking:
		if chance(0.55): await go_to(any(m.offer_hots), "a gift") if m.offer_hots.size() > 0 else await go_to(m.vince_hot, "Vince")
		elif chance(0.35): await go_to(m.vince_hot, "Vince")
		elif m.own_hots.size() > 0: await go_to(any(m.own_hots), "own item")
		return
	if m.carry and chance(0.6):
		if chance(0.4):
			note("right click with a bottle")
			await use(MOUSE_BUTTON_RIGHT)
		else:
			await go_to(any([m.sit, m.vince_hot, m.till_hot]), "a bottle on it")
		return
	if chance(0.05):
		await tap("Esc")
		return
	var sheet := {}
	if g.night >= 2 and not g.uncovered.has("table"): sheet = hot("ROULETTE")
	if g.night >= 4 and not g.uncovered.has("still"): sheet = hot("WHAT IS THIS")
	if g.night >= 3 and not g.uncovered.has("cards"): sheet = hot("BLACKJACK")
	if sheet.size() > 0 and chance(0.3):
		await go_to(sheet, "a sheet")
		return
	if chance(0.16):
		var t: String = any(["THE LENDER", "THE GAMBLER", "THE SMUGGLER", "PLAY ROULETTE", "PLAY BLACKJACK"])
		if hot(t).size() > 0: await go_to(hot(t), t.to_lower())
		return
	var r := rng.randf()
	if r < 0.24: await go_to(m.sit, "the machine")
	elif r < 0.36: await go_to(any(m.goods_hots.values()), "a drink or smoke")
	elif r < 0.45 and m.stock_hots.size() > 0: await go_to(any(m.stock_hots), "an item for sale")
	elif r < 0.48: await go_to(m.suit_hot, "restock")
	elif r < 0.52 and m.own_hots.size() > 0: await go_to(any(m.own_hots), "own item")
	elif r < 0.60: await tap("Q")
	elif r < 0.63: await go_to(m.till_hot, "the till")
	elif r < 0.73: await go_to(m.vince_hot, "Vince")
	elif r < 0.80: await go_to(hot("TAKE A BOTTLE") if hot("TAKE A BOTTLE").size() > 0 else m.sit, "bottles")
	elif r < 0.97: await go_to(any(m.hots.filter(func(h): return h.view == "walk" and h.area.collision_layer > 0)), "something")
	else: await tap(any(["M", "W", "S"]), 0.4)

func machine() -> void:
	var r := rng.randf()
	if r < 0.60: await tap("Space")
	elif r < 0.64: await tap("Space", 3.0)
	elif r < 0.74: await at_thing(m.deck.dbl.node, "DOUBLE")
	elif r < 0.79: await tap("F")
	elif r < 0.88:
		note("click a reel")
		var i := rng.randi() % 5
		await click(m.cam.unproject_position(m.face_n.global_transform * Vector3((i - 2) * m.CW, m.WINDOW_Y, 0)))
	elif r < 0.92: await at_thing(m.deck.spin.node, "SPIN")
	else: await tap(any(["Esc", "W", "E", "Q"]))

func at_thing(n: Node3D, name_: String) -> void:
	note(name_)
	await click(m.cam.unproject_position(n.global_position))

func table() -> void:
	var r := rng.randf()
	if m.view == "roulette" and r < 0.45:
		var spot: String = any(m.rou.spots.keys())
		note("chip on " + spot)
		var c: Vector2 = m.rou.center(spot)
		await click(m.cam.unproject_position(m.rou.to_global(Vector3(c.x, m.rou.TOP, c.y))))
	elif r < 0.55: await tap(any(["Space", "Enter"]))
	elif r < 0.88: await push_any()
	else: await tap(any(["Esc", "Q", "W", "E"]))

# ---------------------------------------------------------------- leaving and coming back

## What a spin, a ball or a hand has used up. If it is less after Continue, the game forgot something.
func used(g: Rules) -> Array:
	return [g.night, g.stats.spins, g.balls, g.hands, g.stats.smokes]

func by_menu() -> void:
	if m.view != "walk" or m.hud.speech.visible and m.hud.back >= 0 or m.hud.waiting:
		if not m.view in ["spin", "wheel"]:
			return
	note("Esc, Main menu")
	if not m.pause_ui.visible:
		await key(KEY_ESCAPE)
	if not m.pause_ui.visible or not m.menu_btn.visible:
		return
	var g: Rules = m.g
	var over: bool = m.run_over
	var old := m.get_instance_id()
	await click_at(m.menu_btn)
	var gone := await until(func(): return m != null and m.get_instance_id() != old, 40.0)
	if not gone:
		fault("Main menu does nothing", "40 seconds")
		return
	await w(0.5)
	await come_back(g, over, "menu and continue")

func by_close() -> void:
	note("close the window")
	var g: Rules = m.g
	var over: bool = m.run_over
	on = false
	var live_now := []
	if m.in_run and not m.picking: # what this moment has used up, a spin that turns too
		live_now = used(g)
	await close_window()
	on = true
	was = {}
	await come_back(g, over, "closed and continue", live_now if live_now.size() > 0 else used(g))

func come_back(g: Rules, over: bool, how: String, live := []) -> void:
	if live.is_empty():
		live = used(g)
	if over:
		if m.cont_btn.visible: fault("a lost game can be continued", how)
		return
	if not m.cont_btn.visible:
		fault("the game cannot be continued after leaving", how)
		return
	did(how)
	note("Continue")
	await click_at(m.cont_btn)
	await until(func(): return m.in_run, 10.0)
	if m.in_run and used(m.g) != live:
		fault("leaving undoes a spin, ball or hand (%s)" % how, "[night, spins, balls, hands, smokes] %s -> %s" % [live, used(m.g)])

# ---------------------------------------------------------------- the way out

## A player who wants to go on: whatever the state is, the night must end or the game must be over in a reasonable time.
func way_out() -> void:
	var secs := 0.0
	if m == null or not await until(func(): return m != null, 20.0):
		fault("no game", "")
		return
	if not m.in_run:
		return
	var n: int = m.g.night
	var id: int = m.g.get_instance_id()
	while secs < 300.0:
		secs += 0.4
		await w(0.4)
		if m == null: continue
		if m.g.night != n or m.g.get_instance_id() != id or not m.in_run:
			return
		if m.pause_ui.visible or m.panels.visible or m.test.visible: await key(KEY_ESCAPE)
		elif m.hud.speech.visible and m.hud.waiting: await use()
		elif m.hud.speech.visible: await key(KEY_1 + maxi(0, options().size() - 1))
		elif m.picking: await go_to(m.vince_hot, "Vince")
		elif m.busy: continue
		elif m.g.reading: await key(KEY_2)
		elif m.g.cash >= m.g.debt or m.g.spins <= 0: await key(KEY_Q)
		elif m.view == "machine": await key(KEY_SPACE)
		elif m.view == "walk": await go_to(m.sit, "the machine")
		else: await key(KEY_ESCAPE)
	fault("no way to end the night in 5 minutes", "")

func _ready() -> void:
	Engine.max_physics_steps_per_frame = 60
	var seeds := OS.get_environment("QA_SEEDS")
	var many := int(OS.get_environment("QA_STEPS")) if OS.get_environment("QA_STEPS") != "" else 900
	for s in (seeds.split(",") if seeds != "" else ["1", "2", "3", "4", "5", "6"]):
		seed_ = int(s)
		said = {}
		trace = []
		was = {}
		steps = 0
		rich_night = -1
		best_night = 0
		waiting_t = 0.0
		longest_wait = 0.0
		on = false
		rng.seed = seed_
		wipe()
		await boot()
		seed(seed_)
		await new_game("fisher" if seed_ == 4 else any(Rules.KITS.keys())) # he has moonshine from the start
		m.g.rng.seed = seed_
		on = true
		var idle := 0
		var last := ""
		while steps < many:
			await step()
			if m:
				var g: Rules = m.g
				var now := str([g.night, g.stats.spins, int(g.cash), int(g.debt), g.balls, g.hands, g.trinkets, g.bottles.size(), g.drunk, g.get_instance_id()])
				idle = idle + 1 if now == last else 0
				last = now
				if idle >= 90: # it wanders about: see that there is a way on
					idle = 0
					await way_out()
			for e in ears.heard:
				if not NOISE.any(func(x): return x in e):
					fault(e.left(160), "")
			ears.take()
		await way_out()
		on = false
		if said.is_empty():
			ok("seed %d: %d steps, best night %d, longest wait %.1f s" % [seed_, steps, best_night, longest_wait], true)
		else:
			print("     seed %d: %d steps, best night %d, longest wait %.1f s, faults %s" % [seed_, steps, best_night, longest_wait, said])
	print("     what happened: ", cov)
	if seeds == "":
		var missing := MUST.filter(func(k): return not cov.has(k) and not k in [])
		ok("the monkey has tried everything", missing.is_empty(), "never: %s" % [missing])
	done()
