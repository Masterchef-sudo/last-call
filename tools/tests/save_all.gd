extends "res://tools/tests/qa_base.gd"
## play: fps=30 lim=1500
## Leave the game at every moment of a night (close the window, or Esc and "Main menu") and press Continue.
## Nothing may be lost, nothing may come back, nothing may be given twice. Then old and damaged save files.
## play.sh <project> save_all     Only a part of it: QA_ONLY=ball play.sh ...

const WORK := ["forced", "limited", "shoe", "bj_bet", "bj_you", "bj_dealer", "staked"]
const HERE := "res://tools/tests/saves22/" # runs saved by the real 2.2

var only := OS.get_environment("QA_ONLY")

func part(n: String) -> bool:
	return only == "" or n in only.split(",")

func twin(g: Rules) -> Rules:
	var r := Rules.new()
	for k in Rules.SAVE + WORK:
		var v = g.get(k)
		r.set(k, v.duplicate(true) if v is Dictionary or v is Array else v)
	return r

## Closes the window and starts the game again.
func close() -> void:
	await close_window()

## Esc, "Main menu". Gives back the rules of the game that was left, with everything that still happened to them.
func menu() -> Rules:
	var g: Rules = m.g
	var old := m.get_instance_id()
	if not m.pause_ui.visible:
		await key(KEY_ESCAPE)
	if not m.pause_ui.visible:
		return null
	await press("Main menu")
	if not await until(func(): return m != null and m.get_instance_id() != old, 40.0):
		return null
	await w(0.6)
	return g

## A game at the start of a night, her card is taken, nothing special going on.
func fresh(night := 1, cash := 1000.0) -> Rules:
	wipe()
	await boot()
	m.save.asc = 1
	m.save.best = 1
	m.save.goals = Goals.LIST.keys()
	await new_game()
	var g: Rules = m.g
	if night > 1:
		m.busy = true
		g.night = night
		g.uncovered = ["still", "table", "cards"]
		m.next_night()
		await take_card()
	g.event = ""
	g.trinkets = []
	g.cash = cash
	g.debt = g.debt_for(night)
	g.opened["owed"] = g.debt
	g.spins = 9
	g.balls = 5
	g.hands = 5
	g.drunk = 0
	g.cigs = 2
	g.free_smokes = 0
	g.next_mult = 1.0
	g.mash = 0 # or the still makes a bottle in the middle of a check
	m.refresh()
	m.save_run()
	await frame(2)
	return g

## Continue, and compare field by field.
func same(what: String, want: Dictionary, skip := []) -> bool:
	if not await press_continue():
		ok(what, false, "no Continue button in the menu")
		return false
	var d := diff(want, state(m.g), skip)
	ok(what, d.is_empty(), "; ".join(d))
	errors(what)
	return d.is_empty()

func sit(v: String) -> void:
	m.set_view(v, 0.0)
	if v == "roulette": m.rou.sit()
	if v == "blackjack": m.bj.sit()
	await w(0.3)

# ---------------------------------------------------------------- the machine

