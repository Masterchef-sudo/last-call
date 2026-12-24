class_name Rules
extends RefCounted
## All game rules and numbers. No visuals here, so it can be tested by a bot.

enum { LEMON, SMOKES, BOTTLE, BULL, SEVEN, RAT, HAT, DUCK, WATCH, CUP }
const NAMES := ["LEMON", "SMOKES", "BOTTLE", "BULL", "SEVEN", "RAT", "HAT", "DUCK", "WATCH", "CUP"]
const PAYING := [LEMON, SMOKES, BOTTLE, BULL, SEVEN, CUP]
const PAY := [4, 7, 11, 20, 60, 0, 0, 0, 0, 150]
const WEIGHT := [6.0, 4.5, 3.2, 2.0, 0.9, 1.5, 0.8, 1.6, 0.6, 0.7]
## The night on which each symbol shows up.
const FROM := [1, 1, 1, 1, 1, 1, 2, 3, 4, 5]
const MAX_MULT := 6.0
## One spin can never pay more than this times the debt of the night.
const LIMIT := [5.0, 2.5, 1.5, 1.2, 1.0]
const RED := [1, 3, 5, 7, 9, 12, 14, 16, 18, 19, 21, 23, 25, 27, 30, 32, 34, 36]
const WHEEL := [0, 32, 15, 19, 4, 21, 2, 25, 17, 34, 6, 27, 13, 36, 11, 30, 8, 23, 10, 5, 24, 16, 33, 1, 20, 14, 31, 9, 22, 18, 29, 7, 28, 12, 35, 3, 26]
const COPY := 0.27
const LINES := [[[0, 0], [1, 0], [2, 0]], [[0, 1], [1, 1], [2, 1]], [[0, 2], [1, 2], [2, 2]], [[0, 0], [1, 1], [2, 2]], [[0, 2], [1, 1], [2, 0]]]
const DEBTS := [24, 130, 560, 2200, 8000]
const LAST_NIGHT := 5
const BASE_SPINS := 8
const PRICE := { "beer": 5, "vodka": 7, "smokes": 6, "cigar": 14, "lime": 7 }

## id: [name, text, rarity]   rarity 0 = common, 1 = rare, 2 = legendary
const TRINKETS := {
	"wedge": ["LEMON", "Lemon lines pay x2.", 0],
	"jug": ["LEMONADE JUG", "Every 2 lemon lines make all lemons pay $1 more, for the whole run.", 1],
	"poison": ["DRAIN CLEANER", "Rat lines pay $25 instead of stealing. Grows with stakes.", 0],
	"trap": ["MOUSETRAP", "Every rat on the reels pays $2. Grows with stakes.", 0],
	"cheese": ["CHEESE BOX", "Rats never steal. They count as hats, but such lines pay half.", 2],
	"bull": ["BRASS BULL", "Diagonal lines pay x2.", 0],
	"bust": ["MARBLE HEAD", "The middle line pays x2.", 0],
	"lion": ["LION HEAD", "Bull lines pay x3.", 0],
	"nag": ["LUCKY NAG", "Sevens show up 3 times as often.", 1],
	"lens": ["MAGNIFIER", "Hats show up twice as often.", 1],
	"bread": ["OLD CROISSANT", "Ducks show up twice as often.", 1],
	"goblet": ["DEEP GOBLET", "Beer gives 2 spins instead of 1.", 1],
	"duck": ["RUBBER LIVER", "You black out much later. Drunk bonus is a bit bigger.", 0],
	"cake": ["BIRTHDAY CAKE", "Your first 2 wins each night pay +1x.", 0],
	"ashtray": ["ASHTRAY", "The first 3 smokes each night do not hurt you.", 0],
	"lighter": ["LUCKY LIGHTER", "Every smoke adds +1x to your next win.", 1],
	"glasses": ["DEAD MAN'S GLASSES", "Once a night, a near miss spins its reel again for free.", 0],
	"bucket": ["TIP BUCKET", "Every losing spin pays $3. Grows with stakes.", 0],
	"bulb": ["BRIGHT IDEA", "The first losing spin each night is given back.", 0],
	"boombox": ["BOOMBOX", "Every win in a row adds +0.5x to the next one. Up to +3x.", 1],
	"tape": ["OLD TAPE", "Win with the same symbol as your last win: +1.5x.", 1],
	"gnome": ["GARDEN GNOME", "All wins pay 10% more for each thing you own.", 1],
	"alarm": ["ALARM CLOCK", "Your last spin of the night pays +3x.", 0],
	"watch": ["STOPPED WATCH", "3 more spins every night.", 2],
	"cheat": ["CHEAT CODE", "Every 4th spin is a sure win.", 2],
	"pot": ["SECOND POT", "The still is twice as fast and makes 2 more bottles.", 0],
	"can": ["JERRYCAN", "Moonshine sells for double.", 0],
	"apple": ["AN APPLE", "+3 health every night. The doctor is furious.", 0],
	"medkit": ["FIRST AID BOX", "If your health hits 0, you wake up with 5. Works once.", 0],
	"chest": ["SMALL CHEST", "Your cash grows 35% overnight.", 0],
	"book": ["TAX BOOK", "Your debts are 20% smaller.", 1],
	"elephant": ["LUCKY ELEPHANT", "Lost roulette bets give back 20%.", 0],
	"stallion": ["THE STALLION", "Two or more lines in one spin pay double.", 1],
}
const RARITY := ["COMMON", "RARE", "LEGENDARY"]
const ITEM_PRICE := [9, 18, 40]

