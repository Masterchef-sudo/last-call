extends SceneTree
## Does everything do what its text says? 33 items, 17 combos, 10 cards, 3 jobs, 6 bets, Vince's bet, the tables, 6 characters, 10 upgrades.
## Without graphics, a few seconds:  godot --headless --path . -s res://tools/tests/rules_all.gd
const L := Rules.LEMON
const K := Rules.SMOKES
const B := Rules.BOTTLE
const BAR := Rules.BULL
const S := Rules.SEVEN
const RAT := Rules.RAT
const HAT := Rules.HAT
const DUCK := Rules.DUCK
const WATCH := Rules.WATCH
var good := 0
var bad := 0

func ok(what: String, yes: bool, why = "") -> void:
	if yes: good += 1
	else: bad += 1
	print("PASS " if yes else "FAIL ", what, "" if yes else "  %s" % [why])

## Night 6: no roof over the wins. Nothing special going on.
func fresh(items := [], night := 6, who := "regular", perks := {}) -> Rules:
	var g := Rules.new()
	g.setup(0, perks, who)
	g.rng.seed = 11
	g.night = night
	g.uncovered = ["still", "table", "cards"]
	g.start_night()
	g.event = ""
	g.reading = false
	g.wager = {}
	g.trinkets = items.duplicate()
	g.cash = 1000.0
	g.jackpot = 0.0
	g.next_mult = 1.0
	g.spins = 5
	g.debt = g.debt_for(night)
	clean(g)
	return g

func clean(g: Rules) -> void:
	g.paid = {}
	g.paid_rats = {}
	g.paid_sum = 0.0
	g.paid_ducks = 0
	g.paid_jackpot = false
	g.lemon_now = g.lemon_up

## A picture on the drums that wins nothing, then `sym` on `cells` ([reel, row]).
func grid(g: Rules, sym := -1, cells := []) -> void:
	g.grid = []
	for c in 5:
		g.grid.append(([L, K, B] if c % 2 == 0 else [BAR, WATCH, K]).duplicate())
	for c in 5:
		if c % 2 == 1: g.grid[c] = [BAR, S, K]
	for x in cells:
		g.grid[x[0]][x[1]] = sym

func row(n: int, r := 1) -> Array:
	return range(n).map(func(c): return [c, r])

## What one win with these items pays: `sym` n times in one row.
func win(items: Array, sym: int, n: int, r := 1, before := Callable()) -> float:
	var g := fresh(items)
	if before.is_valid(): before.call(g)
	grid(g, sym, row(n, r))
	return g.settle().total

func about(a: float, b: float, off := 1.0) -> bool:
	return absf(a - b) <= off

func share(items: Array, sym: int, event := "") -> float:
	var g := fresh(items)
	g.event = event
	var n := 0
	for i in 60000:
		if g.roll() == sym: n += 1
	return n / 60000.0

