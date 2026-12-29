class_name Rules
extends RefCounted
## All game rules and numbers. No visuals here, so it can be tested by a bot.

enum { LEMON, SMOKES, BOTTLE, BULL, SEVEN, RAT, HAT, DUCK, WATCH, CUP }
const NAMES := ["LEMON", "CHERRY", "BELL", "BAR", "SEVEN", "RAT", "WILD", "DUCK", "WATCH", "CROWN"]
const PAYING := [LEMON, SMOKES, BOTTLE, BULL, SEVEN, CUP]
const PAY := [2, 4, 6, 10, 28, 0, 0, 0, 0, 80]
const WEIGHT := [6.0, 4.5, 3.2, 2.0, 0.9, 2.0, 0.8, 1.6, 0.4, 0.7]
## The night on which each symbol shows up.
const FROM := [1, 1, 1, 1, 1, 1, 2, 3, 4, 5]
const MAX_MULT := 6.0
## One spin can never pay more than this times the debt of the night.
const LIMIT := [10.0, 6.0, 5.0, 6.0, 10.0]
const RED := [1, 3, 5, 7, 9, 12, 14, 16, 18, 19, 21, 23, 25, 27, 30, 32, 34, 36]
const WHEEL := [0, 32, 15, 19, 4, 21, 2, 25, 17, 34, 6, 27, 13, 36, 11, 30, 8, 23, 10, 5, 24, 16, 33, 1, 20, 14, 31, 9, 22, 18, 29, 7, 28, 12, 35, 3, 26]
const COPY := 0.20
const COLS := 5
## Row of every line on reels 1 to 5. The machine starts with the first five, feeding it opens more.
const LINES := [[1, 1, 1, 1, 1], [0, 0, 0, 0, 0], [2, 2, 2, 2, 2], [0, 1, 2, 1, 0], [2, 1, 0, 1, 2], [0, 0, 1, 2, 2], [2, 2, 1, 0, 0], [1, 0, 0, 0, 1], [1, 2, 2, 2, 1], [1, 0, 1, 2, 1], [1, 2, 1, 0, 1]]
## What 3, 4 and 5 in a row are worth.
const RUN_X := [0.0, 0.0, 0.0, 1.0, 3.0, 12.0]
const DEBTS := [16, 150, 1900, 17000, 170000]
const LAST_NIGHT := 5
## After night 5 the debt grows faster every night.
const END_A := 6.0
const END_B := 2.0
const BASE_SPINS := 8
## From night 2 there is one more: the night has more places to play at.
const LATER_SPINS := 1
const DARTS := 3
const PRICE := { "beer": 5, "vodka": 7, "smokes": 6, "lime": 7 }

## id: [name, text, rarity]   rarity 0 = common, 1 = rare, 2 = legendary
const TRINKETS := {
	"wedge": ["LEMON", "Lemon lines x2", 0],
	"jug": ["LEMONADE JUG", "2 lemon lines: lemons pay $1 more, forever", 1],
	"poison": ["DRAIN CLEANER", "3 rats pay you. No stealing.", 0],
	"trap": ["MOUSETRAP", "Every rat pays $2+", 0],
	"cheese": ["CHEESE BOX", "No stealing. Rats fit every line, half pay.", 2],
	"bull": ["BRASS BULL", "Bent lines x2", 0],
	"bust": ["MARBLE HEAD", "Middle line x2", 0],
	"lion": ["LION HEAD", "BAR lines x3", 0],
	"nag": ["LUCKY HORSE", "4x more sevens", 1],
	"lens": ["MAGNIFYING GLASS", "2x more wilds", 1],
	"bread": ["OLD CROISSANT", "2x more ducks", 1],
	"goblet": ["BIG CUP", "Beer gives 2 spins", 1],
	"duck": ["IRON LIVER", "Your glass holds 5 more", 0],
	"cake": ["BIRTHDAY CAKE", "First 2 wins a night: +1x", 0],
	"ashtray": ["ASHTRAY", "3 smokes a night do not fill the glass", 0],
	"lighter": ["LUCKY LIGHTER", "Every smoke: next win +1x", 1],
	"glasses": ["OLD GLASSES", "Twice a night: fixes one wrong reel", 0],
	"bucket": ["TIP BUCKET", "Every lost spin pays $3+", 0],
	"bulb": ["LIGHT BULB", "First 2 lost spins a night are free", 0],
	"boombox": ["BOOMBOX", "Wins in a row: +0.5x each, up to +3x", 1],
	"tape": ["OLD TAPE", "Same picture wins twice in a row: +1.5x", 1],
	"gnome": ["GARDEN GNOME", "+10% win for every item you own", 1],
	"alarm": ["ALARM CLOCK", "Last 2 spins of the night: +3x", 0],
	"watch": ["STOPPED WATCH", "+4 spins every night", 2],
	"cheat": ["CHEAT CODE", "Every 3rd spin wins", 2],
	"pot": ["SECOND POT", "Moonshine 2x faster, 2 more bottles", 0],
	"can": ["JERRYCAN", "+1 bottle of moonshine every night", 0],
	"apple": ["AN APPLE", "Glass -3 more every night. Empty glass: first win +2x", 0],
	"medkit": ["FIRST AID BOX", "Stops you passing out once. Now: glass -3", 0],
	"chest": ["SMALL CHEST", "+35% money every night", 0],
	"book": ["TAX BOOK", "Debt -20%", 1],
	"elephant": ["LUCKY ELEPHANT", "Roulette, cards: get back 30% of a loss", 0],
	"stallion": ["WHITE HORSE", "2 lines in one spin: x2", 1],
}
## Two things that belong together. Combos MULTIPLY the win, everything else only adds.
## id: [name, item, item, text]
const COMBOS := {
	"farm": ["RAT FARM", "trap", "cheese", "x1.8 for every rat you see"],
	"tycoon": ["LEMON TYCOON", "wedge", "jug", "+0.1x for every lemon line so far"],
	"cross": ["CROSSFIRE", "bull", "bust", "x2 for every extra line"],
	"herd": ["WILD HERD", "lion", "stallion", "BAR wins x5"],
	"derby": ["DERBY DAY", "nag", "elephant", "Seven wins x15"],
	"mix": ["MIXTAPE", "boombox", "tape", "x1.4 for every win in a row"],
	"late": ["OUT OF TIME", "watch", "alarm", "Last 4 spins x5"],
	"chain": ["CHAIN SMOKER", "lighter", "ashtray", "+1x for every smoke tonight"],
	"pro": ["PROFESSIONAL DRUNK", "goblet", "duck", "The more drunk, the bigger the win"],
	"boot": ["MOONSHINER", "pot", "can", "x1.5 for every bottle you have"],
	"hack": ["CHEATER", "cheat", "glasses", "Every 3rd spin x10"],
	"bake": ["BAKERY", "bread", "cake", "x1.6 for every duck you see"],
	"tax": ["NO TAX", "chest", "book", "+1x for every night you paid"],
	"eyes": ["BRIGHT EYES", "lens", "bulb", "x1.7 for every wild you see"],
	"doc": ["DOCTOR'S ORDER", "medkit", "apple", "x5 while your glass holds 3 or less"],
	"clean": ["DIRTY MONEY", "poison", "bucket", "+5x for every lost spin before a win"],
	"pal": ["GARDEN PARTY", "gnome", "jug", "x1.2 for every item you own"],
}
const RARITY := ["COMMON", "RARE", "LEGENDARY"]
const ITEM_PRICE := [9, 18, 40]