## One of these is active on nights 2 to 5.
const EVENTS := {
	"happy": ["HAPPY HOUR", "drinks and smokes cost half", 2],
	"rats": ["RAT NIGHT", "twice the rats, but all wins pay 40% more", 2],
	"slow": ["SLOW NIGHT", "2 fewer spins, every win gets +1x", 2],
	"sale": ["CLEARANCE", "everything in the suitcase is half price", 2],
	"bday": ["VINCE'S BIRTHDAY", "the debt is 15% smaller", 2],
	"ducks": ["DUCK SEASON", "twice the ducks", 3],
	"table": ["BIG TABLE", "roulette limit is doubled and you get 3 more balls", 3],
	"moon": ["FULL MOON", "the still works 3 times faster", 2],
}
## Dares: [text, first night]
const DARES := {
	"lines": ["Win 2 lines in one spin", 1],
	"streak": ["Win 3 spins in a row", 1],
	"smoke": ["Smoke 3 times tonight", 1],
	"drunk": ["Get to 6 drunk without falling over", 1],
	"early": ["Pay the debt with 3 spins left", 1],
	"dry": ["Buy no drinks tonight", 2],
	"big": ["Win half of tonight's debt in one spin", 1],
	"hat": ["Win a line with a hat in it", 2],
	"red": ["Win a bet at the roulette", 3],
}
## Who you play as. id: [name, text, price in cheese]
const KITS := {
	"regular": ["THE REGULAR", "Nothing special. Vince forgot your name.", 0],
	"fisher": ["THE FISHERMAN", "The still works from night 1. Start with 1 bottle. 2 less spins.", 8],
	"smoker": ["THE SMOKER", "Start with 7 smokes and the ashtray. 2 less health.", 8],
	"drunk": ["THE DRUNK", "Start each night 3 drunk. Drunk bonus is 50% bigger.", 18],
	"gambler": ["THE GAMBLER", "Roulette from night 1. Start with $20 more. 1 less spin.", 14],
	"nephew": ["THE OTHER NEPHEW", "Rats never steal, they pay $2. Debts are 25% bigger.", 24],
}

