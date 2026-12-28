class_name Hud
extends CanvasLayer
## 2D layer. Rule: the bar itself shows things, this layer only shows what the bar can not.
## No boxes: light words on a soft shadow, one text font, one poster font, one hand.
signal advanced
signal chosen(i: int)
const CREAM := Color("efe3c6")
const GOLD := Color("f0c558")
const RED := Color("e4553f")
const DIM := Color("cfc09f") # small words on lit wood: with the shade at least 6.2 to 1 (21:9, lightest spot), it was 2.3
const INK := Color("efe3c6")
const BLACK := Color("14100f")
const RARE := [INK, Color("8fd0ff"), Color("ff9d4d")]
const FADED := Color("b9a98a")
const CARD: Texture2D = preload("res://assets/tex/card.png")
const SHADE: Texture2D = preload("res://assets/tex/shade.png")
var f20: Font = preload("res://assets/fonts/OldStandard-Bold.ttf")
var f40: Font = preload("res://assets/fonts/Ultra.ttf")
var hand: Font = preload("res://assets/fonts/Kalam.ttf")
var title_font: Font = f40
var root := Control.new()
var stats := Control.new()
var cross := Control.new()
var pips := Control.new()
var speech := Control.new()
var card := Control.new()
var cross_hot := false
var hint_l: Label
var bark_l: Label
var bark_t := 0.0
var bark_bg: NinePatchRect
var card_bg: NinePatchRect
var shade_l: NinePatchRect
var shade_r: NinePatchRect
var shade_b: Array[NinePatchRect] = []
var bark_low := false # at the machine the news stand under the buttons, not on them
var cash_l: Label
var debt_l: Label
var night_l: Label
var spins_l: Label
var extra_l: Label
var bonus_l: Label
var spins_t: Label
var last_spins := -1
var bottle_box := Control.new()
var bottle_sell: Label
var vis_health := 10.0
var vis_drunk := 0.0
var tip_bg: NinePatchRect
var tip_bg2: NinePatchRect
var tip_up := false # over the bar: Vince stands behind the price tags
var tip_t: Label
var tip_d: Label
var tip_p: Label
var back := -1
var toasts: Array = []
var toast_box: Control
var speech_n: Label
var speech_t: Label
var btns := HBoxContainer.new()
var typing := false
var waiting := false
var full := ""
var shown := 0.0
var blip: Callable
var sfx: Callable
var book_on := false
var book_skip := false
var g: Rules
var shown_cash := 0.0
var held := 0.0 # a prize of an old slot that still turns: yours, but not shown yet
var tip_side := false
var tip_x := 0.0 # another place for the tag when it hangs at the side
var card_t := 0.0

func label(size: int, col: Color, font: Font = null) -> Label:
	var l := Label.new()
	l.add_theme_font_override("font", font if font else (f40 if size >= 40 else f20))
	l.add_theme_font_size_override("font_size", 13 if size == 20 else (24 if size == 40 else size))
	l.add_theme_color_override("font_color", col)
	l.add_theme_constant_override("line_spacing", 0)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

## Text that floats over the 3D picture gets a soft shadow instead of a box.
func float_label(size: int, col: Color, font: Font = null) -> Label:
	var l := label(size, col, font)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.92))
	l.add_theme_constant_override("shadow_offset_x", 1)
	l.add_theme_constant_override("shadow_offset_y", 1)
	l.add_theme_constant_override("shadow_outline_size", 3)
	return l

func put(l: Control, r: Rect2, parent: Control, al := HORIZONTAL_ALIGNMENT_LEFT) -> void:
	parent.add_child(l)
	l.position = r.position
	l.size = r.size
	if l is Label:
		l.horizontal_alignment = al

## A soft shadow behind the words. No edges, so nothing looks glued on.
func paper(r: Rect2, parent: Control) -> NinePatchRect:
	var p := NinePatchRect.new()
	p.texture = SHADE
	for i in 4:
		p.set_patch_margin(i, 34)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	put(p, r.grow(16), parent)
	return p

func rule(r: Rect2, parent: Control, col := INK) -> void:
	var c := ColorRect.new()
	c.color = col
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	put(c, r, parent)

var corner := {} # label: [place on 640x360, which corner]

