extends "res://tools/tests/qa_base.gd"
## play: fps=30 lim=1500
## Every way a night and a game can end: losing on each night, the key and going home, staying up to night 9, the fifth key,
## the deal with Vince, a full glass with and without the money. Answers are clicked with the mouse.
## play.sh <project> ending     Only a part of it: QA_ONLY=lose,win play.sh ...

var only := OS.get_environment("QA_ONLY")

func part(n: String) -> bool:
	return only == "" or n in only.split(",")

func fresh(night := 1, keys := 0, best := 0) -> Rules:
	wipe()
	await boot()
	m.save.asc = keys
	m.save.best = best
	m.save.perks = {}
	await new_game()
	return await to_night(night)

func to_night(night: int) -> Rules:
	var g: Rules = m.g
	if night > 1:
		m.busy = true
		g.night = night
		g.uncovered = ["still", "table", "cards"]
		m.next_night()
		await take_card()
		g.spins = 9
	g.event = ""
	g.trinkets = []
	g.stats.best = 1234.0
	g.debt = g.debt_for(night)
	m.refresh()
	return g

## The last page of a game. Gives back all words on it, or "" when it never came.
func last_page() -> String:
	if not await until(func():
		if m.hud.speech.visible and m.hud.waiting: m.hud.click(); m.hud.click()
		return buttons().any(func(b): return b.text == "Play again"), 30.0):
		return ""
	await w(0.5)
	for c in m.hud.root.get_children():
		if c.visible and c.get_children().any(func(b): return b is Button and b.text == "Play again"):
			return " | ".join(c.get_children().filter(func(l): return l is Label and l.text != "").map(func(l): return l.text))
	return ""

func lose() -> void:
	for n in range(1, 9):
		var items: Array = [[], ["trap"], ["trap", "lion", "tape"], ["trap", "lion", "tape", "watch", "can"]][n % 4]
		var g := await fresh(n)
		g.cash = 3.0
		g.spins = 0
		g.trinkets = items.duplicate()
		m.refresh()
		await key(KEY_Q)
		var q := await asked("PAY")
		var o := options()
		ok("night %d, no money: you can give up" % n, q and o.any(func(x): return "GIVE UP" in x), o)
		await answer("GIVE UP")
		var kept := ""
		if items.size() > 0:
			ok("night %d: keep one item" % n, await asked("KEEP ONE") and options().size() == mini(3, items.size()), options())
			await w(0.5)
			if n % 2 == 0: # the picture is a button too
				var cards := buttons().filter(func(b): return b.text == "" and b.size.y > 100.0)
				ok("night %d: a card for each of them" % n, cards.size() == mini(3, items.size()), cards.size())
				await click_at(cards[-1])
			else:
				await key(KEY_1 + mini(3, items.size()) - 1)
			kept = items[-1]
		var page := await last_page()
		ok("night %d: the last page" % n, "YOU COULD NOT PAY" in page and "Night %d." % n in page, page)
		ok("night %d: the game cannot be continued" % n, not FileAccess.file_exists(RUN) and m.run_over and not m.in_run)
		ok("night %d: best night is %d" % [n, n - 1], int(m.save.best) == n - 1, m.save.best)
		ok("night %d: the item is kept" % n, m.save.keep == kept, m.save.keep)
		if n % 3 == 0:
			m.notification(NOTIFICATION_WM_CLOSE_REQUEST)
			ok("night %d: closing the last page brings nothing back" % n, not FileAccess.file_exists(RUN))
		if n % 2 == 0:
			await press("Menu")
			await w(1.0)
			ok("night %d: back in the menu, no Continue" % n, m.title_ui.visible and not m.cont_btn.visible and m.view == "title", [m.title_ui.visible, m.cont_btn.visible, m.view])
			await press("New game")
			await w(0.3)
			await press("PLAY")
		else:
			await press("Play again")
		await w(1.6)
		await calm()
		ok("night %d: the next game starts clean" % n, m.in_run and not m.busy and m.g.night == 1 and m.g.spins == Rules.BASE_SPINS + 4 * int(kept == "watch") and not m.g.passed and m.gloom < 0.5, [m.in_run, m.busy, m.g.night, m.g.spins, m.g.event, m.gloom])
		ok("night %d: with the kept item and only once" % n, m.g.trinkets == ([] if kept == "" else [kept]) and m.save.keep == "", [m.g.trinkets, m.save.keep])
		errors("losing on night %d" % n)

