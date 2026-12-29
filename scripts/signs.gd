extends RefCounted
## Things that carry words: boards with a real edge, and letters bent from glass tube.
## Use it with preload, it has no global name.

# ---------------------------------------------------------------- boards

## A slab with a cut edge. The front is at z = 0, the back at z = -deep.
static func slab(w: float, h: float, deep: float, cut := 0.003) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var ring := func(x: float, y: float, z: float) -> Array:
		return [Vector3(-x, -y, z), Vector3(x, -y, z), Vector3(x, y, z), Vector3(-x, y, z)]
	var a: Array = ring.call(w / 2 - cut, h / 2 - cut, 0.0)
	var b: Array = ring.call(w / 2, h / 2, -cut)
	var c: Array = ring.call(w / 2, h / 2, -deep)
	var mid := Vector3(0, 0, -deep / 2)
	face(st, [a[0], a[1], a[2], a[3]], mid)
	face(st, [c[0], c[1], c[2], c[3]], mid)
	for i in 4:
		var j := (i + 1) % 4
		face(st, [a[i], a[j], b[j], b[i]], mid)
		face(st, [b[i], b[j], c[j], c[i]], mid)
	return st.commit()

static func face(st: SurfaceTool, q: Array, mid: Vector3) -> void:
	var n: Vector3 = (q[1] - q[0]).cross(q[2] - q[0]).normalized()
	var out: Vector3 = (q[0] + q[1] + q[2] + q[3]) / 4.0 - mid
	var order := [0, 2, 1, 0, 3, 2]
	if n.dot(out) < 0.0:
		n = -n
		order = [0, 1, 2, 0, 2, 3]
	for k in order:
		st.set_normal(n)
		st.add_vertex(q[k])

static var woods := {}

## Old wood from a photo, laid from three sides so the edge has grain too.
static func wood(c: Color) -> StandardMaterial3D:
	if woods.has(c):
		return woods[c]
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.albedo_texture = load("res://assets/tex/wood_table_worn_Diffuse.jpg")
	m.roughness_texture = load("res://assets/tex/wood_table_worn_Rough.jpg")
	m.normal_enabled = true
	m.normal_texture = load("res://assets/tex/wood_table_worn_nor_gl.jpg")
	m.uv1_triplanar = true
	m.uv1_scale = Vector3.ONE * 2.2
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	woods[c] = m
	return m

# ---------------------------------------------------------------- glass tubes

## The bends of every letter, 1 high. One list = one tube.
const LETTERS := {
	"L": [0.44, [[Vector2(0, 1), Vector2(0, 0), Vector2(0.44, 0)]]],
	"A": [0.64, [[Vector2(0, 0), Vector2(0.32, 1), Vector2(0.64, 0)], [Vector2(0.15, 0.33), Vector2(0.49, 0.33)]]],
	"T": [0.60, [[Vector2(0, 1), Vector2(0.60, 1)], [Vector2(0.30, 0.90), Vector2(0.30, 0)]]],
	"I": [0.0, [[Vector2(0, 1), Vector2(0, 0)]]],
	"N": [0.56, [[Vector2(0, 0), Vector2(0, 1), Vector2(0.56, 0), Vector2(0.56, 1)]]],
	"S": [0.52, []], "C": [0.60, []], "O": [0.68, []],
}
const GAP := 0.24
const SPACE := 0.34

static func strokes(ch: String) -> Array:
	match ch:
		"S":
			return [arc(Vector2(0.26, 0.745), Vector2(0.25, 0.255), 25, 270) + arc(Vector2(0.26, 0.245), Vector2(0.26, 0.245), 90, -155)]
		"C":
			return [arc(Vector2(0.38, 0.5), Vector2(0.38, 0.5), 52, 308)]
		"O": # one tube: it ends beside its own start
			return [arc(Vector2(0.34, 0.5), Vector2(0.34, 0.5), 278, 622)]
	return LETTERS[ch][1].map(func(s): return bend(s))