## One card between two nights, from night 2. You choose the rule of the coming night.
## id: [name, text, first night]
const FATES := {
	"chariot": ["THE CHARIOT", "+3 spins", 2],
	"tower": ["THE TOWER", "+5 spins.  Debt +20%", 2],
	"strength": ["STRENGTH", "Machine wins +25%", 2],
	"moon": ["THE MOON", "More rats.  Machine wins +40%", 2],
	"hermit": ["THE HERMIT", "-2 spins.  Every machine win +1x", 2],
	"death": ["DEATH", "Next win +5x.  Glass +4", 2],
	"magician": ["THE MAGICIAN", "+5 smokes.  3 of them do not fill the glass", 2],
	"empress": ["THE EMPRESS", "Your glass is empty", 2],
	"justice": ["JUSTICE", "Debt -20%.  The tables are closed", 3],
	"fortune": ["THE WHEEL", "Tables: double limits, 3 more rounds each.  -1 spin", 3],
}
## The bets of the Gambler. id: [what you have to do, how many times, first night]
const BETS := {
	"lines": ["win 2 lines in one spin", 1, 2],
	"streak": ["win 3 spins in a row", 3, 2],
	"big": ["win half the debt in one spin", 1, 2],
	"hat": ["win a line with a WILD", 1, 2],
	"red": ["win 3 times at roulette with the middle chip", 3, 2],
	"cards": ["win 2 hands of blackjack with the middle bet", 2, 3],
}
## Who you play as. id: [name, text, opens after you beat this night]
const KITS := {
	"regular": ["THE REGULAR", "Good for a first game.", 0],
	"smoker": ["THE SMOKER", "7 smokes, an ashtray. Smaller glass.", 2],
	"fisher": ["THE FISHERMAN", "Moonshine from night 1. -2 spins.", 3],
	"gambler": ["HIGH ROLLER", "Roulette from night 1. +$20. -1 spin.", 4],
	"drunk": ["THE DRUNK", "Always a bit drunk. Drunk pays 50% more.", 5],
	"nephew": ["THE NEPHEW", "Rats pay you. Debt +25%.", 7],
}

## Upgrades that stay forever, paid with cheese. key: [name, text, prices, opens after you beat this night]
const PERKS := {
	"cash": ["MORE MONEY", "+$6 at the start", [4, 8, 16], 0],
	"smokes": ["MORE SMOKES", "+1 smoke at the start", [3, 6, 12], 0],
	"health": ["BIGGER GLASS", "Your glass holds 1 more", [6, 12, 24], 0],
	"haggle": ["CHEAP ITEMS", "Items cost 12% less", [6, 12, 20], 0],
	"reroll": ["FREE RESTOCK", "1 free restock a night", [8, 18], 1],
	"slots": ["MORE SPACE", "+1 item slot", [10, 25], 2],
	"offers": ["MORE CHOICE", "+1 free item to pick from", [12], 3],
	"spins": ["MORE SPINS", "+1 spin every night", [18, 45], 4],
	"limit": ["BIGGER WINS", "Max win +25%", [10, 25], 5],
	"mercy": ["NICE VINCE", "No money? +3 spins, once", [30], 6],
}
const LEVELS := ["", "Debt +25%", "Drinks and smokes +25%", "-1 spin a night", "More rats"]

## Everything that opens when you beat this night.
static func opens(night_: int) -> Array:
	var o := []
	for k in KITS:
		if KITS[k][2] == night_ and night_ > 0:
			o.append(KITS[k][0])
	for k in PERKS:
		if PERKS[k][3] == night_ and night_ > 0:
			o.append(PERKS[k][0])
	return o

