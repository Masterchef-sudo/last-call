extends SceneTree
# Balance bot. args: mode (items | runs | skill | combos | endless | cards) part parts
## skill: 0 = never touches tools, guests or the still. 1 = plays sensibly.
func run(sd: int, lv := 0, pk := {}, kit := "regular", give := "", shop := true, skill := 1) -> Rules:
	var g := Rules.new()
	g.setup(lv, pk, kit)
	g.rng.seed = sd
	if give != "":
		for x in give.split("+"): g.gain(x)
	while g.night <= last:
		g.start_night()
		if g.night >= 2: g.uncovered.append("still")
		if g.night >= 2: g.uncovered.append("table")
		if g.night >= 3: g.uncovered.append("cards")
		if cards != 0 and g.cash > g.card_price() * 2.5: ask_her(g)
		var guard := 0
		while g.spins > 0 and guard < 120:
			guard += 1
			var rich := g.night > 1 or g.cash > g.debt
			while g.spins >= 3 and g.cash >= g.feed_cost() and rich and g.feed_cost() < maxf(12.0, g.debt / (2.5 if skill > 0 else 5.0)): g.feed()
			if shop and g.trinkets.size() < g.slots():
				for t in g.stock.duplicate():
					if skill > 1 and g.trinkets.size() >= 3 and g.finishes(t).is_empty() and g.trinkets.size() + 2 > g.slots(): continue
					if g.cash > g.item_price(t) * 1.6 and g.spins >= 3 and g.trinkets.size() < g.slots() and (g.night > 1 or g.cash > g.debt + g.item_price(t)): g.buy_item(t)
			var go := true
			while go and g.next_mult < 2.0:
				go = false
				if skill > 0 and g.bottles.size() > 1 and g.slosh == 0 and g.spins >= 4: g.pour_bottle()
				elif g.bottles.size() > 0 and g.drunk + 4 < g.blackout_at(): g.drink_bottle(); go = true
				elif g.can_buy("vodka") and g.drunk + 2 < g.blackout_at() and g.cash > g.price("vodka") * 4: g.buy("vodka"); go = true
			if g.can_buy("cigar") and g.drunk + 3 < g.blackout_at() and g.next_mult >= 3.0: g.buy("cigar")
			while g.can_buy("beer") and g.drunk + 1 < g.blackout_at() and g.cash > g.price("beer") * 3.0 and g.rng.randf() < 0.4: g.buy("beer")
			if g.can_buy("lime") and g.cash > g.price("lime") * 2 and g.drunk > g.blackout_at() - 5: g.buy("lime")
			if g.cigs == 0 and g.drunk < g.blackout_at() - 5 and g.cash > g.price("smokes") * 2: g.buy("smokes")
			if skill > 0 and g.guest.size() > 0 and not g.guest.done:
				var d := g.guest_deal()
				var want: bool = { "duck": g.spins >= 3 and g.fed < 3, "head": true, "horse": true, "gnome": g.cash > g.guest.n * 1.5, "lion": g.trinkets.size() >= 3, "bull": true, "elephant": g.drunk <= 3 }[g.guest.id]
				if d[2] and want: g.take_deal()
			g.bet_lost()
			g.spin()
			var r := g.settle()
			if r.has("again"): g.free_reel(r.again); r = g.settle(r.again)
			g.guest_due()
			for i in 12: g.tick(1.0)
			while r.total == 0 and g.cigs > 0 and (g.drunk < g.blackout_at() - 3 or g.free_smokes > 0) and g.near_miss() >= 0:
				var c := g.near_miss()
				g.smoke_reel(c); g.note("smoke"); r = g.settle(c)
			if r.total > 0: wins += 1
			spun += 1
		if tables: card_table(g) # short at the end of the night: try the cards
		while g.cash < g.debt and g.bottles.size() > 0: g.sell_bottle()
		if g.cash < g.debt and shop:
			for t in g.trinkets.duplicate():
				if g.cash < g.debt: g.sell_item(t)
		if g.cash < g.debt:
			if not beg or not g.can_beg(): return g
			begged += 1; g.beg(); g.end_night(); continue
		g.pay(g.debt); g.cash += g.tip(); g.end_night()
		if shop and skill > 1 and g.trinkets.size() >= g.slots():
			# throw out something that is in no combo
			for t in g.trinkets.duplicate():
				if g.trinkets.size() >= g.slots() and not g.combos().any(func(c): return Rules.COMBOS[c][1] == t or Rules.COMBOS[c][2] == t): g.sell_item(t)
		if shop and g.trinkets.size() < g.slots():
			var of := g.offers()
			var ch: String = of[0]
			if skill > 1:
				for o in of:
					if g.finishes(o).size() > 0: ch = o
			g.gain(ch)
	return g