func machine() -> void:
	for how in ["window closed", "main menu"]:
		var g := await fresh()
		var a := state(g)
		if how == "window closed": await close()
		else: await menu()
		await same("before the first spin, " + how, a)

		g = await fresh()
		await sit("machine")
		await key(KEY_SPACE)
		await until(func(): return not m.busy)
		a = state(g)
		ok("a spin was used", g.stats.spins == 1, g.spins)
		m.stand_up()
		await w(0.8)
		if how == "window closed": await close()
		else: await menu()
		await same("after a spin, " + how, a)

		for kind in ["a win", "a loss", "5 sevens"]:
			g = await fresh()
			await sit("machine")
			if kind == "a win": g.forced = [Rules.LEMON, 5]
			elif kind == "5 sevens": g.forced = [Rules.SEVEN, 5]
			else: g.dead_spin = true
			await key(KEY_SPACE)
			await w(0.5)
			var r := twin(g)
			r.settle(-1)
			var turning: bool = m.reels.any(func(x): return x.spinning)
			if how == "window closed": await close()
			else: await menu()
			ok("the drums were turning (%s, %s)" % [kind, how], turning)
			await same("in the middle of a spin with %s, %s" % [kind, how], state(r))

	# the money is being counted
	var g := await fresh()
	await sit("machine")
	g.forced = [Rules.SEVEN, 5]
	await key(KEY_SPACE)
	await until(func(): return m.counting, 20.0)
	var real: float = m.true_cash
	await close()
	await press_continue()
	ok("closed while the money is counted: all of it is yours", is_equal_approx(m.g.cash, real) and real > 1000.0, "%s of %s" % [m.g.cash, real])

	# one drum turns again for a smoke
	g = null
	for how in ["window closed", "main menu"]:
		g = await fresh()
		await sit("machine")
		g.dead_spin = true
		await key(KEY_SPACE)
		await until(func(): return not m.busy)
		g.cigs = 3
		m.smoke(2)
		await until(func(): return m.rolling == 2, 10.0)
		await w(0.1)
		var r := twin(g)
		r.settle(2)
		if how == "window closed": await close()
		elif await menu() == null: # Esc does nothing at the machine while a drum turns
			await until(func(): return not m.busy)
			await key(KEY_ESCAPE)
			await w(1.0)
			await menu()
		await same("while a smoked drum turns, " + how, state(r))

	# double or nothing
	g = await fresh()
	await sit("machine")
	g.last_win = 100.0
	g.spun_once = true
	m.double_up()
	await until(func(): return g.doubles > 0, 10.0)
	await frame(2)
	real = m.true_cash if m.true_cash >= 0.0 else g.cash
	await close()
	await press_continue()
	ok("closed in a double: win or loss counts", is_equal_approx(m.g.cash, real) and real != 1000.0, "%s, should be %s" % [m.g.cash, real])

	# the first two wins with a birthday cake
	g = await fresh()
	g.trinkets = ["cake"]
	await sit("machine")
	g.forced = [Rules.LEMON, 5]
	await key(KEY_SPACE)
	await until(func(): return not m.busy, 20.0)
	var a := state(g)
	m.stand_up()
	await w(0.8)
	await menu()
	await same("the cake, the picture on the drums and the last win are the same", a)
	ok("one smoke can still save the last spin", m.g.spun_once and m.g.grid == a.grid)

# ---------------------------------------------------------------- the tables

func tables() -> void:
	for how in ["window closed", "main menu"]:
		var g := await fresh(3)
		await sit("roulette")
		m.rou.add("red", 100.0)
		m.rou.add("7", 50.0)
		var a := state(g)
		a.cash = 1000.0
		if how == "window closed":
			await close()
		else:
			await key(KEY_ESCAPE) # up from the table: the chips come back
			await w(1.0)
			await menu()
		await same("chips on the roulette table, " + how, a)

		for win in [true, false]:
			g = await fresh(3)
			await sit("roulette")
			for s in (["red", "black", "0"] if win else ["0"]):
				m.rou.add(s, 100.0)
			for i in 100: # a number that wins (or not)
				var p := RandomNumberGenerator.new()
				p.seed = i
				var n := p.randi_range(0, 36)
				if (n > 0) == win or not win and n > 0:
					g.rng.seed = i
					break
			await key(KEY_SPACE)
			await w(1.0)
			var spins: bool = m.rou.spinning
			var r := twin(g)
			var owed: float = m.rou.owed.get("back", 0.0) + m.rou.owed.get("bonus", 0.0)
			r.ball_pay(m.rou.owed.duplicate())
			a = state(r)
			if how == "window closed": await close()
			else: await menu()
			ok("the ball was rolling, %s" % how, spins and (owed > 0.0) == win, "owed %s" % owed)
			await same("the ball rolls to a %s, %s" % ["win" if win else "loss", how], a)

	# after the ball
	var g := await fresh(3)
	await sit("roulette")
	m.rou.add("red", 100.0)
	await key(KEY_SPACE)
	await until(func(): return m.busy, 2.0)
	await until(func(): return not m.busy, 40.0)
	var a := state(g)
	ok("a ball was used", g.balls == 4)
	await close()
	await same("after a ball, window closed", a)

	# cards
	for what in ["the cards come", "your turn", "the dealer draws"]:
		g = await fresh(3)
		await sit("blackjack")
		# yours 10 and 9, hers 10 and 6, then a ten for her: you win
		var s := []
		for i in 20: s.append(1)
		s.append_array([9, 5, 21, 35, 48])
		g.shoe = s
		g.bj_you = []
		g.bj_dealer = []
		await key(KEY_SPACE)
		await frame(3)
		var bet: float = g.bj_bet
		if what != "the cards come": await until(func(): return not m.busy, 10.0)
		if what == "the dealer draws":
			await key(KEY_ENTER)
			await w(0.5)
		a = state(g)
		var r := twin(g)
		if r.bj_live(): r.bj_finish()
		var live := g.bj_live()
		await close()
		ok("a hand was on the table (%s)" % what, bet > 0.0 and live and r.cash != 1000.0, [bet, live, r.cash])
		await same("blackjack: %s, window closed" % what, state(r))
	g = await fresh(3)
	await sit("blackjack")
	await key(KEY_SPACE)
	await until(func(): return not m.busy, 20.0)
	if g.bj_live(): await key(KEY_ENTER)
	await until(func(): return not m.busy and not g.bj_live(), 20.0)
	a = state(g)
	await key(KEY_ESCAPE)
	await w(1.2)
	await menu()
	await same("after a hand, main menu", a)