func _ready() -> void:
	layer = 10
	add_child(root)
	root.size = Vector2(640, 360)
	get_viewport().size_changed.connect(center)
	center()
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for c in [stats, speech, pips, card, cross]:
		c.size = Vector2(640, 360)
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(stats)
	# a soft dark corner under the numbers and under the news, so lit wood never eats the words
	shade_l = paper(Rect2(4, 0, 170, 88), stats)
	shade_r = paper(Rect2(536, 0, 100, 78), stats)
	bark_bg = paper(Rect2(140, 14, 360, 22), stats)
	for i in 2: # health and drunk hang in front of the price tags, that needs two
		shade_b.append(paper(Rect2(6, 322, 176, 34), stats))
	for s in [shade_l, shade_r]:
		s.self_modulate.a = 0.62
	cash_l = float_label(26, CREAM, f40); put(cash_l, Rect2(14, 6, 300, 32), stats)
	debt_l = float_label(13, DIM); put(debt_l, Rect2(15, 38, 260, 18), stats)
	bonus_l = float_label(12, GOLD); put(bonus_l, Rect2(15, 55, 180, 32), stats)
	bonus_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	spins_l = float_label(38, CREAM, f40); put(spins_l, Rect2(426, 2, 200, 44), stats, HORIZONTAL_ALIGNMENT_RIGHT)
	spins_l.pivot_offset = Vector2(190, 24)
	spins_t = float_label(14, CREAM); put(spins_t, Rect2(426, 44, 200, 18), stats, HORIZONTAL_ALIGNMENT_RIGHT)
	night_l = float_label(11, DIM); put(night_l, Rect2(426, 61, 200, 16), stats, HORIZONTAL_ALIGNMENT_RIGHT)
	extra_l = float_label(11, GOLD); put(extra_l, Rect2(326, 76, 300, 16), stats, HORIZONTAL_ALIGNMENT_RIGHT)
	for l in [cash_l, debt_l, bonus_l]:
		corner[l] = [l.position, Vector2(-1, -1)]
	corner[shade_l] = [shade_l.position, Vector2(-1, -1)]
	corner[shade_r] = [shade_r.position, Vector2(1, -1)]
	for l in [spins_l, spins_t, night_l, extra_l]:
		corner[l] = [l.position, Vector2(1, -1)]
	center()
	bottle_box.size = Vector2(640, 360)
	bottle_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stats.add_child(bottle_box)
	paper(Rect2(12, 146, 196, 92), bottle_box)
	for i in 5:
		var a := float_label(12, GOLD if i == 0 else CREAM); put(a, Rect2(16, 148 + i * 17, 64, 16), bottle_box)
		var b := float_label(12, FADED); put(b, Rect2(84, 148 + i * 17, 130, 16), bottle_box)
		a.text = ["Moonshine", "Right click", "Machine", "Vince", "Till"][i]
		b.text = ["", "next win +3x, drunk +4", "5 lucky spins", "sleeps, no stealing", ""][i]
		bottle_sell = b
	bottle_box.hide()
	stats.add_child(pips)
	pips.draw.connect(_draw_pips)
	tip_bg = paper(Rect2(0, 0, 10, 10), stats)
	tip_bg2 = paper(Rect2(0, 0, 10, 10), stats) # twice, so the price tags behind it do not mix with the words
	tip_t = label(15, INK); put(tip_t, Rect2(120, 274, 400, 18), stats, HORIZONTAL_ALIGNMENT_CENTER)
	tip_d = label(12, INK); put(tip_d, Rect2(100, 293, 440, 44), stats, HORIZONTAL_ALIGNMENT_CENTER)
	tip_p = label(19, GOLD, f40); put(tip_p, Rect2(120, 290, 400, 24), stats, HORIZONTAL_ALIGNMENT_CENTER)
	hint_l = float_label(12, DIM); put(hint_l, Rect2(120, 340, 400, 16), stats, HORIZONTAL_ALIGNMENT_CENTER)
	bark_l = float_label(15, CREAM); put(bark_l, Rect2(140, 14, 360, 22), stats, HORIZONTAL_ALIGNMENT_CENTER)
	bark_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stats.add_child(cross)
	cross.draw.connect(func():
		cross.draw_circle(Vector2(320, 180), 1.7 if cross_hot else 0.9, CREAM if cross_hot else Color(CREAM, 0.7), true, -1, true))
	root.add_child(card)
	root.add_child(speech)
	for i in 2:
		paper(Rect2(96, 240, 448, 108), speech)
	speech_n = label(11, RED, f40); put(speech_n, Rect2(134, 257, 300, 16), speech)
	speech_t = label(14, INK); put(speech_t, Rect2(134, 273, 372, 46), speech)
	speech_t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	btns.alignment = BoxContainer.ALIGNMENT_END
	btns.add_theme_constant_override("separation", 6)
	put(btns, Rect2(134, 321, 374, 17), speech)
	speech.hide()