## Permanent upgrades, bought with cheese between runs. key: [name, text, prices]
const PERKS := {
	"cash": ["DEEP POCKETS", "Start with $6 more", [4, 8, 16]],
	"smokes": ["SMOKER'S FRIEND", "Start with 1 more smoke", [3, 6, 12]],
	"health": ["STRONG LUNGS", "1 more max health", [6, 12, 24]],
	"spins": ["LONG NIGHTS", "1 more spin every night", [18, 45]],
	"slots": ["MORE POCKETS", "Carry 1 more thing", [10, 25]],
	"offers": ["GOOD EYES", "1 more free thing to pick from", [12]],
	"haggle": ["HAGGLER", "Suitcase is 12% cheaper", [6, 12, 20]],
	"reroll": ["PICKY", "1 free new suitcase a night", [8, 18]],
	"limit": ["BLIND EYE", "House limit is 25% higher", [10, 25]],
	"mercy": ["SOFT SPOT", "Short on money? 3 spins, once a run", [30]],
}
const LEVELS := ["", "Debts are 25% bigger", "Drinks and smokes cost 25% more", "1 less spin every night", "More rats on the reels"]
const PIECES := 5

var asc := 0
var perks := {}
var health_max := 10
var streak := 0
var kit := "regular"
var event := ""
var past_events: Array = []
var dare := ""
var dare_done := false
var dare_n := 0
var stock: Array = []
var rerolls := 0
var lemon_up := 0
var last_sym := -1
var wins_tonight := 0
var spin_no := 0
var glasses_used := false
var medkit_used := false
var mercy_used := false
var rat_bank := 0
var stats := { "spins": 0, "best": 0, "smokes": 0, "drinks": 0, "stolen": 0, "dares": 0 }
const SAVE := ["night", "cash", "debt", "spins", "health", "drunk", "cigs", "next_mult", "sure_win", "stake", "still", "trinkets", "bottles", "mash", "asc", "perks", "health_max", "kit", "event", "past_events", "dare", "dare_done", "dare_n", "stock", "rerolls", "lemon_up", "last_sym", "spin_no", "medkit_used", "mercy_used", "total_won", "stats", "free_smokes", "balls", "bought"]
var idea_used := false
var rng := RandomNumberGenerator.new()
var night := 1
var cash := 10
var debt := 24
var spins := BASE_SPINS
var health := 10
var drunk := 0
var cigs := 2
var next_mult := 1.0
var sure_win := false
var dead_spin := false
var stake := 0
var still := 0
var trinkets: Array = []
var bottles: Array = []
var mash := 3
var drip := 0.0
var free_smokes := 0
var cigar_used := false
var lime_used := false
var spun_once := false
var bought := {}
var balls := 5
var limited := false
var total_won := 0
var grid := [[0, 1, 2], [2, 3, 0], [1, 0, 5]]

func perk(k: String) -> int:
	return int(perks.get(k, 0))

## Called once at the start of a run.
func setup(level: int, p: Dictionary, who := "regular") -> void:
	asc = level
	perks = p
	kit = who
	cash = 10 + 6 * perk("cash") + (20 if kit == "gambler" else 0)
	cigs = 2 + perk("smokes") + (5 if kit == "smoker" else 0)
	health_max = 10 + perk("health") - (2 if kit == "smoker" else 0)
	health = health_max
	if kit == "smoker":
		trinkets.append("ashtray")
	if kit == "fisher":
		bottles = [0]

func dump() -> Dictionary:
	var d := {}
	for k in SAVE:
		d[k] = get(k)
	return d

func restore(d: Dictionary) -> void:
	for k in SAVE:
		if d.has(k):
			set(k, d[k])

func slots() -> int:
	return 5 + perk("slots")

func has(t: String) -> bool:
	return trinkets.has(t)

func pay_scale() -> float:
	return pow(1.3, stake)

func night_scale() -> float:
	return pow(2.1, night - 1)

func debt_for(n: int) -> int:
	var d: float = DEBTS[n - 1] if n <= DEBTS.size() else DEBTS[-1] * pow(2.6, n - DEBTS.size())
	return int(round(d * (1.25 if asc >= 1 else 1.0) * (0.8 if has("book") else 1.0) * (1.25 if kit == "nephew" else 1.0) * (0.85 if event == "bday" and n == night else 1.0)))

