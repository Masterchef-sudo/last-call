extends SceneTree
# Balance bot. args: mode (items | runs | skill | combos | endless | cards | tables) part parts
## skill: 0 = never touches tools, guests or the still. 1 = plays sensibly.
func run(sd: int, lv := 0, pk := {}, kit := "regular", give := "", shop := true, skill := 1) -> Rules:
	var g := Rules.new()
	g.setup(lv, pk, kit)
	g.rng.seed = sd
	if give != "":
		for x in give.split("+"): g.gain(x)
	while g.night <= last:
		g.start_night()
		if g.night >= Rules.STILL_NIGHT and not g.uncovered.has("still"): g.uncovered.append("still")
		if g.night == 2: g.uncovered.append("table")
		if g.night == 3: g.uncovered.append("cards")
		if g.reading: g.take_fate(choose_fate(g))
		if skill > 0 and g.night > 1: people(g, true)
		if tables == 2: play_tables(g, false)
		var guard := 0
		while g.spins > 0 and guard < 120:
			guard += 1
			var rich := g.night > 1 or g.cash > g.debt
			while g.spins >= 3 and g.cash >= g.feed_cost() and g.pledge <= 0 and rich and g.feed_cost() < maxf(12.0, g.debt / (2.5 if skill > 0 else 5.0)): g.feed()
			if shop and g.pledge <= 0 and g.trinkets.size() < g.slots():
				for t in g.stock.duplicate():
					if skill > 1 and g.trinkets.size() >= 3 and g.finishes(t).is_empty() and g.trinkets.size() + 2 > g.slots(): continue
					if g.cash > g.item_price(t) * 1.6 and g.spins >= 3 and g.trinkets.size() < g.slots() and (g.night > 1 or g.cash > g.debt + g.item_price(t)): g.buy_item(t)
			var go := true
			while go and g.next_mult < 2.0:
				go = false
				if skill > 0 and g.bottles.size() > 1 and g.slosh == 0 and g.spins >= 4: g.pour_bottle()
				elif g.bottles.size() > 0 and g.drunk + 4 < g.blackout_at(): g.drink_bottle(); go = true
				elif g.can_buy("vodka") and g.drunk + 2 < g.blackout_at() and g.cash > g.price("vodka") * 4: g.buy("vodka"); go = true
			while g.can_buy("beer") and g.drunk + 1 < g.blackout_at() and g.cash > g.price("beer") * 3.0 and g.rng.randf() < 0.4: g.buy("beer")
			if g.can_buy("lime") and g.cash > g.price("lime") * 2 and g.drunk > g.blackout_at() - 5: g.buy("lime")
			if g.cigs == 0 and g.drunk < g.blackout_at() - 5 and g.cash > g.price("smokes") * 2: g.buy("smokes")
			if skill > 0 and g.night > 1: people(g, false)
			if g.debt > 0 and g.cash >= g.debt * 1.1 and g.spins >= 3 and pledging: # pays early and takes Vince's bet
				g.pay(g.debt); paid_early += 1
				if g.can_pledge(): g.pledge = g.pledge_target()
			safe += int(g.debt <= 0 and g.pledge <= 0); shown += int(g.pledge > 0 and g.cash >= g.pledge)
			g.spin()
			var r := g.settle()
			if r.has("again"): g.free_reel(r.again); r = g.settle(r.again)
			for i in 12: g.tick(1.0)
			while r.total == 0 and g.cigs > 0 and (g.drunk < g.blackout_at() - 3 or g.free_smokes > 0) and g.near_miss() >= 0:
				var c := g.near_miss()
				g.smoke_reel(c); g.note("smoke"); r = g.settle(c)
			if r.total > 0: wins += 1
			spun += 1
			if g.spins == 0 and tables > 0 and g.cash < g.debt: play_tables(g, true) # short at the end of the night: the tables may help, and bring spins
		if g.cash < g.debt and shop:
			for t in g.trinkets.duplicate():
				if g.cash < g.debt: g.sell_item(t)
		if g.cash < g.debt:
			if not beg or not g.can_beg(): return g
			begged += 1; g.beg(); g.end_night(); continue
		if g.debt > 0: g.pay(g.debt)
		var show := g.pledge_end()
		if show != 0: pledges[1 if show > 0 else 0] += 1
		g.cash += g.tip(); g.end_night()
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
## tables: 0 = never, 1 = only when the spins are gone and money is missing, 2 = goes there every night for the two spins
var tables := 1
## Blackjack with the plain strategy.
func one_hand(g: Rules, b: float) -> void:
	if not g.bj_deal(b): # the table takes at most bj_max()
		g.hands = 0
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
	var r := g.bj_end()
	tab += r.back + r.bonus - r.bet
