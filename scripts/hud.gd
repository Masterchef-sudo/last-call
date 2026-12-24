class_name Hud
extends CanvasLayer
## 2D layer: numbers, speech, choices, menus.
signal advanced
signal chosen(i: int)
const CREAM := Color("f1e3bf")
const GOLD := Color("ffc24a")
const RED := Color("e8463a")
const DIM := Color("a08a6a")
var f10: Font = preload("res://assets/fonts/BarlowCondensed-SemiBold.ttf")
var f20: Font = preload("res://assets/fonts/BarlowCondensed-SemiBold.ttf")
var f40: Font = preload("res://assets/fonts/BebasNeue-Regular.ttf")
var cross := Control.new()
var cross_hot := false
var hint_l: Label
var bark_l: Label
var bark_t := 0.0
var title_font: Font = preload("res://assets/fonts/Rye-Regular.ttf")
var root := Control.new()
var stats := Control.new()
var cash_l: Label
var debt_l: Label
var night_l: Label
var event_l: Label
var dare_l: Label
var spins_l: Label
var tip_bg := ColorRect.new()
var tip_t: Label
var tip_d: Label
var speech := Control.new()
var speech_n: Label
var speech_t: Label
var speech_box: ColorRect
var btns := HBoxContainer.new()
var nav := HBoxContainer.new()
var typing := false
var waiting := false
var full := ""
var shown := 0.0
var blip: Callable
var g: Rules
var pips := Control.new()
var shown_cash := 0.0

func label(size: int, col: Color, font: Font = null) -> Label:
	var l := Label.new()
	l.add_theme_font_override("font", font if font else (f40 if size >= 40 else f20))
	l.add_theme_font_size_override("font_size", 16 if size == 20 else (34 if size == 40 else size))
	l.add_theme_color_override("font_color", col)
	l.add_theme_color_override("font_outline_color", Color(0.04, 0.02, 0.02))
	l.add_theme_constant_override("outline_size", 5)
	l.add_theme_constant_override("line_spacing", -1)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

func put(l: Control, r: Rect2, parent: Control, al := HORIZONTAL_ALIGNMENT_LEFT) -> void:
	parent.add_child(l)
	l.position = r.position
	l.size = r.size
	if l is Label:
		l.horizontal_alignment = al

