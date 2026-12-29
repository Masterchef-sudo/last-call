extends Node
var m
func w(s): await get_tree().create_timer(s).timeout
func ok(c, s): print("PASS " if c else "FAIL ", s)
func _ready():
	Engine.time_scale = 4
	m = load("res://main.tscn").instantiate(); add_child(m); m.auto = true; await w(0.5)
	m.start_run(); await w(1.0)
	for k in 12:
		if m.hud.speech.visible: m.hud.click(); m.hud.click()
		await w(0.2)
	m.g.night = 3; m.g.cash = 777; m.auto = false; m.save_run(); m.auto = true; print("saved ", m.g.night, " ", m.g.cash, " spins ", m.g.spins)
	m.queue_free(); await w(0.5)
	m = load("res://main.tscn").instantiate(); add_child(m); m.auto = true; await w(0.5)
	m.continue_run(); await w(2.5)
	ok(m.g.night == 3 and m.g.cash == 777 and m.in_run and not m.busy, "night 3 and $777 are back")
	var b = m.g.drunk; m.g.cash = 5000; m.buy("beer"); await w(4.0)
	ok(m.g.drunk == b + 1 and m.goods.beer.visible and not m.busy, "a beer: the glass fills, a new one stands there")
	m.set_view("walk", 0.0); m.sit_down(); await w(1.5); m.auto = false; var was = m.g.spins; m.pull(); await w(1.0)
	while m.busy: await w(0.2)
	await w(0.5); m.auto = true
	var d = FileAccess.open("user://run.dat", FileAccess.READ).get_var()
	ok(d.v == 23 and d.g.spins == m.g.spins and d.g.cash == m.g.cash and m.g.spins <= was, "a spin is in the file: spins %d, cash %s" % [d.g.spins, d.g.cash])
	print("DONE")
	get_tree().quit()