func items() -> void:
	var plain := win([], L, 5)
	ok("a picture with no line pays nothing", (func(): var g := fresh(); grid(g); return g.settle().total).call() == 0.0)
	ok("5 lemons pay $24", plain == 24.0, plain)
	ok("LEMON: lemon lines x2", win(["wedge"], L, 5) == 48.0, win(["wedge"], L, 5))
	ok("LEMON: other lines stay", win(["wedge"], B, 5) == win([], B, 5))
	var g := fresh(["jug"])
	for i in 2:
		clean(g)
		grid(g, L, row(5))
		g.settle()
	clean(g); grid(g, L, row(3)); g.lemon_now = g.lemon_up
	var j: float = g.settle().total
	ok("LEMONADE JUG: 2 lemon lines = lemons pay $1 more", j == 3.0, j)
	g = fresh(["poison"]); grid(g, RAT, row(3)); var r := g.settle()
	ok("DRAIN CLEANER: 3 rats pay, nothing is stolen", r.total == 25.0 and r.stolen == 0.0, [r.total, r.stolen])
	g = fresh(["trap"]); grid(g, RAT, [[0, 0], [3, 2]]); r = g.settle()
	ok("MOUSETRAP: every rat pays $2", r.extra == 4.0, r.extra)
	g = fresh(["cheese"]); grid(g, B, row(4)); g.grid[1][1] = RAT; r = g.settle()
	ok("CHEESE BOX: a rat fits the line, half pay", r.total == Rules.PAY[B] * 3.0 / 2.0 and r.stolen == 0.0, r.total)
	var bent := [[0, 0], [1, 1], [2, 2], [3, 1], [4, 0]]
	g = fresh(["bull"]); grid(g, B, bent); var x: float = g.settle().total
	g = fresh(); grid(g, B, bent)
	ok("BRASS BULL: bent lines x2", x == g.settle().total * 2.0 and win(["bull"], B, 5) == win([], B, 5), x)
	ok("MARBLE HEAD: the middle line x2, not the top one", win(["bust"], B, 5) == win([], B, 5) * 2.0 and win(["bust"], B, 5, 0) == win([], B, 5, 0), win(["bust"], B, 5))
	ok("LION HEAD: BAR lines x3", win(["lion"], BAR, 5) == win([], BAR, 5) * 3.0)
	for t in [["nag", S, 4.0, "LUCKY HORSE: 4x more sevens"], ["lens", HAT, 2.0, "MAGNIFYING GLASS: 2x more wilds"], ["bread", DUCK, 2.0, "OLD CROISSANT: 2x more ducks"]]:
		var a := share([], t[1]); var b := share([t[0]], t[1])
		ok(t[3], b / a > t[2] * 0.82 and b / a < t[2] * 1.12, "%.3f -> %.3f = x%.2f" % [a, b, b / a])
	g = fresh(["goblet"]); g.cash = 1e9; g.buy("beer")
	ok("BIG CUP: a beer gives 2 spins", g.spins == 7, g.spins)
	ok("IRON LIVER: the glass holds 5 more", fresh(["duck"]).blackout_at() == fresh().blackout_at() + 5)
	g = fresh(["duck"]); g.drunk = 17; g.sell_item("duck")
	ok("IRON LIVER sold with 17 in the glass: the glass does not run over", g.drunk <= g.blackout_at() and (g.drunk < g.blackout_at() or g.passed), "the glass shows %d / %d and you are awake" % [g.drunk, g.blackout_at()])
	g = fresh(["cake"]); var c := []
	for i in 3: clean(g); grid(g, L, row(5)); c.append(g.settle().total)
	ok("BIRTHDAY CAKE: the first 2 wins +1x", c == [48.0, 48.0, 24.0], c)
	g = fresh(["ashtray"], 1); g.start_night(); g.trinkets = ["ashtray"]; g.start_night(); g.cigs = 5; g.drunk = 0
	for i in 4: g.smoke_reel(0)
	ok("ASHTRAY: 3 smokes do not hurt, the 4th does", g.drunk == 1, g.drunk)
	g = fresh(["lighter"]); g.cigs = 3; g.smoke_reel(0); g.smoke_reel(1)
	ok("LUCKY LIGHTER: every smoke +1x", g.next_mult == 3.0, g.next_mult)
	g = fresh(["glasses"]); var again := 0
	for i in 4:
		clean(g); grid(g, S, [[0, 1], [1, 1], [3, 1]]); again += int(g.settle().has("again"))
	ok("OLD GLASSES: twice a night", again == 2, again)
	g = fresh(["bucket"]); grid(g); ok("TIP BUCKET: a lost spin pays $3", g.settle().extra == 3.0)
	g = fresh(["bulb"]); var free := 0
	for i in 4:
		var was := g.spins; clean(g); grid(g); g.settle(); free += g.spins - was
	ok("LIGHT BULB: the first 2 lost spins are free", free == 2, free)
	g = fresh(["boombox"]); c = []
	for i in 9: clean(g); grid(g, L, row(5)); c.append(g.settle().total / 24.0)
	ok("BOOMBOX: +0.5x for each win in a row, up to +3x", c == [1.0, 1.5, 2.0, 2.5, 3.0, 3.5, 4.0, 4.0, 4.0], c)
	g = fresh(["tape"]); c = []
	for i in 2: clean(g); grid(g, L, row(5)); c.append(g.settle().total)
	ok("OLD TAPE: the same picture again +1.5x", c == [24.0, 60.0], c)
	ok("GARDEN GNOME: +10% for every item", about(win(["gnome", "trap", "can"], S, 5), win([], S, 5) * 1.3), win(["gnome", "trap", "can"], S, 5))
	for i in [[3, 24.0], [1, 96.0], [0, 96.0]]:
		x = win(["alarm"], L, 5, 1, func(q): q.spins = i[0])
		ok("ALARM CLOCK: %d spins left after this one" % i[0], x == i[1], x)
	g = fresh(["watch"]); g.start_night()
	ok("STOPPED WATCH: +4 spins every night", g.spins == Rules.BASE_SPINS + Rules.LATER_SPINS + 4, g.spins)
	g = fresh(["cheat"]); var lost := 0; g.spin_no = 0
	for i in 60:
		g.spins = 9; g.spin()
		if g.spin_no % 3 == 0 and g.settle().total <= 0.0: lost += 1
	ok("CHEAT CODE: every 3rd spin wins", lost == 0, "%d of 20 lost" % lost)
	g = fresh(["pot"]); var t1 := g.drip_time(); g.start_night()
	ok("SECOND POT: 2x faster, 2 more bottles", t1 == fresh().drip_time() / 2.0 and g.mash == 5, [t1, g.mash])
	g = fresh(); g.gain("can"); var b0 := g.bottles.size(); g.start_night()
	ok("JERRYCAN: +1 bottle now and every night", b0 == 1 and g.bottles.size() == 2, [b0, g.bottles.size()])
	g = fresh(["can"], 1); g.uncovered = []
	ok("JERRYCAN is not sold before you can take a bottle", (func():
		var q := fresh([], 1); q.uncovered = []
		for i in 3000:
			if q._roll_item([]) == "can": return false
		return true).call(), "on night 1 it fills a shelf that stays under the sheet until night 4")
	g = fresh(["apple"]); g.drunk = 11; g.end_night(); g.start_night()
	ok("AN APPLE: 11 out of the glass, empty = first win +2x", g.drunk == 0 and g.next_mult == 3.0, [g.drunk, g.next_mult])
	g = fresh(); g.drunk = 7; g.gain("medkit")
	ok("FIRST AID BOX: glass -3 now", g.drunk == 4)
	g = fresh(["chest"]); g.cash = 100.0; g.end_night()
	ok("SMALL CHEST: +35% money", g.cash == 135.0, g.cash)
	ok("TAX BOOK: debt -20%", about(fresh(["book"]).debt_for(6), fresh().debt_for(6) * 0.8))
	ok("TAX BOOK does not make the biggest win smaller", fresh(["book"], 3).limit() >= fresh([], 3).limit(), "max win on night 3: %s with the book, %s without" % [fresh(["book"], 3).limit(), fresh([], 3).limit()])
	g = fresh(["elephant"]); g.cash = 0.0; g.bj_bet = 100.0; g.bj_you = [9, 22, 35]; g.bj_dealer = [9, 22]
	ok("LUCKY ELEPHANT: 30% of a lost hand", g.bj_end().elephant == 30.0 and g.cash == 30.0, g.cash)
	var two := row(5) + row(5, 0)
	g = fresh(["stallion"]); grid(g, B, two); x = g.settle().total
	g = fresh(); grid(g, B, two)
	ok("WHITE HORSE: 2 lines x2", x == g.settle().total * 2.0, x)
	# with the elephant a bet on red AND black can not lose money
	var gain := 0.0
	g = fresh(["elephant"])
	for n in 37:
		var r2 := g.ball_result({ "red": 100.0, "black": 100.0 }, n)
		gain += r2.back + r2.bonus + r2.elephant - 200.0
	ok("LUCKY ELEPHANT: red and black together do not win", gain < 0.0, "%.1f%% on average" % (gain / 74.0))
	ok("LUCKY ELEPHANT: 30% of a lost ball", g.ball_result({ "red": 100.0, "7": 100.0 }, 0).elephant == 60.0 and g.ball_result({ "red": 100.0, "7": 100.0 }, 1).elephant == 0.0)