func _ready() -> void:
	layer = 10
	add_child(root)
	root.size = Vector2(640, 360)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for c in [stats, speech, pips]:
		c.size = Vector2(640, 360)
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(stats)
	cash_l = label(40, GOLD); put(cash_l, Rect2(12, 2, 260, 40), stats)
	debt_l = label(20, RED); put(debt_l, Rect2(13, 40, 260, 20), stats)
	spins_l = label(40, CREAM); put(spins_l, Rect2(400, 2, 228, 40), stats, HORIZONTAL_ALIGNMENT_RIGHT)
	night_l = label(20, DIM); put(night_l, Rect2(400, 40, 228, 20), stats, HORIZONTAL_ALIGNMENT_RIGHT)
	event_l = label(20, GOLD); put(event_l, Rect2(400, 58, 228, 20), stats, HORIZONTAL_ALIGNMENT_RIGHT)
	dare_l = label(20, CREAM); put(dare_l, Rect2(13, 60, 260, 20), stats)
	stats.add_child(pips)
	pips.draw.connect(_draw_pips)
	tip_bg.color = Color(0.05, 0.03, 0.03, 0.88)
	tip_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stats.add_child(tip_bg)
	tip_t = label(20, GOLD); put(tip_t, Rect2(120, 274, 400, 20), stats, HORIZONTAL_ALIGNMENT_CENTER)
	tip_d = label(20, CREAM); put(tip_d, Rect2(100, 293, 440, 44), stats, HORIZONTAL_ALIGNMENT_CENTER)
	nav.alignment = BoxContainer.ALIGNMENT_CENTER
	nav.add_theme_constant_override("separation", 6)
	put(nav, Rect2(170, 336, 300, 20), stats)
	hint_l = label(20, CREAM); put(hint_l, Rect2(120, 338, 400, 20), stats, HORIZONTAL_ALIGNMENT_CENTER)
	bark_l = label(20, CREAM); put(bark_l, Rect2(130, 6, 380, 22), stats, HORIZONTAL_ALIGNMENT_CENTER)
	bark_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var bs := StyleBoxFlat.new()
	bs.bg_color = Color(0.05, 0.03, 0.03, 0.85)
	bark_l.add_theme_stylebox_override("normal", bs)
	cross.size = Vector2(640, 360)
	cross.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stats.add_child(cross)
	cross.draw.connect(func():
		cross.draw_circle(Vector2(320, 180), 3.2 if cross_hot else 1.7, Color(0, 0, 0, 0.6), true, -1, true)
		cross.draw_circle(Vector2(320, 180), 2.3 if cross_hot else 1.0, GOLD if cross_hot else CREAM, true, -1, true))
	root.add_child(speech)
	speech_box = ColorRect.new()
	speech_box.color = Color(0.05, 0.03, 0.03, 0.93)
	speech_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	put(speech_box, Rect2(90, 258, 460, 92), speech)
	var line := ColorRect.new()
	line.color = Color("7a3b22")
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	put(line, Rect2(90, 258, 460, 2), speech)
	speech_n = label(20, RED); put(speech_n, Rect2(102, 262, 300, 20), speech)
	speech_t = label(20, CREAM); put(speech_t, Rect2(102, 281, 436, 44), speech)
	speech_t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	btns.alignment = BoxContainer.ALIGNMENT_END
	btns.add_theme_constant_override("separation", 6)
	put(btns, Rect2(102, 325, 438, 22), speech)
	speech.hide()

