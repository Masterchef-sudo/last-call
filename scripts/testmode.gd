class_name TestMode
extends Control
## Test mode. Starts from the title. Nothing here touches the real save.
## F1 or the key under Esc (`) opens the panel, F2 saves a picture and a text with the state of the game.
var m
var on := false
var god := false
var page := ""
var bar := HBoxContainer.new()
var list := GridContainer.new()
var info: Label
var flag: Label
var tabs := {}
var god_btn: Button

func setup(main) -> void:
	m = main
	size = Vector2(640, 360)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var h: Hud = m.hud
	h.paper(Rect2(4, -30, 632, 230), self)
	info = h.label(11, Hud.FADED)
	h.put(info, Rect2(26, 6, 588, 30), self)
	bar.position = Vector2(24, 36)
	bar.add_theme_constant_override("separation", 4)
	add_child(bar)
	list.columns = 5
	list.position = Vector2(24, 62)
	list.add_theme_constant_override("h_separation", 6)
	list.add_theme_constant_override("v_separation", 3)
	add_child(list)
	for p in ["Money", "You", "Night", "Go to", "Machine", "Hall", "Items"]:
		var b := h.button(p, open_page.bind(p))
		b.custom_minimum_size = Vector2(80, 20)
		bar.add_child(b)
		tabs[p] = b
	# bottom right corner: the middle of the bottom line belongs to the game ("Q: pay Vince")
	flag = h.label(11, Hud.GOLD)
	flag.text = "TEST    F1: panel    F2: report"
	h.put(flag, Rect2(454, 341, 180, 16), h.root, HORIZONTAL_ALIGNMENT_RIGHT)
	h.corner[flag] = [flag.position, Vector2(1, 1)]
	h.center()
	flag.hide()
	hide()

func toggle() -> void:
	if not on or not m.in_run:
		return
	visible = not visible
	m.hud.stats.visible = not visible
	if visible and page == "":
		open_page("Money")

func _process(_dt: float) -> void:
	flag.visible = on and m.in_run and not visible
	if not on or not m.in_run:
		return
	if god:
		m.g.health = m.g.health_max
	if visible:
		info.text = state()

func state() -> String:
	var g = m.g
	var p: Vector3 = m.player.global_position
	return "%d FPS   night %d   cash %s   debt %s   spins %d   next win %s   health %d/%d   drunk %d/%d   smokes %d\nview %s   busy %s   event %s   guest %s   at %.1f %.1f %.1f   coins left %d   fortune %s" % [
		Engine.get_frames_per_second(), g.night, Hud.money(g.cash), Hud.money(g.debt), g.spins, Hud.times(g.next_mult), g.health, g.health_max, g.drunk, g.blackout_at(), g.cigs,
		m.view, "yes" if m.busy else "no", g.event if g.event != "" else "-", g.guest.get("id", "-"), p.x, p.y, p.z, Coins.left(g), "used" if m.seer_used else "free"]

func add(text: String, act: Callable, keep := true) -> Button:
	var b: Button = m.hud.button(text, func():
		if m.busy or m.picking:
			return
		act.call()
		m.hud.bump()
		m.refresh()
		if not keep:
			toggle())
	b.custom_minimum_size = Vector2(112, 19)
	b.clip_text = true
	list.add_child(b)
	return b

