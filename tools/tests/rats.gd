extends Node
## Three rats side by side always do something, on any reel.
var bad := 0
func ok(what: String, yes: bool, more = "") -> void:
	if not yes:
		bad += 1
	print("%s %s  %s" % ["ok  " if yes else "BAD ", what, more])

## A screen with no three in a row anywhere, then rats on the given reels of one row.
func screen(g: Rules, reels: Array, row := 1) -> void:
	var a := [Rules.LEMON, Rules.SMOKES, Rules.BOTTLE]
	var b := [Rules.BULL, Rules.SEVEN, Rules.WATCH]
	g.grid = []
	for c in 5:
		g.grid.append((a if c % 2 == 0 else b).duplicate())
	for c in reels:
		g.grid[c][row] = Rules.RAT

func fresh(items := []) -> Rules:
	var g := Rules.new()
	g.setup(0, {})
	g.rng.seed = 7
	g.start_night()
	g.event = ""
	g.trinkets = items.duplicate()
	g.cash = 100.0
	g.paid = {}
	g.paid_rats = {}
	return g

func _ready() -> void:
	for reels in [[0, 1, 2], [1, 2, 3], [2, 3, 4], [0, 1, 2, 3, 4], [1, 2, 3, 4]]:
		for row in 3:
			var g := fresh()
			screen(g, reels, row)
			var r := g.settle()
			ok("rats on reels %s row %d take 30%%" % [str(reels.map(func(c): return c + 1)), row], r.stolen == 30.0 and g.cash == 70.0, "took %s" % r.stolen)
	for reels in [[0, 1], [3, 4], [0, 1, 3, 4], [0, 2, 4]]:
		var g := fresh()
		screen(g, reels)
		var r := g.settle()
		ok("rats on reels %s do nothing" % str(reels.map(func(c): return c + 1)), r.stolen == 0.0 and g.cash == 100.0)
	var g := fresh()
	screen(g, [1, 2, 3])
	g.settle()
	var r := g.settle(0)
	ok("the same line does not take twice", r.stolen == 0.0 and g.cash == 70.0)
	g = fresh(["poison"])
	screen(g, [2, 3, 4])
	r = g.settle()
	ok("Drain Cleaner: middle rats pay you", r.stolen == 0.0 and r.total >= 25.0, "won %s" % r.total)
	g = fresh(["cheese"])
	screen(g, [2, 3, 4])
	r = g.settle()
	ok("Cheese Box: nothing taken, the rats are shown", r.stolen == 0.0 and g.cash == 100.0 and r.has("rats_held") and r.rat_line.size() == 3)
	g = fresh()
	g.asleep = true
	screen(g, [1, 2, 3])
	r = g.settle()
	ok("Vince sleeps: nothing taken, the rats are shown", r.stolen == 0.0 and r.has("rats_held"))
	g = fresh()
	var seen := 0
	for i in 400:
		g.sure_win = true
		g.spins = 5
		g.spin()
		for li in g.line_count():
			if g.rats_on(li).size() > 0:
				seen += 1
	ok("400 sure wins have no rat line", seen == 0, str(seen))
	print("DONE, failed: %d" % bad)
	get_tree().quit()
