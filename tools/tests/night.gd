extends Node
## The end of a night: last call, the deal with Vince, losing, "Play again", and paying half.
var m
var hold := false
func w(s): await get_tree().create_timer(s).timeout
func ok(c, s): print("PASS " if c else "FAIL ", s)
func idle():
	var k := 0
	while m.busy and k < 600: await w(0.05); k += 1
	ok(k < 600, "not stuck")
func speech(t: String):
	var k := 0
	while not (m.hud.speech.visible and m.hud.speech_n.text == t) and k < 400:
		await w(0.05); k += 1
	ok(k < 400, "asks: %s" % t)
	await w(0.1)
func pick_btn(t: String):
	for i in m.hud.btns.get_child_count():
		if t in m.hud.btns.get_child(i).text: m.hud.chosen.emit(i); return
	ok(false, "no button " + t)
func skip():
	while true:
		await w(0.1)
		if m.hud.speech.visible and m.hud.waiting: m.hud.click(); m.hud.click()
		if m.g.reading and not m.busy and m.hall.teller.deal.size() == 3 and not hold: m.hall.teller.take(0)
func _ready():
	Engine.time_scale = 4
	m = load("res://main.tscn").instantiate(); add_child(m); m.auto = true; await w(0.5)
	skip(); m.start_run(); await w(1); await idle()
	var g = m.g
	# last call
	g.spins = 3; g.cash = 0; g.debt = 1000; m.bell_rang = false; m.sit_down(); await w(0.5)
	g.dead_spin = true; m.pull(); await w(0.2); await idle()
	ok(m.bell_rang and g.spins == 2, "the bell rings at 2 spins")
	await w(3); ok(m.gloom > 0.25, "the bar gets darker %.2f" % m.gloom)
	# a big win can be skipped
	g.sure_win = true; g.next_mult = 6; m.pull(); await w(0.2)
	var saw = false
	for i in 400:
		if m.counting and m.showing:
			saw = true
			var e = InputEventMouseButton.new(); e.button_index = 1; e.pressed = true; m._unhandled_input(e)
		if not m.busy: break
		await w(0.02)
	ok(saw and not m.counting, "count can be skipped")
	# pay half
	m.stand_up(); g.debt = 1000; g.cash = 400; g.spins = 2; m.pay(); await speech("PAY"); pick_btn("PAY HALF"); await w(0.2); await idle()
	ok(g.cash == 200 and g.debt == 800, "half paid: cash %s debt %s" % [g.cash, g.debt])
	# deal
	g.night = 2; g.debt = 100; g.cash = 10; g.spins = 0; g.trinkets = ["trap", "watch", "wedge"]; g.drunk = 0; m.refresh()
	m.pay(); await speech("PAY"); ok(not m.hud.btns.get_children().any(func(b): return "DEAL" in b.text) and "$50" in m.hud.full, "too little for a deal: " + m.hud.full); pick_btn("NOT NOW"); await idle()
	hold = true
	g.cash = 60; m.pay(); await speech("PAY"); pick_btn("DEAL"); await speech("VINCE"); print("     ", m.hud.full); pick_btn("DEAL")
	var kk := 0
	while not (g.reading and not m.busy) and kk < 600: await w(0.05); kk += 1
	ok(g.night == 3 and g.cash == 0 and g.trinkets == ["trap", "wedge"] and g.drunk == 0 and g.reading, "deal: night %d cash %s items %s glass %d, her cards %s" % [g.night, g.cash, g.trinkets, g.drunk, g.fates])
	ok(g.debt == roundf(g.debt_for(3) * 1.25), "debt +25%%: %s" % g.debt)
	hold = false
	await w(1); await idle()
	g.event = ""
	ok(m.hud.stats.visible, "the numbers are back")
	await w(2); ok(m.post.get_shader_parameter("dark") < 0.01, "screen is clear")
	var d = g.dump(); var g2 = Rules.new(); g2.restore(d); ok(g2.deals == 1 and g2.ledger.size() == 1, "the deal is saved")
	# no second deal, lose, play again
	g.cash = g.debt - 1; g.spins = 0; m.pay(); await speech("PAY"); ok(not m.hud.btns.get_children().any(func(b): return "DEAL" in b.text), "no second deal"); pick_btn("GIVE UP"); await speech("KEEP ONE"); m.hud.chosen.emit(0); await w(4)
	ok(not m.in_run, "game over")
	m.hud.chosen.emit(1); await w(1); await idle()
	ok(m.in_run and m.g.night == 1 and m.g.trinkets.size() == 1 and m.gloom < 0.1 and m.view == "walk", "play again: night %d" % m.g.night)
	# rich and paid: full circle
	m.g.cash = 500; m.pay(); await speech("PAY"); pick_btn("PAY $"); await w(1.5)
	await speech("PAY"); print("     ", m.hud.full.replace("\n", " ")); pick_btn("GO HOME")
	var k := 0
	while not m.picking and k < 400: await w(0.05); k += 1
	await w(0.5); m.picked.emit(m.g.gifts[0]); await w(1.0)
	k = 0
	while (m.g.reading or m.busy) and k < 600: await w(0.05); k += 1
	ok(Rules.FATES.has(m.g.event), "a card was taken: " + m.g.event)
	ok(m.g.night == 2 and m.g.ledger.size() == 1 and m.g.ledger[0].paid, "next night %s" % [m.g.ledger])
	print("DONE")
	get_tree().quit()
