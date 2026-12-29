extends Node
## Quit while the free item waits, and at the key: Continue must go on from there and give nothing twice.
var m
func w(s): await get_tree().create_timer(s).timeout
func boot():
	if m: m.queue_free(); await w(0.5)
	m = load("res://main.tscn").instantiate(); add_child(m); m.auto = true; await w(0.5)
func ok(c, s): print("PASS " if c else "FAIL ", s)
func to_pick():
	var k := 0
	while not m.picking and k < 300:
		await w(0.05); k += 1
		if m.hud.speech.visible:
			if m.hud.waiting: m.hud.click(); m.hud.click()
			else: m.hud.choose(m.hud.btns.get_child_count() - 1)
	await w(0.3)
func _ready():
	Engine.time_scale = 4
	await boot(); m.start_run(); await w(3)
	while m.hud.speech.visible: m.hud.click(); m.hud.click(); await w(0.2)
	m.auto = false
	m.g.night = 5; m.g.debt = 10; m.g.cash = 5000; m.g.trinkets = ["trap", "wedge"]
	var asc = int(m.save.asc); var cheese = int(m.save.cheese)
	m.pay()
	var k := 0
	while m.hud.speech_n.text != "YOU WON A KEY" and k < 400:
		await w(0.05); k += 1
		if m.hud.speech.visible and m.hud.speech_n.text != "YOU WON A KEY":
			if m.hud.waiting: m.hud.click(); m.hud.click()
			else: m.hud.choose(m.hud.btns.get_child_count() - 1)
	ok(int(m.save.asc) == asc + 1, "key given")
	var c1 = int(m.save.cheese); var cash1 = m.g.cash
	await boot(); m.continue_run(); await w(4); m.auto = false
	ok(m.g.cash == cash1 and m.g.debt == 0, "continue after the key: cash %s debt %s" % [m.g.cash, m.g.debt])
	m.pay(); await to_pick()
	ok(int(m.save.asc) == asc + 1 and int(m.save.cheese) == c1, "no second key or cheese: %d %d" % [int(m.save.asc), int(m.save.cheese) - c1])
	ok(m.g.cash == cash1, "no second tip")
	var of = m.g.gifts.duplicate()
	m.sell_own("trap"); await w(0.5); if m.hud.speech.visible: m.hud.choose(m.hud.btns.get_child_count() - 1)
	await w(0.5)
	await boot(); m.continue_run(); await w(5); m.auto = false
	ok(m.picking and m.g.gifts == of and m.offer_hots.size() == of.size(), "same free items after continue %s" % [of])
	m.picked.emit(of[0])
	k = 0
	while not (m.g.reading and not m.busy) and k < 600: await w(0.05); k += 1
	ok(m.g.fates.size() == 3 and m.view == "seer", "then her three cards")
	m.hall.teller.take(1); await w(4)
	ok(not m.picking and m.g.night == 6 and m.g.debt > 0 and m.g.trinkets.has(of[0]) and not m.g.gift, "night %d debt %s" % [m.g.night, m.g.debt])
	await boot(); m.continue_run(); await w(4)
	ok(not m.picking and m.g.night == 6 and not m.busy, "continue in the new night")
	print("DONE")
	get_tree().quit()
