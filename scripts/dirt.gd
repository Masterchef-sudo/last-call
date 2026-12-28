class_name Dirt
extends Node3D
## Years of smoke, spilled beer and wet coats: stains laid over the clean models.
## Real photographed stains (ambientCG, CC0), made ready by tools/dirt.py. Nothing here can be touched.
const P := "res://assets/dirt/"
var few: Array[Decal] = [] # these stay on low graphics
var more: Array[Decal] = []

## One stain. `up` is the way out of the surface, `deep` is how far it may reach into it.
func stain(n: String, at: Vector3, size: Vector2, up := Vector3.UP, turn := 0.0, a := 1.0, deep := 0.05, always := false) -> Decal:
	var d := Decal.new()
	d.texture_albedo = load(P + n + ".png")
	if ResourceLoader.exists(P + n + "_orm.png"):
		d.texture_orm = load(P + n + "_orm.png")
	d.size = Vector3(size.x, deep * 2.0, size.y)
	d.modulate = Color(1, 1, 1, a)
	d.upper_fade = 0.05
	d.lower_fade = 0.05
	d.normal_fade = 0.45 # only what faces the stain, not the sides of things
	d.cull_mask = 0xFFFFF
	d.distance_fade_enabled = true
	d.distance_fade_begin = 7.5
	d.distance_fade_length = 1.5
	# the top edge of the picture points up on a wall and to the north on a floor
	var back := Vector3.DOWN if absf(up.y) < 0.5 else Vector3.BACK
	d.basis = Basis(up.cross(back), up, back) * Basis(Vector3.UP, deg_to_rad(turn))
	d.position = at
	add_child(d)
	(few if always else more).append(d)
	return d

func setup(bar_y: float, up_y: float) -> void:
	# glasses stood here: the bar and the tables
	var i := 0
	for p in [Vector3(4.40, bar_y, 1.12), Vector3(4.34, bar_y, 0.42), Vector3(4.52, bar_y, -0.22), Vector3(4.62, bar_y, 1.52), Vector3(5.02, bar_y, 1.98), Vector3(5.62, bar_y, 2.42), Vector3(4.38, bar_y, -0.78),
			Vector3(1.05, 1.0, 1.62), Vector3(1.42, 1.0, 1.30), Vector3(0.80, 1.0, 4.36), Vector3(1.18, 1.0, 4.72), Vector3(3.10, 1.6, 3.42), Vector3(3.42, 1.6, 3.02), Vector3(-1.14, 1.027, 0.62)]:
		stain("rings%d" % (i % 2), p, Vector2.ONE * 0.21, Vector3.UP, i * 73.0, 0.95 if i > 6 else 0.6, 0.012, i < 7)
		i += 1
	# spilled and wiped
	for p in [[Vector3(4.46, bar_y, 0.75), 0.9, 20.0], [Vector3(4.50, bar_y, -0.45), 0.8, 130.0], [Vector3(5.3, bar_y, 2.15), 0.9, 75.0], [Vector3(1.12, 1.0, 1.5), 0.8, 10.0], [Vector3(1.0, 1.0, 4.5), 0.8, 200.0], [Vector3(3.25, 1.6, 3.25), 0.7, 60.0]]:
		stain("spill", p[0], Vector2.ONE * p[1], Vector3.UP, p[2], 0.8, 0.012, true)
		stain("hands", p[0] + Vector3(0.1, 0, -0.1), Vector2.ONE * p[1] * 1.2, Vector3.UP, p[2] + 90.0, 1.0, 0.012)
	# where everybody walks: door, steps, along the bar, around the card table
	for p in [[Vector3(-1.0, 0, 4.2), 2.0, 0.0], [Vector3(-0.35, 0, 2.6), 2.2, 40.0], [Vector3(-0.1, 0, 0.6), 2.2, 110.0], [Vector3(1.2, 0, -0.7), 1.6, 20.0], [Vector3(-0.5, 0, 5.2), 1.8, 75.0],
			[Vector3(3.55, up_y, 0.2), 1.9, 10.0], [Vector3(3.5, up_y, 1.7), 1.9, 95.0], [Vector3(4.6, up_y, 3.6), 2.2, 30.0], [Vector3(3.4, up_y, 4.8), 1.8, 60.0],
			[Vector3(0.0, 0.01, -2.4), 1.9, 5.0], [Vector3(0.1, 0.01, -4.3), 1.7, 90.0], [Vector3(2.7, 0.01, -2.3), 2.0, 35.0], [Vector3(4.3, 0.01, -4.0), 2.0, 80.0], [Vector3(2.3, 0.01, -5.0), 2.0, 140.0]]:
		stain("grime", p[0], Vector2.ONE * p[1], Vector3.UP, p[2], 0.9, 0.03, true)
	for p in [[Vector3(-1.2, 0, 3.5), 1.3, 0.0], [Vector3(0.1, 0, 1.6), 1.2, 60.0], [Vector3(3.9, up_y, 1.0), 1.1, 140.0], [Vector3(3.0, 0.01, -5.4), 1.3, 30.0], [Vector3(1.2, 0.01, -2.4), 1.2, 210.0]]:
		stain("spill", p[0], Vector2.ONE * p[1], Vector3.UP, p[2], 0.9, 0.03)
	var k := 0
	# the hall: smoke under the gold line
	for p in [[Vector3(1.9, 2.42, Casino.Z1), Vector3.BACK, 1.8], [Vector3(4.2, 2.42, Casino.Z1), Vector3.BACK, 1.6], [Vector3(Casino.X1, 2.42, -4.6), Vector3.LEFT, 1.8], [Vector3(Casino.X0, 2.42, -2.6), Vector3.RIGHT, 1.4]]:
		stain("leak%d" % (k % 2), p[0], Vector2(p[2], 0.9), p[1], 0.0, 1.0, 0.10)
		k += 1
	# hands and coats on the wood at shoulder height
	for p in [[Vector3(-1.36, 1.25, -1.36), Vector3.BACK, 0.8], [Vector3(1.6, 1.3, -1.36), Vector3.BACK, 1.1], [Vector3(-1.75, 1.05, 4.75), Vector3.RIGHT, 0.7], [Vector3(-1.235, 1.2, -1.31), Vector3.BACK, 0.7], [Vector3(1.015, 1.2, -1.31), Vector3.BACK, 0.7], [Vector3(2.55, 0.9, 1.6), Vector3.LEFT, 1.2]]:
		stain("soot", p[0], Vector2.ONE * p[2], p[1], 0.0, 1.0, 0.12)

func quality(q: int) -> void:
	for d in more:
		d.visible = q >= 1