## Pays and goes on to the question at the end of the night.
func pay_up(stay_words := "") -> void:
	await key(KEY_Q)
	await asked("PAY")
	await answer("PAY $")
	await w(0.3)
	if m.g.spins > 0:
		await asked("PAY")
		await answer("GO HOME")
	if stay_words != "":
		await until(func():
			if m.hud.speech.visible and m.hud.waiting: m.hud.click(); m.hud.click()
			return m.hud.speech.visible and not m.hud.waiting and m.hud.speech_n.text == stay_words, 60.0)

func gift(take := true) -> void:
	await until(func(): return m.picking and not m.busy, 30.0)
	await w(0.5)
	if take and m.offer_hots.size() > 0 and m.g.trinkets.size() < m.g.slots(): await aim(m.offer_hots[0])
	else: await aim(m.vince_hot)
	await use()
	await until(func(): return not m.picking and not m.busy and m.g.reading, 40.0)

func win() -> void:
	# five nights from the start, the way a player goes
	var g := await fresh(1)
	for n in range(1, 6):
		ok("night %d begins" % n, g.night == n and g.debt > 0.0 and g.spins >= 6 and not m.busy, [g.night, g.debt, g.spins])
		g.cash = maxf(g.cash, g.debt * 2.0 + 50.0)
		await pay_up("YOU WON A KEY" if n == 5 else "")
		if n < 5:
			await gift()
			ok("night %d: three cards for the next one" % n, g.fates.size() == 3 and m.view == "seer", [g.fates, m.view])
			await take_card(n % 3)
	ok("night 5 is paid: YOU WON A KEY", m.hud.speech.visible and m.hud.speech_n.text == "YOU WON A KEY" and int(m.save.asc) == 1, [m.hud.speech_n.text, m.save.asc])
	ok("Esc does not answer it", await esc_keeps("YOU WON A KEY"))
	var cash := g.cash
	await answer("LEAVE FOR GOOD")
	var page := await last_page()
	ok("you walk out: the last page", "YOU WON" in page and "Night 5." in page and "1 / 5 keys" in page and Hud.money(cash) in page, page)
	ok("the game is over and saved", not FileAccess.file_exists(RUN) and int(m.save.best) == 5 and int(m.save.asc) == 1 and int(m.save.wins) == 1, [m.save.best, m.save.asc, m.save.wins])
	await press("Menu")
	await w(1.0)
	ok("one key hangs in the menu", m.title_keys[0].modulate == Color.WHITE and m.title_keys[1].modulate != Color.WHITE and m.best_l.text == "Best: night 5", m.best_l.text)
	await new_game()
	ok("the next game is harder", m.g.asc == 1 and m.g.debt >= 19.0, [m.g.asc, m.g.debt])
	errors("winning")

	# the fifth key
	g = await fresh(5, 4, 5)
	g.cash = 1e7
	await pay_up("YOU WON A KEY")
	ok("the fifth key: the bar is yours", m.save.owner and int(m.save.asc) == 5, [m.save.owner, m.save.asc])
	await answer("LEAVE FOR GOOD")
	page = await last_page()
	ok("the last page says so", "THE BAR IS YOURS" in page and "5 / 5 keys" in page, page)
	await press("Play again")
	await w(1.6)
	await calm()
	ok("the owner can play again", m.in_run and not m.busy and m.g.night == 1)
	g = await to_night(5)
	g.cash = 1e9
	await pay_up("YOU WON A KEY")
	ok("no sixth key", int(m.save.asc) == 5, m.save.asc)
	print("     what an owner reads: ", m.hud.full)
	errors("the fifth key")