## Menus are drawn for 640x360 and stay in the middle of any screen shape.
func center() -> void:
	root.position = ((get_viewport().get_visible_rect().size - Vector2(640, 360)) / 2).round()
	# only the numbers go to the real corners of the screen
	for l in corner:
		var c: Array = corner[l]
		l.position = c[0] + root.position * c[1]

const MENU: Texture2D = preload("res://assets/tex/menu.png")
func menu_icon(i: int, r: Rect2, parent: Control) -> TextureRect:
	var t := TextureRect.new()
	var a := AtlasTexture.new()
	a.atlas = MENU
	a.region = Rect2((i % 6) * 192, (i / 6) * 192, 192, 192)
	t.texture = a
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	put(t, r, parent)
	return t

## The first thing to press in the menu: a small enamel sign, like the one on the door.
func plate_button(text: String, act: Callable) -> Button:
	var b := menu_button(act, Vector2(212, 44))
	var pic := TextureRect.new()
	pic.texture = load("res://assets/tex/plate.png")
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	put(pic, Rect2(0, 0, 212, 44), b)
	var l := label(18, INK, f40)
	l.text = text
	l.name = "word"
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	put(l, Rect2(0, 0, 212, 43), b, HORIZONTAL_ALIGNMENT_CENTER)
	b.pivot_offset = Vector2(106, 22)
	var go := func(on: bool):
		var t := menu_tween(b)
		t.tween_property(pic, "modulate", Color(1.45, 1.30, 1.20) if on else Color.WHITE, 0.10)
		t.tween_property(b, "scale", Vector2.ONE * (1.035 if on else 1.0), 0.10)
	light_up(b, go)
	b.button_down.connect(func(): b.scale = Vector2.ONE * 0.97)
	b.button_up.connect(func(): go.call(b.is_hovered() or b.has_focus()))
	return b

## The rest of the menu: one big word, no box and no line. It lights up and steps aside for the mouse.
func word_button(text: String, act: Callable) -> Button:
	var b := menu_button(act, Vector2(212, 27))
	var l := label(16, INK, f40)
	l.text = text
	l.name = "word"
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	put(l, Rect2(8, 0, 200, 27), b)
	var go := func(on: bool):
		var t := menu_tween(b)
		t.tween_property(l, "position:x", 16.0 if on else 8.0, 0.10)
		t.tween_property(l, "modulate", Color(1.0, 0.80, 0.36) if on else Color.WHITE, 0.10)
	light_up(b, go)
	return b

## Mouse and keyboard light the same thing, and only one thing at a time.
func light_up(b: Button, go: Callable) -> void:
	b.mouse_entered.connect(func():
		var f := b.get_viewport().gui_get_focus_owner()
		if f and f != b:
			f.release_focus()
		go.call(true))
	b.mouse_exited.connect(func(): go.call(b.has_focus()))
	b.focus_entered.connect(go.bind(true))
	b.focus_exited.connect(func(): go.call(b.is_hovered()))
	b.hidden.connect(go.bind(false))

func menu_tween(b: Button) -> Tween:
	if b.has_meta("tw") and b.get_meta("tw") is Tween and b.get_meta("tw").is_valid():
		b.get_meta("tw").kill()
	var t := b.create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	b.set_meta("tw", t)
	return t

func menu_button(act: Callable, size: Vector2) -> Button:
	var b := Button.new()
	b.focus_mode = Control.FOCUS_ALL
	b.custom_minimum_size = size
	for st in ["normal", "hover", "pressed", "disabled", "focus"]:
		b.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	b.pressed.connect(act)
	return b

## An empty flat card. All of it can be clicked.
func card_button(r: Rect2, parent: Control, act: Callable, picked := false) -> Button:
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	for st in ["normal", "hover", "pressed", "disabled"]:
		var s := StyleBoxFlat.new()
		s.bg_color = { "normal": Color(INK, 0.16 if picked else 0.05), "hover": Color(INK, 0.24), "pressed": Color(INK, 0.32), "disabled": Color(0, 0, 0, 0.16) }[st]
		b.add_theme_stylebox_override(st, s)
	b.pressed.connect(act)
	alive(b, 1.0)
	put(b, r, parent)
	return b

