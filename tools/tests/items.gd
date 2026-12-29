extends Node
## Every item must stand on the bar: lowest real point at 0, not sunk, not floating, not wider than its place.
func _ready():
	var m = load("res://main.tscn").instantiate(); add_child(m); m.auto = true
	await get_tree().create_timer(0.5).timeout
	var bad := 0
	for id in m.PROP:
		var n = m.stand(m.prop(m.PROP[id][0], Vector3.ZERO, m.PROP[id][1] * 1.25, 0), 0.33)
		var lo := 9.0; var a := 9.0; var b := -9.0
		for x in n.find_children("*", "MeshInstance3D", true, false):
			for q in x.mesh.get_faces():
				var w: Vector3 = x.global_transform * q
				lo = minf(lo, w.y); a = minf(a, w.x); b = maxf(b, w.x)
		if absf(lo) > 0.006 or absf(a + b) > 0.03 or b - a > 0.34:
			bad += 1; print("BAD ", id, " bottom ", lo, " from ", a, " to ", b)
		n.free()
	print("PASS " if bad == 0 and m.PROP.size() == 33 else "FAIL ", "all 33 items stand on the wood, bad ", bad)
	# one line pays once, a longer one pays the rest
	var g = Rules.new(); g.setup(0, {}); g.night = 5; g.cigs = 99
	var S = Rules.SEVEN; var L = Rules.LEMON; var B = Rules.BOTTLE; var K = Rules.SMOKES; var D = Rules.DUCK
	var sum := func(r): return snappedf(r.total - r.jackpot, 1)
	g.paid = {}; g.paid_jackpot = false; g.paid_ducks = 0
	g.grid = [[L,S,B],[B,S,K],[K,S,L],[L,S,B],[B,K,L]]
	var one = g.settle(); g.grid[4] = [K,L,B]; var two = g.settle(4); g.grid[4] = [K,S,B]; var three = g.settle(4); var four = g.settle(4)
	print("PASS " if two.total == 0.0 and two.get("old") == true and four.total == 0.0 and sum.call(three) > 0.0 else "FAIL ", "a line pays once, a longer one the rest")
	print("4 sevens ", sum.call(one), " jackpot ", one.jackpot, " | again ", two.total, " old ", two.get("old"), " | 5th seven ", sum.call(three), " jackpot ", three.jackpot, " | again ", four.total)
	var h = Rules.new(); h.setup(0, {}); h.night = 5; h.grid = [[L,S,B],[B,S,K],[K,S,L],[L,S,B],[K,S,B]]; print("5 sevens at once ", sum.call(h.settle()))
	g.paid_ducks = 0; g.paid = {}; g.grid = [[D,L,B],[D,B,K],[D,K,L],[L,B,K],[B,L,K]]; var d = g.settle(); g.grid[2] = [K,D,L]; print("ducks ", d.spins, " again ", g.settle(2).spins)
	# random play: a line never pays more in one spin than its best value
	for set_ in [[], ["cheese"], ["bull", "lion"], ["jug", "wedge"]]:
		var q = Rules.new(); q.setup(0, {}); q.night = 5; q.start_night()
		for x in set_: q.gain(x)
		var wrong := 0; var again := 0
		for i in 3000:
			q.spins = 5; q.cash = 1000.0; q.spin()
			for k in 6:
				var c := -1
				if k > 0: c = randi() % 5; q.free_reel(c)
				var before: Dictionary = q.paid.duplicate()
				var res = q.settle(c); var gain := 0.0; var got := 0.0
				for li in q.paid:
					var was: float = before.get(li, 0.0)
					gain += q.paid[li] - was
					if q.paid[li] < was: wrong += 1
				for l in res.lines: got += l[2] / (q.pay_scale() * q.drunk_mult())
				if absf(got - gain) > 0.01: wrong += 1
				if res.get("old", false): again += 1
		print("PASS " if wrong == 0 else "FAIL ", "3000 random spins with ", set_, ": no line pays more than its best value")
		print("random ", set_, " wrong ", wrong, " old lines met ", again)
	var z = Rules.new(); z.setup(0, {}); z.night = 5
	var H = Rules.HAT; z.grid = [[L,S,B],[B,H,K],[K,H,L],[L,H,B],[B,H,L]]; print("wild 5: ", z.settle().total)
	z.grid[0] = [B, L, K]; var y = z.settle(0); print("wild line again with a lemon pays ", y.total, " ", y.lines)
	print("DONE")
	get_tree().quit()