const PIECES := 5
## You feed the machine coins. Every time it eats enough, it grows by one step. One price, one next thing.
const FEED := ["lines", "pay", "rats", "grease", "pay", "lines", "pay", "grease", "over", "rats", "lines", "over"]
const FEED_TEXT := {
	"pay": ["BIGGER WINS", "All lines pay +40%"],
	"lines": ["MORE LINES", "+2 lines"],
	"rats": ["FEWER RATS", "Fewer rats"],
	"grease": ["MORE LUCK", "Better luck"],
	"over": ["DOUBLE", "All wins x2"],
}
## The people in the bar. Everybody has his own place, one job, and one deal a night. id: [name, first night]
const PEOPLE := {
	"lender": ["THE LENDER", 3],
	"gambler": ["THE GAMBLER", 4],
	"smuggler": ["THE SMUGGLER", 2],
}
var asc := 0
var perks := {}
var streak := 0
var kit := "regular"
var event := ""
var fates: Array = [] # the three cards on the table
var reading := false # the night can not begin before you take one of them
var offer := "" # the bet the Gambler offers tonight
var wager := {} # the bet you took: id, n = your money, have, won
var darts := 0 # thrown tonight
var dart_won := false # the spin for a bullseye is yours
var met: Array = [] # who has done his job tonight
var box := "" # what is in the Smuggler's box
var first_win := {} # tables that have given their spins tonight
var staked := 0.0 # money that lies on the roulette now
var stock: Array = []
var rerolls := 0
var lemon_up := 0
var last_sym := -1
var wins_tonight := 0
var spin_no := 0
var glasses_used := 0
var medkit_used := false
var mercy_used := false
var rat_bank := 0
var stats := { "spins": 0, "best": 0.0, "smokes": 0, "drinks": 0, "stolen": 0 }
const SAVE := ["night", "cash", "debt", "spins", "drunk", "passed", "cigs", "next_mult", "sure_win", "trinkets", "bottles", "mash", "drip", "asc", "perks", "kit", "event", "fates", "reading", "offer", "wager", "met", "box", "first_win", "stock", "rerolls", "lemon_up", "last_sym", "spin_no", "medkit_used", "mercy_used", "total_won", "stats", "free_smokes", "balls", "hands", "bought", "fed", "jackpot", "slosh", "asleep", "uncovered", "used", "smokes_tonight", "dry", "deed_done", "streak", "wins_tonight", "lime_used", "idea_used", "glasses_used", "free_tonight", "gift", "gifts", "paid_night", "deals", "hike", "opened", "ledger", "drinks_tonight", "pledge", "pledge_won", "dead_spin", "grid", "spun_once", "paid", "paid_rats", "paid_sum", "lemon_now", "paid_ducks", "paid_jackpot", "last_win", "doubles", "darts", "dart_won"]
## Ducks can give this many free spins in one night, not more. Without it some nights never end.
const FREE_MAX := 30
var fed := 0
var jackpot := 0.0
var last_win := 0.0
## What this spin has paid so far. A smoked reel only pays lines that are new or longer.
var paid := {}
var paid_rats := {}
var paid_sum := 0.0
var lemon_now := 0
var paid_ducks := 0
var paid_jackpot := false
var doubles := 0
var slosh := 0
var smokes_tonight := 0
var dry := 0
var deed_done := false
var asleep := false
## Vince lets you go once a game when you can not pay. It costs a lot.
const DEAL_HIKE := 0.25
const DEAL_GLASS := 3
var deals := 0
var hike := 0.0
## What the money was when the night began, and one line for every night that is over.
var opened := {}
var ledger: Array = []
var uncovered: Array = []
var hands := 0 # blackjack hands left tonight
var shoe: Array = []
var bj_bet := 0.0
var bj_you: Array = []
var bj_dealer: Array = []
var used := 0
var idea_used := 0
var free_tonight := 0
## The night is paid and a free item still waits on the bar. Saved, so Continue goes on from there.
var gift := false
var gifts: Array = []
## The last night you got your reward for. Nobody gets it twice.
var paid_night := 0
var drinks_tonight := 0
var rng := RandomNumberGenerator.new()
var night := 1
var cash := 10.0
var debt := 24.0
var spins := BASE_SPINS
## The glass. Everything that wears you out is poured into it: drink, smoke, blood. Full means you pass out.
var drunk := 0
var passed := false # you passed out tonight, the night is over
var box_used := false # the first aid box has just woken you, the screen tells it once
var cigs := 2
var next_mult := 1.0
var sure_win := false
var forced: Array = [] # only for test mode: [symbol, how many from the left]
var dead_spin := false
var trinkets: Array = []
var bottles: Array = []
var mash := 3
var drip := 0.0
var free_smokes := 0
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
	var num := [TYPE_INT, TYPE_FLOAT]
	var fresh := stats.duplicate()
	for k in SAVE: # a field of the wrong kind (a broken file) stays as it is in a new game
		if d.has(k) and (typeof(d[k]) == typeof(get(k)) or typeof(d[k]) in num and typeof(get(k)) in num):
			set(k, d[k])
	stats.merge(fresh)
	night = maxi(1, night)
	if grid.size() != COLS or grid.any(func(c): return not c is Array or c.size() != 3 or c.any(func(v): return not v is int or v < 0 or v >= NAMES.size())):
		grid = FIRST.duplicate(true)
	# runs saved by an older version
	for i in bottles.size():
		if not bottles[i] is Array:
			bottles[i] = [int(bottles[i]), 0]
	if not d.has("uncovered"):
		uncovered = ["still", "table"]
	if not d.has("hands"):
		hands = 5
	if not d.has("reading"): # a game from 2.2: its random event, its bonus and the bets of the old guests are gone
		event = ""
		cash += float(d.get("bet", {}).get("n", 0.0)) # the bet of the Bones comes back
		var h: Dictionary = stats.get("hall", {})
		cash += float(h.get("floor", 0.0)) # a coin that lies on the floor too
		if h.has("deal"): # and the coin of a reading that was not finished
			cash += float(h.get("paid", 0.0))
		stats.erase("hall")
		draw_people()
	# things that this version does not have
	trinkets = trinkets.filter(func(x): return TRINKETS.has(x))
	stock = stock.filter(func(x): return TRINKETS.has(x))
	gifts = gifts.filter(func(x): return TRINKETS.has(x))
	fates = fates.filter(func(x): return FATES.has(x))
	met = met.filter(func(x): return PEOPLE.has(x))
	if not FATES.has(event): event = ""
	if not KITS.has(kit): kit = "regular"
	if not TRINKETS.has(box): box = ""
	if not wager.is_empty() and not BETS.has(wager.get("id", "")):
		cash += float(wager.get("n", 0.0))
		wager = {}
	if not BETS.has(offer):
		new_offer()
	if gift and gifts.is_empty():
		gifts = offers()
	if reading and fates.is_empty():
		fates = deal_fates()
		reading = fates.size() > 0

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
		"cross": return pow(2.0, maxi(0, res.n_lines - 1))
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
		"doc": return 5.0 if drunk <= 3 else 1.0
		"clean": return 1.0 + 5.0 * dry
		"pal": return pow(1.2, trinkets.size())
	return 1.0

func has(t: String) -> bool:
	return trinkets.has(t)

func pay_scale() -> float:
	return pow(1.4, mod("pay"))

func night_scale() -> float:
	return pow(2.1, night - 1)

## `book`: with the TAX BOOK. The limits of the house do not care about it, or the item would hurt you in secret.
func debt_for(n: int, book := true) -> float:
	var d: float = DEBTS[n - 1] if n <= DEBTS.size() else DEBTS[-1] * pow(END_A, n - DEBTS.size()) * pow(END_B, pow(n - DEBTS.size(), 2))
	return roundf((d * (1.25 if asc >= 1 else 1.0) * (0.8 if book and has("book") else 1.0) * (1.25 if kit == "nephew" else 1.0)))