## The same drink costs more every time you order it on the same night.
func price(k: String) -> int:
	var grow: float = { "beer": 1.3, "vodka": 1.6, "smokes": 1.3 }.get(k, 1.0)
	return int(round(PRICE[k] * (1.25 if asc >= 2 else 1.0) * (0.5 if event == "happy" else 1.0) * night_scale() * pow(grow, bought.get(k, 0))))

func limit() -> int:
	return int(debt_for(night) * LIMIT[mini(night, LIMIT.size()) - 1] * (1.0 + 0.25 * perk("limit")))

## Multipliers add up. They do not multiply each other.
func add_mult(x: float) -> void:
	next_mult = minf(MAX_MULT, next_mult + x)

func roulette_open() -> bool:
	return night >= 3 or kit == "gambler"

func table_max() -> int:
	return maxi(10, int(debt_for(night) * (1.0 if event == "table" else 0.5)))

static func bet_wins(spot: String, n: int) -> bool:
	if spot.is_valid_int():
		return int(spot) == n
	if n == 0:
		return false
	match spot:
		"red": return RED.has(n)
		"black": return not RED.has(n)
		"even": return n % 2 == 0
		"odd": return n % 2 == 1
		"low": return n <= 18
		"high": return n > 18
		"d1": return n <= 12
		"d2": return n > 12 and n <= 24
		"d3": return n > 24
	return false

static func bet_pays(spot: String) -> int:
	if spot.is_valid_int():
		return 36
	return 3 if spot.begins_with("d") else 2

func stake_cost() -> int:
	return int(round(15.0 * pow(1.9, stake)))

func still_cost() -> int:
	return int(round(15.0 * pow(2.3, still)))

func drip_time() -> float:
	return (22.0 / pow(1.12, still)) * (0.5 if has("pot") else 1.0) * (0.33 if event == "moon" else 1.0)

func bottle_value(age: int) -> int:
	return int(round(6.0 * night_scale() * pow(1.4, still) * (1.0 + 0.4 * age) * (2.0 if has("can") else 1.0)))

func blackout_at() -> int:
	return 15 if has("duck") else 10

func drunk_mult() -> float:
	return 1.0 + (0.05 + (0.02 if has("duck") else 0.0)) * (1.5 if kit == "drunk" else 1.0) * drunk

func start_night() -> void:
	event = ""
	if night >= 2:
		var pool := []
		for e in EVENTS:
			if EVENTS[e][2] <= night and not past_events.has(e):
				pool.append(e)
		if pool.size() > 0:
			event = pool[rng.randi() % pool.size()]
			past_events.append(event)
	debt = debt_for(night)
	spins = BASE_SPINS + (3 if has("watch") else 0) + perk("spins") - (1 if asc >= 3 else 0) - (2 if event == "slow" else 0) - (2 if kit == "fisher" else (1 if kit == "gambler" else 0))
	mash = 3 + (2 if has("pot") else 0)
	free_smokes = 3 if has("ashtray") else 0
	if kit == "drunk":
		drunk = maxi(drunk, 3)
	cigar_used = false
	lime_used = false
	spun_once = false
	dead_spin = false
	idea_used = false
	glasses_used = false
	wins_tonight = 0
	streak = 0
	bought = {}
	balls = 5 + (3 if event == "table" else 0)
	drip = 0.0
	rerolls = 0
	restock()
	var dp := []
	for d in DARES:
		if DARES[d][1] <= night and d != dare and not (d == "red" and not roulette_open()):
			dp.append(d)
	dare = dp[rng.randi() % dp.size()]
	dare_done = false
	dare_n = 0

## Something happened that a dare may care about. Returns true when the dare is done.
func note(what: String, n := 1) -> bool:
	if dare_done or what != dare:
		return false
	dare_n = n if what in ["streak", "drunk"] else dare_n + n
	var need: int = { "streak": 3, "smoke": 3, "drunk": 6 }.get(dare, 1)
	if dare_n >= need:
		dare_done = true
		stats.dares += 1
		cash += dare_prize()
		return true
	return false

