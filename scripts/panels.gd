class_name Panels
extends Control
## Full screen menus: who you play as, upgrades for cheese, and the things you found.
const TEX: Texture2D = preload("res://assets/tex/items.png")
const ORDER := ["alarm", "apple", "ashtray", "book", "boombox", "bread", "bucket", "bulb", "bull", "bust", "cake", "can", "cheat", "cheese", "chest", "duck", "elephant", "glasses", "gnome", "goblet", "jug", "lens", "lighter", "lion", "medkit", "nag", "poison", "pot", "stallion", "tape", "trap", "watch", "wedge", "ball8", "ball1", "seer"]
const LOCK := 11
const TOP := 54.0 # every page starts here ...
const FOOT := 318.0 # ... and its last line stands here
const ICONS := { "cash": 0, "smokes": 1, "health": 2, "spins": 3, "slots": 4, "offers": 5, "haggle": 6, "reroll": 7, "limit": 8, "mercy": 9, "regular": 12, "fisher": 13, "smoker": 14, "drunk": 15, "gambler": 16, "nephew": 17 }
var m
var tab := ""
var sure := false # PLAY was pressed once while an old game is still there
var daily := false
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
	bg.color = Color(0.03, 0.02, 0.018, 0.88)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.hud.put(bg, Rect2(-900, -600, 2440, 1560), self)
	body.size = size
	body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(body)
	hide()

func close() -> void:
	hide()
	if not m.in_run:
		m.title_ui.show()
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
		t.modulate = Color(0.25, 0.22, 0.20)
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
	sure = false
	pick_kit = m.save.kit
	show()
	m.hud.fade_in(self)
	m.title_ui.hide()
	m.play("cards", -12)
	draw_board()

func play() -> void:
	if m.in_run:
		return
	if not sure and m.read_run() is Dictionary: # a new game ends the old one: ask once
		sure = true
		draw_board()
		return
	hide()
	m.start_run()

func is_open(night: int) -> bool:
	return int(m.save.best) >= night

func draw_board() -> void:
	clear()
	var tabs := [["who", "Characters"], ["up", "Upgrades"], ["things", "Items"], ["goals", "Achievements"]]
	for i in 4:
		var b := btn(tabs[i][1], Rect2([40, 134, 218, 284][i], 18, [90, 80, 62, 108][i], 26), func():
			tab = tabs[i][0]
			m.play("click", -12)
			draw_board())
		b.add_theme_font_size_override("font_size", 14)
		if tab == tabs[i][0]:
			b.add_theme_stylebox_override("normal", b.get_theme_stylebox("hover"))
			b.add_theme_color_override("font_color", Hud.BLACK)
	m.hud.menu_icon(9, Rect2(404, 16, 30, 30), body)
	text("%d cheese" % int(m.save.cheese), Rect2(436, 22, 90, 20), Hud.GOLD, 15, HORIZONTAL_ALIGNMENT_LEFT)
	var bk := btn("Back", Rect2(530, 18, 70, 26), close)
	bk.add_theme_font_size_override("font_size", 14)
	match tab:
		"who": _who()
		"up": _up()
		"things": _things()
		"goals": _goals()