## The same drink costs more every time you order it on the same night.
func price(k: String) -> float:
	var grow: float = { "beer": 1.3, "vodka": 1.6, "smokes": 1.3 }.get(k, 1.0)
	return roundf((PRICE[k] * (1.25 if asc >= 2 else 1.0) * maxf(night_scale(), 0.002 * debt_for(night, false)) * pow(grow, bought.get(k, 0))))

## The house only dares to say no on the first nights. After night 5 the sky is the limit.
func limit() -> float:
	if night > LIMIT.size():
		return INF
	return floorf(debt_for(night, false) * LIMIT[night - 1] * (1.0 + 0.25 * perk("limit")))

## Multipliers add up. They do not multiply each other.
func add_mult(x: float) -> void:
	next_mult = minf(MAX_MULT, next_mult + x)

## JUSTICE closes both tables for one night.
func roulette_open() -> bool:
	return ((night >= 2 and uncovered.has("table")) or kit == "gambler") and event != "justice"

func cards_open() -> bool:
	return night >= 3 and uncovered.has("cards") and event != "justice"

## What the roulette takes on one spin. The house gets braver: half the debt, from night 4 all of it,
## and after night 5 everything you own.
func table_max() -> float:
	var top := debt_for(night, false) * (0.5 if night < 4 else 1.0) * (2.0 if event == "fortune" else 1.0)
	if night > LAST_NIGHT:
		top = maxf(top, cash + staked + bj_bet)
	return maxf(10, floorf(top))

## The three chips: small, five times that, twenty times that. Always a round number.
func chip(i: int) -> float:
	var base := maxf(1.0, table_max() / 50.0)
	var e := pow(10.0, floor(log(base) / log(10.0) + 0.0000001))
	base = (1.0 if base / e < 2.0 else (2.0 if base / e < 5.0 else 5.0)) * e
	return floorf(minf(base * [1, 5, 20][i], table_max()))

## The three bets at the card table: small, bigger, the most it takes.
func bj_chip(i: int) -> float:
	var v := bj_max() * float([0.1, 0.3, 1.0][i])
	if i < 2:
		var e := pow(10.0, floor(log(maxf(v, 1.0)) / log(10.0) + 0.0000001))
		v = (1.0 if v / e < 2.0 else (2.0 if v / e < 5.0 else 5.0)) * e
	return floorf(maxf(1.0, v))

## "Next win +3x" also works on a table: it multiplies what you win, not your own money.
## The bonus alone never brings more than the biggest slot win of the night (after night 5 ten times the debt).
func table_bonus(profit: float) -> float:
	if profit <= 0.0 or next_mult <= 1.0:
		return 0.0
	return floorf(minf(profit * (next_mult - 1.0), debt_for(night, false) * LIMIT[mini(night, LIMIT.size()) - 1]))

## Is there still a table for you tonight?
func tables_left() -> bool:
	return not passed and cash >= 1 and (roulette_open() and balls > 0 or cards_open() and hands > 0)

const TABLE_SPINS := 2
## The first win of the night at each table brings spins. Only a real bet counts: the middle chip or more.
func table_spins(table: String, stake: float) -> int:
	if first_win.has(table) or passed or stake < (chip(1) if table == "roulette" else bj_chip(1)):
		return 0
	first_win[table] = true
	spins += TABLE_SPINS
	return TABLE_SPINS

## What this ball brings: { stake, back, bonus, elephant, profit }. Counts only, moves no money.
func ball_result(bets: Dictionary, n: int) -> Dictionary:
	var r := { "stake": 0.0, "all": 0.0, "back": 0.0, "bonus": 0.0, "elephant": 0.0, "profit": 0.0 }
	for k in bets:
		r.all += bets[k]
		if bet_wins(k, n):
			r.stake += bets[k]
			r.back += bets[k] * bet_pays(k)
	r.profit = r.back - r.all
	r.bonus = table_bonus(r.profit)
	r.elephant = floorf(-r.profit * 0.3) if has("elephant") and r.profit < 0.0 else 0.0 # only when the whole ball loses
	return r

## Pays it. Called once, when the ball lies still (or when the game closes before that).
func ball_pay(r: Dictionary) -> Dictionary:
	cash += r.back + r.bonus + r.elephant
	r["spins"] = 0
	r["bet"] = false
	if r.profit > 0.0:
		total_won += r.profit + r.bonus
		if r.bonus > 0.0:
			next_mult = 1.0
		r.spins = table_spins("roulette", r.stake)
		r.bet = r.stake >= chip(1) and note("red") # small change is no bet
	return r

# ---------------------------------------------------------------- blackjack
## A card is 0..51: suit * 13 + rank, rank 0 = ace ... 12 = king.
## The dealer draws to 17 and stands on every 17. Blackjack pays 3 to 2. No split: Hit, Stand, Double.

## [total, soft]. Soft: one ace counts as 11.
static func bj_total(c: Array) -> Array:
	var t := 0
	var aces := false
	for k in c:
		var r: int = int(k) % 13
		t += 10 if r >= 9 else r + 1
		aces = aces or r == 0
	var soft := aces and t + 10 <= 21
	return [t + (10 if soft else 0), soft]

static func bj_natural(c: Array) -> bool:
	return c.size() == 2 and bj_total(c)[0] == 21

## What comes back for every 1 you bet: 0 lost, 1 your money, 2 won, 2.5 blackjack.
static func bj_back(you: Array, dealer: Array) -> float:
	var y: int = bj_total(you)[0]
	var d: int = bj_total(dealer)[0]
	if y > 21:
		return 0.0
	if bj_natural(you):
		return 1.0 if bj_natural(dealer) else 2.5
	if bj_natural(dealer):
		return 0.0
	if d > 21 or y > d:
		return 2.0
	return 1.0 if y == d else 0.0

func bj_draw() -> int:
	if shoe.is_empty():
		for i in 52:
			if not bj_you.has(i) and not bj_dealer.has(i):
				shoe.append(i)
		for i in range(shoe.size() - 1, 0, -1):
			var j := rng.randi_range(0, i)
			var k = shoe[i]
			shoe[i] = shoe[j]
			shoe[j] = k
	return shoe.pop_back()

## Cards on the table and the money still on them.
func bj_live() -> bool:
	return bj_bet > 0