func dare_prize() -> int:
	return maxi(5, int(debt_for(night) * 0.15))

# ---- the suitcase

func _roll_item(skip: Array) -> String:
	var pool := []
	var w := []
	for t in TRINKETS:
		if has(t) or skip.has(t):
			continue
		if t in ["lens"] and night < 2 or t in ["bread", "elephant"] and night < 3:
			continue
		pool.append(t)
		w.append([60.0, 28.0, 4.0 + 2.0 * night][TRINKETS[t][2]])
	if pool.is_empty():
		return ""
	var total := 0.0
	for x in w:
		total += x
	# pick a rarity first by weight of each item
	var r := rng.randf() * total
	for i in pool.size():
		r -= w[i]
		if r <= 0.0:
			return pool[i]
	return pool[-1]

func restock() -> void:
	stock = []
	for i in 3:
		var t := _roll_item(stock)
		if t != "":
			stock.append(t)

func item_price(t: String) -> int:
	return maxi(1, int(round(ITEM_PRICE[TRINKETS[t][2]] * night_scale() * (1.0 - 0.12 * perk("haggle")) * (0.5 if event == "sale" else 1.0))))

func sell_price(t: String) -> int:
	return maxi(1, int(round(ITEM_PRICE[TRINKETS[t][2]] * night_scale() * 0.4)))

func reroll_price() -> int:
	if rerolls < perk("reroll"):
		return 0
	return int(round(3.0 * night_scale() * pow(1.6, rerolls - perk("reroll"))))

func reroll() -> bool:
	if cash < reroll_price():
		return false
	cash -= reroll_price()
	rerolls += 1
	restock()
	return true

func buy_item(t: String) -> bool:
	if cash < item_price(t) or trinkets.size() >= slots() or not stock.has(t):
		return false
	cash -= item_price(t)
	stock.erase(t)
	gain(t)
	return true

func gain(t: String) -> void:
	trinkets.append(t)
	if t == "ashtray":
		free_smokes += 3
	if t == "watch":
		spins += 3

func sell_item(t: String) -> void:
	cash += sell_price(t)
	trinkets.erase(t)

func end_night() -> void:
	night += 1
	drunk = maxi(0, drunk - 5)
	health = mini(health_max, health + (5 if has("apple") else 2))
	if has("chest"):
		cash += int(cash * 0.35)
	for i in bottles.size():
		bottles[i] += 1

func still_open() -> bool:
	return night >= 2 or kit == "fisher"

func tick(dt: float) -> bool:
	if mash <= 0 or not still_open():
		return false
	drip += dt / drip_time()
	if drip >= 1.0:
		drip = 0.0
		mash -= 1
		bottles.append(0)
		return true
	return false

func roll() -> int:
	var w := WEIGHT.duplicate()
	for i in w.size():
		if FROM[i] > night:
			w[i] = 0.0
	if has("nag"):
		w[SEVEN] *= 3.0
	if has("lens"):
		w[HAT] *= 2.0
	if has("bread"):
		w[DUCK] *= 2.0
	if event == "ducks":
		w[DUCK] *= 2.0
	if event == "rats":
		w[RAT] *= 2.0
	if asc >= 4:
		w[RAT] *= 1.5
	var t := 0.0
	for x in w:
		t += x
	var r := rng.randf() * t
	for i in w.size():
		r -= w[i]
		if r <= 0.0 and w[i] > 0.0:
			return i
	return 0

func _fill(c: int, base: Array) -> Array:
	var col := []
	for row in 3:
		if rng.randf() < COPY:
			col.append(base[row])
		else:
			col.append(roll())
	return col

## Lines of one symbol. A hat stands in for anything that pays. Three hats count as sevens.
func lines_of(s: int) -> Array:
	var out := []
	for l in LINES:
		var hits := 0
		var hats := 0
		for c in 3:
			var v: int = grid[l[c][0]][l[c][1]]
			if v == s:
				hits += 1
			elif (v == HAT or (v == RAT and has("cheese"))) and PAYING.has(s):
				hats += 1
		if (hits > 0 and hits + hats == 3) or (hats == 3 and s == SEVEN):
			out.append(l)
	return out

