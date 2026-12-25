extends Node
## Every item must stand on the bar: lowest real point at 0, not sunk, not floating, not wider than its place.
func _ready():
	var m = load("res://main.tscn").instantiate(); add_child(m); m.auto = true
	await get_tree().create_timer(0.5).timeout
	var bad := 0
	for id in m.PROP:
		var n = m.stand(m.prop(m.PROP[id][0], Vector3.ZERO, m.PROP[id][1] * 1.25, 0), 0.33, id == "lens")
		var lo := 9.0; var a := 9.0; var b := -9.0
		for x in n.find_children("*", "MeshInstance3D", true, false):
			for q in x.mesh.get_faces():
				var w: Vector3 = x.global_transform * q
				lo = minf(lo, w.y); a = minf(a, w.x); b = maxf(b, w.x)
		if absf(lo) > 0.006 or absf(a + b) > 0.03 or b - a > 0.34:
			bad += 1; print("BAD ", id, " bottom ", lo, " from ", a, " to ", b)
		n.free()
	print("items ", m.PROP.size(), " bad ", bad)
	# one line pays once, a longer one pays the rest
	var g = Rules.new(); g.setup(0, {}); g.night = 5; g.health = 10; g.cigs = 99
	var S = Rules.SEVEN; var L = Rules.LEMON; var B = Rules.BOTTLE; var K = Rules.SMOKES; var D = Rules.DUCK
	var sum := func(r): return snappedf(r.total - r.jackpot, 1)
	g.paid = {}; g.paid_jackpot = false; g.paid_ducks = 0
	g.grid = [[L,S,B],[B,S,K],[K,S,L],[L,S,B],[B,K,L]]
	var one = g.settle(); g.grid[4] = [K,L,B]; var two = g.settle(4); g.grid[4] = [K,S,B]; var three = g.settle(4); var four = g.settle(4)
	print("4 sevens ", sum.call(one), " jackpot ", one.jackpot, " | again ", two.total, " old ", two.get("old"), " | 5th seven ", sum.call(three), " jackpot ", three.jackpot, " | again ", four.total)
	var h = Rules.new(); h.setup(0, {}); h.night = 5; h.grid = [[L,S,B],[B,S,K],[K,S,L],[L,S,B],[K,S,B]]; print("5 sevens at once ", sum.call(h.settle()))
	g.paid_ducks = 0; g.paid = {}; g.grid = [[D,L,B],[D,B,K],[D,K,L],[L,B,K],[B,L,K]]; var d = g.settle(); g.grid[2] = [K,D,L]; print("ducks ", d.spins, " again ", g.settle(2).spins)
	get_tree().quit()
