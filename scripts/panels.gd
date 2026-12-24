class_name Panels
extends Control
## Full screen menus: the suitcase shop, and the cheese board (upgrades, who you are, things you found).
const TEX: Texture2D = preload("res://assets/tex/items.png")
const ORDER := ["alarm", "apple", "ashtray", "book", "boombox", "bread", "bucket", "bulb", "bull", "bust", "cake", "can", "cheat", "cheese", "chest", "duck", "elephant", "glasses", "gnome", "goblet", "jug", "lens", "lighter", "lion", "medkit", "nag", "poison", "pot", "stallion", "tape", "trap", "watch", "wedge"]
const RCOL := [Color("a08a6a"), Color("4fa8e8"), Color("ffb02a")]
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
	bg.color = Color(0.045, 0.028, 0.024, 0.95)
	m.hud.put(bg, Rect2(0, 0, 640, 360), self)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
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

func text(t: String, r: Rect2, col := Hud.CREAM, size_ := 20, al := HORIZONTAL_ALIGNMENT_CENTER, wrap := false, font: Font = null) -> Label:
	var l: Label = m.hud.label(size_, col, font)
	l.text = t
	if wrap:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	m.hud.put(l, r, body, al)
	return l

func btn(t: String, r: Rect2, act: Callable, on := true) -> Button:
	var b: Button = m.hud.button(t, act)
	b.disabled = not on
	b.add_theme_color_override("font_disabled_color", Color("6a5644"))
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

func card(r: Rect2, col: Color, fill := Color("24130d")) -> void:
	var p := Panel.new()
	var s := StyleBoxFlat.new()
	s.bg_color = fill
	s.border_color = col
	s.set_border_width_all(2)
	s.set_corner_radius_all(5)
	p.add_theme_stylebox_override("panel", s)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.hud.put(p, r, body)

# ---------------------------------------------------------------- the suitcase

func open_shop() -> void:
	show()
	draw_shop()

func draw_shop() -> void:
	clear()
	var g: Rules = m.g
	text("VINCE'S SUITCASE", Rect2(0, 8, 640, 40), Hud.GOLD, 40, HORIZONTAL_ALIGNMENT_CENTER, false, m.hud.title_font)
	text(Hud.money(g.cash), Rect2(20, 10, 160, 36), Hud.GOLD, 40, HORIZONTAL_ALIGNMENT_LEFT)
	text("OWED %s" % Hud.money(g.debt) if g.debt > 0 else "PAID UP", Rect2(460, 16, 160, 22), Color("e8463a") if g.cash < g.debt else Color("8fbf5a"), 20, HORIZONTAL_ALIGNMENT_RIGHT)
	for i in 3:
		var r := Rect2(74 + i * 168, 54, 156, 172)
		if i >= g.stock.size():
			card(r, Color("3a2a22"))
			text("SOLD", Rect2(r.position + Vector2(0, 70), Vector2(156, 24)), Hud.DIM)
			continue
		var id: String = g.stock[i]
		var t: Array = Rules.TRINKETS[id]
		card(r, RCOL[t[2]])
		icon(id, Rect2(r.position + Vector2(47, 6), Vector2(62, 62)))
		text(t[0], Rect2(r.position + Vector2(4, 68), Vector2(148, 20)), Hud.GOLD)
		text(Rules.RARITY[t[2]], Rect2(r.position + Vector2(4, 84), Vector2(148, 18)), RCOL[t[2]], 13)
		text(t[1], Rect2(r.position + Vector2(8, 100), Vector2(140, 46)), Hud.CREAM, 14, HORIZONTAL_ALIGNMENT_CENTER, true)
		var full := g.trinkets.size() >= g.slots()
		btn("POCKETS FULL" if full else "BUY %s" % Hud.money(g.item_price(id)), Rect2(r.position + Vector2(18, 146), Vector2(120, 22)), func():
			if m.g.buy_item(id):
				m.found(id)
				m.play("register", -8)
				m.play("chips", -6)
			else:
				m.play("click", -6, 0.6)
			draw_shop(), not full and g.cash >= g.item_price(id))
	text("YOUR POCKETS  %d / %d   (click to sell)" % [g.trinkets.size(), g.slots()], Rect2(0, 232, 640, 20), Hud.DIM)
	var n := g.slots()
	var info := text("", Rect2(40, 302, 560, 20), Hud.CREAM)
	for i in n:
		var r := Rect2(320 - n * 25 + i * 50, 252, 46, 46)
		if i < g.trinkets.size():
			var id: String = g.trinkets[i]
			var b := btn("", r, func():
				m.g.sell_item(id)
				m.play("register", -10, 1.1)
				draw_shop())
			icon(id, r.grow(-4))
			b.mouse_entered.connect(func(): info.text = "%s:  %s   Sells for %s" % [Rules.TRINKETS[id][0], Rules.TRINKETS[id][1], Hud.money(m.g.sell_price(id))])
			b.mouse_exited.connect(func(): info.text = "")
		else:
			card(r, Color("3a2a22"))
	var rp := g.reroll_price()
	btn("NEW STUFF  %s" % ("FREE" if rp == 0 else Hud.money(rp)), Rect2(170, 328, 145, 24), func():
		if m.g.reroll():
			m.play("cards", -4)
		draw_shop(), g.cash >= rp)
	btn("CLOSE", Rect2(325, 328, 145, 24), close)