## The most for one hand: half of what the roulette takes. More made the game too easy for the bots.
func bj_max() -> float:
	return maxf(10, floorf(table_max() * 0.5))

func bj_deal(bet: float) -> bool:
	bet = floorf(minf(bet, minf(cash, bj_max())))
	if bj_live() or hands <= 0 or bet <= 0 or passed:
		return false
	cash -= bet
	bj_bet = bet
	hands -= 1
	bj_you = []
	bj_dealer = []
	if shoe.size() < 15: # a fresh deck before it runs low
		shoe = []
	for i in 2:
		bj_you.append(bj_draw())
		bj_dealer.append(bj_draw())
	return true

## True when there is nothing left for you to decide.
func bj_over() -> bool:
	return bj_total(bj_you)[0] >= 21 or bj_natural(bj_dealer)

func bj_hit() -> void:
	if bj_live() and not bj_over():
		bj_you.append(bj_draw())

func bj_can_double() -> bool:
	return bj_live() and bj_you.size() == 2 and not bj_over() and cash >= bj_bet

## Double: the same money again, one card, then the dealer.
func bj_double() -> bool:
	if not bj_can_double():
		return false
	cash -= bj_bet
	bj_bet *= 2
	bj_you.append(bj_draw())
	return true

func bj_dealer_play() -> void:
	if bj_total(bj_you)[0] > 21 or bj_natural(bj_you):
		return
	while bj_total(bj_dealer)[0] < 17:
		bj_dealer.append(bj_draw())

## Pays. The cards stay where they are until the next deal.
func bj_end() -> Dictionary:
	var bet := bj_bet
	if bet <= 0:
		return {}
	var back := floorf(bet * bj_back(bj_you, bj_dealer))
	var eleph := floorf(bet * 0.3) if back <= 0 and has("elephant") else 0.0
	var bonus := table_bonus(back - bet)
	bj_bet = 0.0
	cash += back + eleph + bonus
	var r := { "bet": bet, "back": back, "elephant": eleph, "bonus": bonus, "spins": 0, "done": false }
	if back > bet:
		total_won += back - bet + bonus
		if bonus > 0.0:
			next_mult = 1.0
		r.spins = table_spins("cards", bet)
		r.done = bet >= bj_chip(1) and note("cards")
	return r

## Leaving the table or closing the game in the middle of a hand: you stand.
func bj_finish() -> Dictionary:
	if not bj_live():
		return {}
	bj_dealer_play()
	return bj_end()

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
	return 22.0 * (0.5 if has("pot") else 1.0)

## How much the glass holds.
func blackout_at() -> int:
	return 14 + perk("health") - (2 if kit == "smoker" else 0) + (5 if has("duck") else 0)

func drunk_mult() -> float:
	return 1.0 + (0.05 + (0.02 if has("duck") else 0.0)) * (1.5 if kit == "drunk" else 1.0) * drunk

func start_night() -> void:
	event = ""
	debt = roundf(debt_for(night) * (1.0 + hike))
	hike = 0.0
	opened = { "won": total_won, "stolen": stats.stolen, "owed": debt }
	spins = BASE_SPINS + (LATER_SPINS if night > 1 else 0) + (4 if has("watch") else 0) + perk("spins") - (1 if asc >= 3 else 0) - (2 if kit == "fisher" else (1 if kit == "gambler" else 0))
	if pledge_won:
		spins += PLEDGE_SPINS
	pledge_won = false
	pledge = 0.0
	mash = 3 + (2 if has("pot") else 0)
	if has("can"):
		bottles.append([0, 0])
	free_smokes = 3 if has("ashtray") else 0
	if kit == "drunk":
		drunk = maxi(drunk, 3)
	if has("apple") and drunk == 0:
		add_mult(2.0)
	darts = 0
	dart_won = false
	lime_used = false
	spun_once = false
	dead_spin = false
	idea_used = 0
	glasses_used = 0
	free_tonight = 0
	gift = false
	gifts = []
	drinks_tonight = 0
	wins_tonight = 0
	streak = 0
	bought = {}
	jackpot += floorf(debt * 0.3)
	last_win = 0.0
	slosh = 0
	smokes_tonight = 0
	dry = 0
	asleep = false
	used = 0
	balls = 5
	hands = 5
	staked = 0.0
	bj_bet = 0.0
	bj_you = []
	bj_dealer = []
	drip = 0.0
	rerolls = 0
	restock()
	draw_people()
	fates = deal_fates()
	reading = fates.size() > 0

## Three darts a night. The first bullseye of the night is worth one spin.
func throw_dart(bull: bool) -> bool:
	if darts >= DARTS:
		return false
	darts += 1
	if not bull or dart_won:
		return false
	dart_won = true
	spins += 1
	return true

## What the people of the bar have for you tonight. Decided once, so leaving the game changes nothing.
func draw_people() -> void:
	met = []
	wager = {}
	first_win = {}
	box = best_of(4)
	new_offer()

func new_offer() -> void:
	var pool := []
	for b in BETS:
		if BETS[b][2] <= night and b != offer and not (b == "red" and not uncovered.has("table") and night > 2) and not (event == "justice" and b in ["red", "cards"]):
			pool.append(b)
	offer = pool[rng.randi() % pool.size()] if pool.size() > 0 else ""

## The rarest of some items.
func best_of(n: int) -> String:
	var best := _roll_item([])
	if best == "":
		return ""
	for i in n - 1:
		var o := _roll_item([])
		if o != "" and TRINKETS[o][2] > TRINKETS[best][2]:
			best = o
	return best

# ---- one card between two nights

func deal_fates() -> Array:
	if night < 2:
		return []
	var pool := []
	for id in FATES:
		if FATES[id][2] <= night and not (id == "empress" and drunk < 4):
			pool.append(id)
	var out := []
	while out.size() < 3 and pool.size() > 0:
		out.append(pool.pop_at(rng.randi() % pool.size()))
	return out

## You took a card: it is the rule of this night.
func take_fate(id: String) -> void:
	reading = false
	fates = []
	event = id
	match id:
		"chariot": spins += 3
		"tower":
			spins += 5
			debt = roundf(debt * 1.2)
		"hermit": spins -= 2
		"death":
			add_mult(5.0)
			drunk = mini(blackout_at() - 1, drunk + 4)
		"magician":
			cigs += 5
			free_smokes += 3
		"empress": drunk = 0
		"justice":
			debt = roundf(debt * 0.8)
			if offer in ["red", "cards"]:
				new_offer()
		"fortune":
			balls += 3
			hands += 3
			spins -= 1
	opened["owed"] = debt