func _who() -> void:
	var i := 0
	for k in Rules.KITS:
		var d: Array = Rules.KITS[k]
		var own: bool = m.save.kits.has(k) or is_open(d[2])
		var at := Vector2(40 + (i % 3) * 189, TOP + (i / 3) * 118)
		var c: Button = m.hud.card_button(Rect2(at, Vector2(182, 111)), body, func():
			pick_kit = k
			m.save.kit = k
			m.store_save()
			m.play("chips", -10)
			draw_board(), pick_kit == k)
		c.disabled = not own
		var ic: TextureRect = m.hud.menu_icon(ICONS[k], Rect2(at + Vector2(6, 8), Vector2(52, 52)), body)
		text(d[0], Rect2(at + Vector2(62, 10), Vector2(118, 18)), (Hud.GOLD if pick_kit == k else Hud.INK) if own else Hud.FADED, 11, HORIZONTAL_ALIGNMENT_LEFT, false, m.hud.f40)
		if own:
			text(d[1], Rect2(at + Vector2(62, 27), Vector2(114, 80)), Hud.INK, 12, HORIZONTAL_ALIGNMENT_LEFT, true)
			if pick_kit == k:
				text("You", Rect2(at + Vector2(6, 64), Vector2(52, 18)), Hud.GOLD, 12)
		else:
			ic.modulate = Color(0.10, 0.09, 0.085)
			m.hud.menu_icon(LOCK, Rect2(at + Vector2(18, 24), Vector2(30, 30)), body)
			text("Opens after night %d" % d[2], Rect2(at + Vector2(62, 27), Vector2(114, 40)), Hud.FADED, 12, HORIZONTAL_ALIGNMENT_LEFT, true)
		i += 1
	var lv := mini(int(m.save.asc), 4)
	if lv > 0:
		var parts := []
		for j in range(1, lv + 1):
			parts.append(Rules.LEVELS[j])
		text("%d / 5 keys. Harder now:\n%s" % [mini(int(m.save.asc), 5), ".  ".join(parts)], Rect2(40, 291, 400, 34), Hud.FADED, 11, HORIZONTAL_ALIGNMENT_LEFT, true)
	if sure:
		var old = m.read_run()
		text("Your game on night %d will be gone. Really?" % int(old.g.night if old is Dictionary else 1), Rect2(300, 334, 300, 16), Hud.RED, 12, HORIZONTAL_ALIGNMENT_RIGHT)
	var go := btn("YES, PLAY" if sure else "PLAY", Rect2(464, 298, 136, 34), play)
	go.add_theme_font_override("font", m.hud.f40)
	go.add_theme_font_size_override("font_size", 16 if sure else 20)
	var st: StyleBoxFlat = go.get_theme_stylebox("normal").duplicate()
	st.bg_color = Color("8c2018")
	go.add_theme_stylebox_override("normal", st)

func _up() -> void:
	var i := 0
	for k in Rules.PERKS:
		var p: Array = Rules.PERKS[k]
		var lv := int(m.save.perks.get(k, 0))
		var mx: int = p[2].size()
		var open: bool = is_open(p[3]) or lv > 0
		var full: bool = lv >= mx
		var can: bool = open and not full and int(m.save.cheese) >= p[2][mini(lv, mx - 1)]
		var at := Vector2(40 + (i % 2) * 284, TOP + (i / 2) * 51)
		var c: Button = m.hud.card_button(Rect2(at, Vector2(276, 46)), body, func():
			m.save.cheese = int(m.save.cheese) - p[2][lv]
			m.save.perks[k] = lv + 1
			m.play("payout", -10)
			m.store_save()
			draw_board())
		c.disabled = not can
		var ic: TextureRect = m.hud.menu_icon(ICONS[k], Rect2(at + Vector2(4, 2), Vector2(42, 42)), body)
		text(p[0], Rect2(at + Vector2(52, 6), Vector2(150, 18)), Hud.INK if open else Hud.FADED, 11, HORIZONTAL_ALIGNMENT_LEFT, false, m.hud.f40)
		if open:
			text(p[1], Rect2(at + Vector2(52, 22), Vector2(170, 18)), Hud.INK, 11, HORIZONTAL_ALIGNMENT_LEFT)
			text("FULL" if full else "%d cheese" % p[2][lv], Rect2(at + Vector2(200, 7), Vector2(70, 18)), Hud.FADED if full else (Hud.GOLD if can else Hud.RED), 12, HORIZONTAL_ALIGNMENT_RIGHT)
			text("%d / %d" % [lv, mx], Rect2(at + Vector2(200, 23), Vector2(70, 18)), Hud.FADED, 11, HORIZONTAL_ALIGNMENT_RIGHT)
		else:
			ic.modulate = Color(0.10, 0.09, 0.085)
			m.hud.menu_icon(LOCK, Rect2(at + Vector2(12, 10), Vector2(27, 27)), body)
			text("Opens after night %d" % p[3], Rect2(at + Vector2(52, 22), Vector2(200, 18)), Hud.FADED, 11, HORIZONTAL_ALIGNMENT_LEFT)
		i += 1
	text("Forever yours. You get cheese every night you pay.", Rect2(40, FOOT, 560, 18), Hud.FADED, 12)