static func arc(c: Vector2, r: Vector2, from: float, to: float) -> Array:
	var out := []
	var n := int(absf(to - from) / 9.0)
	for i in n + 1:
		var a := deg_to_rad(lerpf(from, to, float(i) / n))
		out.append(c + Vector2(cos(a), sin(a)) * r)
	return out

## Glass does not turn a sharp corner.
static func bend(p: Array) -> Array:
	var out := [p[0]]
	for i in range(1, p.size() - 1):
		var a: Vector2 = p[i] + (p[i - 1] - p[i]).normalized() * 0.085
		var b: Vector2 = p[i] + (p[i + 1] - p[i]).normalized() * 0.085
		for k in 7:
			var t := k / 6.0
			out.append(a.lerp(p[i], t).lerp(p[i].lerp(b, t), t))
	out.append(p[-1])
	return out

static func width(txt: String) -> float:
	var w := -GAP
	for ch in txt:
		w += SPACE if ch == " " else float(LETTERS[ch][0]) + GAP
	return w

## Words from glass tube on a wall: `lit` glows, both ends of every tube go back into black caps at the wall.
static func tubes(txt: String, h: float, r: float, off: float, lit: Material, cap: Material) -> Node3D:
	var root := Node3D.new()
	var st := SurfaceTool.new()
	var sc := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	sc.begin(Mesh.PRIMITIVE_TRIANGLES)
	var x := -width(txt) / 2.0
	for ch in txt:
		if ch == " ":
			x += SPACE
			continue
		for s in strokes(ch):
			var line := []
			for p in s:
				line.append(Vector3((p.x + x) * h, (p.y - 0.5) * h, off))
			var a: Vector3 = line[0]
			var b: Vector3 = line[-1]
			var k := r * 1.3
			# the ends turn round and go back to the wall
			var da: Vector3 = (line[0] - line[1]).normalized()
			var db: Vector3 = (line[-1] - line[-2]).normalized()
			line.push_front(a + da * k * 0.7 + Vector3(0, 0, -k * 0.3))
			line.push_front(a + da * k + Vector3(0, 0, -k))
			line.append(b + db * k * 0.7 + Vector3(0, 0, -k * 0.3))
			line.append(b + db * k + Vector3(0, 0, -k))
			tube(st, line, r)
			tube(sc, [a + da * k + Vector3(0, 0, -k * 0.8), Vector3(a.x + da.x * k, a.y + da.y * k, 0.0)], r * 1.35)
			tube(sc, [b + db * k + Vector3(0, 0, -k * 0.8), Vector3(b.x + db.x * k, b.y + db.y * k, 0.0)], r * 1.35)
		x += float(LETTERS[ch][0]) + GAP
	for q in [[st, lit], [sc, cap]]:
		var n := MeshInstance3D.new()
		n.mesh = q[0].commit()
		n.material_override = q[1]
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(n)
	return root

static func tube(st: SurfaceTool, p: Array, r: float, sides := 10) -> void:
	var rings := []
	var u := Vector3.ZERO
	for i in p.size():
		var d: Vector3 = (p[mini(i + 1, p.size() - 1)] - p[maxi(i - 1, 0)]).normalized()
		if i == 0:
			u = d.cross(Vector3.UP if absf(d.y) < 0.9 else Vector3.RIGHT).normalized()
		u = (u - d * u.dot(d)).normalized()
		var v := d.cross(u)
		var ring := []
		for k in sides:
			var a := TAU * k / sides
			ring.append(u * cos(a) + v * sin(a))
		rings.append(ring)
	for i in p.size() - 1:
		for k in sides:
			var l := (k + 1) % sides
			for c in [[i, k], [i, l], [i + 1, k], [i, l], [i + 1, l], [i + 1, k]]:
				st.set_normal(rings[c[0]][c[1]])
				st.add_vertex(p[c[0]] + rings[c[0]][c[1]] * r)

static func lit(c: Color) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://scripts/neon.gdshader")
	m.set_shader_parameter("tint", Vector3(c.r, c.g, c.b))
	return m