func combos() -> void:
	ok("17 combos, both items exist", Rules.COMBOS.size() == 17 and Rules.COMBOS.values().all(func(c): return Rules.TRINKETS.has(c[1]) and Rules.TRINKETS.has(c[2])))
	# [combo, picture, what is set before, how many times bigger]
	var none := func(_g): pass
	for t in [
		["farm", RAT, func(g): g.grid[3][2] = RAT, pow(1.8, 1)], ["tycoon", L, func(g): g.lemon_up = 10; g.lemon_now = 0, 2.1], ["herd", BAR, none, 5.0], ["derby", S, none, 15.0],
		["mix", B, func(g): g.streak = 2, pow(1.4, 3)], ["late", B, func(g): g.spins = 3, 5.0], ["late", B, func(g): g.spins = 4, 1.0], ["chain", B, func(g): g.smokes_tonight = 3, 4.0], ["pro", B, func(g): g.drunk = 4, 2.0],
		["boot", B, func(g): g.bottles = [[0, 0], [0, 0]], 2.25], ["hack", B, func(g): g.sure_win = true, 10.0], ["bake", B, func(g): g.grid[4][0] = DUCK; g.grid[3][2] = DUCK, 2.56], ["tax", B, none, 6.0],
		["eyes", B, func(g): g.grid[1][1] = HAT, 1.7], ["doc", B, none, 5.0], ["doc", B, func(g): g.drunk = 4, 1.0], ["clean", B, func(g): g.dry = 2, 11.0], ["pal", B, none, 1.44]]:
		var c: Array = Rules.COMBOS[t[0]]
		var g := fresh([c[1], c[2]])
		var sym: int = B if t[1] == RAT else t[1]
		grid(g, sym, row(5))
		t[2].call(g)
		var r := g.settle()
		var x := 1.0
		for q in r.combos:
			if q[0] == c[0]: x = q[1]
		ok("combo %s: %s" % [c[0], c[3]], about(x, t[3], 0.01), "x%.2f, should be x%.2f" % [x, t[3]])
	var g := fresh(["bull", "bust"]); grid(g, B, row(5) + row(5, 0) + row(5, 2))
	var r := g.settle()
	ok("combo CROSSFIRE: x2 for every extra line", r.combos.size() == 1 and r.combos[0][1] == pow(2.0, r.n_lines - 1), [r.combos, r.n_lines])