## Just a word with a thin line under it. Hover fills it in.
func button(text: String, act: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_override("font", f20)
	b.add_theme_font_size_override("font_size", 12)
	for st in ["normal", "hover", "pressed", "disabled"]:
		var s := StyleBoxFlat.new()
		s.bg_color = { "normal": Color(0, 0, 0, 0.0), "hover": INK, "pressed": RED, "disabled": Color(0, 0, 0, 0.0) }[st]
		s.border_color = Color(INK, 0.55) if st != "disabled" else Color(INK, 0.15)
		s.border_width_bottom = 1
		s.content_margin_left = 8
		s.content_margin_right = 8
		s.content_margin_top = 0
		s.content_margin_bottom = 0
		b.add_theme_stylebox_override(st, s)
	b.add_theme_color_override("font_color", INK)
	b.add_theme_color_override("font_hover_color", BLACK)
	b.add_theme_color_override("font_pressed_color", BLACK)
	b.add_theme_color_override("font_hover_pressed_color", BLACK)
	b.add_theme_color_override("font_disabled_color", Color("7a6d58"))
	b.pressed.connect(act)
	alive(b)
	return b

## Every button answers: a small tick and a small step when the mouse comes, a click when you press.
func alive(b: Button, grow := 1.03) -> void:
	b.mouse_entered.connect(func():
		if b.disabled:
			return
		if sfx.is_valid():
			sfx.call("click", -24.0, 1.5)
		b.pivot_offset = Vector2(0 if b.alignment == HORIZONTAL_ALIGNMENT_LEFT else b.size.x / 2, b.size.y / 2)
		b.create_tween().tween_property(b, "scale", Vector2.ONE * grow, 0.08))
	b.mouse_exited.connect(func(): b.create_tween().tween_property(b, "scale", Vector2.ONE, 0.10))
	b.pressed.connect(func():
		if sfx.is_valid():
			sfx.call("click", -13.0, 0.9))

func fade_in(c: Control, secs := 0.18) -> void:
	c.modulate.a = 0.0
	c.create_tween().tween_property(c, "modulate:a", 1.0, secs)

## Ink on the middle of the screen: hits hard, stays a moment, dries out.
func stamp(txt: String, col: Color) -> void:
	var l := stamp_label(txt, col, 54)
	put(l, Rect2(120, 118, 400, 76), root)
	hit(l)
	var tw := l.create_tween()
	tw.tween_interval(1.0)
	tw.tween_property(l, "modulate:a", 0.0, 0.35)
	tw.tween_callback(l.queue_free)

func stamp_label(txt: String, col: Color, size: int) -> Label:
	var l := float_label(size, col, f40)
	l.text = txt
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.rotation = -0.10
	return l

func hit(l: Label) -> void:
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.pivot_offset = l.size / 2
	l.scale = Vector2.ONE * 2.3
	l.create_tween().tween_property(l, "scale", Vector2.ONE, 0.13).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)

## The night in Vince's book, written line by line on the dark screen. A click finishes it.
func read_book(title: String, rows: Array, mark: String, quick := false) -> void:
	book_on = true
	book_skip = false
	var u := Control.new()
	u.size = Vector2(640, 360)
	u.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(u)
	var a := label(26, INK, f40)
	a.text = title
	put(a, Rect2(170, 74, 300, 34), u, HORIZONTAL_ALIGNMENT_CENTER)
	var y := 118.0
	for r in rows:
		var last: bool = r == rows[-1]
		if last:
			y += 12.0
			rule(Rect2(200, y - 5, 240, 1), u, Color(INK, 0.35))
		var ls := []
		for i in 2:
			var l := label(17 if last else 16, r[2] if i == 1 or last else FADED, hand)
			l.text = r[i]
			put(l, Rect2(200, y, 240, 24), u, HORIZONTAL_ALIGNMENT_LEFT if i == 0 else HORIZONTAL_ALIGNMENT_RIGHT)
			fade_in(l, 0.12)
		if sfx.is_valid():
			sfx.call("coin1", -15.0, 0.9)
		y += 24.0
		await hold(0.30 * (0.3 if quick else 1.0))
	var s := stamp_label(mark, Color("a9c777") if mark == "PAID" else RED, 34)
	put(s, Rect2(398, 66, 170, 50), u)
	hit(s)
	if sfx.is_valid():
		sfx.call("stamp", -5.0, 1.0)
	book_skip = false
	await hold(2.4 * (0.1 if quick else 1.0))
	book_on = false
	var tw := u.create_tween()
	tw.tween_property(u, "modulate:a", 0.0, 0.25)
	await tw.finished
	u.queue_free()