# ---------------------------------------------------------------- the three cards between two nights

func fates() -> void:
	for how in ["while she lays the cards", "while they lie open", "while your card shines"]:
		var g := await fresh(2, 5000.0)
		await go_home()
		m.picked.emit("")
		await until(func(): return m.view == "seer", 30.0)
		if how != "while she lays the cards":
			await until(func(): return not m.busy, 20.0)
		var three: Array = g.fates.duplicate()
		var spins := g.spins
		if how == "while your card shines":
			g.fates[1] = "chariot"
			m.hall.teller.deal[1] = "chariot"
			await key(KEY_2)
			await w(0.2)
		var a := state(g)
		await close()
		await press_continue()
		if how == "while your card shines":
			await calm()
			ok("closed " + how + ": it counts once", m.g.event == "chariot" and not m.g.reading and m.g.spins == spins + 3, [m.g.event, m.g.reading, spins, m.g.spins])
		else:
			await until(func(): return m.g.reading and not m.busy, 20.0)
			ok("closed " + how + ": the same three cards", three.size() == 3 and m.g.fates == three and m.hall.teller.deal == three and m.view == "seer", [three, m.g.fates, m.view])
		var d := diff(a, state(m.g))
		ok("closed " + how + ": all the rest is the same", d.is_empty(), "; ".join(d))
		if m.g.reading:
			var id := await take_card(2)
			ok("closed " + how + ": then the night begins", m.g.event == id and id != "" and m.view == "walk" and not m.busy, [id, m.g.event, m.view, m.busy])
		errors("closed " + how)

# ---------------------------------------------------------------- paying, gifts, morning

