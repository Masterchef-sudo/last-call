extends Node
## The glass: what fills it, what empties it, and what happens when it is full.
var m
var bad := 0
func w(s): await get_tree().create_timer(s).timeout
func ok(what: String, yes: bool, more = "") -> void:
	if not yes: bad += 1
	print("ok   " if yes else "FAIL ", what, "  ", more)
func rules() -> void:
	var g = Rules.new(); g.setup(0, {}); g.start_night()
	ok("empty glass of 14", g.drunk == 0 and g.blackout_at() == 14, g.blackout_at())
	g.cash = 1e6
	g.drunk = 0; g.buy("beer"); ok("beer +1", g.drunk == 1, g.drunk)
	g.buy("vodka"); ok("vodka +2", g.drunk == 3, g.drunk)
	g.buy("cigar"); ok("cigar +3", g.drunk == 6, g.drunk)
	g.buy("lime"); ok("lime -4", g.drunk == 2, g.drunk)
	g.free_smokes = 0; g.cigs = 3; g.spin(); g.settle(); g.smoke_reel(0); ok("a smoke +1", g.drunk == 3, g.drunk)
	g.drunk = 13; var spins: int = g.spins
	ok("the last beer fills it", g.buy("beer") and g.passed and g.drunk == 14, [g.drunk, spins])
	ok("the night is over", g.spins == 0 and g.balls == 0)
	ok("nothing more is sold", not g.can_buy("beer") and not g.can_buy("lime"))
	ok("a sleeping man still gives blood", g.can_give_blood())
	g.end_night(); ok("you wake with less in it", not g.passed and g.drunk == 6, g.drunk)
	g.drunk = 2; g.end_night(); ok("never under zero", g.drunk == 0)
	g.trinkets = ["apple"]; g.drunk = 11; g.end_night(); ok("an apple empties 11", g.drunk == 0, g.drunk)
	g.trinkets = ["medkit"]; g.drunk = 13; g.spins = 5
	ok("the first aid box stops it once", not g.add_drunk(1) and not g.passed and g.drunk == 7 and g.box_used and g.spins == 5 and not g.has("medkit"), g.drunk)
	g.trinkets = ["duck"]; ok("iron liver holds 19", g.blackout_at() == 19)
	g.trinkets = []
	g.passed = true; var d = g.dump(); var h = Rules.new(); h.restore(d); ok("passed is saved", h.passed)
func _ready() -> void:
	rules()
	m = load("res://main.tscn").instantiate()
	add_child(m)
	m.auto = true
	await w(0.6)
	m.start_run()
	await w(1.5)
	for i in 200:
		if m.hud.speech.visible: m.hud.click(); m.hud.click()
		elif not m.busy: break
		await w(0.1)
	var g = m.g
	g.cash = 1000.0; g.drunk = 13
	m.buy("beer")
	var asked := false
	for i in 600:
		await w(0.1)
		if m.hud.speech.visible:
			if m.hud.btns.get_child_count() > 0: asked = true; break
			m.hud.click(); m.hud.click()
	ok("you wake and Vince asks for the money", asked and g.passed and g.spins == 0 and m.view == "walk", [m.view, m.hud.full])
	if asked: m.hud.choose(0)
	await w(1.0)
	ok("the hint says what to do", "passed out" in m.objective(), m.objective())
	var cash: float = g.cash
	m.buy("beer")
	await w(0.5)
	ok("no more beer", g.cash == cash)
	print("DONE, failed: ", bad)
	get_tree().quit()