func win_lines() -> int:
	var n := 0
	for s in PAYING:
		n += lines_of(s).size()
	return n

func count(s: int) -> int:
	var n := 0
	for c in 3:
		n += grid[c].count(s)
	return n

func new_grid() -> void:
	grid[0] = [roll(), roll(), roll()]
	grid[1] = _fill(1, grid[0])
	grid[2] = _fill(2, grid[1])

func spin() -> void:
	spins -= 1
	spin_no += 1
	stats.spins += 1
	if has("cheat") and spin_no % 4 == 0:
		sure_win = true
	spun_once = true
	new_grid()
	if dead_spin:
		while win_lines() > 0:
			new_grid()
	elif sure_win:
		while win_lines() == 0 or lines_of(RAT).size() > 0:
			new_grid()

func smoke_reel(c: int) -> void:
	cigs -= 1
	stats.smokes += 1
	if free_smokes > 0:
		free_smokes -= 1
	else:
		health -= 1
	if has("lighter"):
		add_mult(1.0)
	var old: Array = grid[c].duplicate()
	while grid[c] == old:
		grid[c] = [roll(), roll(), roll()]

## Pays out the grid. col = the reel that was changed (-1 = whole spin).
func settle(col := -1) -> Dictionary:
	var res := { "lines": [], "total": 0, "stolen": 0, "mult": 1.0, "extra": 0, "watch": false, "spins": 0 }
	limited = false
	var sum := 0.0
	var top_sym := -1
	var hat_line := false
	for s in PAYING:
		for l in lines_of(s):
			var p: float = PAY[s]
			if s == LEMON:
				p = (p + lemon_up / 2) * (2.0 if has("wedge") else 1.0)
			if s == BULL and has("lion"):
				p *= 3.0
			if has("bull") and l[0][1] != l[1][1]:
				p *= 2.0
			if has("bust") and l[0][1] == 1 and l[2][1] == 1:
				p *= 2.0
			if has("cheese"):
				for c in l:
					if grid[c[0]][c[1]] == RAT:
						p *= 0.5
						break
			for c in l:
				if grid[c[0]][c[1]] == HAT:
					hat_line = true
			sum += p
			res.lines.append([l, s, p])
			top_sym = s
	if has("jug"):
		lemon_up += lines_of(LEMON).size()
	var rats := lines_of(RAT) if not has("cheese") else []
	if rats.size() > 0:
		if has("poison"):
			sum += 25.0 * rats.size()
			for l in rats:
				res.lines.append([l, RAT, 25.0])
		elif kit != "nephew":
			res.stolen = int(ceil(cash * 0.3))
			res["rat_line"] = rats[0]
			stats.stolen += res.stolen
	if sum > 0.0:
		res.watch = count(WATCH) > 0
		wins_tonight += 1
		res.mult = next_mult + 0.5 * maxi(0, res.lines.size() - 1)
		if res.watch:
			res.mult += 1.0
		if has("alarm") and spins == 0:
			res.mult += 3.0
		if has("cake") and wins_tonight <= 2:
			res.mult += 1.0
		if has("boombox"):
			res.mult += minf(3.0, 0.5 * streak)
		if has("tape") and top_sym == last_sym:
			res.mult += 1.5
		if event == "slow":
			res.mult += 1.0
		if has("stallion") and res.lines.size() >= 2:
			res.mult *= 2.0
		last_sym = top_sym
		streak += 1
		var k: float = pay_scale() * drunk_mult() * res.mult
		if has("gnome"):
			k *= 1.0 + 0.10 * trinkets.size()
		if event == "rats":
			k *= 1.4
		res.total = int(round(sum * k))
		if res.total > limit():
			res.total = limit()
			limited = true
		next_mult = 1.0
		sure_win = false
		for l in res.lines:
			l[2] = l[2] * pay_scale() * drunk_mult()
	elif col < 0:
		streak = 0
		if has("bucket"):
			res.extra += int(round(3.0 * pay_scale()))
		if has("bulb") and not idea_used:
			idea_used = true
			res["idea"] = true
			spins += 1
		if has("glasses") and not glasses_used and near_miss() >= 0:
			glasses_used = true
			res["again"] = near_miss()
	if col < 0:
		var per := (2.0 if has("trap") else 0.0) + (2.0 if kit == "nephew" else 0.0)
		res.extra += int(round(per * count(RAT) * pay_scale()))
	if count(DUCK) >= 2 and (col < 0 or grid[col].has(DUCK)):
		res.spins = 1 if count(DUCK) == 2 else 3
		spins += res.spins
	if col < 0:
		dead_spin = false
	cash += res.total + res.extra - res.stolen
	total_won += res.total + res.extra
	stats.best = maxi(stats.best, res.total)
	res["dare"] = false
	if res.total > 0:
		res.dare = note("streak", streak) or (res.lines.size() >= 2 and note("lines")) or (hat_line and note("hat")) or (res.total >= debt_for(night) * 0.5 and note("big"))
	return res