# ---- the people of the bar

func job_open(id: String) -> bool:
	return night >= PEOPLE[id][1]

## [what they want, the button, can you do it, why not]
func job(id: String) -> Array:
	match id:
		"lender":
			var n := loan()
			return ["+%s now. Debt +%s." % [_m(n), _m(ceilf(n * 1.4))], "BORROW %s" % _m(n), debt > 0 and not passed, "You cannot even stand. No money for you." if passed else "You owe nothing tonight. Come back when you do."]
		"gambler":
			if wager.size() > 0:
				return ["", "", false, "The bet is on: %s." % BETS[wager.id][0]]
			var n := stake()
			var left: int = { "red": balls, "cards": hands, "streak": spins }.get(offer, 99)
			if left < BETS[offer][1]:
				return ["", "", false, "Too late for a bet tonight. Come early tomorrow."]
			return ["You cannot %s. %s says so. Do it and get %s." % [BETS[offer][0], _m(n), _m(n * 3)], "BET %s" % _m(n), n >= 1 and cash >= n and spins > 0, "No spins left." if spins < 1 else "You need %s more." % _m(n - cash)]
		"smuggler":
			var n := box_price()
			return ["One closed box, one item in it. Often a good one.", "BUY BOX %s" % _m(n), cash >= n and trinkets.size() < slots() and box != "", "The box is empty tonight." if box == "" else ("You have %d / %d items. Sell one first." % [trinkets.size(), slots()] if trinkets.size() >= slots() else "You need %s more." % _m(n - cash))]
	return ["", "", false, ""]

func loan() -> float:
	return maxf(4, floorf(debt_for(night) * 0.3))

func stake() -> float:
	return maxf(2, floorf(debt_for(night) * 0.1))

func box_price() -> float:
	return maxf(5, floorf(debt_for(night) * 0.15))

## Returns the text of what happened.
func take_job(id: String) -> String:
	met.append(id)
	match id:
		"lender":
			var n := loan()
			cash += n
			debt += ceilf(n * 1.4)
			return "+%s. Now you owe %s." % [_m(n), _m(debt)]
		"gambler":
			var n := stake()
			cash -= n
			wager = { "id": offer, "n": n, "have": 0, "won": false }
			return "The bet is on: %s." % BETS[offer][0]
		"smuggler":
			cash -= box_price()
			var id_ := box
			if has(id_): # you found the same one somewhere else meanwhile
				id_ = best_of(4)
			box = ""
			if id_ == "":
				return "The box is empty."
			gain(id_)
			return "In the box: %s. %s" % [TRINKETS[id_][0], TRINKETS[id_][1]]
	return ""

## Something happened that the Gambler may have bet on. Returns true when you have just won the bet.
func note(what: String, n := 1) -> bool:
	if wager.is_empty() or wager.won or what != wager.id:
		return false
	wager.have = n if what == "streak" else int(wager.have) + n
	if wager.have >= BETS[wager.id][1]:
		wager.won = true
		cash += wager.n * 3
		return true
	return false

func wager_text() -> String:
	if wager.is_empty() or wager.won:
		return ""
	var need: int = BETS[wager.id][1]
	return "Bet %s%s\n%s" % [_m(wager.n * 3), "   %d/%d" % [mini(int(wager.have), need), need] if need > 1 else "", BETS[wager.id][0]]

# ---- the suitcase

func _roll_item(skip: Array) -> String:
	var pool := []
	var w := []
	for t in TRINKETS:
		if has(t) or skip.has(t):
			continue
		if t in ["lens"] and night < 2 or t in ["bread"] and night < 3 or t == "elephant" and night < 2 or t in ["pot", "can"] and not still_open(): # moonshine waits under the sheet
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

## Items follow the debt, or from night 4 they cost nothing: a common one stays at 5% of what you owe.
func item_scale() -> float:
	return maxf(night_scale(), 0.0056 * debt_for(night, false))

func item_price(t: String) -> float:
	return maxf(1, roundf((ITEM_PRICE[TRINKETS[t][2]] * item_scale() * (1.0 - 0.12 * perk("haggle")))))

func sell_price(t: String) -> float:
	return maxf(1, roundf((ITEM_PRICE[TRINKETS[t][2]] * item_scale() * 0.4)))

func reroll_price() -> float:
	if rerolls < perk("reroll"):
		return 0
	return roundf((3.0 * item_scale() * pow(1.6, rerolls - perk("reroll"))))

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
	if t == "watch" and not passed:
		spins += 4
	if t == "can":
		bottles.append([0, 0])
	if t == "pot":
		mash += 2
	if t == "medkit":
		drunk = maxi(0, drunk - 3)

func sell_item(t: String) -> void:
	cash += sell_price(t)
	trinkets.erase(t)
	if not passed: # without the IRON LIVER the glass is smaller, but selling never knocks you out
		drunk = mini(drunk, blackout_at() - 1)

func end_night() -> void:
	night += 1
	drunk = maxi(0, drunk - (11 if has("apple") else 8))
	passed = false
	if has("chest"):
		cash += floorf(cash * 0.35)
	for b in bottles:
		b[0] += 1

const STILL_NIGHT := 4
func still_open() -> bool:
	return uncovered.has("still") or kit == "fisher"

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
		w[SEVEN] *= 4.0
	if has("lens"):
		w[HAT] *= 2.0
	if has("bread"):
		w[DUCK] *= 2.0
	if event == "moon":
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

## Three or more rats side by side on a line. They may start on any reel, not only the first one.
func rats_on(li: int) -> Array:
	var l: Array = LINES[li]
	var cells := []
	for c in COLS:
		if grid[c][l[c]] == RAT:
			cells.append([c, l[c]])
		elif cells.size() >= 3:
			break
		else:
			cells = []
	return cells if cells.size() >= 3 else []