func paying() -> void:
	# a part of the debt
	var g := await fresh(2, 400.0)
	g.debt = 1000.0
	m.pay()
	await asked("PAY")
	await answer("PAY HALF")
	await until(func(): return not m.busy, 20.0)
	var a := state(g)
	ok("half is paid", g.cash == 200.0 and g.debt == 800.0, [g.cash, g.debt])
	await close()
	await same("after paying a part, window closed", a)

	# coins are flying
	g = await fresh(2, 5000.0)
	m.save_run()
	a = state(g)
	var debt := g.debt
	m.pay()
	await asked("PAY")
	await answer("PAY $")
	await w(0.2)
	ok("the coins fly", m.busy and g.debt > 0.0 and g.debt < debt, [g.debt, debt])
	await close()
	await press_continue()
	ok("closed while you pay: money and debt fit together", is_equal_approx(m.g.cash - m.g.debt, 5000.0 - debt), "cash %s debt %s, before 5000 and %s" % [m.g.cash, m.g.debt, debt])

	# paid, but you play on
	g = await fresh(2, 5000.0)
	m.pay()
	await asked("PAY")
	await answer("PAY $")
	await w(0.5)
	await asked("PAY")
	await answer("PLAY")
	await until(func(): return not m.busy, 20.0)
	a = state(g)
	ok("paid and still here", g.debt == 0.0 and g.spins > 0 and g.night == 2, [g.debt, g.spins])
	await menu()
	await same("paid, then play on, main menu", a)
	ok("and you can go home", m.objective() == "Q: go home", m.objective())

	# the free item waits
	for how in ["window closed", "main menu"]:
		g = await fresh(2, 5000.0)
		await go_home()
		ok("the free item waits (%s)" % how, m.picking and g.gifts.size() == 3, g.gifts)
		a = state(g)
		if how == "window closed": await close()
		else: await menu()
		if not await press_continue():
			ok("the free item, " + how, false, "no Continue")
			continue
		await until(func(): return m.picking, 10.0)
		var d := diff(a, state(m.g))
		ok("while the free item waits, " + how, d.is_empty() and m.picking and m.offer_hots.size() == a.gifts.size(), "; ".join(d))
		m.picked.emit(m.g.gifts[0])
		await take_card(0, "strength")
		ok("the item is yours and it is night 3, " + how, m.g.night == 3 and m.g.trinkets == [a.gifts[0]] and not m.g.gift, [m.g.night, m.g.trinkets])
		var b := state(m.g)
		await close()
		await same("the start of night 3, " + how, b)

	# the book of the night is being read
	g = await fresh(2, 5000.0)
	await go_home()
	m.picked.emit("")
	await until(func(): return m.hud.book_on, 10.0)
	a = state(g)
	ok("the book is open", m.hud.book_on and g.night == 3)
	await close()
	await press_continue()
	var d1 := diff(a, state(m.g))
	ok("while the book of the night is read, window closed", d1.is_empty(), "; ".join(d1))
	ok("then her three cards come", await take_card() != "" and m.g.night == 3)

	# a deal with Vince
	g = await fresh(2, 0.0)
	g.cash = g.debt - 1.0
	g.spins = 0
	g.trinkets = ["trap"]
	m.pay()
	await asked("PAY")
	await answer("ASK FOR A DEAL")
	await asked("VINCE")
	await answer("DEAL")
	await until(func():
		if m.hud.speech.visible and m.hud.waiting: m.hud.click(); m.hud.click()
		return m.g.reading and not m.busy, 40.0)
	a = state(g)
	ok("the deal is made", g.night == 3 and g.deals == 1 and g.cash == 0.0 and g.debt == roundf(g.debt_for(3) * 1.25), [g.night, g.deals, g.cash, g.debt])
	await close()
	await press_continue()
	var d2 := diff(a, state(m.g))
	ok("after a deal, window closed", d2.is_empty(), "; ".join(d2))
	ok("no second deal after Continue", not m.g.can_beg())

	# a debt with the lender, a bet with the Gambler, a box
	for who in ["p_lady", "p_party", "p_fisher"]:
		g = await fresh(3, 2000.0)
		g.new_offer()
		m.save_run()
		m.people.talk(who)
		await until(func(): return m.hud.speech.visible, 5.0)
		await key(KEY_2)
		await until(func(): return not m.busy, 10.0)
		a = state(g)
		var job: String = m.people.JOBS[who]
		ok("the %s did his job" % job, g.met == [job] and g.cash != 2000.0, [g.met, g.cash])
		if who == "p_lady": await menu()
		else: await close()
		await same("after the %s" % job, a)
		var before: float = m.g.cash
		m.people.talk(who)
		await w(0.5)
		ok("the %s has nothing more tonight" % job, not m.hud.speech.visible and m.g.cash == before)

	# Vince's bet
	for rich in [true, false]:
		g = await fresh(2, 0.0)
		g.cash = g.debt + 40.0
		m.pay()
		await asked("PAY")
		await answer("PAY $")
		await w(0.5)
		await asked("PAY")
		await answer("VINCE'S BET")
		await asked("VINCE")
		await answer("BET")
		await until(func(): return not m.busy, 10.0)
		a = state(g)
		ok("Vince's bet is on", g.pledge == maxf(g.opened.owed * 3.0, ceilf(40.0 * 1.5)), g.pledge)
		await close()
		await same("with Vince's bet, window closed", a)
		g = m.g
		g.cash = g.pledge if rich else 100.0
		m.pay()
		await asked("PAY")
		ok("no second bet with him", not options().any(func(x): return "BET" in x), options())
		await answer("GO HOME")
		await until(func():
			if m.hud.speech.visible and m.hud.waiting: m.hud.click(); m.hud.click()
			return m.picking, 30.0)
		var tip: float = roundf(g.spins * maxf(2.0 * 2.1, 0.03 * g.debt_for(2)))
		ok("Vince's bet %s" % ("won: nothing is taken" if rich else "lost: half is gone"), absf(g.cash - ((g.opened.owed * 3.0 + tip) if rich else 50.0 + tip)) <= 1.0 and g.pledge_won == rich, [g.cash, tip, g.pledge_won])
		a = state(g)
		await close()
		await press_continue()
		await until(func(): return m.picking, 15.0)
		var dd := diff(a, state(m.g))
		ok("Vince's bet, closed at the free item", dd.is_empty(), "; ".join(dd))
		m.picked.emit("")
		await until(func(): return m.g.reading and not m.busy, 40.0)
		ok("the next night has %d spins" % (12 if rich else 9), m.g.spins == (12 if rich else 9) and not m.g.pledge_won, m.g.spins)

	g = await fresh(2, 100.0)
	g.bottles = [[2, 0], [0, 0]]
	m.refresh()
	m.take_bottle()
	await frame(2)
	a = state(g)
	ok("a bottle is in your hand", m.carry != null)
	await menu()
	await same("a bottle in your hand, main menu", a)