func cards() -> void:
	for id in Rules.FATES:
		var g := fresh()
		g.drunk = 4; g.debt = 1000.0; g.cash = 100.0; g.cigs = 1; g.free_smokes = 0; g.reading = true; g.fates = [id]
		var sp := g.spins
		g.take_fate(id)
		var yes: bool = {
			"magician": g.cigs == 6 and g.free_smokes == 3, "empress": g.drunk == 0, "chariot": g.spins == sp + 3, "strength": true, "moon": true, "hermit": g.spins == sp - 2,
			"justice": g.debt == 800.0 and not g.roulette_open() and not g.cards_open(), "death": g.drunk == 8 and g.next_mult == 6.0, "tower": g.spins == sp + 5 and g.debt == 1200.0,
			"fortune": g.balls == 8 and g.hands == 8 and g.spins == sp - 1 and g.table_max() >= fresh([], 6).debt_for(6) * 2.0 }[id]
		ok("card %s: %s" % [Rules.FATES[id][0], Rules.FATES[id][1]], yes and g.event == id and not g.reading and g.opened.owed == g.debt, [g.spins, g.debt, g.drunk])
		ok("card %s has a picture" % id, ResourceLoader.exists("res://assets/tarot/%s.jpg" % id))
	for t in [["strength", 30.0, 1.0], ["moon", 34.0, 1.0], ["hermit", 48.0, 0.0]]:
		var g := fresh(); g.take_fate(t[0]); grid(g, L, row(5))
		var x: float = g.settle().total
		ok("card %s: 5 lemons pay %s" % [t[0], t[1]], x == t[1], x)
	ok("THE MOON: more rats", share([], RAT, "moon") > share([], RAT) * 1.5)
	var g := fresh(); g.drunk = g.blackout_at() - 1; g.take_fate("death")
	ok("DEATH does not knock you out", g.drunk == g.blackout_at() - 1 and not g.passed)
	for n in [1, 2, 3, 9]:
		var bad_ := 0
		var seen := {}
		g = fresh([], n)
		g.drunk = 0
		for i in 400:
			var f := g.deal_fates()
			if f.size() != (0 if n == 1 else 3): bad_ += 1
			for x in f:
				seen[x] = true
				if f.count(x) > 1 or Rules.FATES[x][2] > n or x == "empress": bad_ += 1
		ok("night %d: %s different cards that can be used" % [n, "no" if n == 1 else "3"], bad_ == 0 and (n < 3 or seen.size() == 9), [bad_, seen.size()])