func esc_keeps(who: String) -> bool:
	await key(KEY_ESCAPE)
	await w(0.3)
	if m.pause_ui.visible: await key(KEY_ESCAPE)
	await w(0.3)
	return m.hud.speech.visible and m.hud.speech_n.text == who

func stay() -> void:
	var g := await fresh(5)
	g.cash = 1e7
	await pay_up("YOU WON A KEY")
	await answer("STAY")
	await gift()
	await take_card()
	for n in range(6, 10):
		ok("night %d after staying" % n, g.night == n and not m.busy and g.debt >= g.debt_for(n) * 0.79 and is_finite(g.debt), [g.night, g.debt, g.debt_for(n)])
		ok("night %d: the counter has no \"/ 5\"" % n, m.hud.night_l.text == "night %d" % n, m.hud.night_l.text)
		# one real spin and one of each table
		g.cash = g.debt * 3.0
		await aim(m.sit)
		await use()
		await w(0.8)
		var s: int = g.spins
		await key(KEY_SPACE)
		await until(func(): return not m.busy and not m.hud.speech.visible or m.hud.speech.visible and not m.hud.waiting, 40.0)
		if m.hud.speech.visible: await key(KEY_1)
		await until(func(): return not m.busy, 20.0)
		ok("night %d: the machine works" % n, g.used == 1 and is_finite(g.cash), [s, g.spins, g.cash])
		await key(KEY_ESCAPE)
		await w(0.8)
		g.cash = maxf(g.cash, g.debt * 3.0)
		await pay_up("NIGHT %d DONE" % n)
		ok("night %d is done: go home or stay" % n, m.hud.speech.visible and m.hud.speech_n.text == "NIGHT %d DONE" % n and options().size() == 2, [m.hud.speech_n.text, options()])
		if n < 9:
			await answer("STAY")
			await gift()
			await take_card()
	ok("night 8 gives its achievement", m.save.goals.has("night8"))
	await answer("LEAVE FOR GOOD")
	var page := await last_page()
	ok("going home after night 9", "YOU WON" in page and "Night 9." in page and int(m.save.best) == 9, page)
	errors("nights 6 to 9")
	# how far the numbers go
	var r := Rules.new()
	var n := 5
	while n < 80 and is_finite(r.debt_for(n)): n += 1
	ok("the debt is a number up to night 30", n > 30, "infinite from night %d" % n)
	print("     debt: night 10 %s, night 15 %s, night 20 %s, night 30 %s, infinite from night %d" % [Hud.money(r.debt_for(10)), Hud.money(r.debt_for(15)), Hud.money(r.debt_for(20)), Hud.money(r.debt_for(30)), n])