func open_page(p: String) -> void:
	page = p
	for k in tabs:
		tabs[k].add_theme_color_override("font_color", Hud.GOLD if k == p else Hud.INK)
	for c in list.get_children():
		c.queue_free()
	var g = m.g
	match p:
		"Money":
			for v in [10, 100, 1000, 100000, 10000000]:
				add("+ %s" % Hud.money(v), func(): g.cash += v)
			add("Cash = debt", func(): g.cash = g.debt)
			add("Cash = 0", func(): g.cash = 0.0)
			add("Debt x2", func(): g.debt *= 2.0)
			add("Debt = 0", func(): g.debt = 0.0)
			add("Jackpot x10", func(): g.jackpot *= 10.0)
			add("+ 10 cheese", func(): m.save.cheese = int(m.save.cheese) + 10)
		"You":
			add("Spins + 10", func(): g.spins += 10)
			add("Spins = 1", func(): g.spins = 1)
			add("Spins = 0", func(): g.spins = 0)
			add("Smokes + 10", func(): g.cigs += 10)
			god_btn = add(god_text(), func():
				god = not god
				god_btn.text = god_text())
			add("Health full", func(): g.health = g.health_max)
			add("Health = 1", func(): g.health = 1)
			add("Drunk + 1", func(): g.drunk = mini(g.blackout_at() - 1, g.drunk + 1))
			add("Drunk max", func(): g.drunk = g.blackout_at() - 1)
			add("Not drunk", func(): g.drunk = 0)
			add("+ 3 moonshine", func():
				for i in 3: g.bottles.append([i, 0]))
		"Night":
			for n in [1, 2, 3, 5, 8, 12]:
				add("Night %d" % n, go_night.bind(n), false)
			add("Next night", func(): go_night(g.night + 1), false)
			add("Open still + table", func():
				for x in ["still", "table"]:
					if not g.uncovered.has(x): g.uncovered.append(x))
			for e in Rules.EVENTS:
				add("Event: " + Rules.EVENTS[e][0].to_lower(), func(): g.event = e)
		"Go to":
			var spots := { "Vince": [m.BAR_SPOT, -PI / 2], "Big machine": [Vector3(0, 0.02, 0.35 + m.DEEP), 0.0], "Old slots": [Vector3(2.0, 0.02, -4.75), 0.0],
				"Fortune teller": [Vector3(0.05, 0.02, -4.42), PI / 2], "Pool": [Casino.POOL_AT + Vector3(-0.3, 0.02, 1.12), 0.0], "Roulette": [Casino.WHEEL_AT + Vector3(-0.95, 0.02, 0), -PI / 2],
				"Still": [Vector3(3.55, 0.62, 4.2), -2.4], "Guest": [Vector3(0.9, 0.02, 4.0), -2.0] }
			for s in spots:
				add(s, go.bind(spots[s][0], spots[s][1]), false)
			for id in Rules.GUESTS:
				add("Guest: " + Rules.GUESTS[id][0].to_lower(), guest.bind(id))
		"Machine":
			add("Next spin wins", func(): g.sure_win = true)
			add("Next win + 5x", func(): g.add_mult(5.0))
			for s in 10:
				if s != Rules.RAT:
					add("5x %s" % name_of(s), force.bind(s, 5), false)
			add("3x rat", force.bind(Rules.RAT, 3), false)
			add("3x duck", force.bind(Rules.DUCK, 3), false)
			add("Upgrade for free", func(): g.cash += g.feed_cost(); g.feed())
		"Hall":
			add("New coins", func(): Pool.note_book(g)["coins"] = 0)
			for x in Coins.TABLE:
				add("Old slot: %dx" % x[1], func(): Coins.force = x[1])
			add("Old slot: nothing", func(): Coins.force = 0)
			add("Fortune: again", func():
				m.seer_used = false
				Pool.note_book(g).erase("deal")
				m.hall.teller.reset())
			for c in Seer.CARDS:
				add("Card: " + Seer.CARDS[c][0].to_lower(), card.bind(c))
			add("Next coin misses", func(): m.force_miss = 1)
			add("Next coin goes in", func(): m.force_miss = 0)
			add("Pool: new games", func(): m.pool.games = 2)
		"Items":
			for id in Rules.TRINKETS:
				add(Rules.TRINKETS[id][0].to_lower(), item.bind(id))
			add("Take all away", func(): g.trinkets.clear())
	list.columns = 7 if p == "Items" else 5
	if p == "Items":
		for c in list.get_children():
			c.custom_minimum_size.x = 79
			c.add_theme_font_size_override("font_size", 10)

func name_of(s: int) -> String:
	return ["lemon", "smokes", "bottle", "bull", "seven", "rat", "wild", "duck", "watch", "crown"][s]

func god_text() -> String:
	return "No death: %s" % ("on" if god else "off")

func item(id: String) -> void:
	if m.g.trinkets.has(id):
		m.g.trinkets.erase(id)
	else:
		m.g.trinkets.append(id)

func card(id: String) -> void:
	var all: Array = Seer.CARDS.keys()
	all.erase(id)
	all.shuffle()
	m.seer_used = false
	Pool.note_book(m.g)["deal"] = [id, all[0], all[1]]
	m.hall.teller.reset()

func force(s: int, n: int) -> void:
	m.g.forced = [s, n]
	if m.g.spins <= 0:
		m.g.spins = 1

func guest(id: String) -> void:
	var g = m.g
	if id == "lion" and g.trinkets.is_empty():
		g.trinkets.append("wedge")
	g.make_guest(id)
	m.show_guest(true)

func go(p: Vector3, y: float) -> void:
	if m.busy or m.picking:
		return
	if m.view != "walk":
		m.leave_seat()
	m.player.place(p, y)
	m.set_view("walk", 0.0)

func go_night(n: int) -> void:
	if m.busy or m.picking:
		return
	m.to_vince()
	m.busy = true
	m.g.night = n
	if n >= 2 and not m.g.uncovered.has("still"):
		m.g.uncovered.append("still")
	if n >= 3 and not m.g.uncovered.has("table"):
		m.g.uncovered.append("table")
	m.next_night()

## A picture and all numbers in one folder, so a bug can be sent to somebody.
func report() -> void:
	var was := visible
	visible = false
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
	var dir := "user://test_reports"
	DirAccess.make_dir_recursive_absolute(dir)
	var name_ := Time.get_datetime_string_from_system().replace(":", "-")
	if DisplayServer.get_name() != "headless":
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, name_])
	var f := FileAccess.open("%s/%s.txt" % [dir, name_], FileAccess.WRITE)
	f.store_string("LAST CALL %s\n%s\n\n%s\n" % [ProjectSettings.get_setting("application/config/version", ""), state(), JSON.stringify(m.g.dump(), "  ")])
	f.close()
	visible = was
	m.hud.note("Saved: %s" % ProjectSettings.globalize_path(dir), 5.0)