## Pays and goes home, up to the free item.
func go_home() -> void:
	m.pay()
	await asked("PAY")
	await answer("PAY $")
	for i in 400:
		if m.picking or m.g.gift: break
		if m.hud.speech.visible and not m.hud.waiting: await answer("GO HOME" if m.g.night < 5 else "STAY") or await answer("GO HOME")
		elif m.hud.speech.visible: m.hud.click()
		await w(0.1)
	await until(func(): return m.picking, 20.0)
	await w(0.3)

func asleep() -> void:
	for how in ["window closed", "main menu"]:
		var g := await fresh(2, 500.0)
		g.drunk = 13
		m.buy("beer")
		await until(func(): return g.passed and m.hud.speech.visible and m.hud.speech_n.text == "...", 20.0)
		var a := state(g)
		if how == "window closed":
			await close()
			await press_continue()
			await asked("PAY")
			var d0 := diff(a, state(m.g))
			ok("closed while you lie on the floor", d0.is_empty(), "; ".join(d0))
			await answer("NOT NOW")
			await until(func(): return not m.busy, 10.0)
			g = m.g
			if not g.passed: # it was forgotten: fall again for the next check
				g.add_drunk(20)
				await asked("PAY", 60.0)
				await answer("NOT NOW")
				await until(func(): return not m.busy, 10.0)
		else:
			await asked("PAY")
			await answer("NOT NOW")
			await until(func(): return not m.busy, 10.0)
		a = state(g)
		if how == "window closed": await close()
		else: await menu()
		await press_continue()
		await asked("PAY")
		var d := diff(a, state(m.g))
		ok("after passing out, " + how, d.is_empty() and m.g.passed and m.g.spins == 0, "; ".join(d))
		errors("after passing out, " + how)

func late_nights() -> void:
	# the question after night 5
	var g := await fresh(5, 1e7)
	var keys := int(m.save.asc)
	m.pay()
	await asked("PAY")
	await answer("PAY $")
	await w(0.3)
	await asked("PAY")
	await answer("GO HOME")
	ok("night 5: the key", await asked("YOU WON A KEY", 60.0))
	var a := state(g)
	var cheese := int(m.save.cheese)
	await close()
	ok("the key is on the wall after a restart", int(m.save.asc) == keys + 1, [keys, m.save.asc])
	await same("night 5, the question about the key, window closed", a)
	await sit("machine")
	var u: int = m.g.used
	await key(KEY_SPACE)
	await w(0.5)
	ok("the spins that Vince paid for are gone after Continue", m.g.used == u, "%d spins are paid and can still be played" % (m.g.spins + 1))
	await until(func(): return not m.busy, 20.0)
	m.stand_up()
	await w(0.8)
	m.pay()
	for i in 200:
		if m.picking: break
		if m.hud.speech.visible and not m.hud.waiting: await answer("STAY") or await answer("GO HOME")
		elif m.hud.speech.visible: m.hud.click()
		await w(0.1)
	ok("the way goes on to the free item, no second key and no second cheese", m.picking and int(m.save.asc) == keys + 1 and int(m.save.cheese) == cheese, [m.picking, m.save.asc, int(m.save.cheese) - cheese])
	if m.picking:
		a = state(m.g)
		await menu()
		await press_continue()
		await until(func(): return m.picking, 10.0)
		var d := diff(a, state(m.g))
		ok("night 5, the free item, main menu", d.is_empty(), "; ".join(d))
		m.picked.emit("")
		await until(func(): return not m.busy and not m.picking, 30.0)
	# the tip is paid for the spins you did not use: you can not use them now
	for n in [6, 7, 9]:
		g = await fresh(n, 1e12)
		g.fed = 9
		g.trinkets = ["trap", "cheese", "boombox", "tape", "watch"]
		m.refresh()
		await sit("machine")
		await key(KEY_SPACE)
		await until(func(): return not m.busy)
		a = state(g)
		m.stand_up()
		await w(0.8)
		if n == 7: await menu()
		else: await close()
		await same("night %d, after a spin" % n, a)

## Small prizes of a night must not come back with Continue.
func small_prizes() -> void:
	await fresh(2, 100.0)
	m.nephew_hot.act.call()
	for i in 7: m.knock()
	await w(0.3)
	var had := [m.g.cash, m.g.cigs]
	ok("the small rat paid, the door gave a smoke", m.nephew_caught and m.g.cash > 100.0 and m.g.cigs == 3, had)
	await menu()
	await press_continue()
	m.nephew_hot.act.call()
	for i in 7: m.knock()
	await w(0.3)
	ok("both give nothing more after Continue", [m.g.cash, m.g.cigs] == had, [had, m.g.cash, m.g.cigs])

