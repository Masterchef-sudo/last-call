extends SceneTree
## Blackjack rules without graphics: totals, pay, the dealer, the deck, and what a player gets back over many hands.
## godot --headless -s tools/tests/cards_rules.gd
var bad := 0
func ok(what: String, yes: bool, more = "") -> void:
	if not yes: bad += 1
	print("PASS " if yes else "FAIL ", what, "  ", more)

# cards by rank: 0 = ace, 9 = ten, 12 = king
func hand(ranks: Array) -> Array:
	var o := []
	for i in ranks.size():
		o.append(ranks[i] + 13 * (i % 4))
	return o

## Plain strategy a sensible player knows.
func play(g: Rules) -> void:
	while not g.bj_over():
		var t: Array = Rules.bj_total(g.bj_you)
		var up: int = g.bj_dealer[0] % 13
		var u := 11 if up == 0 else mini(10, up + 1)
		if g.bj_can_double() and not t[1] and (t[0] == 11 or t[0] == 10 and u <= 9 or t[0] == 9 and u >= 3 and u <= 6):
			g.bj_double(); return
		var hit: bool = t[0] <= 11 or (not t[1] and t[0] < 17 and not (t[0] >= 13 and u <= 6) and not (t[0] == 12 and u >= 4 and u <= 6)) or (t[1] and (t[0] <= 17 or t[0] == 18 and u >= 9))
		if not hit: return
		g.bj_hit()

func _init() -> void:
	ok("ace and king is a soft 21", Rules.bj_total(hand([0, 12])) == [21, true])
	ok("two aces and nine", Rules.bj_total(hand([0, 0, 8])) == [21, true])
	ok("ace turns hard", Rules.bj_total(hand([0, 5, 8])) == [16, false])
	ok("blackjack pays 3 to 2", Rules.bj_back(hand([0, 11]), hand([9, 9])) == 2.5)
	ok("two blackjacks push", Rules.bj_back(hand([0, 11]), hand([0, 9])) == 1.0)
	ok("dealer blackjack beats 21", Rules.bj_back(hand([6, 6, 6]), hand([0, 9])) == 0.0)
	ok("bust loses even if the dealer busts", Rules.bj_back(hand([9, 9, 4]), hand([9, 9, 9])) == 0.0)
	ok("dealer bust pays", Rules.bj_back(hand([9, 7]), hand([9, 5, 9])) == 2.0)
	ok("equal is a push", Rules.bj_back(hand([9, 7]), hand([8, 8])) == 1.0)
	var g := Rules.new(); g.setup(0, {}); g.night = 2; g.start_night()
	g.uncovered = ["cards"]
	ok("closed on night 2", not g.cards_open())
	g.night = 3; g.start_night()
	var n := 8 if g.event == "table" else 5
	ok("open on night 3 once the sheet is off, 5 hands (8 on a big table night)", g.cards_open() and g.hands == n, [g.hands, g.event])
	g.cash = 1000.0
	var most: float = g.bj_max()
	ok("bet is limited by the table", g.bj_deal(1e9) and g.bj_bet == minf(most, 1000.0), [g.bj_bet, most])
	ok("money leaves your pocket", g.cash == 1000.0 - g.bj_bet and g.hands == n - 1, [g.cash, g.hands])
	ok("one hand at a time", not g.bj_deal(10))
	var r: Dictionary = g.bj_finish()
	ok("leaving stands and pays", not g.bj_live() and r.has("back") and (Rules.bj_total(g.bj_dealer)[0] >= 17 or Rules.bj_natural(g.bj_you)), r)
	var h := Rules.new(); h.restore(g.dump()); ok("hands left are saved", h.hands == g.hands, h.hands)
	g.passed = true; ok("no cards for a sleeping man", not g.bj_deal(10)); g.passed = false
	g.hands = 0; ok("no hands left", not g.bj_deal(10))
	# the deck: no card twice on the table, the dealer stops right
	var twice := 0
	var wrong := 0
	g.setup(0, {}); g.night = 3; g.start_night(); g.rng.seed = 7
	var bet := 100.0
	var staked := 0.0
	var got := 0.0
	var naturals := 0
	const N := 200000
	for i in N:
		g.hands = 1; g.cash = 1e12
		g.bj_deal(1e12)
		bet = g.bj_bet
		naturals += int(Rules.bj_natural(g.bj_you))
		play(g)
		g.bj_dealer_play()
		var all: Array = g.bj_you + g.bj_dealer
		var seen := {}
		for k in all:
			if seen.has(k): twice += 1
			seen[k] = true
		var d: int = Rules.bj_total(g.bj_dealer)[0]
		if Rules.bj_total(g.bj_you)[0] <= 21 and not Rules.bj_natural(g.bj_you) and d < 17: wrong += 1
		staked += g.bj_bet
		var res: Dictionary = g.bj_end()
		got += res.back
	ok("never the same card twice on the table", twice == 0, twice)
	ok("dealer always reaches 17", wrong == 0, wrong)
	ok("back per 1 staked, sensible play (%d hands)" % N, got / staked > 0.97 and got / staked < 1.01, "%.4f" % (got / staked))
	ok("about 1 blackjack in 21", naturals * 1.0 / N > 0.043 and naturals * 1.0 / N < 0.053, "%.4f" % (naturals * 1.0 / N))
	# shuffle: every card comes first about as often (52 cards, 52000 decks, chi-square for 51 degrees of freedom)
	var first := []
	first.resize(52); first.fill(0)
	for i in 52000:
		g.shoe = []; g.bj_you = []; g.bj_dealer = []
		first[g.bj_draw()] += 1
	var chi := 0.0
	for c in first:
		chi += pow(c - 1000.0, 2) / 1000.0
	ok("the shuffle is even", chi < 77.4, "chi-square %.1f (bias above 77.4)" % chi)
	var deals := []
	for i in 2:
		var q := Rules.new(); q.setup(0, {}); q.night = 3; q.start_night(); q.rng.seed = 99; q.cash = 100.0
		q.bj_deal(10); deals.append([q.bj_you.duplicate(), q.bj_dealer.duplicate()])
	ok("the same seed deals the same cards", deals[0] == deals[1], deals)
	print("DONE, failed: ", bad)
	quit()