func people() -> void:
	for id in Rules.PEOPLE:
		var g := fresh()
		g.cash = 1e9
		var d := g.job(id)
		ok("%s: the deal can be made" % Rules.PEOPLE[id][0], d[2] and d[0] != "" and d[1] != "", d)
		var was := [g.cash, g.debt, g.trinkets.size()]
		var n: float = { "lender": g.loan(), "gambler": g.stake(), "smuggler": g.box_price() }[id]
		g.take_job(id)
		var yes: bool = { "lender": g.cash == was[0] + n and g.debt == was[1] + ceilf(n * 1.4), "gambler": g.cash == was[0] - n and g.wager.get("n", 0.0) == n, "smuggler": g.cash == was[0] - n and g.trinkets.size() == 1 and g.box == "" }[id]
		ok("%s: you get what he says, once a night" % Rules.PEOPLE[id][0], yes and g.met == [id])
		g = fresh(["trap", "can"])
		g.cash = 0.0; g.spins = 0; g.debt = 0.0
		d = g.job(id)
		ok("%s: a reason when you can not" % Rules.PEOPLE[id][0], not d[2] and d[3] != "", d)
	var g := fresh()
	g.add_drunk(40)
	ok("THE LENDER to a sleeping man: the right reason", not "owe nothing" in g.job("lender")[3], g.job("lender")[3])
	for b in Rules.BETS:
		g = fresh(); g.offer = b; g.take_job("gambler"); g.cash = 0.0
		var n: float = g.wager.n
		for i in Rules.BETS[b][1]: g.note(b, i + 1 if b == "streak" else 1)
		g.note(b, 9)
		ok("bet \"%s\" pays 3 times, once" % Rules.BETS[b][0], g.wager.won and g.cash == n * 3.0, g.cash)
	# a bet must be possible when you take it
	g = fresh(); g.offer = "red"; g.balls = 0
	ok("no bet on the roulette when no ball is left", not g.job("gambler")[2], "he takes your money for \"%s\" with 0 balls left" % Rules.BETS.red[0])
	g = fresh(); g.offer = "cards"; g.hands = 1
	ok("no bet on 2 hands of blackjack with 1 hand left", not g.job("gambler")[2], "he takes the money")
	for n in [2, 3, 6]:
		var seen := {}
		g = fresh([], n)
		for i in 300:
			g.new_offer(); seen[g.offer] = true
		ok("night %d: his bets can be done" % n, seen.keys().all(func(x): return Rules.BETS.has(x) and Rules.BETS[x][2] <= n), seen.keys())
	g = fresh(); g.offer = "red"; g.take_fate("justice")
	ok("JUSTICE: he does not bet on closed tables", not g.offer in ["red", "cards"], g.offer)

func tables() -> void:
	var g := fresh([], 3)
	ok("limits: half the debt on night 3, all of it on night 4", fresh([], 3).table_max() == 1000.0 and fresh([], 4).table_max() == 17000.0, [g.table_max(), fresh([], 4).table_max()])
	g = fresh([], 7); g.cash = 1e12
	ok("after night 5 the table takes all you have", g.table_max() == 1e12, g.table_max())
	for n in range(1, 12):
		g = fresh([], n); g.cash = g.debt
		if not (g.chip(0) >= 1.0 and g.chip(0) < g.chip(1) and g.chip(1) < g.chip(2) and g.chip(2) <= g.table_max() and g.bj_chip(0) <= g.bj_chip(1) and g.bj_chip(1) <= g.bj_chip(2)):
			ok("chips of night %d" % n, false, [g.chip(0), g.chip(1), g.chip(2), g.table_max(), g.bj_chip(0), g.bj_chip(1), g.bj_chip(2)])
	g = fresh([], 3); g.cash = 0.0
	var small := g.ball_pay(g.ball_result({ "red": g.chip(0) }, 1))
	var one := g.ball_pay(g.ball_result({ "red": g.chip(1) }, 1))
	var two := g.ball_pay(g.ball_result({ "red": g.chip(1) }, 1))
	ok("first real win at the roulette: +2 spins, a small chip does not count, the second does not either", small.spins == 0 and one.spins == 2 and two.spins == 0 and g.spins == 7, [small.spins, one.spins, two.spins, g.spins])
	g = fresh([], 3)
	ok("red and black together bring no spins", g.ball_pay(g.ball_result({ "red": 100.0, "black": 100.0 }, 1)).spins == 0)
	g = fresh([], 3); g.cash = 0.0; g.next_mult = 4.0
	var r := g.ball_pay(g.ball_result({ "red": 100.0 }, 1))
	ok("next win +3x at the roulette: 100 on red brings 500, once", g.cash == 500.0 and r.bonus == 300.0 and g.next_mult == 1.0, [g.cash, g.next_mult])
	g = fresh([], 3); g.cash = 0.0; g.next_mult = 4.0
	g.ball_pay(g.ball_result({ "red": 100.0 }, 0))
	ok("a lost ball keeps the bonus", g.cash == 0.0 and g.next_mult == 4.0)
	g = fresh([], 3); g.cash = 0.0; g.next_mult = 6.0
	ok("the bonus has a roof", g.ball_result({ "7": 850.0 }, 7).bonus == g.debt_for(3) * Rules.LIMIT[2], g.ball_result({ "7": 850.0 }, 7).bonus)
	g = fresh([], 3); g.cash = 0.0; g.next_mult = 3.0; g.bj_bet = g.bj_chip(1); g.bj_you = [9, 22]; g.bj_dealer = [9, 21]
	var bet := g.bj_bet
	var h := g.bj_end()
	ok("blackjack: the bonus and 2 spins", g.cash == bet * 4.0 and h.spins == 2 and g.next_mult == 1.0, [g.cash, bet, h.spins])

