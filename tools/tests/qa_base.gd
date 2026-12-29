extends Node
## Shared by monkey, save_all, ending and ui_overlap. Not a test by itself.
## The game runs as the real main scene (the test node sits next to it), so "Main menu" and its reload work as for a player.
## Keys and clicks go in through Input, the same way as from a real keyboard and mouse.
## Nothing here sets `auto`: with `auto` on the game writes no save files, and then a save test proves nothing.

## Catches every error the engine or a script reports, so that a test can fail because of it.
class Ears extends Logger:
	var heard: Array = []
	var lock := Mutex.new()
	func _log_error(function: String, file: String, line: int, code: String, rationale: String, _ed: bool, kind: int, _bt: Array) -> void:
		if kind == ERROR_TYPE_WARNING:
			return
		var s := "%s%s:%d in %s: %s" % ["SCRIPT ERROR " if kind == ERROR_TYPE_SCRIPT else "ERROR ", file.get_file(), line, function, rationale if rationale != "" else code]
		lock.lock()
		heard.append(s)
		lock.unlock()
	func take() -> Array:
		lock.lock()
		var o := heard
		heard = []
		lock.unlock()
		return o

const MAIN := "res://main.tscn"
const RUN := "user://run.dat"
const SAVE := "user://save.json"
const EXTRA := [".old", ".new"] # the game keeps the file before the last one
## Noise of a computer without screen, sound card or graphics card. Not a fault of the game.
const NOISE := ["leaked", "still in use", "Orphan", "RID", "instance_notify", "BUG: Unreferenced", "material_get_instance_shader_parameters", "class instance is gone", "Lambda capture"]

var ears := Ears.new()
var good := 0
var bad := 0
var fails: Array = []
var allow: Array = [] # words of errors that this step expects

## The running game, or null while the scene is being changed.
var m: Node:
	get:
		var s := get_tree().current_scene
		return s if s != null and s.is_node_ready() and "g" in s else null

func ok(what: String, yes: bool, why = "") -> bool:
	if yes:
		good += 1
		print("PASS ", what)
	else:
		bad += 1
		fails.append(what)
		print("FAIL ", what, "  ", why)
	return yes

## Errors since the last time: one FAIL, with the first of them.
func errors(at: String) -> void:
	var seen := {}
	for e in ears.take():
		if NOISE.any(func(x): return x in e) or allow.any(func(x): return x in e):
			continue
		seen[e] = seen.get(e, 0) + 1
	if seen.size() > 0:
		ok("no errors: " + at, false, "%s  (%d times%s)" % [seen.keys()[0], seen.values()[0], ", and %d other errors" % (seen.size() - 1) if seen.size() > 1 else ""])

func done() -> void:
	errors("the whole test")
	print("DONE, passed: %d, failed: %d" % [good, bad])
	if bad > 0:
		print("FAILED: ", ", ".join(fails))
	OS.remove_logger(ears)
	get_tree().quit(1 if bad else 0)

# ---------------------------------------------------------------- time

func frame(n := 1) -> void:
	for i in n:
		await get_tree().process_frame

func w(s: float) -> void:
	await get_tree().create_timer(s).timeout

## Waits until something is true. False when it never was (seconds of game time).
func until(what: Callable, secs := 30.0) -> bool:
	var stop := secs
	while not what.call():
		await get_tree().process_frame
		stop -= get_process_delta_time()
		if stop <= 0.0:
			return false
	return true

# ---------------------------------------------------------------- the game itself

func _enter_tree() -> void:
	OS.add_logger(ears)
	get_tree().root.size = Vector2i(1280, 720) # without a screen the window is 64 x 64, too small to click on anything

## Throws the running game away and starts the exe again (as far as a scene can do that).
func boot() -> void:
	if get_tree().current_scene == self:
		get_tree().current_scene = null # so the test stays when the scene changes
	else:
		get_tree().unload_current_scene()
		await frame(2)
	Rules.new() # keeps the class loaded
	get_tree().change_scene_to_file(MAIN)
	await until(func(): return m != null, 20.0)
	await w(0.6)

