extends Node
var m
var says := 0
func w(s): await get_tree().create_timer(s).timeout
func idle():
	await w(0.05)
	var n := 0
	while (m.busy or m.g.reading) and not m.picking and n < 600: await w(0.05); n += 1
	if n >= 600: print("STUCK busy night ", m.g.night, " view ", m.view, " speech ", m.hud.speech_t.text)
func talker():
	while true:
		await w(0.1)
		if m.hud.speech.visible:
			if m.hud.waiting: says += 1; m.hud.click(); m.hud.click()
			elif m.hud.speech_n.text in ["PAY", "YOU WON A KEY"] or m.hud.speech_n.text.begins_with("NIGHT") or Rules.PEOPLE.values().any(func(x): return x[0] == m.hud.speech_n.text): m.hud.choose(mini(1, m.hud.btns.get_child_count() - 1))
			else: m.hud.choose(0)
		if m.g.reading and not m.busy and m.hall.teller.deal.size() == 3: # the card between two nights
			m.hall.teller.take(randi() % 3)
var step := ""
func dog():
	var last := ""; var n := 0
	while true:
		await w(3.0)
		var st := "%d %d %s %s" % [m.g.night, m.g.spins, m.g.cash, m.g.used]
		n = n + 1 if st == last else 0
		last = st
		if n == 14:
			print("HANG ", st, " view ", m.view, " busy ", m.busy, " speech ", m.hud.speech.visible, " '", m.hud.speech_n.text, "' ", m.hud.speech_t.text.left(80), " waiting ", m.hud.waiting, " carry ", m.carry, " picking ", m.picking, " reading ", m.g.reading, " in_run ", m.in_run, " step ", step, " reels ", m.reels.map(func(r): return r.spinning), " led ", m.led_t, " spin snd ", m.spin_snd.playing, " tarp ", m.tarp_moving)
			get_tree().quit()
func _ready():
	Engine.time_scale = 6
	m = load("res://main.tscn").instantiate(); add_child(m); m.auto = true; await w(0.5)
	talker(); dog(); m.start_run(); await idle()
	print("start said ", says)
	while m.in_run and m.g.night < 8:
		var g = m.g; says = 0
		print("card of the night: ", g.event if g.event != "" else "-")
		if g.night == 4: await m.pull_still()
		if g.night == 2 : await m.pull_table()
		if g.night == 3 and g.event != "justice": await m.pull_cards()
		if g.roulette_open(): m.sit_roulette(); m.rou.add("red", g.chip(1)); await m.rou.spin(); m.leave_seat()
		if g.cards_open():
			m.sit_cards(); await m.bj.deal()
			while m.busy: await w(0.05)
			if g.bj_live(): await m.bj.stand()
			m.leave_seat()
		await idle(); m.sit_down(); await idle()
		g.cash += g.debt * 3; m.refresh()
		for k in 3: await m.feed()
		if g.stock.size() > 0: m.leave_seat(); m.buy_stock(g.stock[0]); m.reroll(); m.sit_down(); await idle()
		if g.night == 5: g.trinkets = ["trap", "cheese", "boombox", "tape", "watch"]; m.refresh()
		while g.spins > 0 and m.in_run:
			step = 'pull'; m.pull(); await idle(); step = 'after'
			if g.can_double(): step = 'dbl'; m.double_up(); await idle()
			if g.bottles.size() > 0:
				step = 'bottle'; m.leave_seat(); m.take_bottle(); await m.use_bottle(["drink", "pour", "vince"][g.spins % 3]); m.sit_down(); await idle()
			for who in ["p_lady", "p_party", "p_fisher"]:
				if g.job_open(m.people.JOBS[who]) and not g.met.has(m.people.JOBS[who]):
					step = who; m.leave_seat(); await m.people.talk(who); await idle(); g.met.append(m.people.JOBS[who]) ; m.sit_down(); await idle(); break
			g.drunk = 2; g.passed = false
		print("night ", g.night, " cash ", Hud.money(g.cash), " debt ", Hud.money(g.debt), " best ", Hud.money(g.stats.best), " fed ", g.fed, " jackpot ", Hud.money(g.jackpot), " items ", g.trinkets.size(), " vince popups ", says, " combos ", g.combos())
		g.cash += g.debt
		var n = g.night
		m.leave_seat(); await idle(); m.pay()
		var k := 0
		while not m.picking and m.in_run and k < 900: await w(0.05); k += 1
		if k >= 900: print("STUCK pay")
		await w(0.3); m.picked.emit("")
		await w(0.5); await idle()
	print("PASS " if m.in_run and m.g.night == 8 and is_finite(m.g.cash) else "FAIL ", "seven nights are played: night ", m.g.night)
	print("PASS " if m.g.stats.spins > 60 else "FAIL ", "spins ", m.g.stats.spins)
	print("DONE")
	get_tree().quit()
