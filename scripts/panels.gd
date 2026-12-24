class_name Panels
extends Control
## Full screen menus: the suitcase shop, and the cheese board (upgrades, who you are, things you found).
const TEX: Texture2D = preload("res://assets/tex/items.png")
const ORDER := ["alarm", "apple", "ashtray", "book", "boombox", "bread", "bucket", "bulb", "bull", "bust", "cake", "can", "cheat", "cheese", "chest", "duck", "elephant", "glasses", "gnome", "goblet", "jug", "lens", "lighter", "lion", "medkit", "nag", "poison", "pot", "stallion", "tape", "trap", "watch", "wedge"]
const KIT_ICON := { "regular": "ashtray", "fisher": "can", "smoker": "lighter", "drunk": "goblet", "gambler": "cheat", "nephew": "trap" }
var m
var tab := ""
var body := Control.new()
var pick_kit := "regular"

static func region(id: String) -> Rect2:
	var i := ORDER.find(id)
	return Rect2((i % 8) * 128, (i / 8) * 128, 128, 128)

func setup(main) -> void:
	m = main
	size = Vector2(640, 360)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var bg := ColorRect.new()
	bg.color = Color(0.03, 0.02, 0.018, 0.72)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.hud.put(bg, Rect2(0, 0, 640, 360), self)
	m.hud.paper(Rect2(40, 14, 560, 332), self)
	m.hud.rule(Rect2(50, 21, 540, 2), self)
	m.hud.rule(Rect2(50, 25, 540, 1), self)
	body.size = size
	body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(body)
	hide()

func close() -> void:
	hide()
	m.play("cards", -12, 0.8)
	m.refresh()
	m.title_refresh()

func clear() -> void:
	for c in body.get_children():
		c.queue_free()

func text(t: String, r: Rect2, col := Hud.INK, size_ := 12, al := HORIZONTAL_ALIGNMENT_CENTER, wrap := false, font: Font = null) -> Label:
	var l: Label = m.hud.label(size_, col, font)
	l.text = t
	if wrap:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	m.hud.put(l, r, body, al)
	return l

func btn(t: String, r: Rect2, act: Callable, on := true) -> Button:
	var b: Button = m.hud.button(t, act)
	b.disabled = not on
	m.hud.put(b, r, body)
	return b

func icon(id: String, r: Rect2, dim := false) -> void:
	var t := TextureRect.new()
	var a := AtlasTexture.new()
	a.atlas = TEX
	a.region = region(id)
	t.texture = a
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if dim:
		t.modulate = Color(0.05, 0.04, 0.04)
	m.hud.put(t, r, body)

static func partners(id: String) -> String:
	var o := []
	for c in Rules.COMBOS:
		var d: Array = Rules.COMBOS[c]
		if d[1] == id or d[2] == id:
			o.append("%s" % Rules.TRINKETS[d[2] if d[1] == id else d[1]][0].to_lower())
	return " or ".join(o) if o.size() > 0 else "nothing"

# ---------------------------------------------------------------- the cheese board

func open_board(t: String) -> void:
	tab = t
	pick_kit = m.save.kit
	show()
	m.play("cards", -12)
	draw_board()

func draw_board() -> void:
	clear()
	var tabs := [["who", "Who are you"], ["up", "Upgrades"], ["things", "Things found"]]
	for i in 3:
		var r := Rect2(60 + i * 104, 33, 98, 18)
		var b := btn(tabs[i][1], r, func():
			tab = tabs[i][0]
			m.play("click", -12)
			draw_board())
		if tab == tabs[i][0]:
			b.add_theme_stylebox_override("normal", b.get_theme_stylebox("hover"))
			b.add_theme_color_override("font_color", Hud.CREAM)
	text("%d cheese" % int(m.save.cheese), Rect2(390, 34, 110, 18), Hud.INK, 13, HORIZONTAL_ALIGNMENT_RIGHT)
	btn("Back", Rect2(520, 33, 60, 18), close)
	match tab:
		"who": _who()
		"up": _up()
		"things": _things()

