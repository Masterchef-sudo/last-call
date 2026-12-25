extends Node
var m
var i := 0
func w(s): await get_tree().create_timer(s).timeout
func shot(n):
	for k in 3: await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png("/tmp/s/%02d_%s.png" % [i, n]); i += 1
func at(p, l, f := 0.0):
	m.player.place(p, 0); m.player.face(l, 0.01); m.set_view("walk", 0.0); await w(0.35)
func _ready():
	m = load("res://main.tscn").instantiate(); add_child(m); m.auto = true; await w(0.8)
	m.start_run(); await w(0.9)
	while m.hud.speech.visible: m.hud.click(); m.hud.click(); await w(0.2)
	await w(0.5)
	m.hud.card_t = 0; m.hud.bark_t = 0
	m.g.night = 3; m.g.uncovered = ["still", "table"]; m.g.bottles = [[0,0],[1,0],[2,0]]; m.g.cash = 60; m.g.trinkets = ["trap"]; m.g.stock = ["lens", "chest", "cake"]; m.refresh()