## Waits, but a click ends it.
func hold(secs: float) -> void:
	var e := 0.0
	while e < secs and not book_skip:
		await get_tree().process_frame
		e += get_process_delta_time()

## Moonshine in your hand: what each thing in the bar does with it.
func bottle_help(on: bool, price: String) -> void:
	bottle_box.visible = on
	bottle_sell.text = "sell it for %s" % price

## Health and drunk show up only when there is something to say about them.
func _draw_pips() -> void:
	if g == null:
		return
	var y := 326.0
	pips.draw_set_transform(root.position * Vector2(-1, 1))
	if speech.visible:
		pass # the talk box needs this corner
	elif g.drunk > 0:
		var m := g.blackout_at()
		var near := g.drunk >= m - 3
		_gauge(12, y, "Drunk", "%d / %d" % [g.drunk, m] + ("   almost asleep" if near and not speech.visible else ""), vis_drunk / m, m, Color("d98a1f"), near)
		y -= 34.0
	if g.health < g.health_max and not speech.visible:
		_gauge(2, y, "Health", "%d / %d" % [g.health, g.health_max], vis_health / g.health_max, g.health_max, Color("b8322a"), g.health <= 3)
	# every smoke you own, as a real cigarette
	pips.draw_set_transform(root.position)
	var n := mini(g.cigs, 14)
	for i in n:
		var x := 622.0 - i * 5.5
		var top := 332.0 + (i % 3) * 0.8
		pips.draw_rect(Rect2(x, top, 3.2, 10), Color("f3ecdc"))
		pips.draw_rect(Rect2(x + 2.2, top, 1.0, 10), Color("c9bfa8"))
		pips.draw_rect(Rect2(x, top + 10, 3.2, 5), Color("c98a45"))

## A picture, a word and a glass tube that fills up.
func _gauge(icon: int, y: float, word: String, num: String, k: float, parts: int, col: Color, alarm: bool) -> void:
	var beat := 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.008) if alarm else 0.0
	var s := 30.0 + beat * 2.0
	pips.draw_texture_rect_region(MENU, Rect2(26 - s / 2, y + 11 - s / 2, s, s), Rect2((icon % 6) * 192, (icon / 6) * 192, 192, 192))
	_word(word, Vector2(46, y + 6), CREAM, 12)
	_word(num, Vector2(46 + f20.get_string_size(word, 0, -1, 12).x + 7, y + 6), RED.lightened(0.25 * beat) if alarm else DIM, 12)
	var r := Rect2(46, y + 11, 124, 11)
	pips.draw_style_box(_tube(Color(0.05, 0.03, 0.025, 0.85), Color("8a6a35"), 5), r)
	var w := (r.size.x - 4) * clampf(k, 0.0, 1.0)
	if w > 1.0:
		pips.draw_style_box(_tube(col.lightened(0.18 * beat), Color(0, 0, 0, 0), 3), Rect2(r.position + Vector2(2, 2), Vector2(w, 7)))
		if w > 5.0:
			pips.draw_rect(Rect2(r.position + Vector2(4, 3), Vector2(w - 4, 1.5)), Color(1, 1, 1, 0.30))
			pips.draw_rect(Rect2(r.position + Vector2(4, 7), Vector2(w - 4, 1.5)), Color(0, 0, 0, 0.22))
	for i in range(1, parts):
		pips.draw_rect(Rect2(r.position.x + 2 + (r.size.x - 4) * i / parts, r.position.y + 2, 0.7, 7), Color(0, 0, 0, 0.55))

func _tube(col: Color, edge: Color, r: int) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = col
	s.border_color = edge
	s.set_border_width_all(1 if edge.a > 0 else 0)
	s.set_corner_radius_all(r)
	s.anti_aliasing_size = 0.5
	return s

func _word(s: String, at: Vector2, col := DIM, size := 11) -> void:
	pips.draw_string(f20, at + Vector2(1, 1), s, 0, -1, size, Color(0, 0, 0, 0.85))
	pips.draw_string(f20, at, s, 0, -1, size, col)

func longest(d: String, size := 12) -> float:
	var m := 0.0
	for x in d.split("\n"):
		m = maxf(m, f20.get_string_size(x, 0, -1, size).x)
	return m

func set_hint(s: String) -> void:
	hint_l.text = s if not speech.visible else ""
	hint_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT if tip_side else HORIZONTAL_ALIGNMENT_CENTER
	hint_l.position = Vector2(14, 334 - 34 * (int(g != null and g.drunk > 0) + int(g != null and g.health < g.health_max))) + root.position * Vector2(-1, 1) if tip_side else Vector2(120, 340 + root.position.y)

