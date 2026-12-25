extends Node
var m
func w(s): await get_tree().create_timer(s).timeout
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
	print("continued ", m.g.night, " ", m.g.cash, " spins ", m.g.spins, " in_run ", m.in_run, " busy ", m.busy)
	var b = m.g.drunk; m.g.cash = 5000; m.buy("beer"); await w(4.0)
	print("beer drunk ", b, " -> ", m.g.drunk, " visible ", m.goods.beer.visible, " busy ", m.busy)
	for id in Rules.GUESTS: m.g.guest = {"id": id, "line": 0, "done": false, "x": "", "n": 5}; m.show_guest(true); await w(0.3)
	print("guests ok")
	m.set_view("walk", 0.0); m.sit_down(); await w(1.5); m.auto = false; var was = m.g.spins; m.pull(); await w(1.0)
	while m.busy: await w(0.2)
	await w(0.5); m.auto = true
	var d = FileAccess.open("user://run.dat", FileAccess.READ).get_var()
	print("after a spin: ", was, " -> ", m.g.spins, " saved ", d.g.spins, " cash ", m.g.cash, " saved ", d.g.cash)
	get_tree().quit()
