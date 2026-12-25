extends Node
var m
var log_ := []
func _ready():
	m = load("res://main.tscn").instantiate(); add_child(m)
	await get_tree().create_timer(1.0).timeout
	print("mode ", DisplayServer.window_get_mode(), " size ", DisplayServer.window_get_size(), " auto ", m.auto, " mouse ", Input.mouse_mode)
	for b in find_all(m.title_ui):
		print(b.text, " ", b.get_global_rect(), " screen ", b.get_screen_position())
	print("READY")
func find_all(n):
	var o := []
	for c in n.get_children():
		if c is Button: o.append(c)
		o += find_all(c)
	return o
var last
func _process(_d):
	var h = get_viewport().gui_get_hovered_control()
	var s := "%s @ %s mode %d" % [(h.text if h is Button else str(h)) , get_viewport().get_mouse_position().round(), Input.mouse_mode]
	if s != last: last = s; print(s)