func bark(s: String, who := "VINCE") -> void:
	note("\"%s\"" % s if who == "VINCE" else s, 3.6)

## Plain news from the game. No name, no sound.
func note(s: String, secs := 3.2) -> void:
	bark_l.size = Vector2(360, 22)
	bark_l.text = s
	bark_t = maxf(secs, 1.4 + s.length() * 0.06)

func bark_hint(s: String) -> void:
	note(s, 7.0)

## A printed handbill at the start of a night. It goes away by itself.
func night_card(title: String, rows: Array) -> void:
	for c in card.get_children():
		c.queue_free()
	var h := 58 + rows.size() * 17
	paper(Rect2(2, 70, 268, h + 16), card)
	card_bg = paper(Rect2(2, 100, 268, h - 14), card) # the small lines over the bright shelves need more, the bonus above does not
	var a := label(26, INK, f40)
	a.text = title
	put(a, Rect2(16, 86, 240, 32), card, HORIZONTAL_ALIGNMENT_CENTER)
	var y := 120
	for r in rows:
		var l := label(12, RED if r[1] == GOLD else INK)
		l.text = r[0]
		put(l, Rect2(6, y, 260, 18), card, HORIZONTAL_ALIGNMENT_CENTER)
		y += 17
	card_t = 3.6 + rows.size() * 0.9
	if toast_box: # it came first, so it steps down
		toast_box.position.y = 70.0 + h + 14.0 - root.position.y