## Spins one reel again for free (Dead Man's Glasses).
func free_reel(c: int) -> void:
	var old: Array = grid[c].duplicate()
	while grid[c] == old:
		grid[c] = [roll(), roll(), roll()]

## Call when health may be 0. Returns true if the first aid box saved you.
func saved_by_box() -> bool:
	if health > 0 or not has("medkit"):
		return false
	trinkets.erase("medkit")
	health = 5
	return true

## Reel that would finish a line if it were spun again, or -1.
func near_miss() -> int:
	for l in LINES:
		for c in 3:
			var a: int = grid[l[(c + 1) % 3][0]][l[(c + 1) % 3][1]]
			var b: int = grid[l[(c + 2) % 3][0]][l[(c + 2) % 3][1]]
			var m: int = grid[l[c][0]][l[c][1]]
			if a == HAT:
				a = b
			if b == HAT:
				b = a
			if a == b and m != a and m != HAT and (PAYING.has(a) or a == HAT):
				return c
	return -1

## Returns true if the player blacked out.
func add_drunk(n: int) -> bool:
	drunk = maxi(0, drunk + n)
	if drunk >= blackout_at():
		drunk = 3
		spins = maxi(0, spins - 3)
		return true
	return false

func can_buy(k: String) -> bool:
	if cash < price(k):
		return false
	return not (k == "cigar" and cigar_used) and not (k == "lime" and lime_used)

func buy(k: String) -> bool:
	cash -= price(k)
	bought[k] = bought.get(k, 0) + 1
	if k in ["beer", "vodka"]:
		stats.drinks += 1
	match k:
		"beer":
			spins += 2 if has("goblet") else 1
			return add_drunk(1)
		"vodka":
			add_mult(1.0)
			return add_drunk(2)
		"smokes":
			cigs += 3
		"cigar":
			cigar_used = true
			sure_win = true
			health -= 3
		"lime":
			lime_used = true
			health = mini(health_max, health + 3)
			drunk = maxi(0, drunk - 3)
	return false

func drink_bottle() -> bool:
	bottles.remove_at(bottles.find(bottles.max()))
	add_mult(3.0)
	return add_drunk(4)

func sell_bottle() -> int:
	var a: int = bottles.max()
	bottles.remove_at(bottles.find(a))
	cash += bottle_value(a)
	return bottle_value(a)

func tip() -> int:
	return int(round(spins * 2.0 * night_scale()))

func pay(amount: int) -> void:
	amount = clampi(amount, 0, mini(cash, debt))
	cash -= amount
	debt -= amount

func offers() -> Array:
	var out := []
	while out.size() < 3 + perk("offers"):
		var t := _roll_item(out)
		if t == "":
			break
		out.append(t)
	return out
