class_name Reel
extends Node3D
## One physical reel: a drum with 12 faces.
signal landed
const N := 12
const R := 0.3
var faces: Array[MeshInstance3D] = []
var mats: Array
var p := 0.0
var target := 0.0
var want: Array = []
var speed := 0.0
var spinning := false
var placed := false
var settle_tw: Tween

func setup(m: Array, width: float) -> void:
	mats = m
	for i in N:
		var f := MeshInstance3D.new()
		f.mesh = _face(width)
		f.rotation.x = -i * TAU / N
		f.material_override = mats[randi() % 5]
		f.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(f)
		faces.append(f)

func _face(w: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var k := 4
	for i in k:
		for t in [[0, 0], [1, 0], [1, 1], [0, 0], [1, 1], [0, 1]]:
			var v: float = (i + t[1]) / float(k)
			var a: float = (0.5 - v) * TAU / N
			st.set_uv(Vector2(t[0], v))
			st.set_normal(Vector3(0, sin(a), cos(a)))
			st.add_vertex(Vector3((t[0] - 0.5) * w, sin(a) * R, cos(a) * R))
	return st.commit()

func set_sym(row: int, s: int) -> void:
	# row 0 = top, 1 = middle, 2 = bottom
	faces[posmod(int(round(p)) + 1 - row, N)].material_override = mats[s]

## The small bounce after a stop must not fight with the next spin.
func rest() -> void:
	if settle_tw and settle_tw.is_valid():
		settle_tw.kill()
		p = round(target)

func start(col: Array, turns: int, spd: float) -> void:
	rest()
	want = col
	target = round(p) + turns
	speed = spd
	spinning = true
	placed = false

## One step down. Only the new top picture changes.
func nudge(col: Array) -> void:
	rest()
	want = col
	target = round(p) + 1
	speed = 6.0
	spinning = true
	placed = false

func slow(f: float, extra: int) -> void:
	speed *= f
	if not placed:
		target += extra

func _process(dt: float) -> void:
	if spinning:
		# slow down smoothly over the last faces instead of stopping dead
		p += minf(speed, 2.2 + maxf(0.0, target - p) * 5.5) * dt
		if not placed and p > target - 6.0:
			placed = true
			for row in 3:
				faces[posmod(int(target) + 1 - row, N)].material_override = mats[want[row]]
		if p >= target:
			p = target
			spinning = false
			settle_tw = create_tween().set_trans(Tween.TRANS_SINE)
			settle_tw.tween_property(self, "p", target + 0.10, 0.07).set_ease(Tween.EASE_OUT)
			settle_tw.tween_property(self, "p", target, 0.2).set_ease(Tween.EASE_IN_OUT)
			landed.emit()
	rotation.x = p * TAU / N