const GOOD := ["chariot", "justice", "strength", "fortune", "tower", "moon", "death", "magician", "empress", "hermit"]
## The one that helps most, as far as this bot knows. `only` = always this one, "random" = the first one.
func choose_fate(g: Rules) -> String:
	if only != "" and only != "random":
		return only
	var d: Array = g.fates
	if only == "random":
		return d[0]
	for k in GOOD:
		if d.has(k) and not (k == "justice" and tables == 2) and not (k == "fortune" and tables == 0):
			return k
	return d[0]
## start = true: the night begins, the deals that need time come first.
func people(g: Rules, start: bool) -> void:
	if start and g.job_open("gambler") and g.job("gambler")[2] and g.offer in ["lines", "streak", "hat"] and g.cash > g.stake() * 2.0: g.take_job("gambler")
	if not g.met.has("smuggler") and g.job_open("smuggler") and g.job("smuggler")[2] and g.cash > g.box_price() * 2.0: g.take_job("smuggler")
	if not g.met.has("lender") and g.job_open("lender") and g.job("lender")[2] and g.spins >= 6 and g.fed < 3 and g.cash < g.feed_cost(): g.take_job("lender")
## short = true: only while money is missing, and only as much as is missing.
func play_tables(g: Rules, short: bool) -> void:
	while g.roulette_open() and g.balls > 0 and g.cash >= 1 and not g.passed:
		if short and (g.cash >= g.debt or g.spins > 0): break
		if not short and g.first_win.has("roulette"): break
		var b := minf(g.cash, minf(g.table_max(), maxf(g.chip(1), g.debt - g.cash) if short else g.chip(1)))
		if not short and g.cash < b * 3.0: break
		g.balls -= 1
		g.cash -= b
		g.staked = b
		var r := g.ball_result({ "red": b }, g.rng.randi_range(0, 36))
		g.staked = 0.0
		g.ball_pay(r)
		tab += r.back + r.bonus - b
	while g.cards_open() and g.hands > 0 and g.cash >= 1 and not g.passed:
		if short and (g.cash >= g.debt or g.spins > 0): break
		if not short and g.first_win.has("cards"): break
		var b := maxf(g.bj_chip(1), g.debt - g.cash) if short else g.bj_chip(1)
		if not short and g.cash < b * 3.0: break
		one_hand(g, b)
var tab := 0.0
var pledging := false
var pledges := [0, 0]
var paid_early := 0
var safe := 0
var shown := 0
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
	if a.size() < 3:
		print("usage: godot --headless --path . -s res://scripts/sim.gd -- <mode> <part> <parts>")
		quit(1)
		return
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
	elif mode == "cards": # one card every night, the bot that takes the best, and the bot that takes any
		for c in ["", "random"] + Rules.FATES.keys():
			only = c
			var q := score(1200, func(s): return run(s, 0, {}, "regular", "", true, 1))
			print("card %-10s lost n1-5/won: %s" % [c if c != "" else "(best)", q.slice(1).map(func(v): return "%d%%" % (100 * v / 1200))])
	elif mode == "tables":
		for sk in [0, 1, 2]:
			for tb in [0, 1, 2]:
				tables = tb
				print("skill %d tables %s  lost n1-5/won: %s" % [sk, ["never     ", "when short", "every night"][tb], score(900, func(s): return run(s, 0, {}, "regular", "", true, sk)).slice(1).map(func(v): return "%d%%" % (100 * v / 900))])
	elif mode == "big": # 10000 games of one player: part = skill, parts = tables. The numbers in docs/TESTS_2.3.md
		tables = parts
		var n := 10000
		var q := score(n, func(s): return run(s, 0, {}, "regular", "", true, part))
		var k: float = float(q[6]) / n
		print("skill %d tables %d  %d games  lost n1-5/key: %s  +-%.2f" % [part, parts, n, q.slice(1).map(func(v): return "%.1f%%" % (100.0 * v / n)), 100.0 * sqrt(k * (1.0 - k) / n)])
	elif mode == "pledge": # Vince's bet: never, always
		for sk in [0, 1, 2]:
			for pl in [false, true]:
				tables = 2; pledging = pl; pledges = [0, 0]; spun = 0; paid_early = 0
				var q := score(900, func(s): return run(s, 0, {}, "regular", "", true, sk))
				print("skill %d bet %s  lost n1-5/won: %s   bets won %d%% of %d" % [sk, pl, q.slice(1).map(func(v): return "%d%%" % (100 * v / 900)), 100 * pledges[1] / maxi(1, pledges[0] + pledges[1]), pledges[0] + pledges[1]])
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