## "New game" while another game waits in the menu.
func new_over_old() -> void:
	var g := await fresh(4, 5000.0)
	await menu()
	ok("Continue is there", m.cont_btn.visible)
	await press("New game")
	await w(0.3)
	await press("PLAY")
	await w(0.5)
	var asked_first: bool = m.hud.speech.visible and not m.hud.waiting
	var d = read_run()
	ok("New game asks before it throws a saved game away", asked_first or d is Dictionary and d.g.night == g.night, "night %d is gone without a question" % g.night)

# ---------------------------------------------------------------- old and damaged files

func write_run(v: Variant) -> void:
	var f := FileAccess.open(RUN, FileAccess.WRITE)
	f.store_var(v)
	f.close()

func write_bytes(at: String, b: PackedByteArray) -> void:
	var f := FileAccess.open(at, FileAccess.WRITE)
	f.store_buffer(b)
	f.close()

## From here to the next night: whatever waits (talk, a free item, her cards) is done, a spin, a drink, the debt is paid.
func playable(what: String) -> void:
	var n: int = m.g.night
	var g: Rules = m.g
	var fell: bool = g.passed
	if g.gift: n -= 1
	else:
		await calm(0)
		if not fell:
			g.spins = maxi(g.spins, 3)
			await sit("machine")
			await key(KEY_SPACE)
			await until(func(): return not m.busy, 30.0)
			ok(what + ": the machine turns", g.stats.get("spins", 0) > 0 and not m.busy)
			m.stand_up()
			await w(0.8)
		g.cash = 1e9
		if not fell:
			m.buy("beer")
			await until(func(): return not m.busy, 10.0)
		m.pay()
	for i in 600:
		if m.g.night > n and not m.busy and not m.picking and not m.g.reading: break
		if m.picking: m.picked.emit("")
		elif m.g.reading and not m.busy: await take_card()
		elif m.hud.speech.visible and not m.hud.waiting: await answer("PAY $") or await answer("STAY") or await answer("GO HOME")
		elif m.hud.speech.visible: m.hud.click()
		await w(0.1)
	ok(what + ": it can be played to the next night", m.g.night == n + 1 and not m.busy and Rules.FATES.has(m.g.event), "night %d, busy %s, picking %s, card %s" % [m.g.night, m.busy, m.picking, m.g.event])
	errors(what)

func old_files() -> void:
	var g := await fresh(3, 500.0)
	g.trinkets = ["trap", "wedge"]
	g.bottles = [[1, 0]]
	g.drunk = 4
	var full := g.dump().duplicate(true)
	# one by one: every field can be the one that an older version did not have
	errors("a game on night 3")
	var broke := []
	for k in Rules.SAVE:
		var d := full.duplicate(true)
		d.erase(k)
		var r := Rules.new()
		r.restore(d)
		r.night = maxi(1, r.night)
		r.spins = 5
		r.spin()
		r.settle()
		r.end_night()
		r.start_night()
		var e: Array = ears.take().filter(func(x): return "SCRIPT" in x and "rules.gd" in x)
		if e.size() > 0: broke.append("%s (%s)" % [k, e[0]])
	ok("a save without any one of the %d fields" % Rules.SAVE.size(), broke.is_empty(), str(broke))
	# real files of 2.2: [money after Continue, what they hold]
	for f in { "guest_ducks": 500.0, "bones_bet": 500.0, "open_reading": 1000.0, "cigar_used": 4923.0, "gift_waits": 4762.0, "passed_out": 500.0 }:
		var money: float = { "guest_ducks": 500.0, "bones_bet": 500.0, "open_reading": 1000.0, "cigar_used": 4923.0, "gift_waits": 4762.0, "passed_out": 500.0 }[f]
		var name_: String = "2.2 save " + f
		wipe()
		write_bytes(RUN, FileAccess.get_file_as_bytes(HERE + f + ".dat"))
		write_bytes(SAVE, FileAccess.get_file_as_bytes(HERE + "save22.json"))
		var old: Dictionary = read_run().g
		await boot()
		ok(name_ + ": keys, cheese, best night, upgrades", int(m.save.asc) == 2 and int(m.save.cheese) == 33 and int(m.save.best) == 6 and int(m.save.perks.slots) == 1 and m.save.keep == "tape" and not m.save.goals.has("dart"), [m.save.asc, m.save.cheese, m.save.goals])
		if not await press_continue():
			ok(name_ + ": Continue", false, "the button is not there")
			continue
		g = m.g
		ok(name_ + ": night, debt, money", g.night == old.night and is_equal_approx(g.debt, old.debt) and is_equal_approx(g.cash, money), "night %d, debt %s, cash %s, should be %s" % [g.night, g.debt, g.cash, money])
		var d := []
		for k in ["trinkets", "bottles", "drunk", "spins", "cigs", "fed", "balls", "hands", "passed", "gift", "gifts", "uncovered"]:
			if str(g.get(k)) != str(old[k]): d.append("%s: %s -> %s" % [k, old[k], g.get(k)])
		ok(name_ + ": items, bottles, glass, spins stay", d.is_empty(), "; ".join(d))
		ok(name_ + ": the old event is gone, the people have work", g.event == "" and g.wager.is_empty() and g.met.is_empty() and Rules.BETS.has(g.offer) and not g.reading, [g.event, g.offer])
		if f == "passed_out": ok(name_ + ": Vince asks", await asked("PAY", 40.0) and g.passed)
		elif f == "gift_waits":
			ok(name_ + ": the free items wait", await until(func(): return m.picking and not m.busy, 10.0) and m.offer_hots.size() == 3)
		await playable(name_)
	var bare := full.duplicate(true)
	bare.stats.erase("dares") # the next version may add a number here
	bare.stats.erase("stolen")
	wipe()
	write_run({ "v": 23, "g": bare, "cheese": 3 })
	await boot()
	await press_continue()
	await playable("a run that lacks one number in stats")

