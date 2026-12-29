class_name Reel
extends Node3D
## One physical reel: a drum with 12 faces.
signal landed
const N := 12
const R := 0.2
var faces: Array[MeshInstance3D] = []
var mats: Array
var p := 0.0
var target := 0.0
var want: Array = []
var speed := 0.0
var spinning := false
var placed := false
var settle_tw: Tween
var blur: Array = []
var syms: Array[int] = []
var fast := false
var age := 0.0
const WIND := 0.09 # seconds it winds back
const RAMP := 0.13 # seconds till full speed
const BRAKE := 5.5 # how hard it brakes. A smaller number = the last pictures crawl by
var brake := BRAKE

func setup(m: Array, width: float, smeared: Array) -> void:
	mats = m
	blur = smeared
	for i in N:
		var f := MeshInstance3D.new()
		f.mesh = _face(width)
		f.rotation.x = -i * TAU / N
		syms.append(randi() % 5)
		f.material_override = mats[syms[i]]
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
	put(int(round(p)) + 1 - row, s)

func put(face: int, s: int) -> void:
	face = posmod(face, N)
	syms[face] = s
	faces[face].material_override = blur[s] if fast else mats[s]

## Smeared pictures while the drum is fast, sharp ones when the eye can follow.
func smear(on: bool) -> void:
	if fast == on:
		return
	fast = on
	for i in N:
		put(i, syms[i])

## The small bounce after a stop must not fight with the next spin.
func rest() -> void:
	if settle_tw and settle_tw.is_valid():
		settle_tw.kill()
		p = round(target)

## `wait` lets the drums start one after another. A drum first gives way a little, then it runs.
func start(col: Array, turns: int, spd: float, wait := 0.0, brake_ := BRAKE) -> void:
	rest()
	brake = brake_
	age = -wait
	want = col
	target = round(p) + turns
	speed = spd
	spinning = true
	placed = false

func _process(dt: float) -> void:
	if spinning:
		# slow down smoothly over the last faces instead of stopping dead
		age += dt
		if age < 0.0:
			return
		var v := minf(speed, 2.2 + maxf(0.0, target - p) * brake)
		if age < WIND:
			v = -3.2 * sin(age / WIND * PI)
		else:
			v *= smoothstep(-0.02, RAMP, age - WIND)
		smear(v > 17.0)
		p += v * dt
		if not placed and p > target - 6.0:
			placed = true
			for row in 3:
				put(int(target) + 1 - row, want[row])
		if p >= target:
			p = target
			spinning = false
			smear(false)
			settle_tw = create_tween().set_trans(Tween.TRANS_SINE)
			settle_tw.tween_property(self, "p", target + 0.10, 0.07).set_ease(Tween.EASE_OUT)
			settle_tw.tween_property(self, "p", target, 0.2).set_ease(Tween.EASE_IN_OUT)
			landed.emit()
	rotation.x = p * TAU / N
