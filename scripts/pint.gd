class_name Pint
extends MeshInstance3D
## A pint of beer. Five pictures of one real-looking glass, each from a steeper angle. It always turns to the eye.
const ANGLES := [2, 14, 26, 38, 52]
## The pictures show 0.1067 x 0.2 m, and the middle of the picture is this high above the bottom of the glass.
const MID := 0.0805
const SIZE := Vector2(0.1067, 0.2)
## How far it stands in front of the real spot, so the bar does not cut it.
const FRONT := 0.04
var size := 1.12
var pics: Array = []
var sm: ShaderMaterial
var now := -1

func _init(s := 1.12) -> void:
	size = s

func _ready() -> void:
	for a in ANGLES:
		pics.append(load("res://assets/tex/beer_%02d.png" % a))
	var q := QuadMesh.new()
	q.size = SIZE * size
	mesh = q
	sm = ShaderMaterial.new()
	sm.shader = load("res://scripts/pint.gdshader")
	material_override = sm
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	top_level = true
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	process_priority = 50
	turn()

func _process(_dt: float) -> void:
	if is_visible_in_tree():
		turn()

func turn() -> void:
	var c := get_viewport().get_camera_3d()
	var home := get_parent() as Node3D
	if c == null or home == null:
		return
	var b := home.global_basis
	var up := b.y.normalized()
	var k := b.y.length()
	var at := home.global_position + up * MID * size * k
	var to := c.global_position - at
	var far := maxf(to.length(), 0.06)
	to /= far
	var side := up.cross(to)
	if side.length() < 0.05:
		side = b.x
	side = side.normalized()
	var front := minf(FRONT * size * k, far * 0.4)
	var s := k * (far - front) / far
	global_transform = Transform3D(Basis(side * s, to.cross(side) * s, to * s), at + to * front)
	# pick the two nearest pictures and change softly from one to the other
	var deg := clampf(rad_to_deg(asin(clampf(to.dot(up), -1.0, 1.0))), ANGLES[0], ANGLES[-1])
	var i := 0
	while i < ANGLES.size() - 2 and deg > ANGLES[i + 1]:
		i += 1
	var f: float = smoothstep(0.38, 0.62, (deg - ANGLES[i]) / float(ANGLES[i + 1] - ANGLES[i]))
	sm.set_shader_parameter("a", pics[i])
	sm.set_shader_parameter("b", pics[i + 1])
	sm.set_shader_parameter("mixing", f)
	var n := i if f < 0.5 else i + 1
	if n != now:
		now = n
		set_meta("cut", pics[n])
		for g in get_children():
			if g is MeshInstance3D and g.material_override is StandardMaterial3D:
				g.material_override.albedo_texture = pics[n]