func damaged() -> void:
	allow = ["JSON", "Parse", "ERR_", "Condition", "get_var", "decode", "Error when", "Failed", "EOF", "err ", "Not enough", "Invalid"]
	await fresh(3, 500.0)
	m.g.cash = 777.0
	await close()
	var raw := FileAccess.get_file_as_bytes(RUN)
	var g: Dictionary = read_run().g
	var cases := {
		"empty": PackedByteArray(), "one byte": raw.slice(0, 1), "half of the file": raw.slice(0, raw.size() / 2), "last 100 bytes missing": raw.slice(0, raw.size() - 100),
		"text instead": "hello, this is not a save".to_utf8_buffer(),
	}
	var r := RandomNumberGenerator.new()
	r.seed = 5
	for i in 6:
		var b := raw.duplicate()
		for k in [1, 1, 3, 10, 40, 200][i]:
			b[r.randi() % b.size()] = r.randi() % 256
		cases["%d bytes changed" % [1, 1, 3, 10, 40, 200][i]] = b
	for c in cases:
		wipe()
		write_bytes(RUN, cases[c])
		await boot()
		await menu_works("run.dat, no copy: " + c)
	for c in ["empty", "half of the file", "text instead"]:
		wipe()
		write_bytes(RUN, cases[c])
		write_bytes(RUN + ".old", raw)
		await boot()
		ok("run.dat: %s, the copy helps" % c, await press_continue() and m.g.night == 3 and m.g.cash == 777.0, m.g.cash)
	wipe()
	write_bytes(RUN + ".new", raw.slice(0, 50)) # the power went out while it was written
	write_bytes(RUN + ".old", raw)
	await boot()
	ok("the power went out between two files: Continue is there", await press_continue() and m.g.cash == 777.0)
	for c in { "no rules in it": { "cheese": 1 }, "no cheese in it": { "g": g }, "rules are a text": { "g": "x", "cheese": 1 }, "money is a text": { "g": mix(g, { "cash": "many" }), "cheese": 1 }, "an item that is gone": { "g": mix(g, { "trinkets": ["trap", "candle"] }), "cheese": 1 }, "a card, a bet, a box that are gone": { "g": mix(g, { "reading": true, "fates": ["sun"], "offer": "x", "wager": { "id": "x", "n": 5.0 }, "box": "x", "met": ["x"] }), "cheese": 1 }, "an event that is gone": { "g": mix(g, { "event": "old" }), "cheese": 1 } }:
		var v: Dictionary = { "no rules in it": { "cheese": 1 }, "no cheese in it": { "g": g }, "rules are a text": { "g": "x", "cheese": 1 }, "money is a text": { "g": mix(g, { "cash": "many" }), "cheese": 1 }, "an item that is gone": { "g": mix(g, { "trinkets": ["trap", "candle"] }), "cheese": 1 }, "a card, a bet, a box that are gone": { "g": mix(g, { "reading": true, "fates": ["sun"], "offer": "x", "wager": { "id": "x", "n": 5.0 }, "box": "x", "met": ["x"] }), "cheese": 1 }, "an event that is gone": { "g": mix(g, { "event": "old" }), "cheese": 1 } }[c]
		wipe()
		write_run(v)
		await boot()
		await menu_works("run.dat: " + c)
	# the file with your keys, cheese and upgrades
	wipe()
	await boot()
	m.save.asc = 3; m.save.cheese = 40; m.save.best = 7; m.save.goals = ["win"]; m.save.kit = "smoker"
	m.store_save()
	var js := FileAccess.get_file_as_string(SAVE)
	await boot()
	ok("save.json: keys, cheese and best night come back", int(m.save.asc) == 3 and int(m.save.cheese) == 40 and int(m.save.best) == 7)
	for c in { "empty": "", "half of the file": js.left(js.length() / 2), "a list": "[]", "nothing in it": "{}" }:
		write_bytes(SAVE, { "empty": "", "half of the file": js.left(js.length() / 2), "a list": "[]", "nothing in it": "{}" }[c].to_utf8_buffer())
		for x in EXTRA:
			if FileAccess.file_exists(SAVE + x): DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE + x))
		if FileAccess.file_exists(RUN): DirAccess.remove_absolute(ProjectSettings.globalize_path(RUN))
		await boot()
		await menu_works("save.json, no copy: " + c)
	wipe()
	write_bytes(SAVE, js.left(js.length() / 2).to_utf8_buffer())
	write_bytes(SAVE + ".old", js.to_utf8_buffer())
	await boot()
	ok("save.json damaged: 3 keys and 40 cheese are saved from a second copy", int(m.save.asc) == 3 and int(m.save.cheese) == 40, "keys %s, cheese %s: everything is gone, there is no second copy" % [m.save.asc, m.save.cheese])
	for c in { "goals": null, "cfg": null, "perks": null, "kit": "wolf", "keep": "candle", "seen": null, "best": null, "kits": null, "asc": "x" }:
		var d: Dictionary = JSON.parse_string(js)
		d[c] = { "goals": null, "cfg": null, "perks": null, "kit": "wolf", "keep": "candle", "seen": null, "best": null, "kits": null, "asc": "x" }[c]
		write_bytes(SAVE, JSON.stringify(d).to_utf8_buffer())
		if FileAccess.file_exists(RUN): DirAccess.remove_absolute(ProjectSettings.globalize_path(RUN))
		await boot()
		await menu_works("save.json: %s = %s" % [c, d[c]])
	allow = []