## All lines that do something. Paying pictures count from the left, rats count anywhere.
## With the cheese box rats are wild, so they are not a rat line.
func runs() -> Array:
	var out := []
	for li in line_count():
		var r := run_on(li)
		if r.size() > 0 and r[1] != RAT:
			r.append(li)
			out.append(r)
		var rats := [] if has("cheese") else rats_on(li)
		if rats.size() > 0:
			out.append([rats, RAT, li])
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
	if has("cheat") and spin_no % 3 == 0:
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
	if forced.size() > 0:
		new_grid()
		for c in forced[1]:
			for r in grid[c].size():
				if r != 1 and grid[c][r] == forced[0]:
					grid[c][r] = SMOKES if forced[0] != SMOKES else LEMON
			grid[c][1] = forced[0]
		forced = []
	slosh = maxi(0, slosh - 1)
	last_win = 0.0
	paid = {}
	paid_rats = {}
	paid_sum = 0.0
	lemon_now = lemon_up
	paid_ducks = 0
	paid_jackpot = false
	doubles = 0
	jackpot += ceilf(debt_for(night) * 0.025)

func smoke_reel(c: int) -> void:
	cigs -= 1
	stats.smokes += 1
	smokes_tonight += 1
	if free_smokes > 0:
		free_smokes -= 1
	else:
		add_drunk(1)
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
	var all := []
	for r in runs():
		if r[1] == RAT:
			if paid_rats.has(r[2]):
				continue
			paid_rats[r[2]] = true
		all.append(r)
	var n_lines := 0
	var lemons := 0
	for r in all:
		if r[1] != RAT:
			var s: int = r[1]
			var l: Array = r[0]
			var p: float = PAY[s] * RUN_X[l.size()]
			if s == LEMON:
				p = (p + lemon_now / 2 * RUN_X[l.size()]) * (2.0 if has("wedge") else 1.0)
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
			# every line pays its best value once a spin. A better line pays only the difference.
			n_lines += 1
			var had: float = paid.get(r[2], 0.0)
			if p <= had + 0.001:
				res["old"] = true
				continue
			paid[r[2]] = p
			p -= had
			if s == LEMON:
				lemons += 1
			for c in l:
				if grid[c[0]][c[1]] == HAT:
					hat_line = true
			sum += p
			res.lines.append([l, s, p])
			if top_sym < 0 or PAY[s] > PAY[top_sym]:
				top_sym = s
	if has("jug"):
		lemon_up += lemons
	var rats := all.filter(func(r): return r[1] == RAT).map(func(r): return r[0])
	if has("cheese"):
		# wild rats in the middle of a line pay nothing. Show them, so it does not look broken.
		for li in line_count():
			var held := rats_on(li)
			if held.size() > 0 and run_on(li).is_empty() and not paid_rats.has(li):
				paid_rats[li] = true
				res["rat_line"] = held
				res["rats_held"] = "Cheese: the rats take nothing."
				break
	if rats.size() > 0:
		if has("poison"):
			sum += 25.0 * rats.size()
			for l in rats:
				res.lines.append([l, RAT, 25.0])
		elif kit != "nephew" and not asleep:
			res.stolen = ceilf((cash * 0.3))
			res["rat_line"] = rats[0]
			stats.stolen += res.stolen
		else:
			res["rat_line"] = rats[0]
			res["rats_held"] = "Vince sleeps. The rats take nothing." if asleep else "Your own rats. They take nothing."
	n_lines = maxi(n_lines, res.lines.size())
	res["n_lines"] = n_lines
	if sum > 0.0:
		res.watch = count(WATCH) > 0
		var again := paid_sum > 0.0 # this spin has won already, a smoke only made it better
		wins_tonight += 0 if again else 1
		res.mult = next_mult + 0.5 * maxi(0, n_lines - 1)
		if res.watch:
			res.mult += 1.0
		if has("alarm") and spins <= 1:
			res.mult += 3.0
		if has("cake") and wins_tonight <= 2:
			res.mult += 1.0
		if has("boombox"):
			res.mult += minf(3.0, 0.5 * streak)
		if has("tape") and top_sym == last_sym:
			res.mult += 1.5
		if event == "hermit":
			res.mult += 1.0
		if has("stallion") and n_lines >= 2:
			res.mult *= 2.0
		last_sym = top_sym
		streak += 0 if again else 1
		var k: float = pay_scale() * drunk_mult() * res.mult
		if has("gnome"):
			k *= 1.0 + 0.10 * trinkets.size()
		if event == "moon":
			k *= 1.4
		if event == "strength":
			k *= 1.25
		k *= pow(2.0, mod("over"))
		for c in combos():
			var x := combo_x(c, res)
			if x > 1.001:
				res.combos.append([COMBOS[c][0], x])
				k *= x
		dry = 0
		res.total = roundf((sum * k))
		if paid_sum + res.total > limit():
			# the house pays no more in one spin. What it keeps goes into the jackpot, so it is not gone
			var cut: float = paid_sum + res.total - maxf(paid_sum, limit())
			jackpot = maxf(jackpot, minf(jackpot + cut, debt_for(night) * 3.0))
			res.total = maxf(0.0, limit() - paid_sum)
			limited = true
		paid_sum += res.total
		next_mult = 1.0
		sure_win = false
		for l in res.lines:
			l[2] = l[2] * pay_scale() * drunk_mult() * pow(2.0, mod("over"))
	elif col < 0:
		streak = 0
		dry += 1
		if has("bucket"):
			res.extra += roundf((3.0 * pay_scale()))
		if has("bulb") and int(idea_used) < 2:
			idea_used = int(idea_used) + 1
			res["idea"] = true
			spins += 1
		if has("glasses") and int(glasses_used) < 2 and near_miss() >= 0:
			glasses_used = int(glasses_used) + 1
			res["again"] = near_miss()
	if col < 0:
		var per := (2.0 if has("trap") else 0.0) + (2.0 if kit == "nephew" else 0.0)
		res.extra += roundf((per * count(RAT) * pay_scale()))
	if count(DUCK) >= 3 and (col < 0 or grid[col].has(DUCK)):
		var due: int = [1, 3, 6][mini(2, count(DUCK) - 3)]
		res.spins = clampi(FREE_MAX - free_tonight, 0, maxi(0, due - paid_ducks))
		res["duck_stop"] = res.spins == 0 and due > paid_ducks
		paid_ducks = maxi(paid_ducks, due)
		free_tonight += res.spins
		spins += res.spins
	if col < 0:
		dead_spin = false
	# what the rats steal goes into the jackpot. Four sevens or four crowns take all of it.
	jackpot += res.stolen
	res["jackpot"] = 0.0
	if not paid_jackpot and all.any(func(r): return r[0].size() >= 4 and r[1] in [SEVEN, CUP]):
		paid_jackpot = true
		res.jackpot = jackpot
		res.total += jackpot
		jackpot = 0.0
	if res.total > 0.0:
		last_win = res.total
	cash += res.total + res.extra - res.stolen
	total_won += res.total + res.extra
	stats.best = maxf(stats.best, res.total)
	res["bet"] = false
	if col < 0 and res.total <= 0:
		note("streak", 0)
	if res.total > 0:
		res.bet = note("streak", streak) or (n_lines >= 2 and note("lines")) or (hat_line and note("hat")) or (res.total >= opened.get("owed", debt_for(night)) * 0.5 and note("big"))
	return res