# ---------------------------------------------------------------- the cheese board

func open_board(t: String) -> void:
	tab = t
	pick_kit = m.save.kit
	show()
	m.play("cards", -12)
	draw_board()

func draw_board() -> void:
	clear()
	text("%d CHEESE" % int(m.save.cheese), Rect2(20, 12, 160, 36), Hud.GOLD, 40, HORIZONTAL_ALIGNMENT_LEFT)
	var tabs := [["who", "WHO ARE YOU"], ["up", "UPGRADES"], ["things", "THINGS FOUND"]]
	for i in 3:
		var b := btn(tabs[i][1], Rect2(196 + i * 112, 16, 106, 24), func():
			tab = tabs[i][0]
			m.play("click", -12)
			draw_board())
		if tab == tabs[i][0]:
			b.add_theme_color_override("font_color", Hud.GOLD)
	btn("BACK", Rect2(546, 16, 76, 24), close)
	match tab:
		"who": _who()
		"up": _up()
		"things": _things()

func _who() -> void:
	var i := 0
	for k in Rules.KITS:
		var d: Array = Rules.KITS[k]
		var own: bool = m.save.kits.has(k)
		var r := Rect2(20 + (i % 3) * 202, 56 + (i / 3) * 122, 196, 114)
		card(r, Hud.GOLD if pick_kit == k else Color("5a3a24"), Color("3a1c12") if pick_kit == k else Color("20110c"))
		icon(KIT_ICON[k], Rect2(r.position + Vector2(8, 10), Vector2(46, 46)), not own)
		text(d[0], Rect2(r.position + Vector2(60, 8), Vector2(130, 20)), Hud.GOLD, 20, HORIZONTAL_ALIGNMENT_LEFT)
		text(d[1], Rect2(r.position + Vector2(60, 27), Vector2(130, 56)), Hud.CREAM, 14, HORIZONTAL_ALIGNMENT_LEFT, true)
		btn(("CHOSEN" if pick_kit == k else "CHOOSE") if own else "%d CHEESE" % d[2], Rect2(r.position + Vector2(38, 87), Vector2(120, 21)), func():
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
		i += 1
	var lv := mini(int(m.save.asc), 4)
	if lv > 0:
		var parts := []
		for j in range(1, lv + 1):
			parts.append(Rules.LEVELS[j])
		text("Deed %d of 5:  %s" % [int(m.save.asc), ".  ".join(parts)], Rect2(20, 298, 600, 20), Color("e8846a"), 15)
	btn("SIT DOWN", Rect2(230, 322, 180, 28), func():
		hide()
		m.start_run())

func _up() -> void:
	var i := 0
	for k in Rules.PERKS:
		var p: Array = Rules.PERKS[k]
		var lv := int(m.save.perks.get(k, 0))
		var mx: int = p[2].size()
		var r := Rect2(20 + (i % 2) * 303, 54 + (i / 2) * 53, 297, 48)
		card(r, Hud.GOLD if lv >= mx else Color("5a3a24"), Color("20110c"))
		text(p[0], Rect2(r.position + Vector2(10, 4), Vector2(180, 20)), Hud.GOLD, 20, HORIZONTAL_ALIGNMENT_LEFT)
		text(p[1], Rect2(r.position + Vector2(10, 23), Vector2(190, 20)), Hud.CREAM, 14, HORIZONTAL_ALIGNMENT_LEFT)
		for j in mx:
			var c := ColorRect.new()
			c.color = Hud.GOLD if j < lv else Color("3a2418")
			m.hud.put(c, Rect2(r.position + Vector2(140 + j * 13, 9), Vector2(10, 9)), body)
		btn("MAX" if lv >= mx else "%d CHEESE" % p[2][lv], Rect2(r.position + Vector2(206, 12), Vector2(82, 23)), func():
			m.save.cheese = int(m.save.cheese) - p[2][lv]
			m.save.perks[k] = lv + 1
			m.play("payout", -10)
			m.store_save()
			draw_board(), lv < mx and int(m.save.cheese) >= p[2][mini(lv, mx - 1)])
		i += 1
	text("Cheese comes from paid nights, dares and walking out.", Rect2(0, 326, 640, 20), Hud.DIM)

func _things() -> void:
	var info := text("Point at something. Empty shapes are things you never had.", Rect2(20, 318, 600, 22), Hud.CREAM)
	var i := 0
	for k in Rules.TRINKETS:
		var r := Rect2(45 + (i % 11) * 50, 60 + (i / 11) * 62, 46, 46)
		var seen: bool = m.save.seen.has(k)
		var b := btn("", r, func(): pass)
		icon(k, r.grow(-4), not seen)
		var t: Array = Rules.TRINKETS[k]
		b.mouse_entered.connect(func(): info.text = "%s  (%s):  %s" % [t[0], Rules.RARITY[t[2]], t[1]] if seen else "??? (%s)" % Rules.RARITY[t[2]])
		i += 1
	text("%d OF %d FOUND" % [m.save.seen.size(), Rules.TRINKETS.size()], Rect2(0, 290, 640, 22), Hud.GOLD)