## The window cross, then the game is started again. What it still does after the click (a real exe is gone by then) does not count.
func close_window() -> void:
	m.notification(NOTIFICATION_WM_CLOSE_REQUEST)
	var files := {}
	for f in [RUN, SAVE, RUN + ".old", SAVE + ".old"]:
		files[f] = FileAccess.get_file_as_bytes(f) if FileAccess.file_exists(f) else null
	await w(0.4) # small timers of the game run out, or they talk to a scene that is gone
	for f in files:
		if files[f] == null:
			if FileAccess.file_exists(f): DirAccess.remove_absolute(ProjectSettings.globalize_path(f))
		else:
			var o := FileAccess.open(f, FileAccess.WRITE)
			o.store_buffer(files[f])
			o.close()
	await boot()

## A clean computer: no save, no run.
func wipe() -> void:
	for f in [RUN, SAVE]:
		for x in [""] + EXTRA:
			if FileAccess.file_exists(f + x):
				DirAccess.remove_absolute(ProjectSettings.globalize_path(f + x))

## New game from the menu, and all the talk at the start clicked away.
func new_game(who := "regular") -> void:
	m.save.kit = who
	m.start_run()
	await w(1.6)
	await calm()

## The three cards between two nights: waits for them and takes one. "" when they never came.
func take_card(i := 0, id := "") -> String:
	if not await until(func(): return m.g.reading and not m.busy and m.hall.teller.deal.size() == 3, 40.0):
		return ""
	if id != "":
		m.g.fates[i] = id
		m.hall.teller.deal[i] = id
	id = m.hall.teller.deal[i]
	await key(KEY_1 + i)
	await until(func(): return not m.g.reading and not m.busy, 20.0)
	return id

func press_continue() -> bool:
	m.title_refresh()
	if not m.cont_btn.visible:
		return false
	m.cont_btn.pressed.emit()
	await w(1.5)
	return true

## Clicks talk away and waits until the game listens again. Questions get the answer `say` (0 = the first button).
func calm(say := -1, secs := 60.0) -> bool:
	return await until(func():
		if m == null: return false
		if m.hud.speech.visible:
			if m.hud.waiting: m.hud.click(); m.hud.click()
			elif say >= 0: m.hud.choose(mini(say, m.hud.btns.get_child_count() - 1))
			else: return not m.hud.typing
			return false
		return not m.busy, secs)

## Waits for a question with this name over it.
func asked(who: String, secs := 40.0) -> bool:
	return await until(func():
		if m.hud.speech.visible and m.hud.waiting: m.hud.click(); m.hud.click()
		return m.hud.speech.visible and not m.hud.waiting and m.hud.speech_n.text == who, secs)

func options() -> Array:
	return m.hud.btns.get_children().filter(func(b): return not b.is_queued_for_deletion()).map(func(b): return b.text)

## Clicks the answer that has these words on it.
func answer(words: String) -> bool:
	await frame(4) # the buttons need a moment to find their places
	for b in m.hud.btns.get_children():
		if not b.is_queued_for_deletion() and words in b.text:
			await click_at(b)
			await frame(2)
			return true
	return false

# ---------------------------------------------------------------- a hand on the keyboard and on the mouse

func key(k: int, hold := 0.0) -> void:
	for down in [true, false]:
		var e := InputEventKey.new()
		e.physical_keycode = k
		e.keycode = k
		e.pressed = down
		Input.parse_input_event(e)
		await frame()
		if down and hold > 0.0:
			await w(hold)

## p: a place on the picture, in the units of the 640x360 layout.
func point(p: Vector2) -> void:
	var e := InputEventMouseMotion.new()
	e.position = get_tree().root.get_final_transform() * p
	e.global_position = e.position
	for i in 4: # after a click the first move is sometimes not noticed (only without a screen)
		Input.parse_input_event(e.duplicate())
		await frame(2)
		if get_viewport().get_mouse_position().distance_to(p) < 2.0: break

func click(p: Vector2, b := MOUSE_BUTTON_LEFT) -> void:
	await point(p)
	for down in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = b
		e.pressed = down
		e.position = get_tree().root.get_final_transform() * p
		e.global_position = e.position
		Input.parse_input_event(e)
		await frame()

