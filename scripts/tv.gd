class_name TvShow
extends SubViewport
## What is on Vince's TV. All shows are home made.
const NAMES := ["RAT TV", "BLITKA LIVE", "CHEESECOIN", "RELATABLE", "VINCE'S LAW"]
var ch := 0
var t := 0.0
var f: Font
var rat: Node3D
var cam := Camera3D.new()
var art := Control.new()
var beat := 0
var play: Callable

func setup(font: Font) -> void:
	f = font
	size = Vector2i(400, 300)
	own_world_3d = true
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	transparent_bg = false
	render_target_update_mode = SubViewport.UPDATE_DISABLED
	var we := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_CANVAS
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color.WHITE
	e.ambient_light_energy = 0.7
	we.environment = e
	add_child(we)
	var l := DirectionalLight3D.new()
	l.rotation = Vector3(-0.7, 0.5, 0)
	l.light_energy = 1.3
	add_child(l)
	rat = Node3D.new()
	add_child(rat)
	var m: Node3D = load("res://assets/models/street_rat.glb").instantiate()
	m.scale = Vector3.ONE * 9
	m.position = Vector3(0, -0.13, 0.12)
	rat.add_child(m)
	add_child(cam)
	cam.fov = 45
	var bg := CanvasLayer.new()
	bg.layer = -1
	add_child(bg)
	var b := Control.new()
	b.size = size
	b.name = "b"
	bg.add_child(b)
	b.draw.connect(_back.bind(b))
	var fg := CanvasLayer.new()
	add_child(fg)
	art.size = size
	fg.add_child(art)
	art.draw.connect(_front)

func show_channel(i: int) -> void:
	ch = i % NAMES.size()
	t = 0.0
	beat = -1
	render_target_update_mode = SubViewport.UPDATE_ALWAYS
	cam.set_perspective(45, 0.05, 20)
	rat.visible = ch in [0, 3, 4]

func meme(txt: String, y: float, sz := 38, col := Color.WHITE) -> void:
	art.draw_string_outline(f, Vector2(0, y), txt, HORIZONTAL_ALIGNMENT_CENTER, 400, sz, 12, Color.BLACK)
	art.draw_string(f, Vector2(0, y), txt, HORIZONTAL_ALIGNMENT_CENTER, 400, sz, col)

func _back(b: Control) -> void:
	match ch:
		0:
			for i in 16:
				var a := i * TAU / 16 + t * 0.8
				b.draw_colored_polygon([Vector2(200, 150), Vector2(200, 150) + Vector2.from_angle(a) * 400, Vector2(200, 150) + Vector2.from_angle(a + TAU / 16) * 400], Color.from_hsv(fmod(i / 16.0 + t * 0.25, 1.0), 0.75, 0.95))
		1:
			b.draw_rect(Rect2(0, 0, 400, 150), Color("9fb7c9"))
			b.draw_rect(Rect2(0, 150, 400, 150), Color("e8f0f5"))
			for i in 9:
				b.draw_colored_polygon([Vector2(i * 50 - 10, 152), Vector2(i * 50 + 18, 84 + (i * 37) % 30), Vector2(i * 50 + 46, 152)], Color("39505a"))
		2:
			b.draw_rect(Rect2(0, 0, 400, 300), Color("0c1420"))
			for i in 8:
				b.draw_line(Vector2(0, i * 40), Vector2(400, i * 40), Color(1, 1, 1, 0.08))
		3:
			b.draw_rect(Rect2(0, 0, 400, 300), Color("4a2015"))
		4:
			b.draw_rect(Rect2(0, 0, 400, 300), Color("1f4a7a"))

