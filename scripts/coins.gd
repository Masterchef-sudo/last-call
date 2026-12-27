class_name Coins
## Rules of the old slots. Three real paper reels with 20 pictures each; the prizes are the ones printed on the machine.
const PULLS := 12 # a night, on all three together
enum { CHERRY, ORANGE, BELL, LEMON, PLUM, BAR }
const NAMES := ["cherries", "oranges", "bells", "lemons", "plums", "bars"]
## The pictures on the paper, read from the model from the front down, and where each one sits (degrees).
const STRIP_A := [CHERRY, ORANGE, BELL, CHERRY, CHERRY, ORANGE, BELL, LEMON, PLUM, BELL, ORANGE, LEMON, PLUM, ORANGE, BELL, ORANGE, BAR, ORANGE, CHERRY, BELL]
const STRIP_B := [BAR, ORANGE, CHERRY, BELL, CHERRY, ORANGE, BELL, CHERRY, CHERRY, ORANGE, BELL, LEMON, PLUM, BELL, ORANGE, LEMON, PLUM, ORANGE, BELL, ORANGE]
const AT_A := [22, 95, 167, 238, 310, 379, 450, 520, 591, 663, 733, 804, 873, 948, 1015, 1088, 1181, 1249, 1324, 1388]
const AT_B := [60, 130, 204, 270, 342, 415, 487, 556, 628, 698, 768, 839, 910, 983, 1053, 1124, 1194, 1268, 1335, 1408]
## [chance, prize]. Everything together gives back 92 coins of 100 and pays about once in four pulls.
const TABLE := [[0.003, 20], [0.006, 16], [0.008, 12], [0.020, 8], [0.050, 4], [0.152, 2]]

static func strip(r: int) -> Array:
	return STRIP_B if r == 2 else STRIP_A

static func angle(r: int, stop: int) -> float:
	return float((AT_B if r == 2 else AT_A)[stop]) / 1440.0 * TAU

static func price(g) -> float:
	return maxf(1.0, floorf(g.debt_for(g.night) * 0.02))

static func left(g) -> int:
	var d: Dictionary = g.stats.get("hall", {})
	return PULLS - int(d.get("coins", 0)) if d.get("night", 0) == g.night else PULLS

## What three pictures in a row pay, as printed on the machine.
static func pays(a: int, b: int, c: int) -> int:
	if a == b and a in [BELL, PLUM, ORANGE] and (c == a or c == BAR):
		return { BELL: 16, PLUM: 12, ORANGE: 8 }[a]
	if a == BAR and b == BAR and c == BAR:
		return 20
	if a == CHERRY and b == CHERRY:
		return 4 if c in [LEMON, BELL] else 2
	return 0

static var book := {} # prize -> all stops that show it

## The prize first, then three stops that really show it.
static func stops(prize: int) -> Array:
	if book.is_empty():
		for a in 20:
			for b in 20:
				for c in 20:
					var p := pays(STRIP_A[a], STRIP_A[b], STRIP_B[c])
					if not book.has(p):
						book[p] = []
					book[p].append([a, b, c])
	return book[prize].pick_random()

static var force := -1 # only for test mode

static func roll(r: float) -> int:
	for x in TABLE:
		r -= x[0]
		if r < 0.0:
			return x[1]
	return 0

## Takes the coin and picks the result. The money comes later, when the reels stand still.
static func pull(g) -> int:
	g.cash -= price(g)
	var d := Pool.note_book(g)
	d["coins"] = int(d.get("coins", 0)) + 1
	if force >= 0:
		var f := force
		force = -1
		return f
	return roll(randf())