func button(text: String, act: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_override("font", f20)
	b.add_theme_font_size_override("font_size", 15)
	for st in ["normal", "hover", "pressed", "disabled"]:
		var s := StyleBoxFlat.new()
		s.bg_color = { "normal": Color("2a1610"), "hover": Color("7a2a1c"), "pressed": Color("4a1810"), "disabled": Color("181010") }[st]
		s.border_color = Color("8a5a34") if st != "disabled" else Color("3a2a22")
		s.set_border_width_all(1)
		s.content_margin_left = 8
		s.content_margin_right = 8
		s.content_margin_top = 0
		s.content_margin_bottom = 0
		b.add_theme_stylebox_override(st, s)
	b.add_theme_color_override("font_color", CREAM)
	b.add_theme_color_override("font_hover_color", GOLD)
	b.pressed.connect(act)
	return b

func _draw_pips() -> void:
	if g == null:
		return
	var f := f20
	var y := 338.0
	pips.draw_string_outline(f, Vector2(12, y), "HEALTH", 0, -1, 14, 4, Color.BLACK)
	pips.draw_string(f, Vector2(12, y), "HEALTH", 0, -1, 14, DIM)
	for i in g.health_max:
		var r := Rect2(70 + i * 7, y - 11, 5, 10)
		pips.draw_rect(r.grow(1), Color.BLACK)
		pips.draw_rect(r, (RED if g.health > 3 or fmod(Time.get_ticks_msec() / 300.0, 2.0) < 1.0 else CREAM) if i < g.health else Color("3a1c18"))
	y = 353.0
	pips.draw_string_outline(f, Vector2(12, y), "DRUNK", 0, -1, 14, 4, Color.BLACK)
	pips.draw_string(f, Vector2(12, y), "DRUNK", 0, -1, 14, DIM)
	var m := g.blackout_at()
	var w := 68.0 / m
	for i in m:
		var r := Rect2(70 + i * w, y - 11, maxf(2, w - 2), 10)
		pips.draw_rect(r.grow(1), Color.BLACK)
		pips.draw_rect(r, (Color("e0a030") if i < m * 0.6 else Color("ff6a20")) if i < g.drunk else Color("33240f"))
	for i in g.slots():
		var ir := Rect2(12 + (i % 8) * 25, 82 + (i / 8) * 25, 23, 23)
		pips.draw_rect(ir, Color(0.05, 0.03, 0.03, 0.55))
		pips.draw_rect(ir, Color("5a3a24") if i >= g.trinkets.size() else Panels.RCOL[Rules.TRINKETS[g.trinkets[i]][2]], false, 1.0)
		if i < g.trinkets.size():
			pips.draw_texture_rect_region(Panels.TEX, ir.grow(-1.5), Panels.region(g.trinkets[i]))
	# every smoke you own, as a real cigarette
	var n := mini(g.cigs, 12)
	for i in n:
		var x := 622.0 - i * 8.5
		var top := 329.0 + (i % 3) * 1.2
		pips.draw_rect(Rect2(x - 1, top - 1, 7, 26), Color(0.04, 0.02, 0.02))
		pips.draw_rect(Rect2(x, top, 5, 15), Color("f6f0e2"))
		pips.draw_rect(Rect2(x + 3.4, top, 1.6, 15), Color("cfc6b2"))
		pips.draw_rect(Rect2(x, top + 14, 5, 1.2), Color("c79a3a"))
		pips.draw_rect(Rect2(x, top + 15, 5, 9), Color("d98a3c"))
		pips.draw_rect(Rect2(x + 3.4, top + 15, 1.6, 9), Color("b06a28"))
	if n > 0:
		var x0 := 622.0 - (n - 1) * 8.5
		var fl := 0.7 + 0.3 * sin(Time.get_ticks_msec() * 0.006)
		pips.draw_rect(Rect2(x0, 329.0 + ((n - 1) % 3) * 1.2 - 1.5, 5, 3), Color(1.0, 0.4 * fl + 0.1, 0.08))
		for k in 5:
			var ph := fmod(Time.get_ticks_msec() * 0.0004 + k * 0.2, 1.0)
			pips.draw_circle(Vector2(x0 + 2.5 + sin(ph * 7.0) * 2.5, 326 - ph * 20), 1.0 + ph * 2.4, Color(0.9, 0.88, 0.85, 0.3 * (1.0 - ph)))
	var s := "x%d" % g.cigs if g.cigs > 0 else "NO SMOKES"
	var sx := 540.0 if n == 0 else 622.0 - n * 8.5 - 56.0
	pips.draw_string_outline(f, Vector2(sx, 350), s, HORIZONTAL_ALIGNMENT_RIGHT, 88 if n == 0 else 56, 15, 4, Color.BLACK)
	pips.draw_string(f, Vector2(sx, 350), s, HORIZONTAL_ALIGNMENT_RIGHT, 88 if n == 0 else 56, 15, CREAM if g.cigs > 0 else DIM)
	if g.bottles.size() > 0:
		s = "MOONSHINE %d" % g.bottles.size()
		pips.draw_string_outline(f, Vector2(500, 318), s, HORIZONTAL_ALIGNMENT_RIGHT, 128, 14, 4, Color.BLACK)
		pips.draw_string(f, Vector2(500, 318), s, HORIZONTAL_ALIGNMENT_RIGHT, 128, 14, CREAM)

func longest(d: String) -> float:
	var m := 0.0
	for x in d.split("\n"):
		m = maxf(m, f20.get_string_size(x, 0, -1, 16).x)
	return m

func set_hint(s: String) -> void:
	hint_l.text = s if not speech.visible else ""

func bark(s: String, who := "VINCE") -> void:
	bark_l.size = Vector2(380, 22)
	bark_l.text = who + ":  " + s
	bark_t = 3.6

func bark_hint(s: String) -> void:
	bark_l.size = Vector2(380, 22)
	bark_l.text = s
	bark_t = 7.0

func bump() -> void:
	cash_l.pivot_offset = Vector2(20, 20)
	cash_l.scale = Vector2.ONE * 1.35
	create_tween().tween_property(cash_l, "scale", Vector2.ONE, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func choose(i: int) -> void:
	if speech.visible and not waiting and i < btns.get_child_count():
		chosen.emit(i)

static func money(v: float) -> String:
	var s := str(int(v))
	var out := ""
	while s.length() > 3:
		out = "," + s.right(3) + out
		s = s.left(-3)
	return "$" + s + out

func tip(t: String, d: String) -> void:
	tip_t.text = t
	tip_d.text = d
	tip_bg.visible = t != ""
	if t != "":
		var w := maxf(f20.get_string_size(t, 0, -1, 16).x, longest(d)) + 24
		tip_bg.size = Vector2(w, 20 + 19 * (d.count("\n") + 1) if d != "" else 22)
		tip_bg.position = Vector2(320 - w / 2, 274 if d != "" else 312)
		tip_t.position.y = 274 if d != "" else 312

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
	nav.hide()
	tip("", "")
	await advanced
	speech.hide()
	nav.show()

func ask(who: String, text: String, opts: Array) -> int:
	speech.show()
	speech_n.text = who
	full = text
	speech_t.text = ""
	shown = 0.0
	typing = true
	waiting = false
	for c in btns.get_children():
		c.queue_free()
	for i in opts.size():
		btns.add_child(button("%d  %s" % [i + 1, opts[i]], func(): chosen.emit(i)))
	nav.hide()
	tip("", "")
	var r: int = await chosen
	speech.hide()
	nav.show()
	return r

func click() -> void:
	if typing:
		shown = full.length()
	elif waiting:
		waiting = false
		advanced.emit()

func _process(dt: float) -> void:
	if g:
		if absf(shown_cash - g.cash) < 1.0:
			shown_cash = g.cash
		else:
			shown_cash = lerpf(shown_cash, g.cash, 1.0 - pow(0.002, dt))
		cash_l.text = money(shown_cash)
		debt_l.text = ("OWED " + money(g.debt)) if g.debt > 0 else "PAID UP"
		debt_l.add_theme_color_override("font_color", Color("8fbf5a") if g.cash >= g.debt else RED)
		spins_l.text = "%d SPIN%s" % [g.spins, "" if g.spins == 1 else "S"]
		spins_l.add_theme_color_override("font_color", RED if g.spins <= 1 else CREAM)
		night_l.text = "NIGHT %d%s" % [g.night, " OF 5" if g.night <= 5 else ""]
		event_l.text = Rules.EVENTS[g.event][0] if g.event != "" else ""
		if g.dare != "":
			var need: int = { "streak": 3, "smoke": 3, "drunk": 6 }.get(g.dare, 1)
			dare_l.text = "DARE: %s%s" % [Rules.DARES[g.dare][0], "  DONE" if g.dare_done else ("  %d/%d" % [g.dare_n, need] if need > 1 else "")]
			dare_l.add_theme_color_override("font_color", Color("8fbf5a") if g.dare_done else Color("c9b48a"))
		pips.queue_redraw()
		cross.queue_redraw()
		bark_t -= dt
		bark_l.visible = bark_t > 0 and not speech.visible
	# soft fades instead of popping in
	var k := 1.0 - exp(-14.0 * dt)
	if speech.visible:
		speech.modulate.a = lerpf(speech.modulate.a, 1.0, k)
		speech.position.y = lerpf(speech.position.y, -34.0, k)
	else:
		speech.modulate.a = 0.0
		speech.position.y = -20.0
	bark_l.modulate.a = clampf(bark_t * 2.5, 0.0, 1.0)
	if typing:
		var before := int(shown)
		shown += dt * 48.0
		if int(shown) / 4 != before / 4 and blip.is_valid():
			blip.call(speech_n.text)
		speech_t.text = full.left(int(shown))
		if shown >= full.length():
			typing = false
			speech_t.text = full