func _front() -> void:
	match ch:
		0:
			meme("RAT SPINNING", 44)
			meme("HOUR %d. STILL GOOD." % (100 + int(t)), 286, 30, Color("ffe14a"))
		1:
			# a man, a bucket, a hole
			art.draw_circle(Vector2(255, 222), 26, Color("c4d4de")); art.draw_circle(Vector2(255, 222), 19, Color("12303f"))
			art.draw_rect(Rect2(140, 205, 34, 30), Color("5a6b75"))
			art.draw_rect(Rect2(142, 160, 32, 50), Color("b5432a"))
			art.draw_circle(Vector2(159, 146), 14, Color("e3b48f"))
			art.draw_rect(Rect2(143, 128, 32, 11), Color("2a3b2a"))
			var j := sin(t * 2.0) * 2.0
			art.draw_line(Vector2(172, 182), Vector2(252, 170 + j), Color("3a2a1a"), 4)
			art.draw_line(Vector2(252, 170 + j), Vector2(255, 222), Color(0, 0, 0, 0.6), 1)
			for i in 40:
				art.draw_circle(Vector2(fmod(i * 71.0 + t * 22.0, 400), fmod(i * 47.0 + t * 50.0, 300)), 1.8, Color.WHITE)
			meme("HOUR 9", 40, 32)
			meme(["ANY SECOND NOW", "HE FELT SOMETHING", "IT WAS THE WIND"][int(t / 3.0) % 3], 286, 32)
		2:
			var pts := PackedVector2Array()
			var n := int(minf(fmod(t, 9.0) * 14.0, 90))
			for i in n:
				var y := 240.0 - pow(i / 74.0, 3) * 190.0 + sin(i * 1.7) * 7 if i < 75 else 60.0 + (i - 74) * 60.0
				pts.append(Vector2(20 + i * 4, minf(y, 270)))
			if pts.size() > 1:
				art.draw_polyline(pts, Color("48e07a") if n < 76 else Color("ff4a3a"), 5)
			meme("CHEESECOIN  +4000%" if n < 76 else "CHEESECOIN  -100%", 40, 32, Color("48e07a") if n < 76 else Color("ff4a3a"))
			meme("THIS CANNOT GO WRONG" if n < 76 else "ANYWAY, SPORTS", 286, 30)
		3:
			meme("ONE LAST SPIN" if fmod(t, 6.0) < 3.0 else "THEN I GO HOME", 44)
			if fmod(t, 6.0) >= 3.0:
				meme("(HE LIVES HERE NOW)", 286, 30)
		4:
			meme("OBJECTION", 44, 40, Color("ffe14a"))
			meme("CALL VINCE'S LAW: 555-RAT", 286, 28)
	for y in range(0, 300, 4):
		art.draw_rect(Rect2(0, y, 400, 1), Color(0, 0, 0, 0.22))

func _process(dt: float) -> void:
	if render_target_update_mode == SubViewport.UPDATE_DISABLED:
		return
	t += dt
	art.queue_redraw()
	(get_node("b") if has_node("b") else find_child("b", true, false)).queue_redraw()
	match ch:
		0:
			rat.rotation = Vector3(0.15, t * 5.0, 0)
			cam.transform = Transform3D(Basis.IDENTITY, Vector3(0, 0.15, 1.45)).looking_at(Vector3.ZERO)
			var bt := int(t * 2.2)
			if bt != beat and bt < 9:
				play.call("squeak1", -16, [1.0, 1.2, 1.5, 1.2][bt % 4])
			beat = bt
		3:
			# slow zoom on the face, then a hard cut
			var u := fmod(t, 6.0)
			rat.rotation = Vector3.ZERO
			var z := lerpf(1.6, 0.95, minf(u / 3.0, 1.0)) if u < 3.0 else 0.72
			cam.transform = Transform3D(Basis.IDENTITY, Vector3(0.0, 0.10, z)).looking_at(Vector3(0, 0.04, 0))
			var bt := int(t / 3.0)
			if bt != beat and bt in [1, 3]:
				play.call("fall", -8, 0.6)
			beat = bt
		4:
			rat.rotation = Vector3(-0.1, sin(t * 1.5) * 0.35, 0)
			cam.transform = Transform3D(Basis.IDENTITY, Vector3(0.1, 0.12, 1.1)).looking_at(Vector3(0, 0.02, 0))