func mix(a: Dictionary, b: Dictionary) -> Dictionary:
	var d := a.duplicate(true)
	d.merge(b, true)
	return d

## The menu is there; Continue (if it is offered) goes on or goes away; a new game can be played.
func menu_works(what: String) -> void:
	if m == null or not m.title_ui.visible:
		ok(what + ": the menu", false, "no menu")
		errors(what)
		return
	var why := ""
	if m.cont_btn.visible:
		await click_at(m.cont_btn)
		await w(3.0)
		if m.g.reading: await take_card()
		if not (m.in_run and not m.busy) and not (m.title_ui.visible and not m.cont_btn.visible) and not m.hud.speech.visible and not m.picking:
			why = "Continue leads nowhere (in_run %s, busy %s, menu %s)" % [m.in_run, m.busy, m.title_ui.visible]
		else:
			m.refresh()
			for h in m.hots: # every sign in the bar can be read
				h.title.call(); h.desc.call()
			await frame(5)
	if why == "" and m.title_ui.visible:
		m.start_run()
		await w(2.0)
		await calm(0, 20.0)
		if not m.in_run or m.busy:
			why = "a new game does not start (in_run %s, busy %s)" % [m.in_run, m.busy]
	var e: Array = ears.take().filter(func(x): return "SCRIPT" in x)
	if e.size() > 0:
		why += (", " if why != "" else "") + e[0]
	ok(what + ": the game can be played", why == "", why)

func _ready() -> void:
	Engine.max_physics_steps_per_frame = 60
	if part("machine"): await machine()
	if part("tables"): await tables()
	if part("fates"): await fates()
	if part("paying"): await paying()
	if part("asleep"): await asleep()
	if part("late"): await late_nights()
	if part("prizes"): await small_prizes()
	if part("new"): await new_over_old()
	if part("old"): await old_files()
	if part("damaged"): await damaged()
	wipe()
	done()
