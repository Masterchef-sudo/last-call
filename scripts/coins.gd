class_name Coins
## The old slots. One press, one small coin, one quick answer. Loses a little on average.
const PULLS := 10 # a night, on all three together
## [chance, pays x times, what you see]. Together they give back 92% of the coins.
const TABLE := [[0.005, 20, "3 bars"], [0.02, 10, "3 bells"], [0.06, 5, "3 plums"], [0.16, 2, "2 cherries"]]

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

## What is painted on every drum, one letter per picture: orange, bell, plum, lemon, cherry, and the bar.
const STRIP := "OBOPLOBPLBOCCBOCBCOS"

## Where the three drums stop. The middle row always shows exactly what was paid, or nothing that looks like a win.
static func stops(words: String) -> Array:
	var need: String = {"3 bars": "SSS", "3 bells": "BBB", "3 plums": "PPP", "2 cherries": "CC-"}.get(words, "---")
	while true:
		var out := []
		var seen := ""
		for c in 3:
			var k := randi() % STRIP.length()
			while need[c] != "-" and STRIP[k] != need[c]:
				k = randi() % STRIP.length()
			out.append(k)
			seen += STRIP[k]
		var three := seen[0] == seen[1] and seen[1] == seen[2]
		if need == "CC-" and three:
			continue
		if need == "---" and (three or seen.count("C") > 1):
			continue
		return out
	return []