## cards: 0 = never goes to the fortune teller, 1 = always takes the open card, 2 = takes it only if it is good, 3 = always a closed one
var cards := 0
## Blackjack with the plain strategy, only while you are short and only as much as is missing.
var tables := false
func card_table(g: Rules) -> void:
	while g.cards_open() and g.cash < g.debt and g.hands > 0 and g.cash >= 1:
		if not g.bj_deal(maxf(1.0, g.debt - g.cash)): # the table takes at most bj_max()
			return
		while not g.bj_over():
			var t: Array = Rules.bj_total(g.bj_you)
			var up: int = g.bj_dealer[0] % 13
			var u := 11 if up == 0 else mini(10, up + 1)
			if g.bj_can_double() and not t[1] and (t[0] == 11 or t[0] == 10 and u <= 9):
				g.bj_double()
				break
			var hit: bool = t[0] <= 11 or (not t[1] and t[0] < 17 and not (t[0] >= 13 and u <= 6) and not (t[0] == 12 and u >= 4 and u <= 6)) or (t[1] and (t[0] <= 17 or t[0] == 18 and u >= 9))
			if not hit:
				break
			g.bj_hit()
		g.bj_dealer_play()
		g.bj_end()
const GOOD := ["justice", "chariot", "tower", "fortune", "strength", "priestess", "fool"]
func ask_her(g: Rules) -> void:
	for again in 3:
		var p := g.card_price()
		g.cash -= p
		var d := g.deal_cards()
		var c: String = only if only != "" else (d[0] if cards == 1 or cards == 2 and GOOD.has(d[0]) else d[1])
		g.take_card(c, p)
		if c != "fool" or only != "": return
var only := ""
var wins := 0
var begged := 0
var beg := true
var last := 5
var spun := 0
func score(N: int, f: Callable) -> Array:
	var d := [0, 0, 0, 0, 0, 0, 0]
	for i in N: d[f.call(i).night] += 1
	return d
func _init() -> void:
	var a := OS.get_cmdline_user_args()
	var mode: String = a[0]; var part := int(a[1]); var parts := int(a[2])
	if mode == "combos":
		# what each combo is worth when you own both halves on night 1
		last = 40
		for c in Rules.COMBOS:
			var won := 0
			var ns := []
			for i in 250:
				var q := run(i, 0, {}, "regular", Rules.COMBOS[c][1] + "+" + Rules.COMBOS[c][2], false, 1)
				won += int(q.night > 5); ns.append(q.night)
			ns.sort()
			print("combo %-20s past5 %d%%  night 50%%:%d 90%%:%d" % [Rules.COMBOS[c][0], won * 100 / 250, ns[125], ns[225]])
	elif mode == "endless":
		last = 40
		for sk in [1, 2]:
			var nights := []
			var best := []
			for i in 300:
				var q := run(i, 0, {}, "regular", "", true, sk)
				nights.append(q.night); best.append(q.stats.best)
			nights.sort(); best.sort()
			print("skill %d  night reached 50%%:%d 75%%:%d 90%%:%d 99%%:%d max:%d   best win 50%%:%s 75%%:%s 90%%:%s 99%%:%s max:%s  past5 %d%%" % [sk, nights[150], nights[225], nights[270], nights[297], nights[299], Hud.money(best[150]), Hud.money(best[225]), Hud.money(best[270]), Hud.money(best[297]), Hud.money(best[299]), nights.filter(func(n): return n > 5).size() / 3])
	elif mode == "cards":
		for c in [0, 1, 2, 3]:
			cards = c
			print("cards %d  lost n1-5/won: %s" % [c, score(1500, func(s): return run(s, 0, {}, "regular", "", true, 1)).slice(1).map(func(v): return "%d%%" % (100 * v / 1500))])
		cards = 1
		for c in Rules.DECK:
			only = c
			var q := score(1200, func(s): return run(s, 0, {}, "regular", "", true, 1))
			print("only %-10s past n3 %d%%  won %d%%" % [c, 100 * (q[4] + q[5] + q[6]) / 1200, 100 * q[6] / 1200])
	elif mode == "tables":
		for sk in [0, 1, 2]:
			for tb in [false, true]:
				tables = tb
				print("skill %d %s  lost n1-5/won: %s" % [sk, "with cards " if tb else "no cards   ", score(900, func(s): return run(s, 0, {}, "regular", "", true, sk)).slice(1).map(func(v): return "%d%%" % (100 * v / 900))])
	elif mode == "skill":
		for sk in [0, 1, 2]:
			wins = 0; spun = 0
			var c := [[0, {}], [4, { "cash": 1, "smokes": 1, "health": 1, "slots": 1, "haggle": 1 }]]
			for x in c:
				print("skill %d level %d  lost n1-5/won: %s  spins that win %d%%" % [sk, x[0], score(900, func(s): return run(s, x[0], x[1], "regular", "", true, sk)).slice(1).map(func(v): return "%d%%" % (100 * v / 900)), 100 * wins / maxi(1, spun)])
	elif mode == "items":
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
	print("deals taken ", begged); quit()
