extends SceneTree
# Balance bot. args: mode (items | runs) part parts
func run(sd: int, lv := 0, pk := {}, kit := "regular", give := "", shop := true) -> Rules:
	var g := Rules.new()
	g.setup(lv, pk, kit)
	g.rng.seed = sd
	if give != "": g.gain(give)
	while g.night <= 5:
		g.start_night()
		var guard := 0
		while g.spins > 0 and guard < 120:
			guard += 1
			while g.spins >= 3 and g.cash >= g.stake_cost() and (g.night > 1 or g.cash > g.debt + g.stake_cost()) and (g.night < 5 or g.stake_cost() < g.debt / 5.0):
				g.cash -= g.stake_cost(); g.stake += 1
			if shop and g.trinkets.size() < g.slots():
				for t in g.stock.duplicate():
					if g.cash > g.item_price(t) * 1.6 and g.spins >= 3 and g.trinkets.size() < g.slots() and (g.night > 1 or g.cash > g.debt + g.item_price(t)): g.buy_item(t)
			var go := true
			while go and g.next_mult < 2.0:
				go = false
				if g.bottles.size() > 0 and g.drunk + 4 < g.blackout_at(): g.drink_bottle(); go = true
				elif g.can_buy("vodka") and g.drunk + 2 < g.blackout_at() and g.cash > g.price("vodka") * 4: g.buy("vodka"); go = true
			if g.can_buy("cigar") and g.health > 5 and g.next_mult >= 3.0: g.buy("cigar")
			while g.can_buy("beer") and g.drunk + 1 < g.blackout_at() and g.cash > g.price("beer") * 3.0 and g.rng.randf() < 0.4: g.buy("beer")
			if g.can_buy("lime") and g.cash > g.price("lime") * 2 and (g.health < 6 or g.drunk > 6): g.buy("lime")
			if g.cigs == 0 and g.health > 5 and g.cash > g.price("smokes") * 2: g.buy("smokes")
			g.spin()
			var r := g.settle()
			if r.has("again"): g.free_reel(r.again); r = g.settle(r.again)
			for i in 12: g.tick(1.0)
			while r.total == 0 and g.cigs > 0 and (g.health > 3 or g.free_smokes > 0) and g.near_miss() >= 0:
				var c := g.near_miss()
				g.smoke_reel(c); g.note("smoke"); r = g.settle(c)
		while g.cash < g.debt and g.bottles.size() > 0: g.sell_bottle()
		if g.cash < g.debt and shop:
			for t in g.trinkets.duplicate():
				if g.cash < g.debt: g.sell_item(t)
		if g.cash < g.debt: return g
		g.pay(g.debt); g.cash += g.tip(); g.end_night()
		if shop and g.trinkets.size() < g.slots(): g.trinkets.append(g.offers()[0])
	return g
func score(N: int, f: Callable) -> Array:
	var d := [0, 0, 0, 0, 0, 0, 0]
	for i in N: d[f.call(i).night] += 1
	return d
func _init() -> void:
	var a := OS.get_cmdline_user_args()
	var mode: String = a[0]; var part := int(a[1]); var parts := int(a[2])
	if mode == "items":
		var i := 0
		for t in [""] + Rules.TRINKETS.keys():
			i += 1
			if i % parts != part: continue
			var N := 700
			var d := score(N, func(s): return run(s, 0, {}, "regular", t, false))
			var nights := 0.0
			for n in 7: nights += d[n] * n
			print("%-9s %-9s avg %.2f  past3 %d%%  win %d%%" % [t if t != "" else "(none)", Rules.RARITY[Rules.TRINKETS[t][2]] if t != "" else "", nights / N, 100 * (d[4] + d[5] + d[6]) / N, 100 * d[6] / N])
	else:
		var full := {}
		for p in Rules.PERKS: full[p] = Rules.PERKS[p][2].size()
		var mid := { "cash": 1, "smokes": 1, "health": 1, "slots": 1, "haggle": 1 }
		var cf := [[0, {}, "regular"], [1, mid, "regular"], [2, mid, "regular"], [4, mid, "regular"], [4, full, "regular"], [0, {}, "fisher"], [0, {}, "smoker"], [0, {}, "drunk"], [0, {}, "gambler"], [0, {}, "nephew"]]
		for i in cf.size():
			if i % parts != part: continue
			var c: Array = cf[i]
			print("level %d perks %d %s  lost n1-5/won: %s" % [c[0], c[1].size(), c[2], score(900, func(s): return run(s, c[0], c[1], c[2])).slice(1).map(func(x): return "%d%%" % (100 * x / 900))])
	quit()