func bump() -> void:
	cash_l.pivot_offset = Vector2(20, 16)
	cash_l.scale = Vector2.ONE * 1.18
	create_tween().tween_property(cash_l, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func choose(i: int) -> void:
	if speech.visible and not waiting and i < btns.get_child_count():
		chosen.emit(i)

## $950, $12,400, $3.52M ... $8.1 NO, and after that $4.20e33.
const UNITS := ["", "K", "M", "B", "T", "QA", "QI", "SX", "SP", "OC", "NO", "DC"]
static func money(v: float) -> String:
	if is_inf(v):
		return "$???"
	if v < 1000000.0:
		var s := str(int(v))
		var out := ""
		while s.length() > 3:
			out = "," + s.right(3) + out
			s = s.left(-3)
		return "$" + s + out
	var e := int(floor(log(v) / log(10.0) + 0.0000001))
	var i := e / 3
	if i < UNITS.size():
		var m := v / pow(10.0, i * 3)
		return "$%s%s" % [String.num(m, 2 if m < 10 else (1 if m < 100 else 0)), UNITS[i]]
	return "$%se%d" % [String.num(v / pow(10.0, e), 2), e]

static func times(x: float) -> String:
	return "X%s" % (String.num(x, 1) if x < 1000 else money(x).right(-1))

## A small paper tag with what you are looking at.
func tip(t: String, d: String, price := "", ok := true, col := INK) -> void:
	tip_t.add_theme_color_override("font_color", col)
	tip_t.text = t
	tip_d.text = d
	tip_p.text = price
	tip_p.add_theme_color_override("font_color", GOLD if ok else RED)
	tip_bg.visible = t != ""
	tip_bg2.visible = tip_bg.visible
	if t != "":
		# at the machine the tag hangs on the right, so it never covers the buttons
		if tip_side:
			d = fold(d.replace("\n", " "), 26)
			tip_d.text = d
		var lines := d.count("\n") + 1 if d != "" else 0
		var w := maxf(longest(t, 15), longest(d)) + 26
		var ph := 22 if price != "" else 0
		var h := 27 + ph + 15 * lines
		var cx := (tip_x if tip_x > 0.0 else 545.0) if tip_side else 320.0
		var y := 190.0 if tip_side else (252.0 if tip_up else 330.0) - h
		tip_bg.size = Vector2(w + 70, h + 44)
		tip_bg.position = Vector2(cx - w / 2 - 35, y - 22)
		tip_bg2.size = tip_bg.size
		tip_bg2.position = tip_bg.position
		tip_t.position = Vector2(cx - 200, y + 3)
		tip_p.position = Vector2(cx - 200, y + 20)
		tip_d.position = Vector2(cx - 220, y + 21 + ph + (2 if ph > 0 else 0))

static func fold(s: String, n: int) -> String:
	var out := ""
	var line := 0
	for w in s.split(" ", false):
		if line > 0 and line + w.length() > n:
			out += "\n"
			line = 0
		elif line > 0:
			out += " "
		out += w
		line += w.length() + 1
	return out

func say(who: String, text: String) -> void:
	speech.show()
	speech_n.text = who
	full = text
	speech_t.text = ""
	shown = 0.0
	typing = true
	waiting = true
	for c in btns.get_children():
		c.queue_free()
	tip("", "")
	await advanced
	speech.hide()

## Esc picks the answer number esc. -1 means there is no way around this question.
func ask(who: String, text: String, opts: Array, esc := 0) -> int:
	back = esc
	speech.show()
	speech_n.text = who
	full = text
	speech_t.text = ""
	shown = 0.0
	typing = true
	waiting = false
	for c in btns.get_children():
		btns.remove_child(c)
		c.queue_free()
	for i in opts.size():
		btns.add_child(button("%d  %s" % [i + 1, opts[i]], func(): chosen.emit(i)))
	tip("", "")
	var r: int = await chosen
	speech.hide()
	return r

func leave() -> void:
	if waiting:
		click()
		if waiting:
			click()
	elif back >= 0:
		chosen.emit(back)

## Money that leaves your pocket falls down from the number on the left.
func spent(v: float) -> void:
	if v <= 0:
		return
	var l := float_label(18, RED, f40)
	l.text = "-%s" % money(v)
	put(l, Rect2(Vector2(16, 88) - root.position, Vector2(200, 24)), stats)
	var tw := create_tween()
	tw.tween_property(l, "position:y", 106.0 - root.position.y, 1.5)
	tw.parallel().tween_property(l, "modulate:a", 0.0, 0.6).set_delay(0.9)
	tw.tween_callback(l.queue_free)

## Picture of an achievement, dark when it is not yours yet.
func goal_icon(id: String, r: Rect2, parent: Control) -> TextureRect:
	var p = Goals.LIST[id][2]
	if p is int:
		return menu_icon(p, r, parent)
	var t := menu_icon(0, r, parent)
	t.texture.atlas = Panels.TEX
	t.texture.region = Panels.region(p)
	return t

## New achievement, bottom left. One at a time, the others wait.
func toast(id: String) -> void:
	toasts.append(id)
	if toast_box == null:
		next_toast()

## Not while the drums turn or the money is counted: that moment belongs to the machine.
var quiet := false
var toast_waits := false
var toast_tw: Tween

## A menu is open: the note hides and its time stands still.
func toast_hold(on: bool) -> void:
	toast_box.visible = not on
	if toast_tw and toast_tw.is_valid():
		if on:
			toast_tw.pause()
		elif not toast_tw.is_running():
			toast_tw.play()

func next_toast() -> void:
	if toasts.is_empty():
		toast_box = null
		return
	if toast_waits:
		return
	toast_waits = true
	while quiet:
		await get_tree().process_frame
	toast_waits = false
	var d: Array = Goals.LIST[toasts[0]]
	toast_box = Control.new()
	toast_box.size = Vector2(230, 60)
	toast_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(toast_box)
	for i in 2:
		paper(Rect2(0, 0, 226, 56), toast_box)
	goal_icon(toasts[0], Rect2(8, 6, 44, 44), toast_box)
	for x in [["ACHIEVEMENT   +%d cheese" % d[3], 10, GOLD, 5, null], [d[0], 13, CREAM, 18, f40], [d[1], 11, FADED, 35, null]]:
		var l := label(x[1], x[2], x[4])
		l.text = x[0]
		put(l, Rect2(60, x[3], 170, 18), toast_box)
	toasts.pop_front()
	var at := root.position.x
	toast_box.position = Vector2(-at - 260, 92 - root.position.y)
	var tw := create_tween()
	toast_tw = tw
	tw.tween_property(toast_box, "position:x", 8.0 - at, 0.5).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_interval(3.6)
	tw.tween_property(toast_box, "position:x", -at - 260.0, 0.4).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tw.tween_callback(func():
		toast_box.queue_free()
		next_toast())

func click() -> void:
	if typing:
		shown = full.length()
	elif waiting:
		waiting = false
		advanced.emit()

func _process(dt: float) -> void:
	if g:
		if absf(shown_cash - (g.cash - held)) < 1.0:
			shown_cash = (g.cash - held)
		else:
			shown_cash = lerpf(shown_cash, (g.cash - held), 1.0 - pow(0.002, dt))
		cash_l.text = money(maxf(0.0, shown_cash))
		debt_l.text = ("debt %s" % money(g.debt)) if g.debt > 0 else "paid"
		debt_l.add_theme_color_override("font_color", Color("a9c777") if g.cash - held >= g.debt else DIM)
		spins_l.text = str(g.spins)
		spins_t.text = "spin left" if g.spins == 1 else "spins left"
		if g.spins != last_spins:
			if last_spins >= 0:
				spins_l.scale = Vector2.ONE * (1.35 if g.spins > last_spins else 1.15)
				create_tween().tween_property(spins_l, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			last_spins = g.spins
		bonus_l.text = "Bonus %s:\n%s" % [money(g.dare_prize()), Rules.DARES[g.dare][0].to_lower()] if g.dare != "" and not g.dare_done else ""
		vis_health = lerpf(vis_health, g.health, 1.0 - exp(-6.0 * dt))
		vis_drunk = lerpf(vis_drunk, g.drunk, 1.0 - exp(-6.0 * dt))
		spins_l.add_theme_color_override("font_color", Color("e0604e") if g.spins <= 1 else CREAM)
		night_l.text = "night %d%s" % [g.night, " / 5" if g.night <= 5 else ""]
		var bits := []
		if g.slosh > 0:
			bits.append("lucky spins: %d" % g.slosh)
		if g.asleep:
			bits.append("Vince sleeps")
		if g.bet.size() > 0:
			bits.append("bet: %s" % ("last chance" if g.bet.left <= 0 else ("1 spin" if g.bet.left == 1 else "%d spins" % g.bet.left)))
		extra_l.text = ",  ".join(bits)
		pips.queue_redraw()
		cross.queue_redraw()
		bark_t -= dt
		bark_l.visible = bark_t > 0 and not speech.visible
		var fs := 12 if bark_low and bark_l.text.length() > 46 else 15 # one line, or it covers the buttons
		if bark_l.get_theme_font_size("font_size") != fs:
			bark_l.add_theme_font_size_override("font_size", fs)
		if bark_low: # on the dark shelf under the buttons, next to the health and drunk bars
			var bars := g.drunk > 0 or g.health < g.health_max
			bark_l.size.x = 344.0
			bark_l.position = Vector2(204.0 if bars else 148.0, 352.0 - 19.0 * maxi(1, bark_l.get_line_count()) + root.position.y)
		else:
			bark_l.size.x = 360.0
			bark_l.position = Vector2(maxf(140.0, cash_l.position.x + cash_l.get_minimum_size().x + 10.0), 14 - root.position.y) # not into the money
		hint_l.visible = not (bark_low and bark_l.visible)
		# not at the machine: the shelf under the buttons is dark already and the buttons stay bright
		bark_bg.visible = bark_l.visible and not bark_low
		if bark_bg.visible:
			var bw := minf(bark_l.size.x, longest(bark_l.text, 15))
			bark_bg.position = bark_l.position + Vector2((bark_l.size.x - bw) / 2.0 - 24.0, -16.0)
			bark_bg.size = Vector2(bw + 48.0, 19.0 * maxi(1, bark_l.get_line_count()) + 34.0)
			bark_bg.modulate.a = bark_l.modulate.a * 0.80
		var rows := 0 if speech.visible else int(g.drunk > 0) + int(g.health < g.health_max)
		for s in shade_b:
			s.visible = rows > 0
			s.position = Vector2(-10.0, 340.0 - 34.0 * rows) + root.position * Vector2(-1, 1)
			s.size.y = 34.0 * rows + 32.0
		shade_l.size.y = (88.0 if bonus_l.text != "" else 56.0) + 32.0
	# soft fades instead of popping in
	var k := 1.0 - exp(-14.0 * dt)
	if speech.visible:
		speech.modulate.a = lerpf(speech.modulate.a, 1.0, k)
		speech.position.y = lerpf(speech.position.y, 0.0, k)
	else:
		speech.modulate.a = 0.0
		speech.position.y = 14.0
	card_t -= dt
	card.visible = card_t > 0.0 and not speech.visible and stats.visible
	if card.visible and card_bg:
		card_bg.visible = not bark_low # at the machine it would darken the pay table
	card.modulate.a = clampf(card_t * 1.5, 0.0, 1.0)
	bark_l.modulate.a = clampf(bark_t * 2.5, 0.0, 1.0)
	if typing:
		var before := int(shown)
		shown += dt * 60.0
		if before == 0 and int(shown) > 0 and blip.is_valid():
			blip.call(speech_n.text)
		speech_t.text = full.left(int(shown))
		if shown >= full.length():
			typing = false
			speech_t.text = full