## Reel `c` (2 to 4) decides something big: the reels before it already show the start of a top line.
## Two sevens or crowns, three bars or better, or four of anything that pays.
func tease(c: int) -> bool:
	if c < 2:
		return false
	for li in line_count():
		var s := -1
		var ok := true
		for i in c:
			var v: int = grid[i][LINES[li][i]]
			if v == HAT:
				continue
			if s < 0:
				s = v
			ok = ok and v == s
		if ok and (s < 0 or PAYING.has(s) and (c == 4 or PAY[s] >= PAY[SEVEN if c == 2 else BULL])):
			return true
	return false

## Spins one reel again for free (Dead Man's Glasses).
func free_reel(c: int) -> void:
	var old: Array = grid[c].duplicate()
	while grid[c] == old:
		grid[c] = [roll(), roll(), roll()]

## Reel that would finish a line if it were spun again, or -1.
func near_miss() -> int:
	var c := near_cell()
	return -1 if c.is_empty() else int(c[0])

## A line of bars, sevens or crowns was one picture away. Only that is worth the words "so close".
func near_big() -> bool:
	return not near_cell().is_empty() and near_sym >= 0 and PAY[near_sym] >= PAY[BULL]

var near_sym := -1 # what the line of near_cell() would have been

## The one picture that is in the way of the best line: [reel, row], or [].
func near_cell() -> Array:
	var best := []
	var top := 0.0
	near_sym = -1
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
				near_sym = r[1]
				best = [c, row]
	return best

## Pours into the glass (or out of it). Returns true if it is full and you have passed out.
func add_drunk(n: int) -> bool:
	drunk = maxi(0, drunk + n)
	if n <= 0 or drunk < blackout_at():
		return false
	if has("medkit"):
		trinkets.erase("medkit")
		drunk = int(blackout_at() / 2.0)
		box_used = true
		return false
	drunk = blackout_at()
	passed = true
	spins = 0
	balls = 0
	return true


func can_buy(k: String) -> bool:
	return not passed and cash >= price(k) and not (k == "lime" and lime_used) and not (k == "vodka" and next_full())

## "Next win" cannot grow any more. Another drink would only fill the glass.
func next_full() -> bool:
	return next_mult >= MAX_MULT

func buy(k: String) -> bool:
	cash -= price(k)
	bought[k] = bought.get(k, 0) + 1
	if k in ["beer", "vodka"]:
		stats.drinks += 1
		drinks_tonight += 1
	match k:
		"beer":
			spins += 2 if has("goblet") else 1
			return add_drunk(1)
		"vodka":
			add_mult(1.0)
			return add_drunk(2)
		"smokes":
			cigs += 3
		"lime":
			lime_used = true
			drunk = maxi(0, drunk - 4)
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
	drinks_tonight += 1
	add_mult(3.0)
	return add_drunk(4)

## The machine drinks too. For 5 spins its reels stick together.
func pour_bottle(i := -1) -> void:
	bottles.pop_at(i if i >= 0 else oldest())
	slosh += 5

## Vince sleeps till morning: his rats do not steal.
func serve_vince(i := -1) -> void:
	bottles.pop_at(i if i >= 0 else oldest())
	asleep = true

func _m(v: float) -> String:
	return Hud.money(v)

## Enough on the table to talk about it: half of what you owe, something to lose and no key tonight.
func can_beg() -> bool:
	return deals == 0 and night < LAST_NIGHT and debt > 0 and cash < debt and cash >= floorf(debt * 0.5)

## The best thing you own. He knows which one it is.
func dearest() -> String:
	var best := ""
	for t in trinkets:
		if best == "" or TRINKETS[t][2] > TRINKETS[best][2]:
			best = t
	return best

## All your money, your best item, some blood, and a bigger debt tomorrow. Returns the item he took.
func beg() -> String:
	var took := dearest()
	deals += 1
	hike = DEAL_HIKE
	cash = 0
	debt = 0
	if not passed: # it never knocks you out, the night is over anyway
		drunk = maxi(drunk, mini(blackout_at() - 1, drunk + DEAL_GLASS))
	trinkets.erase(took)
	return took

## Writes the night down. Called once, when it is over.
func close_book(paid: bool) -> Dictionary:
	var d := { "night": night, "owed": opened.get("owed", debt_for(night)), "won": total_won - opened.get("won", 0.0), "stolen": stats.stolen - opened.get("stolen", 0), "left": cash, "paid": paid }
	if not ledger.any(func(x): return x.night == night):
		ledger.append(d)
	return d

# ---- Vince's bet: you have paid, there are spins left, and he wants to see more

const PLEDGE_X := 3.0
const PLEDGE_SPINS := 3
var pledge := 0.0 # the money you promised to show when the night ends, 0 = no bet
var pledge_won := false # brings spins tomorrow

func can_pledge() -> bool:
	return night >= 2 and debt <= 0 and pledge <= 0 and spins >= 3 and not passed and not asleep

func pledge_target() -> float:
	return maxf(floorf(opened.get("owed", debt_for(night)) * PLEDGE_X), ceilf(cash * 1.5))

## The night ends. Returns 1 = you showed the money, -1 = he takes half of what you have, 0 = there was no bet.
func pledge_end() -> int:
	if pledge <= 0:
		return 0
	var ok := cash >= pledge
	pledge = 0.0
	if ok:
		pledge_won = true
		return 1
	cash = floorf(cash * 0.5)
	return -1

## Every spin you do not use is worth 3% of the debt.
func tip() -> float:
	return roundf(spins * maxf(2.0 * night_scale(), 0.03 * debt_for(night)))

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
