class_name Rules
extends RefCounted
## All game rules and numbers. No visuals here, so it can be tested by a bot.

enum { LEMON, SMOKES, BOTTLE, BULL, SEVEN, RAT, HAT, DUCK, WATCH, CUP }
const NAMES := ["LEMON", "CHERRY", "BELL", "BAR", "SEVEN", "RAT", "SUN", "DUCK", "WATCH", "CROWN"]
const PAYING := [LEMON, SMOKES, BOTTLE, BULL, SEVEN, CUP]
const PAY := [2, 4, 6, 10, 28, 0, 0, 0, 0, 80]
const WEIGHT := [6.0, 4.5, 3.2, 2.0, 0.9, 2.0, 0.8, 1.6, 0.4, 0.7]
## The night on which each symbol shows up.
const FROM := [1, 1, 1, 1, 1, 1, 2, 3, 4, 5]
const MAX_MULT := 6.0
## One spin can never pay more than this times the debt of the night.
const LIMIT := [5.0, 3.0, 2.5, 3.0, 5.0]
const RED := [1, 3, 5, 7, 9, 12, 14, 16, 18, 19, 21, 23, 25, 27, 30, 32, 34, 36]
const WHEEL := [0, 32, 15, 19, 4, 21, 2, 25, 17, 34, 6, 27, 13, 36, 11, 30, 8, 23, 10, 5, 24, 16, 33, 1, 20, 14, 31, 9, 22, 18, 29, 7, 28, 12, 35, 3, 26]
const COPY := 0.20
const COLS := 5
## Row of every line on reels 1 to 5. The machine starts with the first five, feeding it opens more.
const LINES := [[1, 1, 1, 1, 1], [0, 0, 0, 0, 0], [2, 2, 2, 2, 2], [0, 1, 2, 1, 0], [2, 1, 0, 1, 2], [0, 0, 1, 2, 2], [2, 2, 1, 0, 0], [1, 0, 0, 0, 1], [1, 2, 2, 2, 1], [1, 0, 1, 2, 1], [1, 2, 1, 0, 1]]
## What 3, 4 and 5 in a row are worth.
const RUN_X := [0.0, 0.0, 0.0, 1.0, 3.0, 12.0]
const DEBTS := [16, 190, 1700, 15000, 150000]
const LAST_NIGHT := 5
## After night 5 the debt grows faster every night.
const END_A := 6.0
const END_B := 2.0
const BASE_SPINS := 8
const PRICE := { "beer": 5, "vodka": 7, "smokes": 6, "cigar": 14, "lime": 7 }