func _who() -> void:
	var i := 0
	for k in Rules.KITS:
		var d: Array = Rules.KITS[k]
		var own: bool = m.save.kits.has(k)
		var at := Vector2(60 + (i % 3) * 176, 66 + (i / 3) * 112)
		icon(KIT_ICON[k], Rect2(at + Vector2(0, 2), Vector2(40, 40)), not own)
		text(d[0], Rect2(at + Vector2(46, 0), Vector2(122, 18)), Hud.RED if pick_kit == k else Hud.INK, 11, HORIZONTAL_ALIGNMENT_LEFT, false, m.hud.f40)
		text(d[1], Rect2(at + Vector2(46, 17), Vector2(120, 60)), Hud.INK, 11, HORIZONTAL_ALIGNMENT_LEFT, true)
		if pick_kit != k:
			btn("This one" if own else "%d cheese" % d[2], Rect2(at + Vector2(46, 78), Vector2(74, 17)), func():
				if not m.save.kits.has(k):
					if int(m.save.cheese) < d[2]:
						return
					m.save.cheese = int(m.save.cheese) - d[2]
					m.save.kits.append(k)
					m.play("payout", -10)
				pick_kit = k
				m.save.kit = k
				m.store_save()
				m.play("chips", -10)
				draw_board(), own or int(m.save.cheese) >= d[2])
		else:
			text("That is you.", Rect2(at + Vector2(46, 78), Vector2(100, 17)), Hud.FADED, 11, HORIZONTAL_ALIGNMENT_LEFT)
		i += 1
	var lv := mini(int(m.save.asc), 4)
	if lv > 0:
		var parts := []
		for j in range(1, lv + 1):
			parts.append(Rules.LEVELS[j].to_lower())
		text("Deed %d of 5:  %s" % [int(m.save.asc), ",  ".join(parts)], Rect2(60, 291, 520, 18), Hud.RED, 11)
	btn("Sit down", Rect2(260, 314, 120, 22), func():
		hide()
		m.start_run())

func _up() -> void:
	var i := 0
	for k in Rules.PERKS:
		var p: Array = Rules.PERKS[k]
		var lv := int(m.save.perks.get(k, 0))
		var mx: int = p[2].size()
		var at := Vector2(60 + (i % 2) * 268, 64 + (i / 2) * 48)
		text(p[0], Rect2(at, Vector2(170, 18)), Hud.INK, 11, HORIZONTAL_ALIGNMENT_LEFT, false, m.hud.f40)
		text(p[1], Rect2(at + Vector2(0, 16), Vector2(176, 18)), Hud.INK, 11, HORIZONTAL_ALIGNMENT_LEFT)
		m.hud.rule(Rect2(at + Vector2(0, 38), Vector2(252, 1)), body, Color("b8a988"))
		for j in mx:
			m.hud.rule(Rect2(at + Vector2(180 + j * 0, 6) + Vector2(-10 * (mx - j), 0), Vector2(7, 7)), body, Hud.RED if j < lv else Color("c9ba98"))
		btn("full" if lv >= mx else "%d cheese" % p[2][lv], Rect2(at + Vector2(184, 8), Vector2(68, 17)), func():
			m.save.cheese = int(m.save.cheese) - p[2][lv]
			m.save.perks[k] = lv + 1
			m.play("payout", -10)
			m.store_save()
			draw_board(), lv < mx and int(m.save.cheese) >= p[2][mini(lv, mx - 1)])
		i += 1
	text("You get cheese for paid nights, dares and pieces of the deed.", Rect2(60, 318, 520, 18), Hud.FADED, 11)

func _things() -> void:
	var info := text("Dark shapes are things you never had.", Rect2(60, 296, 520, 32), Hud.INK, 11, HORIZONTAL_ALIGNMENT_CENTER, true)
	var i := 0
	for k in Rules.TRINKETS:
		var r := Rect2(74 + (i % 11) * 45, 66 + (i / 11) * 70, 38, 38)
		var seen: bool = m.save.seen.has(k)
		icon(k, r, not seen)
		var z := Control.new()
		m.hud.put(z, r, body)
		var t: Array = Rules.TRINKETS[k]
		z.mouse_entered.connect(func(): info.text = "%s.  %s  Goes with %s." % [t[0].capitalize(), t[1], partners(k)] if seen else "?")
		i += 1
	text("%d of %d" % [m.save.seen.size(), Rules.TRINKETS.size()], Rect2(60, 276, 520, 18), Hud.FADED, 11)
