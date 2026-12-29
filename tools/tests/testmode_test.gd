extends Node
## Presses every button of the test mode and checks that the real save stays as it was. Run with its own HOME.
var m
var bad := 0
func w(s): await get_tree().create_timer(s).timeout
func ok(what: String, yes: bool, more = "") -> void:
	if not yes: bad += 1
	print("PASS " if yes else "FAIL ", what, "  ", more)
func calm() -> void:
	for i in 300:
		if m.hud.speech.visible: m.hud.click(); m.hud.click()
		elif m.g.reading and not m.busy: m.hall.teller.take(0)
		elif m.picking: m.picked.emit("")
		elif not m.busy: return
		await w(0.1)
	ok("busy never ends", false)
func files() -> Array:
	var d = JSON.parse_string(FileAccess.get_file_as_string("user://save.json"))
	d.erase("cfg") # settings may change
	return [d, FileAccess.get_file_as_bytes("user://run.dat")]
func _ready() -> void:
	m = load("res://main.tscn").instantiate(); add_child(m); await w(0.5)
	m.start_run(); await w(1.5); await calm()
	m.g.cash = 321.0; m.save_run(); m.store_save()
	var was := files()
	m.queue_free(); await w(0.5)
	m = load("res://main.tscn").instantiate(); add_child(m); await w(0.5)
	m.start_test(); await w(1.5); await calm()
	ok("test mode is on", m.test.on and m.in_run)
	m.test.toggle()
	ok("the panel opens", m.test.visible)
	var n := 0
	for p in m.test.tabs:
		m.test.open_page(p)
		await get_tree().process_frame
		for i in m.test.list.get_child_count():
			m.test.open_page(p)
			await get_tree().process_frame
			var b = m.test.list.get_child(i)
			if not m.test.visible: m.test.show()
			var t: String = b.text
			b.pressed.emit()
			n += 1
			await w(0.06)
			await calm()
			if not is_finite(m.g.cash): ok("money after " + t, false)
	print("buttons pressed: ", n)
	m.test.hide()
	m.set_view("machine", 0.0)
	for f in [[Rules.SEVEN, 5], [Rules.DUCK, 3], [Rules.RAT, 3], [Rules.CUP, 5]]:
		m.test.force(f[0], f[1])
		m.g.spin()
		var hit := 0
		for c in f[1]:
			if m.g.grid[c][1] == f[0]: hit += 1
		ok("forced %s" % m.test.name_of(f[0]), hit == f[1], m.g.grid)
	m.test.report()
	await w(0.5)
	ok("a report is written", DirAccess.get_files_at("user://test_reports").size() > 0)
	m.save_run(); m.store_save(); m.drop_run()
	ok("the real save is the same", files() == was)
	m.queue_free(); await w(0.5)
	m = load("res://main.tscn").instantiate(); add_child(m); await w(0.5)
	ok("a new game is a real one again", not m.test.on)
	m.continue_run(); await w(2.0)
	ok("the old run goes on", m.g.cash == 321.0, m.g.cash)
	print("DONE, failed: ", bad)
	get_tree().quit()
