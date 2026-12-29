extends "res://tools/tests/qa_base.gd"
## play: fps=30 lim=400
## The three cards between two nights: by key, by a click on the card, by a click on its words. Nothing else gets you out of there,
## she waits as long as you like, and the card is the rule of the night on the screen, at the tables and in her window.
func to_cards(night := 3) -> void:
	m.busy = true
	m.g.night = night
	m.g.uncovered = ["still", "table", "cards"]
	m.next_night()
	await until(func(): return m.g.reading and not m.busy, 20.0)

func _ready() -> void:
	wipe()
	await boot()
	await new_game()
	ok("night 1 begins without a card", m.g.event == "" and not m.g.reading and m.view == "walk")
	var i := 0
	for id in Rules.FATES:
		await to_cards()
		var g: Rules = m.g
		g.drunk = 4
		var k := i % 3
		g.fates = Rules.FATES.keys().filter(func(x): return x != id).slice(0, 2)
		g.fates.insert(k, id)
		m.busy = true
		m.hall.teller.show_deal(g.fates)
		await w(0.2)
		await until(func(): return not m.busy, 10.0)
		if i == 0:
			for x in [KEY_ESCAPE, KEY_Q, KEY_W, KEY_E, KEY_SPACE, KEY_F, KEY_4]: await key(x)
			await use(MOUSE_BUTTON_RIGHT)
			await w(60.0)
			ok("no other key ends it and she waits a minute", g.reading and m.view == "seer" and not m.pause_ui.visible and m.hall.teller.deal.size() == 3, [m.view, m.pause_ui.visible])
		var words: Array = m.hall.teller.words.get_children().filter(func(l): return l is Label).map(func(l): return l.text)
		ok("%s: name and rule can be read" % id, words.any(func(x): return Rules.FATES[id][0] in x) and words.has(Rules.FATES[id][1]), words)
		var how: String = ["key", "card", "words"][(i / 3) % 3]
		if how == "key": await key(KEY_1 + k)
		elif how == "card":
			var at: Vector2 = m.cam.unproject_position(m.hall.teller.cards[k].node.global_position)
			await click(m.cam.unproject_position(m.hall.teller.cards[k].node.global_position))
		else: await click_at(m.hall.teller.words.get_children().filter(func(b): return b is Button)[k])
		await until(func(): return not g.reading and not m.busy, 10.0)
		var news: Array = m.hud.card.get_children().filter(func(l): return l is Label and not l.is_queued_for_deletion()).map(func(l): return l.text)
		ok("%s taken by %s: the night begins and says so" % [id, how], g.event == id and m.view == "walk" and news.any(func(x): return Rules.FATES[id][0].to_lower() in x.to_lower()), [g.event, m.view, news])
		ok("%s stands in her window" % id, m.hall.teller.cards.any(func(c): return c.node.visible and c.id == id))
		ok("%s: the debt on the screen is the debt" % id, news.has("Debt: %s" % Hud.money(g.debt)), news)
		i += 1
	# JUSTICE closes both tables, for one night
	await to_cards()
	m.g.fates[0] = "justice"
	m.hall.teller.deal[0] = "justice"
	await key(KEY_1)
	await until(func(): return not m.busy and not m.g.reading, 10.0)
	for t in ["ROULETTE", "BLACKJACK"]:
		await aim(hot(t))
		await use()
		await w(1.0)
		ok("JUSTICE: %s is closed and says why" % t, m.view == "walk" and "JUSTICE" in hot(t).desc.call(), m.view)
	await to_cards(4)
	await key(KEY_1)
	await until(func(): return not m.busy and not m.g.reading, 10.0)
	ok("the next night they are open again", m.g.event == "justice" or m.g.roulette_open() and m.g.cards_open(), m.g.event)
	# a finished game does not come back, and every achievement has its picture
	m.drop_run()
	m.run_over = true
	m.save_run()
	ok("a dead run stays dead", not FileAccess.file_exists(RUN) and not FileAccess.file_exists(RUN + ".old"))
	var bare := Goals.LIST.keys().filter(func(x): return Goals.LIST[x][2] is String and Panels.ORDER.find(Goals.LIST[x][2]) < 0)
	ok("every achievement has a picture", bare.is_empty(), bare)
	wipe()
	done()