## Two kinds of things: items that stay with you, and what you buy again every day and use up.
func _things() -> void:
	for i in 2:
		var on := daily == (i == 1)
		var b := btn(["Items: yours to keep", "Every day: you use them up"][i], Rect2(40 + i * 166, TOP, 160, 22), func():
			daily = i == 1
			m.play("click", -12)
			draw_board())
		if on:
			b.add_theme_color_override("font_color", Hud.GOLD)
	if daily:
		_daily()
		return
	var info := text("Dark = not found yet", Rect2(40, 274, 560, 48), Hud.INK, 13, HORIZONTAL_ALIGNMENT_CENTER, true)
	var i := 0
	for k in Rules.TRINKETS:
		var r := Rect2(40 + (i % 11) * 51.2, 80 + (i / 11) * 62, 48, 57)
		var seen: bool = m.save.seen.has(k)
		var z: Button = m.hud.card_button(r, body, func(): pass)
		icon(k, Rect2(r.position + Vector2(3, 7), Vector2(42, 42)), not seen)
		var t: Array = Rules.TRINKETS[k]
		z.mouse_entered.connect(func(): 
			info.add_theme_color_override("font_color", Hud.RARE[t[2]] if seen else Hud.INK)
			info.text = "%s%s:  %s\nBest with: %s" % [t[0].capitalize(), ["", " (rare)", " (legendary)"][t[2]], t[1], partners(k)] if seen else "Not found yet")
		i += 1
	text("%d / %d found" % [m.save.seen.size(), Rules.TRINKETS.size()], Rect2(400, TOP + 2, 200, 18), Hud.FADED, 12, HORIZONTAL_ALIGNMENT_RIGHT)

const GOODS_TEX: Texture2D = preload("res://assets/tex/goods.png")
const DAILY := [["Beer", "+1 spin.  Glass +1"], ["Vodka", "Next win +1x.  Glass +2"], ["Smokes", "3 smokes. Click a reel: 1 smoke spins it again.  Glass +1"], ["Lime", "Glass -4.  One a night"],
	["Moonshine", "From your still, night 4.  Drink it: next win +3x, glass +4.  Machine: 5 lucky spins.  Vince: sleeps, no stealing"],
	["The glass", "Every drink and smoke fills it. The fuller it is, the bigger your wins. Full: you pass out and the night is over"]]
const DAILY_PIC := [0, 1, 2, 4, 5, -1] # places in goods.png, the glass has its own picture

func _daily() -> void:
	for i in DAILY.size():
		var at := Vector2(40 + (i % 2) * 284, 84 + (i / 2) * 76)
		var bg := ColorRect.new()
		bg.color = Color(Hud.INK, 0.06)
		bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		m.hud.put(bg, Rect2(at, Vector2(276, 70)), body)
		var pic := TextureRect.new()
		var a := AtlasTexture.new()
		a.atlas = GOODS_TEX if DAILY_PIC[i] >= 0 else Hud.GLASS
		a.region = Rect2(DAILY_PIC[i] * 192, 0, 192, 192) if DAILY_PIC[i] >= 0 else Rect2(12 * 96, 0, 96, 187)
		pic.texture = a
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		pic.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		m.hud.put(pic, Rect2(at + Vector2(6, 7), Vector2(56, 56)), body)
		text(DAILY[i][0], Rect2(at + Vector2(70, 5), Vector2(200, 16)), Hud.GOLD, 12, HORIZONTAL_ALIGNMENT_LEFT, false, m.hud.f40)
		text(DAILY[i][1], Rect2(at + Vector2(70, 20), Vector2(202, 50)), Hud.INK, 11, HORIZONTAL_ALIGNMENT_LEFT, true)

func _goals() -> void:
	var i := 0
	for k in Goals.LIST:
		var d: Array = Goals.LIST[k]
		var own: bool = m.save.goals.has(k)
		var at := Vector2(40 + (i % 3) * 189, TOP + (i / 3) * 32.5)
		var bg := ColorRect.new()
		bg.color = Color(Hud.INK, 0.13 if own else 0.04)
		bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		m.hud.put(bg, Rect2(at, Vector2(182, 30)), body)
		var ic: TextureRect = m.hud.goal_icon(k, Rect2(at + Vector2(4, 1), Vector2(28, 28)), body)
		if not own:
			ic.modulate = Color(0.42, 0.39, 0.36)
		text(d[0], Rect2(at + Vector2(38, 1), Vector2(144, 14)), Hud.GOLD if own else Hud.FADED, 10, HORIZONTAL_ALIGNMENT_LEFT, false, m.hud.f40)
		text(d[1], Rect2(at + Vector2(38, 13), Vector2(144, 16)), Hud.INK if own else Hud.FADED, 11, HORIZONTAL_ALIGNMENT_LEFT)
		i += 1
	text("%d / %d done.  Each one gives cheese." % [m.save.goals.size(), Goals.LIST.size()], Rect2(40, FOOT, 560, 18), Hud.INK, 13)
