class_name Coins
## The old slots. One press, one small coin, one quick answer. Loses a little on average.
const PULLS := 10 # a night, on all three together
## [chance, pays x times, what you see]. Together they give back 92% of the coins.
const TABLE := [[0.005, 20, "3 sevens"], [0.02, 10, "3 bells"], [0.06, 5, "3 plums"], [0.16, 2, "2 cherries"]]

static func price(g) -> float:
	return maxf(1.0, floorf(g.debt_for(g.night) * 0.02))

static func left(g) -> int:
	var d: Dictionary = g.stats.get("hall", {})
	return PULLS - int(d.get("coins", 0)) if d.get("night", 0) == g.night else PULLS

## Takes the coin. Gives back [times, words]; the money comes later, when the reels stop.
static func pull(g) -> Array:
	g.cash -= price(g)
	var d := Pool.note_book(g)
	d["coins"] = int(d.get("coins", 0)) + 1
	return roll(randf())

static func roll(r: float) -> Array:
	for x in TABLE:
		r -= x[0]
		if r < 0.0:
			return [x[1], x[2]]
	return [0, ""]
