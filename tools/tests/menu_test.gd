extends Node
## The main menu: mouse, keyboard, settings on top, both faces of it. play.sh <project> menu_test
var m
var bad := 0
func w(s): await get_tree().create_timer(s).timeout
func ok(what: String, yes: bool, more = "") -> void:
	if not yes: bad += 1
	print("PASS " if yes else "FAIL ", what, "  ", more)
func key(a: String) -> void:
	for down in [true, false]:
		var e := InputEventAction.new()
		e.action = a; e.pressed = down
		Input.parse_input_event(e)
		await get_tree().process_frame
	await w(0.25)
func seen() -> Array:
	return m.menu_col.get_children().filter(func(b): return b.visible).map(func(b): return b.get_node("word").text)
func focus() -> Control:
	return get_viewport().gui_get_focus_owner()
func _ready() -> void:
	m = load("res://main.tscn").instantiate()
	add_child(m)
	await w(0.8)
	m.drop_run(); m.title_refresh()
	await w(0.1)
	ok("no saved game", seen() == ["New game", "Upgrades", "Settings", "Test mode", "Quit"], seen())
	ok("nothing lit at first", focus() == null)
	await key("ui_down")
	ok("arrows wake the main button", focus() == m.new_plate)
	await key("ui_down")
	ok("next one", focus() != null and focus().get_node("word").text == "Upgrades")
	ok("first one is back to normal", m.new_plate.scale.is_equal_approx(Vector2.ONE), m.new_plate.scale)
	await key("ui_down")
	focus().pressed.emit()
	await w(0.2)
	ok("settings open, menu behind is off", m.pause_ui.visible and focus() == null)
	await key("ui_cancel")
	ok("settings close", not m.pause_ui.visible)
	m.save.asc = 0; m.title_refresh(); ok("new player reads what keys are for", m.level_l.visible)
	m.save.asc = 2; m.title_refresh(); ok("others do not", not m.level_l.visible)
	m.start_run(); await w(2.0)
	m.keep_run() if m.has_method("keep_run") else m.hall.keep()
	m.queue_free(); await w(0.4)
	m = load("res://main.tscn").instantiate(); add_child(m); await w(0.8)
	ok("saved game", seen() == ["Continue", "New game", "Upgrades", "Settings", "Test mode", "Quit"], seen())
	m.cont_btn.pressed.emit(); await w(2.0)
	ok("continue works", m.in_run and not m.title_ui.visible)
	for b in m.menu_col.get_children():
		if b.visible and not Rect2(0, 0, 640, 360).encloses(Rect2(m.menu_col.position + b.position, b.size)): ok("fits " + b.name, false)
	print("DONE, failed: ", bad)
	get_tree().quit(1 if bad else 0)
