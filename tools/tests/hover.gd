extends "res://tools/tests/qa_base.gd"
## play: fps=30 lim=400
## Everything that can be used answers to the crosshair, from places where a person can stand: the four people with and without money,
## tables with and without the sheet, the shelf of bottles, and the free items (everything else sends you back to them).
func _ready() -> void:
	wipe()
	await boot()
	m.save.goals = Goals.LIST.keys()
	await new_game()
	var g: Rules = m.g
	for night in range(1, 5):
		if night > 1:
			m.busy = true
			g.night = night
			m.next_night()
			await take_card(0, "strength")
		for t in ["PLAY", "FORTUNE TELLER", "BEER", "VODKA", "SMOKES", "LIME", "RESTOCK", "VINCE", "JUKEBOX", "THE HOUSE", "THE DEALER"]:
			ok("night %d: %s" % [night, t], await aim(hot(t)))
		for t in [["ROULETTE", 2, "table"], ["BLACKJACK", 3, "cards"], ["WHAT IS THIS", 4, "still"]]:
			var there := await aim(hot(t[0]))
			await use()
			await until(func(): return not m.busy, 10.0)
			ok("night %d: the sheet over %s %s" % [night, t[2], "comes off" if night == t[1] else ("stays" if night < t[1] else "is gone")], (there or night > t[1]) and g.uncovered.has(t[2]) == (night >= t[1]), [there, g.uncovered])
			if m.view != "walk":
				m.stand_up()
				await w(1.0)
		for id in ["p_lady", "p_party", "p_fisher"]:
			for rich in [false, true]:
				g.cash = 1e6 if rich else 0.0
				g.met = []
				g.wager = {}
				g.trinkets = []
				g.box = "trap"
				m.refresh()
				var seen := await aim(m.people.all[id].get_meta("hot"))
				await use()
				await w(0.6)
				if night < Rules.PEOPLE[People.JOBS[id]][1]:
					ok("night %d: %s only talks" % [night, People.WHO[id][0]], seen and not m.hud.speech.visible and m.hud.bark_t > 0.0)
					continue
				var o := options()
				ok("night %d: %s, %s" % [night, People.WHO[id][0], "a deal" if rich or id == "p_lady" else "says why not"], seen and m.hud.speech.visible and o.size() == (2 if rich or id == "p_lady" else 1), [seen, o, m.hud.full])
				await key(KEY_1 + o.size() - 1)
				await until(func(): return not m.busy, 5.0)
				ok("night %d: %s, the deal is %s" % [night, People.WHO[id][0], "done" if o.size() == 2 else "still there"], g.met.size() == o.size() - 1, g.met)
		if night < Rules.STILL_NIGHT: # nothing gives you a bottle before that, see _roll_item()
			continue
		# moonshine
		g.bottles = [[0, 0]]
		g.debt = g.debt_for(night)
		m.refresh()
		await w(0.2)
		var got := await aim(hot("TAKE A BOTTLE"))
		if got: await use()
		ok("night %d: a bottle you own can be taken" % night, got and m.carry != null, "you have it, but the shelf is under the sheet until night 4")
		m.drop_bottle()
	# the free items
	g.cash = g.debt * 2.0
	g.trinkets = []
	await key(KEY_Q)
	await asked("PAY")
	await answer("PAY $")
	await asked("PAY")
	await answer("GO HOME")
	await until(func(): return m.picking and not m.busy, 30.0)
	await w(0.8)
	for h in m.offer_hots: ok("free item %s" % h.title.call(), await aim(h))
	await aim(m.sit)
	await use()
	await w(1.0)
	ok("the machine sends you back to the free items", m.picking and m.view == "walk" and m.player.global_position.distance_to(m.BAR_SPOT) < 0.4)
	await aim(m.offer_hots[0])
	await use()
	ok("one is taken, then her cards", await take_card() != "" and g.trinkets.size() == 1 and g.night == 5, [g.trinkets, g.night])
	wipe()
	done()