func deal() -> void:
	for n in [1, 4, 5, 6]:
		var g := await fresh(n)
		g.cash = floorf(g.debt * 0.5)
		g.spins = 0
		g.trinkets = ["trap", "watch"]
		m.refresh()
		await key(KEY_Q)
		await asked("PAY")
		var has := options().any(func(x): return "DEAL" in x)
		ok("night %d with half of the money: deal %s" % [n, "offered" if n < 5 else "not offered"], has == (n < 5), options())
		if not has: continue
		await answer("ASK FOR A DEAL")
		ok("night %d: Vince says what he wants" % n, await asked("VINCE") and "stopped watch" in m.hud.full, m.hud.full)
		if n == 1:
			await answer("NO")
			await w(0.5)
			ok("you say NO: nothing is lost", not m.busy and g.deals == 0 and g.trinkets.size() == 2 and g.cash > 0.0, [m.busy, g.deals])
			await key(KEY_Q)
			await asked("PAY")
			await answer("ASK FOR A DEAL")
			await asked("VINCE")
		await answer("DEAL")
		await until(func():
			if m.hud.speech.visible and m.hud.waiting: m.hud.click(); m.hud.click()
			return g.night == n + 1 and not m.busy, 40.0)
		ok("night %d: the deal" % n, g.reading and g.night == n + 1 and g.cash == 0.0 and g.trinkets == ["trap"] and g.deals == 1 and not m.picking, [g.night, g.cash, g.trinkets, m.picking])
		ok("night %d: +25%% the next night" % n, absf(g.debt - g.debt_for(n + 1) * 1.25) <= 1.0, [g.debt, g.debt_for(n + 1)])
		await take_card(0, "strength")
		ok("night %d: with no money left the next night can still be played" % n, g.spins > 0, g.spins)
		g.cash = g.debt * 0.6
		g.spins = 0
		await key(KEY_Q)
		await asked("PAY")
		ok("night %d: no second deal" % n, not options().any(func(x): return "DEAL" in x), options())
		errors("the deal on night %d" % n)
	var g := await fresh(2)
	g.cash = g.debt * 0.7
	g.spins = 0
	await key(KEY_Q)
	await asked("PAY")
	await answer("ASK FOR A DEAL")
	await asked("VINCE")
	ok("a deal with no item to take", not "your " in m.hud.full.replace("your money", ""), m.hud.full)
	ok("the words are the words of version 2.2 (one glass, no Health)", not "Health" in m.hud.full, m.hud.full)
	await answer("DEAL")
	await until(func():
		if m.hud.speech.visible and m.hud.waiting: m.hud.click(); m.hud.click()
		return g.night == 3 and not m.busy, 40.0)
	ok("and the night goes on", g.night == 3 and g.trinkets.is_empty(), [g.night, g.trinkets])

func glass() -> void:
	for n in [1, 5]:
		for rich in [true, false]:
			var name_ := "passing out on night %d %s the money" % [n, "with" if rich else "without"]
			var g := await fresh(n)
			g.cash = g.debt * 4.0 + 100.0 if rich else g.price("beer") + 10.0
			g.debt = g.debt if rich else maxf(g.debt, 500.0)
			g.drunk = 13
			await aim(m.goods_hots.beer)
			await use()
			await until(func(): return g.passed, 10.0)
			ok(name_ + ": you fall and Vince asks", g.passed and g.spins == 0 and await asked("PAY", 60.0), [g.passed, g.spins])
			var o := options()
			ok(name_ + ": the right answers", o.any(func(x): return ("PAY $" if rich else "GIVE UP") in x), o)
			if rich:
				await answer("PAY $")
				if n == 5:
					ok(name_ + ": the key", await asked("YOU WON A KEY", 60.0) and int(m.save.asc) == 1)
					await answer("STAY")
				await gift()
				ok(name_ + ": the next night, half sober", g.night == n + 1 and not g.passed and g.drunk == 6 and g.spins > 0, [g.night, g.passed, g.drunk, g.spins])
				ok(name_ + ": and her cards", await take_card() != "")
			else:
				await answer("NOT NOW")
				await until(func(): return not m.busy, 10.0)
				ok(name_ + ": you can still walk to sell something", not m.busy and m.view == "walk" and g.passed)
				await answer("GIVE UP") if m.hud.speech.visible else await key(KEY_Q)
				await asked("PAY")
				await answer("GIVE UP")
				var page := await last_page()
				ok(name_ + ": lost, and the tip is about the glass", "YOU COULD NOT PAY" in page and "full glass" in page, page)
			errors(name_)
	# sleeping, short of money, but an item saves you
	var g := await fresh(2)
	g.trinkets = ["watch"]
	g.cash = g.debt - 10.0
	m.refresh()
	g.add_drunk(20)
	await asked("PAY", 60.0)
	await answer("NOT NOW")
	await until(func(): return not m.busy, 10.0)
	m.player.place(Vector3(0, 0.02, -4.4), 0.0)
	await w(0.3)
	var can := await aim(m.own_hots[0]) if m.own_hots.size() > 0 else false
	await use()
	await asked("STOPPED WATCH", 10.0)
	await answer("SELL")
	await until(func(): return not m.busy, 10.0)
	ok("asleep and short of money: sell an item", can and g.trinkets.is_empty() and g.cash > g.debt, [can, g.trinkets, g.cash, g.debt])
	await key(KEY_Q)
	await asked("PAY")
	await answer("PAY $")
	await gift(false)
	ok("and the night is paid", g.night == 3 and g.ledger[-1].paid, g.night)
	# the debt is paid, then you drink too much
	g = await fresh(2)
	g.cash = g.debt + 300.0
	await key(KEY_Q)
	await asked("PAY")
	await answer("PAY $")
	await asked("PAY")
	await answer("PLAY")
	await until(func(): return not m.busy, 10.0)
	g.drunk = 13
	await aim(m.goods_hots.beer)
	await use()
	await gift(false)
	ok("paid, then passed out: the night ends well", g.night == 3 and not g.passed and g.ledger[-1].paid, [g.night, g.passed])
	# at the machine
	g = await fresh(2)
	m.set_view("machine", 0.0)
	await w(0.3)
	g.add_drunk(20)
	ok("passing out at the machine: you wake at the bar", await asked("PAY", 60.0) and m.view == "walk", m.view)
	errors("a full glass")