func click_at(c: Control) -> void:
	await click(c.get_global_rect().get_center())

## A click where the crosshair is.
func use(b := MOUSE_BUTTON_LEFT) -> void:
	await click(get_tree().root.get_visible_rect().size / 2, b)

## Every button that a player can see and press now.
func buttons() -> Array:
	var o := []
	var screen := get_tree().root.get_visible_rect()
	var walk := func(n: Node, f: Callable):
		for c in n.get_children():
			if c is Button and c.is_visible_in_tree() and not c.disabled and not c.is_queued_for_deletion() and screen.has_point(c.get_global_rect().get_center()):
				o.append(c)
			f.call(c, f)
	# an open menu lies over everything else
	walk.call(m.pause_ui if m.pause_ui.visible else (m.panels if m.panels.visible else m.hud.root), walk)
	return o

static func word(b: Button) -> String:
	return b.text if b.text != "" or not b.has_node("word") else b.get_node("word").text

func press(text: String) -> bool:
	for b in buttons():
		if word(b).begins_with(text):
			await click_at(b)
			return true
	return false

## Is there room for a person on this spot, and a floor under it?
func room_at(p: Vector3) -> bool:
	var s := CapsuleShape3D.new()
	s.radius = 0.19
	s.height = 1.5
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = s
	q.transform.origin = p + Vector3.UP * 0.85
	q.collision_mask = 1
	q.exclude = [m.player.get_rid()]
	var world: PhysicsDirectSpaceState3D = m.get_world_3d().direct_space_state
	if world.intersect_shape(q, 1).size() > 0:
		return false
	var down := PhysicsRayQueryParameters3D.create(p + Vector3.UP * 0.3, p + Vector3.DOWN * 0.3, 1)
	return not world.intersect_ray(down).is_empty()

## Stands in front of a thing, where a person can stand, and looks at it. True when the crosshair lights it up.
## The bar floor is at 0.6, the hall floor at 0: it tries places on both.
func aim(h: Dictionary) -> bool:
	if h.is_empty() or not is_instance_valid(h.area) or m.view != "walk":
		return false
	var c: Vector3 = h.area.global_position
	var tries := 0
	for r in [1.1, 1.5, 0.9, 1.9]:
		for a in 24:
			for y in [0.02, 0.62]:
				var at := Vector3(c.x + cos(a * TAU / 24) * r, y, c.z + sin(a * TAU / 24) * r)
				var from: Vector3 = at + Vector3.UP * m.player.EYE
				var hit: Dictionary = m.ray_hot(from, (c - from).normalized())
				if hit.is_empty() or hit.collider != h.area and not (h == m.sit and hit.collider.get_meta("h").view == "machine"):
					continue
				if not room_at(at):
					continue
				tries += 1
				m.player.place(at, 0.0)
				m.player.face(c, 0.01)
				if m.walk_t < 1.0:
					m.set_view("walk", 0.0)
				await frame(5)
				if m == null or not is_instance_valid(h.area): return false
				if m.hovered == h: return true
				if tries >= 8: return false
	return false

func hot(title: String) -> Dictionary:
	for h in m.hots:
		if String(h.title.call()).begins_with(title):
			return h
	return {}

# ---------------------------------------------------------------- what is in the save

static func read_run() -> Variant:
	if not FileAccess.file_exists(RUN):
		return null
	var f := FileAccess.open(RUN, FileAccess.READ)
	return f.get_var() if f else null

## Everything of a night that is saved.
func state(g: Rules) -> Dictionary:
	var d := {}
	for k in Rules.SAVE:
		var v = g.get(k)
		d[k] = v.duplicate(true) if v is Dictionary or v is Array else v
	return d

## Names of the fields that differ, with both values.
static func diff(a: Dictionary, b: Dictionary, skip := []) -> Array:
	var o := []
	for k in a:
		if skip.has(k) or k == "drip": # the still goes on dripping while you look
			continue
		var x = a[k]
		var y = b.get(k)
		var same: bool = is_equal_approx(x, y) if (x is float or x is int) and (y is float or y is int) else str(x) == str(y)
		if not same:
			o.append("%s: %s -> %s" % [k, str(x).left(120), str(y).left(120)])
	return o
