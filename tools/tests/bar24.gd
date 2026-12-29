extends "res://tools/tests/qa_base.gd"
## play: fps=60 lim=300
## What sergejs found in 2.3: the way in at the start, the bottle on the floor, the darts, the $ on the display, cards that are paper.
func _ready() -> void:
	wipe()
	await boot()
	# the way from the door to the bar: a mouse that moves must not turn you away from Vince
	m.start_run()
	var secs := 0.0
	while m.walk_t < 1.0 and secs < 10.0:
		var e := InputEventMouseMotion.new()
		e.relative = Vector2(25, 4)
		e.screen_relative = e.relative
		Input.parse_input_event(e)
		await get_tree().process_frame
		secs += get_process_delta_time()
	ok("the way in takes 2.2 to 3.2 seconds", secs > 2.2 and secs < 3.2, secs)
	var to: Vector3 = (m.VINCE_AT - m.cam.global_position).normalized()
	ok("at its end you look at Vince", -m.cam.global_basis.z.dot(to) > 0.999, rad_to_deg(acos(-m.cam.global_basis.z.dot(to))))
	await calm()
	await w(1.4) # in the very first game he then shows you the way to the casino
	var g: Rules = m.g
	# the bottle
	var p: Patron = m.people.all["p_party"]
	ok("nobody has seen the standing woman: her bottle is nowhere", not p.bottle.visible or p.bottle.global_position.distance_to(p.global_position) < 2.0, p.bottle.global_position)
	m.player.place(Vector3(3.4, 0.02, -4.0), 0.0)
	m.player.face(p.global_position + Vector3.UP, 0.01)
	m.set_view("walk", 0.0)
	await w(0.5)
	ok("now it is in her hand", p.bottle.visible and p.bottle.global_position.distance_to(p.global_position) < 1.8 and p.bottle.global_position.y > 0.5, p.bottle.global_position)
	# darts
	var at: Vector3 = m.dart_hot.area.global_position
	m.player.place(Vector3(at.x + 1.3, 0.02, at.z), 0.0)
	m.player.face(at, 0.01)
	m.set_view("walk", 0.0)
	await w(0.3)
	ok("the board answers to the crosshair", m.hovered == m.dart_hot, m.hovered.title.call() if m.hovered else "nothing")
	var had := g.spins
	await until(func(): return m.dart_aim().length() < 0.012, 60.0)
	ok("the dot on the screen moves with the hand", m.hud.cross.position != Vector2.ZERO)
	await use()
	await w(0.5)
	ok("a throw with the dot on the middle is a bullseye and +1 spin", g.spins == had + 1 and g.dart_won and g.darts == 1, [g.spins, had, g.darts])
	ok("the dart sticks where the dot was", m.darts.size() == 1 and m.darts[0].global_position.distance_to(m.dart_base * m.DARTBOARD) < 0.06, m.darts[0].global_position)
	await until(func(): return m.dart_aim().length() < 0.012, 60.0)
	await use()
	await w(0.5)
	ok("a second bullseye gives nothing", g.spins == had + 1 and g.darts == 2, [g.spins, g.darts])
	await use(); await w(0.5); await use(); await w(0.5)
	ok("three darts a night", g.darts == 3 and m.darts.size() == 3, [g.darts, m.darts.size()])
	await close_window()
	await press_continue()
	await calm()
	g = m.g
	ok("quit and continue: no new darts, the spin stays", g.darts == 3 and g.dart_won and g.spins == had + 1, [g.darts, g.dart_won, g.spins])
	g.start_night()
	ok("the next night has three again", g.darts == 0 and not g.dart_won)
	# items: how many you can have, and how to sell one
	g.trinkets = ["bust", "lens"]
	m.refresh()
	await w(0.2)
	ok("the sign on the bar counts your items", "2 / %d" % g.slots() in m.bar_signs[0].text, m.bar_signs[0].text)
	ok("the board by the machine counts them too", "2 / %d" % g.slots() in m.slots_l.text, m.slots_l.text)
	var own: Dictionary = m.own_hots[0]
	ok("your item can be pointed at", await aim(own))
	ok("it says that a click sells it, and for how much", "sell" in own.desc.call().to_lower() and Hud.money(g.sell_price("bust")) in own.desc.call(), own.desc.call())
	var cash := g.cash
	await use()
	await asked("MARBLE HEAD")
	await answer("SELL")
	await until(func(): return not m.busy, 5.0)
	ok("sold", g.trinkets == ["lens"] and g.cash > cash and "1 / %d" % g.slots() in m.slots_l.text, [g.trinkets, g.cash, cash])
	ok("a thing on the bar says how much room you have", "1 / %d" % g.slots() in m.thing_text("bust"), m.thing_text("bust"))
	# the display
	m.led_t = "$67"
	m.machine_lights()
	ok("space between $ and the number", "$!6" in m.led.text, m.led.text)
	# long sums late in the game
	var width := func(l: Label3D) -> float: return l.pixel_size * l.font.get_multiline_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, l.font_size).x
	for n in [1, 3, 5, 7, 9, 12, 16]:
		g.night = n
		g.fed = n * 3 - 3
		g.jackpot = 648126.0 * pow(12.0, n - 5)
		m.refresh()
		m.machine_lights()
		var gap := 1.0
		for ls in m.pay_labels:
			for i in range(1, ls.size()):
				gap = minf(gap, ls[i].position.x - ls[i - 1].position.x - (width.call(ls[i]) + width.call(ls[i - 1])) / 2.0)
		var row: Array = m.pay_labels[Rules.CUP].map(func(l): return l.text)
		ok("night %d: free space between the columns of the pay table" % n, gap > 0.010, [gap, row])
		ok("night %d: the jackpot fits beside the display" % n, width.call(m.jack_l) < 0.146, [m.jack_l.text, width.call(m.jack_l)])
		print(row, "  ", m.jack_l.text.replace("\n", " / "))
	ok("the words fit on the board by the machine", width.call(m.slots_l) * 1.12 < 0.45 and width.call(m.slots_l.get_parent().get_node("how")) < 0.45, [width.call(m.slots_l), width.call(m.slots_l.get_parent().get_node("how"))])
	print("board ", width.call(m.slots_l), " ", width.call(m.slots_l.get_parent().get_node("how")))
	# the orange frame stands over its reel, however far the drum has turned
	for i in 5:
		m.reels[i].p = 7.0 + i * 2
	await w(0.2)
	ok("the frame of a reel does not turn with the drum", range(5).all(func(i): return absf(m.panes[i].global_position.x - m.reels[i].global_position.x) < 0.02 and m.panes[i].global_basis.is_equal_approx(m.face_n.global_basis)))
	# every card has a body and hides the orange line behind it
	var cards: Array = [m.till_label.get_parent()] + m.bar_signs.map(func(l): return l.get_parent()) + m.price_tags.values().map(func(l): return l.get_parent())
	ok("cards and signs are boards with an edge", cards.all(func(c): return c.get_child(0).mesh.get_aabb().size.z > 0.008))
	ok("they hide the orange line behind them", cards.all(func(c): return c.get_child(0).get_children().any(func(x): return x is MeshInstance3D and x.layers == m.GHOST_LAYER)))
	for l in m.bar_signs:
		var c: Node3D = l.get_parent()
		var back: float = c.global_position.x + c.get_child(0).mesh.get_aabb().size.z
		ok("the sign touches the bar: %s" % l.text.left(12), back > 4.25 and c.global_position.x < 4.25, [c.global_position.x, back])
	wipe()
	done()