## id: [name, text, rarity]   rarity 0 = common, 1 = rare, 2 = legendary
const TRINKETS := {
	"wedge": ["LEMON", "Lemon lines pay x2.", 0],
	"jug": ["LEMONADE JUG", "Every 2 lemon lines make all lemons pay $1 more, for the whole run.", 1],
	"poison": ["DRAIN CLEANER", "Rat lines pay $25 instead of stealing. Grows with the machine.", 0],
	"trap": ["MOUSETRAP", "Every rat on the reels pays $2. Grows with the machine.", 0],
	"cheese": ["CHEESE BOX", "Rats never steal. They count as suns, but such lines pay half.", 2],
	"bull": ["BRASS BULL", "Crooked lines pay x2.", 0],
	"bust": ["MARBLE HEAD", "The middle line pays x2.", 0],
	"lion": ["LION HEAD", "BAR lines pay x3.", 0],
	"nag": ["LUCKY NAG", "Sevens show up 3 times as often.", 1],
	"lens": ["MAGNIFIER", "Suns show up twice as often.", 1],
	"bread": ["OLD CROISSANT", "Ducks show up twice as often.", 1],
	"goblet": ["DEEP GOBLET", "Beer gives 2 spins instead of 1.", 1],
	"duck": ["RUBBER LIVER", "You black out much later. Drunk bonus is a bit bigger.", 0],
	"cake": ["BIRTHDAY CAKE", "Your first 2 wins each night pay +1x.", 0],
	"ashtray": ["ASHTRAY", "The first 3 smokes each night do not hurt you.", 0],
	"lighter": ["LUCKY LIGHTER", "Every smoke adds +1x to your next win.", 1],
	"glasses": ["DEAD MAN'S GLASSES", "Once a night, a near miss spins its reel again for free.", 0],
	"bucket": ["TIP BUCKET", "Every losing spin pays $3. Grows with the machine.", 0],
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
## Two things that belong together. Combos MULTIPLY the win, everything else only adds.
## id: [name, item, item, text]
const COMBOS := {
	"farm": ["RAT FARM", "trap", "cheese", "x1.8 for every rat you can see"],
	"tycoon": ["LEMON TYCOON", "wedge", "jug", "+0.1x for every lemon line you ever hit"],
	"cross": ["CROSSFIRE", "bull", "bust", "x2 for every line after the first"],
	"herd": ["WILD HERD", "lion", "stallion", "BAR wins pay x5"],
	"derby": ["DERBY DAY", "nag", "elephant", "SEVEN wins pay x15"],
	"mix": ["MIXTAPE", "boombox", "tape", "x1.4 for every win in a row"],
	"late": ["OUT OF TIME", "watch", "alarm", "the last 4 spins of the night pay x5"],
	"chain": ["CHAIN SMOKER", "lighter", "ashtray", "+1x for every smoke tonight"],
	"pro": ["PROFESSIONAL DRUNK", "goblet", "duck", "+0.25x for every point of drunk"],
	"boot": ["BOOTLEGGER", "pot", "can", "x1.5 for every bottle you own"],
	"hack": ["SAVE SCUM", "cheat", "glasses", "sure wins pay x10"],
	"bake": ["BAKERY", "bread", "cake", "x1.6 for every duck you can see"],
	"tax": ["TAX HAVEN", "chest", "book", "+1x for every night you survived"],
	"eyes": ["BRIGHT EYES", "lens", "bulb", "x1.7 for every sun you can see"],
	"doc": ["PRESCRIPTION", "medkit", "apple", "x5 while your health is 7 or more"],
	"clean": ["DIRTY MONEY", "poison", "bucket", "+5x for every spin you lost before this win"],
	"pal": ["GARDEN PARTY", "gnome", "jug", "x1.2 for every thing you own"],
}
const RARITY := ["COMMON", "RARE", "LEGENDARY"]
const ITEM_PRICE := [9, 18, 40]

## One of these is active on nights 2 to 5.
const EVENTS := {
	"happy": ["HAPPY HOUR", "drinks and smokes cost half", 1],
	"rats": ["RAT NIGHT", "twice the rats, but all wins pay 40% more", 2],
	"slow": ["SLOW NIGHT", "2 fewer spins, every win gets +1x", 2],
	"sale": ["CLEARANCE", "everything in the suitcase is half price", 1],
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
	"hat": ["Win a line with a sun in it", 2],
	"red": ["Win a bet at the roulette", 3],
}
## Who you play as. id: [name, text, price in cheese]
const KITS := {
	"regular": ["THE REGULAR", "Nothing special. Vince forgot your name.", 0],
	"fisher": ["THE FISHERMAN", "The still works from night 1. Start with 1 bottle. 2 less spins.", 8],
	"smoker": ["THE SMOKER", "Start with 7 smokes and the ashtray. 2 less health.", 8],
	"drunk": ["THE DRUNK", "Start each night 3 drunk. Drunk bonus is 50% bigger.", 18],
	"gambler": ["THE GAMBLER", "Roulette from night 1. Start with $20 more. 1 less spin.", 14],
	"nephew": ["THE NEPHEW", "Rats never steal, they pay $2. Debts are 25% bigger.", 24],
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
## You feed the machine coins. Every time it eats enough, it grows by one step. One price, one next thing.
const FEED := ["lines", "pay", "rats", "grease", "pay", "lines", "pay", "grease", "over", "rats", "lines", "over"]
const FEED_TEXT := {
	"pay": ["IT PAYS MORE", "Every line pays 40% more."],
	"lines": ["TWO MORE LINES", "Two more ways to win on every spin."],
	"rats": ["FEWER RATS", "A quarter of the rats leave the reels."],
	"grease": ["OLD GREASE", "The reels match more often."],
	"over": ["IT PAYS DOUBLE", "Every win is doubled."],
}
## People in the booth. id: [name, first night, lines]
const GUESTS := {
	"duck": ["THE LENDER", 1, ["I lend. I do not ask why. I only ask when.", "Money today. More money later. That is all I do.", "You look poor. I love poor."]],
	"head": ["THE BONES", 1, ["I bet you do not win once in your next 2 spins.", "I lost everything else on a bet. Another one? Next 2 spins.", "Statistically, you are me in five years. 2 spins. Prove me wrong."]],
	"horse": ["OLD PETE", 1, ["Long day. Long year. Buy me a beer?", "The doctor said no beer. The doctor is dead now.", "One beer and I give you something I should not have."]],
	"gnome": ["THE SMUGGLER", 1, ["One box. I do not know what is in it. I stole it closed.", "It could be gold. It could be a lemon. It is heavy, so not gold.", "No looking. No shaking. No refunds."]],
	"lion": ["THE COLLECTOR", 2, ["I need that thing you have. Do not ask for which wall.", "I pay too much for junk. It is a sickness. Use it.", "That. In your pocket. Now."]],
	"bull": ["THE THIRSTY MAN", 2, ["I heard there is a still. I heard nothing else. I am thirsty.", "One bottle. Homemade. I pay like it is 1920.", "The tie is from work. The thirst is from work too."]],
	"elephant": ["THE DOCTOR", 1, ["We need blood. Yours is mostly vodka, but we are not picky.", "It is for a good cause. My rent.", "You will not feel a thing. You did not before."]],
}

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
var stats := { "spins": 0, "best": 0.0, "smokes": 0, "drinks": 0, "stolen": 0, "dares": 0 }
const SAVE := ["night", "cash", "debt", "spins", "health", "drunk", "cigs", "next_mult", "sure_win", "trinkets", "bottles", "mash", "asc", "perks", "health_max", "kit", "event", "past_events", "dare", "dare_done", "dare_n", "stock", "rerolls", "lemon_up", "last_sym", "spin_no", "medkit_used", "mercy_used", "total_won", "stats", "free_smokes", "balls", "bought", "fed", "jackpot", "slosh", "asleep", "uncovered", "guest", "guests_seen", "bet", "used", "smokes_tonight", "dry", "deed_done", "streak"]
var fed := 0
var jackpot := 0.0
var last_win := 0.0
var doubles := 0
var slosh := 0
var smokes_tonight := 0
var dry := 0
var deed_done := false
var asleep := false
var uncovered: Array = []
var guest := {}
var guests_seen: Array = []
var bet := {}
var used := 0
var idea_used := false
var rng := RandomNumberGenerator.new()
var night := 1
var cash := 10.0
var debt := 24.0
var spins := BASE_SPINS
var health := 10
var drunk := 0
var cigs := 2
var next_mult := 1.0
var sure_win := false
var dead_spin := false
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
var total_won := 0.0
const FIRST := [[0, 1, 2], [2, 3, 0], [1, 0, 5], [4, 2, 1], [0, 3, 1]]
var grid: Array = FIRST.duplicate(true)

func perk(k: String) -> int:
	return int(perks.get(k, 0))

## Called once at the start of a run.
func setup(level: int, p: Dictionary, who := "regular") -> void:
	asc = level
	perks = p
	kit = who
	cash = 10.0 + 6 * perk("cash") + (20 if kit == "gambler" else 0)
	cigs = 2 + perk("smokes") + (5 if kit == "smoker" else 0)
	health_max = 10 + perk("health") - (2 if kit == "smoker" else 0)
	health = health_max
	if kit == "smoker":
		trinkets.append("ashtray")
	if kit == "fisher":
		bottles = [[0, 0]]

func dump() -> Dictionary:
	var d := {}
	for k in SAVE:
		d[k] = get(k)
	return d

func restore(d: Dictionary) -> void:
	for k in SAVE:
		if d.has(k):
			set(k, d[k])
	# runs saved by an older version
	for i in bottles.size():
		if not bottles[i] is Array:
			bottles[i] = [int(bottles[i]), 0]
	if not d.has("uncovered"):
		uncovered = ["still", "table"]
	if grid.size() < COLS:
		grid = FIRST.duplicate(true)

## Pockets grow: one more from night 3, 4 and every night after.
func slots() -> int:
	return mini(12, 5 + perk("slots") + maxi(0, night - 2))

func combos() -> Array:
	var out := []
	for c in COMBOS:
		if has(COMBOS[c][1]) and has(COMBOS[c][2]):
			out.append(c)
	return out

## Combos this thing would finish right now.
func finishes(t: String) -> Array:
	var out := []
	for c in COMBOS:
		if COMBOS[c][1] == t and has(COMBOS[c][2]) or COMBOS[c][2] == t and has(COMBOS[c][1]):
			out.append(c)
	return out

## How much a combo multiplies this win. 1 = nothing.
func combo_x(c: String, res: Dictionary) -> float:
	match c:
		"farm": return pow(1.8, count(RAT))
		"tycoon": return 1.0 + 0.1 * lemon_up
		"cross": return pow(2.0, maxi(0, res.lines.size() - 1))
		"herd": return 5.0 if res.lines.any(func(l): return l[1] == BULL) else 1.0
		"derby": return 15.0 if res.lines.any(func(l): return l[1] == SEVEN) else 1.0
		"mix": return pow(1.4, mini(streak, 40))
		"late": return 5.0 if spins < 4 else 1.0
		"chain": return 1.0 + smokes_tonight
		"pro": return 1.0 + 0.25 * drunk
		"boot": return pow(1.5, mini(bottles.size(), 12))
		"hack": return 10.0 if sure_win else 1.0
		"bake": return pow(1.6, count(DUCK))
		"tax": return float(night)
		"eyes": return pow(1.7, count(HAT))
		"doc": return 5.0 if health >= 7 else 1.0
		"clean": return 1.0 + 5.0 * dry
		"pal": return pow(1.2, trinkets.size())
	return 1.0

func has(t: String) -> bool:
	return trinkets.has(t)

func pay_scale() -> float:
	return pow(1.4, mod("pay"))

func night_scale() -> float:
	return pow(2.1, night - 1)

func debt_for(n: int) -> float:
	var d: float = DEBTS[n - 1] if n <= DEBTS.size() else DEBTS[-1] * pow(END_A, n - DEBTS.size()) * pow(END_B, pow(n - DEBTS.size(), 2))
	return roundf((d * (1.25 if asc >= 1 else 1.0) * (0.8 if has("book") else 1.0) * (1.25 if kit == "nephew" else 1.0) * (0.85 if event == "bday" and n == night else 1.0)))

## The same drink costs more every time you order it on the same night.
func price(k: String) -> float:
	var grow: float = { "beer": 1.3, "vodka": 1.6, "smokes": 1.3 }.get(k, 1.0)
	return roundf((PRICE[k] * (1.25 if asc >= 2 else 1.0) * (0.5 if event == "happy" else 1.0) * night_scale() * pow(grow, bought.get(k, 0))))

## The house only dares to say no on the first nights. After night 5 the sky is the limit.
func limit() -> float:
	if night > LIMIT.size():
		return INF
	return floorf(debt_for(night) * LIMIT[night - 1] * (1.0 + 0.25 * perk("limit")))

## Multipliers add up. They do not multiply each other.
func add_mult(x: float) -> void:
	next_mult = minf(MAX_MULT, next_mult + x)

func roulette_open() -> bool:
	return (night >= 3 and uncovered.has("table")) or kit == "gambler"

func table_max() -> float:
	return maxf(10, floorf(debt_for(night) * (1.0 if event == "table" else 0.5)))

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

func feed_id(n: int) -> String:
	return FEED[n] if n < FEED.size() else ["pay", "over", "pay"][(n - FEED.size()) % 3]

func mod(k: String) -> int:
	var c := 0
	for i in fed:
		if feed_id(i) == k:
			c += 1
	return c

func feed_cost() -> float:
	return roundf(9.0 * pow(1.95, fed))

func feed() -> bool:
	if cash < feed_cost():
		return false
	cash -= feed_cost()
	fed += 1
	return true

## Double or nothing with the last win. Fair coin, five times at most.
func can_double() -> bool:
	return last_win > 0.0 and doubles < 5 and cash >= last_win

func double_up() -> bool:
	doubles += 1
	if rng.randf() < 0.5:
		cash += last_win
		total_won += last_win
		last_win *= 2.0
		return true
	cash -= last_win
	last_win = 0.0
	return false

func drip_time() -> float:
	return 22.0 * (0.5 if has("pot") else 1.0) * (0.33 if event == "moon" else 1.0)

func bottle_value(age: int) -> float:
	return roundf((6.0 * night_scale() * (1.0 + 0.4 * age) * (2.0 if has("can") else 1.0)))

func blackout_at() -> int:
	return 15 if has("duck") else 10

func drunk_mult() -> float:
	return 1.0 + (0.05 + (0.02 if has("duck") else 0.0)) * (1.5 if kit == "drunk" else 1.0) * drunk

func start_night() -> void:
	event = ""
	if night >= 2 or rng.randf() < 0.5:
		var pool := []
		for e in EVENTS:
			if EVENTS[e][2] <= night and not past_events.has(e):
				pool.append(e)
		if pool.is_empty():
			past_events = [past_events[-1]]
			pool = EVENTS.keys().filter(func(e): return e != past_events[0])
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
	jackpot += floorf(debt * 0.3)
	last_win = 0.0
	slosh = 0
	smokes_tonight = 0
	dry = 0
	asleep = false
	guest = {}
	bet = {}
	used = 0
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

func dare_prize() -> float:
	return maxf(5, floorf(debt_for(night) * 0.15))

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
		w.append([60.0, 28.0, 4.0 + 2.0 * night][TRINKETS[t][2]] * (1.5 if finishes(t).size() > 0 else 1.0))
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

func item_price(t: String) -> float:
	return maxf(1, roundf((ITEM_PRICE[TRINKETS[t][2]] * night_scale() * (1.0 - 0.12 * perk("haggle")) * (0.5 if event == "sale" else 1.0) * (0.6 if asleep else 1.0))))

func sell_price(t: String) -> float:
	return maxf(1, roundf((ITEM_PRICE[TRINKETS[t][2]] * night_scale() * 0.4)))

func reroll_price() -> float:
	if rerolls < perk("reroll"):
		return 0
	return roundf((3.0 * night_scale() * pow(1.6, rerolls - perk("reroll"))))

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
		cash += floorf(cash * 0.35)
	for b in bottles:
		b[0] += 1

func still_open() -> bool:
	return (night >= 2 and uncovered.has("still")) or kit == "fisher"

func tick(dt: float) -> bool:
	if mash <= 0 or not still_open():
		return false
	drip += dt / drip_time()
	if drip >= 1.0:
		drip = 0.0
		mash -= 1
		bottles.append([0, 0])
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
	w[RAT] *= pow(0.75, mod("rats"))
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
		if rng.randf() < COPY * (1.0 if c < 3 else 0.4) + 0.03 * mod("grease") + (0.16 if slosh > 0 else 0.0):
			col.append(base[row])
		else:
			col.append(roll())
	return col

## Lines of one symbol. A wild stands in for anything that pays. Three wilds count as sevens.
func line_count() -> int:
	return mini(LINES.size(), 5 + 2 * mod("lines"))

func wild(v: int) -> bool:
	return v == HAT or (v == RAT and has("cheese"))

## Same pictures from the left, at least three. Returns [cells, symbol] or [].
func run_on(li: int) -> Array:
	var l: Array = LINES[li]
	var s := -1
	var n := 0
	var w := 0
	for c in COLS:
		var v: int = grid[c][l[c]]
		if wild(v):
			if n == w:
				w += 1
			n += 1
		elif s < 0 and (PAYING.has(v) or (v == RAT and n == 0)):
			s = v
			n += 1
		elif v == s:
			n += 1
		else:
			break
		if s == RAT and wild(v):
			n -= 1
			break
	if s < 0 or (w >= 3 and n < 5 and PAY[s] < PAY[SEVEN]):
		s = SEVEN
		n = w
	if n < 3:
		return []
	var cells := []
	for c in n:
		cells.append([c, l[c]])
	return [cells, s]

func runs() -> Array:
	var out := []
	for li in line_count():
		var r := run_on(li)
		if r.size() > 0:
			out.append(r)
	return out

func lines_of(s: int) -> Array:
	return runs().filter(func(r): return r[1] == s).map(func(r): return r[0])

func win_lines() -> int:
	return runs().filter(func(r): return r[1] != RAT).size()

func count(s: int) -> int:
	var n := 0
	for c in COLS:
		n += grid[c].count(s)
	return n

func new_grid() -> void:
	grid[0] = [roll(), roll(), roll()]
	for c in range(1, COLS):
		grid[c] = _fill(c, grid[c - 1])

func spin() -> void:
	spins -= 1
	spin_no += 1
	used += 1
	stats.spins += 1
	if has("cheat") and spin_no % 4 == 0:
		sure_win = true
	spun_once = true
	new_grid()
	var tries := 0
	if dead_spin:
		while win_lines() > 0 and tries < 500:
			tries += 1
			new_grid()
	elif sure_win:
		while (win_lines() == 0 or lines_of(RAT).size() > 0) and tries < 500:
			tries += 1
			new_grid()
	slosh = maxi(0, slosh - 1)
	last_win = 0.0
	doubles = 0
	jackpot += ceilf(debt_for(night) * 0.025)

func smoke_reel(c: int) -> void:
	cigs -= 1
	stats.smokes += 1
	smokes_tonight += 1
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
	var res := { "lines": [], "total": 0.0, "stolen": 0.0, "mult": 1.0, "extra": 0.0, "combos": [], "watch": false, "spins": 0 }
	limited = false
	var sum := 0.0
	var top_sym := -1
	var hat_line := false
	var all := runs()
	for r in all:
		if r[1] != RAT:
			var s: int = r[1]
			var l: Array = r[0]
			var p: float = PAY[s] * RUN_X[l.size()]
			if s == LEMON:
				p = (p + lemon_up / 2 * RUN_X[l.size()]) * (2.0 if has("wedge") else 1.0)
			if s == BULL and has("lion"):
				p *= 3.0
			if has("bull") and l.any(func(c): return c[1] != l[0][1]):
				p *= 2.0
			if has("bust") and l.all(func(c): return c[1] == 1):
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
			if top_sym < 0 or PAY[s] > PAY[top_sym]:
				top_sym = s
	if has("jug"):
		lemon_up += lines_of(LEMON).size()
	var rats := lines_of(RAT) if not has("cheese") else []
	if rats.size() > 0:
		if has("poison"):
			sum += 25.0 * rats.size()
			for l in rats:
				res.lines.append([l, RAT, 25.0])
		elif kit != "nephew" and not asleep:
			res.stolen = ceilf((cash * 0.3))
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
		k *= pow(2.0, mod("over"))
		for c in combos():
			var x := combo_x(c, res)
			if x > 1.001:
				res.combos.append([COMBOS[c][0], x])
				k *= x
		dry = 0
		res.total = roundf((sum * k))
		if res.total > limit():
			res.total = limit()
			limited = true
		next_mult = 1.0
		sure_win = false
		for l in res.lines:
			l[2] = l[2] * pay_scale() * drunk_mult() * pow(2.0, mod("over"))
	elif col < 0:
		streak = 0
		dry += 1
		if has("bucket"):
			res.extra += roundf((3.0 * pay_scale()))
		if has("bulb") and not idea_used:
			idea_used = true
			res["idea"] = true
			spins += 1
		if has("glasses") and not glasses_used and near_miss() >= 0:
			glasses_used = true
			res["again"] = near_miss()
	if col < 0:
		var per := (2.0 if has("trap") else 0.0) + (2.0 if kit == "nephew" else 0.0)
		res.extra += roundf((per * count(RAT) * pay_scale()))
	if count(DUCK) >= 3 and (col < 0 or grid[col].has(DUCK)):
		res.spins = [1, 3, 6][mini(2, count(DUCK) - 3)]
		spins += res.spins
	if col < 0:
		dead_spin = false
	# what the rats steal goes into the jackpot. Four sevens or four crowns take all of it.
	jackpot += res.stolen
	res["jackpot"] = 0.0
	if all.any(func(r): return r[0].size() >= 4 and r[1] in [SEVEN, CUP]):
		res.jackpot = jackpot
		res.total += jackpot
		jackpot = 0.0
	if res.total > 0.0:
		last_win = res.total
	res["bet"] = 0
	if bet.size() > 0:
		if res.total > 0:
			res.bet = bet.n * 2
			cash += bet.n * 3
			bet = {}
		elif col < 0:
			bet.left -= 1
	cash += res.total + res.extra - res.stolen
	total_won += res.total + res.extra
	stats.best = maxf(stats.best, res.total)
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
	var best := -1
	var top := 0.0
	for li in line_count():
		if run_on(li).size() > 0:
			continue
		for c in 4:
			var row: int = LINES[li][c]
			var old: int = grid[c][row]
			grid[c][row] = HAT
			var r := run_on(li)
			grid[c][row] = old
			if r.size() > 0 and r[1] != RAT and PAY[r[1]] * RUN_X[r[0].size()] > top:
				top = PAY[r[1]] * RUN_X[r[0].size()]
				best = c
	return best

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

## The bet of the Bones is lost once both spins are gone and you start another one.
func bet_lost() -> bool:
	if bet.size() > 0 and bet.left <= 0:
		bet = {}
		return true
	return false

func oldest() -> int:
	var k := 0
	for i in bottles.size():
		if bottles[i][0] > bottles[k][0]:
			k = i
	return k

func drink_bottle(i := -1) -> bool:
	bottles.pop_at(i if i >= 0 else oldest())
	stats.drinks += 1
	add_mult(3.0)
	return add_drunk(4)

func sell_bottle(i := -1) -> float:
	var b: Array = bottles.pop_at(i if i >= 0 else oldest())
	var v := bottle_value(b[0])
	cash += v
	return v

## The machine drinks too. For 5 spins its reels stick together.
func pour_bottle(i := -1) -> void:
	bottles.pop_at(i if i >= 0 else oldest())
	slosh += 5

## Vince sleeps till morning: rats do not steal and the suitcase is 40% cheaper.
func serve_vince(i := -1) -> void:
	bottles.pop_at(i if i >= 0 else oldest())
	asleep = true

# ---- people in the booth

## A new guest comes after the 2nd and the 5th spin. Returns true when somebody walks in.
func guest_due() -> bool:
	if used == 0 or not used in [2, 5] or guest.get("at", -1) == used:
		return false
	var pool := []
	for k in GUESTS:
		if GUESTS[k][1] > night or guests_seen.has(k):
			continue
		if k == "lion" and trinkets.is_empty() or k == "bull" and not still_open():
			continue
		pool.append(k)
	if pool.is_empty():
		if guests_seen.size() <= 1:
			return false
		guests_seen = guests_seen.slice(-1)
		return guest_due()
	var id: String = pool[rng.randi() % pool.size()]
	guests_seen.append(id)
	var d := debt_for(night)
	guest = { "id": id, "at": used, "line": rng.randi() % 3, "done": false, "n": 0, "x": "" }
	match id:
		"duck": guest.n = maxf(4, floorf(d * 0.3))
		"head": guest.n = maxf(3, floorf(d * 0.12))
		"horse":
			guest.n = price("beer")
			guest.x = ["smokes", "luck", "spin", "health"][rng.randi() % 4]
		"gnome":
			guest.n = maxf(5, roundf((11.0 * night_scale())))
			var best := _roll_item([])
			for i in 3:
				var o := _roll_item([])
				if o != "" and TRINKETS[o][2] > TRINKETS[best][2]:
					best = o
			guest.x = best
		"lion":
			guest.x = trinkets[rng.randi() % trinkets.size()]
			guest.n = floorf(ITEM_PRICE[TRINKETS[guest.x][2]] * night_scale() * 1.6)
		"elephant": guest.n = maxf(6, floorf(d * 0.3))
	return true

## [what they want, the button, can you do it]
func guest_deal() -> Array:
	var n: float = guest.n
	match guest.id:
		"duck": return ["Take %s now. Your debt tonight grows by %s." % [_m(n), _m(ceilf((n * 1.4)))], "BORROW %s" % _m(n), debt > 0]
		"head": return ["Put down %s. Win any line in 2 spins and you get %s back." % [_m(n), _m(n * 3)], "BET %s" % _m(n), cash >= n and spins >= 2 and bet.is_empty()]
		"horse": return ["Pay for the beer and you get %s." % { "smokes": "3 smokes", "luck": "+2x on your next win", "spin": "2 spins", "health": "3 health" }[guest.x], "BUY HIM A BEER %s" % _m(n), cash >= n]
		"gnome": return ["A closed box. Better things than the suitcase, most of the time.", "BUY THE BOX %s" % _m(n), cash >= n and trinkets.size() < slots() and not has(guest.x)]
		"lion": return ["He pays %s for your %s." % [_m(n), TRINKETS[guest.x][0]], "SELL IT %s" % _m(n), has(guest.x)]
		"bull":
			var v := bottle_value(bottles[oldest()][0]) * 3 if bottles.size() > 0 else 0.0
			return ["He pays three times the price for a bottle of moonshine.", "GIVE A BOTTLE %s" % _m(v) if v > 0 else "YOU HAVE NO BOTTLE", v > 0]
		"elephant": return ["3 of your health for %s." % _m(n), "GIVE BLOOD %s" % _m(n), health > 3]
	return ["", "", false]

func _m(v: float) -> String:
	return Hud.money(v)

## Returns the text of what happened.
func take_deal() -> String:
	var n: float = guest.n
	guest.done = true
	match guest.id:
		"duck":
			cash += n
			debt += ceilf((n * 1.4))
			return "+%s. The debt is now %s." % [_m(n), _m(debt)]
		"head":
			cash -= n
			bet = { "n": n, "left": 2 }
			return "The bet is on. Win in 2 spins."
		"horse":
			cash -= n
			match guest.x:
				"smokes": cigs += 3
				"luck": add_mult(2.0)
				"spin": spins += 2
				"health": health = mini(health_max, health + 3)
			return "+%s" % { "smokes": "3 smokes", "luck": "+2x on your next win", "spin": "2 spins", "health": "3 health" }[guest.x]
		"gnome":
			cash -= n
			gain(guest.x)
			return "In the box: %s. %s" % [TRINKETS[guest.x][0], TRINKETS[guest.x][1]]
		"lion":
			trinkets.erase(guest.x)
			cash += n
			return "Sold for %s." % _m(n)
		"bull":
			var v := bottle_value(bottles[oldest()][0]) * 3
			bottles.pop_at(oldest())
			cash += v
			return "He drinks it in one go. +%s" % _m(v)
		"elephant":
			health -= 3
			cash += n
			return "+%s. You feel light." % _m(n)
	return ""

func tip() -> float:
	return roundf((spins * 2.0 * night_scale()))

func pay(amount: float) -> void:
	amount = clampf(amount, 0, minf(cash, debt))
	cash -= amount
	debt -= amount

func offers() -> Array:
	var out := []
	while out.size() < 3 + perk("offers") + (1 if night > 5 else 0):
		var t := _roll_item(out)
		if t == "":
			break
		out.append(t)
	return out
