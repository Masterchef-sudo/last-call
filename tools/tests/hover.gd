extends Node
## Three nights: the hall and the booth must answer to the crosshair, also while the free item waits on the bar.
var m
var bad := 0
func w(s): await get_tree().create_timer(s).timeout
func ok(c: bool, what: String) -> void:
	if not c: bad += 1
	if not c: print("BAD  ", what)
func talker():
	while true:
		await w(0.1)
		if m.hud.speech.visible and not hold:
			if m.hud.waiting: m.hud.click(); m.hud.click()
			elif m.hud.speech_n.text == "PAY" or m.hud.speech_n.text.begins_with("NIGHT"): m.hud.choose(1)
			else: m.hud.choose(0)
var hold := false
func look(p: Vector3, l: Vector3) -> String:
	m.player.place(p, 0); m.player.face(l, 0.01); m.set_view("walk", 0.0); await w(0.15)
	m.update_hover()
	return "-" if m.hovered == null else m.hovered.title.call()
func hall() -> void:
	for x in [["POOL", Vector3(2.75, 0.02, -2.2), Vector3(2.75, 0.8, -3.4)], ["OLD SLOT", Vector3(2.42, 0.02, -4.9), Vector3(2.42, 1.0, -6.0)], ["FORTUNE TELLER", Vector3(0.1, 0.02, -4.42), Vector3(-1.1, 1.2, -4.42)], ["PLAY", Vector3(0, 0.02, -4.3), Vector3(0, 1.3, -5.9)], ["PLAY ROULETTE" if m.g.roulette_open() else "ANOTHER SHEET", Vector3(4.4, 0.02, -3.3), Vector3(5.5, 0.8, -3.3)]]:
		var got: String = await look(x[1], x[2])
		ok(got == x[0], "night %d picking %s: %s -> %s" % [m.g.night, m.picking, x[0], got])
func _ready():
	Engine.time_scale = 4
	m = load("res://main.tscn").instantiate(); add_child(m); m.auto = true; await w(0.5)
	talker(); m.start_run(); await w(3.0)
	for n in 3:
		await hall()
		for id in Rules.GUESTS:
			for rich in [false, true]:
				m.g.cash = 1e6 if rich else 2.0; m.g.trinkets = ["trap"]; m.g.bet = {}; m.g.bottles = [[1, 0]] if rich else []; m.g.health = 10
				m.g.guest = { "id": id, "at": 2, "line": 0, "done": false, "n": 30.0, "x": { "horse": "smokes", "lion": "trap", "gnome": "bull" }.get(id, "") }; m.show_guest(false); m.refresh()
				var seen: String = await look(Vector3(0.9, 0.02, 5.2), Vector3(1.9, 1.25, 4.45))
				hold = true; m.use(); await w(0.6)
				var opts = m.hud.btns.get_children().map(func(b): return b.text)
				ok(seen == Rules.GUESTS[id][0] and m.hud.speech.visible and (opts.size() == 2 or not rich) and (id != "head" or opts.size() == 2), "%s rich %s: %s | %s" % [seen, rich, opts, m.hud.full.replace("\n", " / ")])
				m.hud.choose(opts.size() - 1); await w(0.4); hold = false
				ok(m.g.guest.done == (opts.size() == 2), "   deal done: %s" % m.g.guest.done)
				while m.busy: await w(0.1)
		m.g.trinkets = []; m.g.cash = m.g.debt * 3 + 100; m.refresh(); m.sit_down(); await w(1); m.stand_up(); await w(1)
		m.pay()
		var k := 0
		while not m.picking and k < 400: await w(0.05); k += 1
		await w(1.2); m.update_hover()
		for h in m.offer_hots:
			var got: String = await look(m.BAR_SPOT, h.area.global_position)
			ok(got == h.title.call(), "gift %s -> %s" % [h.title.call(), got])
		ok(m.guest_node == null, "booth is empty while picking")
		await hall()
		var got2: String = await look(Vector3(2.42, 0.02, -4.9), Vector3(2.42, 1.0, -6.0))
		m.use(); await w(1.5)
		ok(got2 == "OLD SLOT" and m.player.global_position.distance_to(m.BAR_SPOT) < 0.4, "a click in the hall brings you to the bar")
		var id2: String = await look(m.BAR_SPOT, m.offer_hots[0].area.global_position)
		m.use(); await w(2.5)
		ok(not m.picking and m.g.night == n + 2 and m.g.trinkets.size() == 1, "took %s, night %d" % [id2, m.g.night])
		if m.g.night == 2: await m.pull_still()
		if m.g.night == 3: await m.pull_table()
	await hall()
	print("BAD: ", bad)
	get_tree().quit()