func vince() -> void:
	var g := fresh([], 2); g.debt = 0.0; g.cash = 100.0; g.spins = 3
	ok("Vince's bet: 3 times the debt", g.can_pledge() and g.pledge_target() == 660.0, g.pledge_target())
	g.cash = 1000.0
	ok("Vince's bet: a rich man must show half more", g.pledge_target() == 1500.0)
	g.spins = 2; ok("not with 2 spins", not g.can_pledge())
	for rich in [true, false]:
		g = fresh([], 2); g.debt = 0.0; g.pledge = 570.0; g.cash = 570.0 if rich else 569.0
		var won := g.pledge_end(); g.end_night(); g.start_night()
		ok("Vince's bet %s" % ("won: +3 spins tomorrow" if rich else "lost: half is gone"), won == (1 if rich else -1) and g.cash == (570.0 if rich else 284.0) and g.spins == (12 if rich else 9) and g.pledge == 0.0, [g.cash, g.spins])
	g.end_night(); g.start_night()
	ok("only one night", g.spins == 9)
	# what goes over the limit
	g = fresh([], 3); g.fed = 40; g.jackpot = 100.0; grid(g, B, row(5)); var r := g.settle()
	ok("a win over the limit: the rest goes into the jackpot", r.total == g.limit() and g.jackpot > 100.0 and g.jackpot <= g.debt_for(3) * 3.0, [r.total, g.limit(), g.jackpot])

func nights() -> void:
	var g := fresh()
	for k in Rules.KITS:
		g = Rules.new(); g.setup(0, {}, k); g.start_night()
		var yes: bool = { "regular": g.spins == 8, "smoker": g.cigs == 7 and g.has("ashtray") and g.blackout_at() == 12, "fisher": g.still_open() and g.spins == 6, "gambler": g.roulette_open() and g.cash == 30.0 and g.spins == 7, "drunk": g.drunk == 3 and about(g.drunk_mult(), 1.0 + 0.05 * 1.5 * 3, 0.001), "nephew": g.debt == roundf(Rules.DEBTS[0] * 1.25) }[k]
		ok("character %s: %s" % [Rules.KITS[k][0], Rules.KITS[k][1]], yes, [g.cash, g.spins, g.cigs, g.debt])
	var p := {}
	for k in Rules.PERKS: p[k] = Rules.PERKS[k][2].size()
	g = Rules.new(); g.setup(0, p)
	ok("all upgrades count", g.cash == 28.0 and g.cigs == 5 and g.blackout_at() == 17 and g.slots() == 7 and g.reroll_price() == 0.0 and g.offers().size() == 4 and g.item_price("trap") == roundf(9 * 0.64), [g.cash, g.cigs, g.blackout_at(), g.slots(), g.offers().size(), g.item_price("trap")])
	for n in range(1, 13):
		g = fresh([], n, "regular", { "haggle": 3 })
		var cheap := Rules.TRINKETS.keys().filter(func(t): return g.sell_price(t) >= g.item_price(t))
		if cheap.size() > 0: ok("night %d: no item sells for more than it costs" % n, false, [cheap[0], g.item_price(cheap[0]), g.sell_price(cheap[0])])
	ok("items cost about the same part of the debt on nights 4 to 12", range(4, 13).all(func(n): return absf(fresh([], n).item_price("trap") / fresh([], n).debt_for(n) - 0.05) < 0.02), range(4, 13).map(func(n): return snappedf(fresh([], n).item_price("trap") / fresh([], n).debt_for(n), 0.001)))

func _init() -> void:
	items()
	combos()
	cards()
	people()
	tables()
	vince()
	nights()
	print("DONE, passed: %d, failed: %d" % [good, bad])
	quit(1 if bad else 0)