## Short of money, the machine is empty: the last chance is a table.
func table() -> void:
	var g := await fresh(3)
	g.cash = 1050.0
	g.spins = 0
	await key(KEY_Q)
	await asked("PAY")
	ok("no spins, but the tables are open: TO THE TABLE", options().any(func(x): return "TO THE TABLE" in x), options())
	await answer("TO THE TABLE")
	await until(func(): return m.view == "roulette" and not m.busy, 20.0)
	ok("you sit at the roulette", m.view == "roulette" and m.rou.ui.visible, m.view)
	for i in 200: # a red number
		var r := RandomNumberGenerator.new()
		r.seed = i
		if Rules.RED.has(r.randi_range(0, 36)):
			g.rng.seed = i
			break
	m.rou.add("red", 1000.0)
	ok("the bet is on the table", g.cash == 50.0 and g.staked == 1000.0, [g.cash, g.staked])
	await key(KEY_SPACE)
	await w(0.3)
	await until(func(): return not m.busy, 40.0)
	ok("one red pays the night and brings 2 spins", g.cash == 2050.0 and g.spins == 2 and g.first_win.has("roulette"), [g.cash, g.spins])
	await pay_up()
	await gift(false)
	ok("and the night is paid", g.night == 4 and g.ledger[-1].paid, g.night)
	# on the night of JUSTICE there is no table
	g = await fresh(3)
	g.event = "justice"
	g.cash = 900.0
	g.spins = 0
	m.refresh()
	await key(KEY_Q)
	await asked("PAY")
	ok("JUSTICE: no table is offered", not options().any(func(x): return "TABLE" in x), options())
	await answer("NOT NOW")
	await until(func(): return not m.busy, 5.0)
	m.set_view("walk", 0.0)
	await aim(hot("ROULETTE"))
	await use()
	await w(1.2)
	ok("JUSTICE: you can not sit down at the roulette", m.view == "walk", m.view)

func mercy() -> void:
	wipe()
	await boot()
	m.save.perks = { "mercy": 1 }
	m.save.best = 6
	await new_game()
	var g := await to_night(3)
	g.cash = 0.0
	g.spins = 0
	await key(KEY_Q)
	await until(func():
		if m.hud.speech.visible and m.hud.waiting: m.hud.click(); m.hud.click()
		return not m.busy, 20.0)
	ok("NICE VINCE: 3 more spins", g.spins == 3 and g.mercy_used, g.spins)
	g.spins = 0
	await key(KEY_Q)
	ok("but once", await asked("PAY") and g.spins == 0, g.spins)

func _ready() -> void:
	Engine.max_physics_steps_per_frame = 60
	if part("lose"): await lose()
	if part("win"): await win()
	if part("stay"): await stay()
	if part("deal"): await deal()
	if part("glass"): await glass()
	if part("table"): await table()
	if part("mercy"): await mercy()
	wipe()
	done()
