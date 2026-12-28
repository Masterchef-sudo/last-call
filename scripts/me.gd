class_name Me
extends Node3D
## Your own body: legs and coat when you look down, and arms that really take things.
## Model: Microsoft Rocketbox (MIT). Two copies of one man: the trunk stays under your head, the arms may lean forward.
const TALL := 0.925 # he is a bit taller than the camera
const EYES := 1.60 # how high his eyes would be, already in our size
const BACK := 0.17 # the chest stands behind the eyes, so you do not look out of it
const SHOULDERS := Vector3(0, 1.45, 0)
var m
var trunk: Node3D
var arms: Node3D
var sk_t: Skeleton3D
var sk_a: Skeleton3D
var clip: Animation
var tracks: Array = []
var right: Limb
var left: Limb
var phase := 0.0
var going := 0.0
var yaw := 0.0
var sit := 0.0
## What the hands do: [world point (Callable), hand basis (Callable), finger pose, weight now, weight wanted]
var jobs := { "R": {}, "L": {} }
var w := { "R": 0.0, "L": 0.0 }
var last := { "R": [Vector3.ZERO, Basis.IDENTITY], "L": [Vector3.ZERO, Basis.IDENTITY] }
var lean := Vector3.ZERO
var table := false
var big := 1.0 # the arms grow a little when a thing is really far away, so the shoulder never comes into the picture
const LEAN_MAX := 0.42
const BIG_MAX := 1.5

func setup(main) -> void:
	m = main
	trunk = load("res://assets/models/me.glb").instantiate()
	arms = load("res://assets/models/me.glb").instantiate()
	for n in [trunk, arms]:
		add_child(n)
		n.scale = Vector3.ONE * TALL
		for q in n.find_children("*", "MeshInstance3D", true, false):
			q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			q.extra_cull_margin = 2.0
			q.visible = (q.name == "Arms") == (n == arms)
			var mt: BaseMaterial3D = q.mesh.surface_get_material(0).duplicate()
			mt.roughness = 0.88
			mt.metallic = 0.0
			mt.metallic_specular = 0.3
			mt.cull_mode = BaseMaterial3D.CULL_DISABLED
			q.material_override = mt
	sk_t = trunk.find_children("*", "Skeleton3D", true, false)[0]
	sk_a = arms.find_children("*", "Skeleton3D", true, false)[0]
	var ap: AnimationPlayer = trunk.find_children("*", "AnimationPlayer", true, false)[0]
	clip = ap.get_animation("walk")
	for i in clip.get_track_count():
		if clip.track_get_type(i) == Animation.TYPE_ROTATION_3D:
			var bn := sk_t.find_bone(str(clip.track_get_path(i)).get_slice(":", 1))
			if bn >= 0:
				var nm := sk_t.get_bone_name(bn)
				tracks.append([i, bn, "Arm" in nm or "arm" in nm or "Clavicle" in nm, "Thigh" in nm or "Calf" in nm or "Foot" in nm or "Toe" in nm])
	for n in [trunk, arms]:
		for a in n.find_children("*", "AnimationPlayer", true, false):
			a.active = false
	right = Limb.new(sk_a, "R")
	left = Limb.new(sk_a, "L")
	process_priority = 40 # after the camera
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	visible = false

## The hand goes to a point and stays there for some time. `at` and `how` may be values or functions.
func grab(at, how, fingers := "ball", secs := 0.6, side := "R", quick := 11.0) -> void:
	jobs[side] = { "at": at, "how": how, "pose": fingers, "left": secs, "speed": quick }

## A quiet job that any other job may take over.
func rest_on(at: Callable, how, from = null) -> void:
	jobs["R"] = { "at": at, "how": how, "pose": "ball", "left": 0.12, "speed": 9.0, "idle": true }
	if from != null:
		jobs["R"]["from"] = from

## True when the right hand does something real.
func taken() -> bool:
	return busy("R") and not jobs["R"].has("idle")

func let_go(side := "R") -> void:
	if jobs[side].size() > 0:
		jobs[side].left = 0.0

func busy(side := "R") -> bool:
	return jobs[side].size() > 0 and jobs[side].left > 0.0

## The hand holds a thing that hangs on the camera. `dir` and `palm` are seen from the camera, `far` is wrist to thing.
func carry(n: Node3D, mid: Vector3, dir: Vector3, palm: Vector3, fingers: String, far: float) -> void:
	var cam: Camera3D = m.cam
	var at := func():
		if not is_instance_valid(n) or not n.is_inside_tree():
			return last["R"][0]
		return n.global_transform * mid - cam.global_basis * dir.normalized() * far - cam.global_basis * palm.normalized() * 0.028
	grab(at, func(): return Limb.hand(cam.global_basis * dir, cam.global_basis * palm), fingers, 6.0, "R", 30.0)

## A short press or touch with the first finger.
func tap(p: Vector3, fingers := "point", secs := 0.28, side := "R", from = null) -> void:
	var cam: Camera3D = m.cam
	var d := (p - cam.global_position).normalized()
	var flat := Vector3(d.x, clampf(d.y, -0.55, 0.25), d.z).normalized()
	var palm := Vector3.DOWN
	grab(p - flat * 0.165 + Vector3(0, 0.03, 0), Limb.hand(flat, palm), fingers, secs, side, 15.0)
	if from != null:
		jobs[side]["from"] = from

func _process(dt: float) -> void:
	if m == null:
		return
	var v: String = m.view
	visible = m.in_run and v != "title" and not m.panels.visible
	if not visible:
		for s in jobs: # nothing waits for you behind your back
			jobs[s] = {}
			w[s] = 0.0
		return
	dt = minf(dt, 0.05)
	table = v in ["roulette", "wheel"]
	trunk.visible = not table # from above you only see what the hands do
	var cam: Camera3D = m.cam
	var seat: bool = v != "walk"
	var f := -cam.global_basis.z
	var want: float = m.player.yaw if not seat and m.walk_t >= 1.0 else atan2(-f.x, -f.z)
	yaw = lerp_angle(yaw, want, 1.0 - exp(-(30.0 if not seat else 12.0) * dt)) if absf(wrapf(want - yaw, -PI, PI)) < 1.2 else want
	var face := Basis(Vector3.UP, yaw)
	var speed := 0.0 if seat else Vector2(m.player.velocity.x, m.player.velocity.z).length()
	going = lerpf(going, clampf(speed / 1.4, 0.0, 1.0), 1.0 - exp(-10.0 * dt))
	# the real walk covers about 1.45 m in one round
	phase = fmod(phase + speed * dt / 1.45, 1.0)
	var eye := cam.global_position
	var foot := eye.y - EYES
	if not seat and m.walk_t >= 1.0:
		foot = lerpf(m.player.global_position.y - 0.02, foot, 0.25)
	var low := clampf(-f.y, 0.0, 1.0)
	var root := Vector3(eye.x, foot, eye.z) + face * Vector3(0, 0, BACK + 0.10 * low)
	var tr := Transform3D(face * Basis(Vector3.UP, PI) * Basis.from_scale(Vector3.ONE * TALL), root)
	trunk.global_transform = tr
	arms.global_transform = tr
	pose_body(dt)
	hands(dt, tr)

func pose_body(_dt: float) -> void:
	var tm := phase * clip.length
	for x in tracks:
		var rest := sk_t.get_bone_rest(x[1]).basis.get_rotation_quaternion()
		var walk := clip.rotation_track_interpolate(x[0], tm)
		var q: Quaternion
		if x[2]: # arms hang down, and swing when you walk
			q = clip.rotation_track_interpolate(x[0], clip.length * 0.5).slerp(walk, going)
		elif x[3]:
			q = rest.slerp(walk, going)
		else:
			q = rest.slerp(walk, going * 0.35)
		sk_t.set_bone_pose_rotation(x[1], q)
		sk_a.set_bone_pose_rotation(x[1], q)

func hands(dt: float, tr: Transform3D) -> void:
	var push := Vector3.ZERO
	var size := 1.0
	var goals := {}
	for s in ["R", "L"]:
		var j: Dictionary = jobs[s]
		var on := 0.0
		if j.size() > 0:
			j.left -= dt
			if j.left > 0.0:
				on = 1.0
				last[s] = [j.at.call() if j.at is Callable else j.at, j.how.call() if j.how is Callable else j.how]
			w[s] = lerpf(w[s], on, 1.0 - exp(-(j.speed if on > 0.0 else 6.0) * dt))
			if on == 0.0 and w[s] < 0.01:
				jobs[s] = {}
				w[s] = 0.0
		if w[s] > 0.0:
			var limb: Limb = right if s == "R" else left
			goals[s] = last[s]
			var gap: Vector3 = last[s][0] - limb.shoulder()
			var arm := limb.reach() * 0.96 # here the arms stand upright and in their own size
			var over := gap.length() - arm
			if jobs[s].has("from"): # the shoulder comes from a chosen place outside the picture
				var seen: Vector3 = jobs[s].from.call() if jobs[s].from is Callable else jobs[s].from
				var far: Vector3 = m.cam.global_transform * seen - limb.shoulder()
				var more := (gap - far).length() - arm * BIG_MAX
				if more > 0.0: # still too far: you bend over the table
					far += (gap - far).normalized() * more
				push += far * w[s]
				size = maxf(size, lerpf(1.0, clampf((gap - far).length() / arm, 1.0, BIG_MAX), w[s]))
			elif over > 0.0:
				var go := minf(over, LEAN_MAX)
				var grow := clampf((gap.length() - go) / arm, 1.0, BIG_MAX)
				go = maxf(go, gap.length() - arm * grow)
				push += gap.normalized() * go * w[s]
				size = maxf(size, lerpf(1.0, grow, w[s]))
	# arms that are too short lean in with the shoulders
	lean = lean.lerp(push, 1.0 - exp(-14.0 * dt))
	big = lerpf(big, size, 1.0 - exp(-14.0 * dt))
	# it grows around the shoulders, not around the feet
	var mid := tr.basis * SHOULDERS
	arms.global_transform = Transform3D(tr.basis * Basis.from_scale(Vector3.ONE * big), tr.origin + mid * (1.0 - big) + lean)
	# an arm without work does not lean along
	for s in ["R", "L"]:
		var limb: Limb = right if s == "R" else left
		var away: bool = not goals.has(s) and (table or lean.length() > 0.12)
		sk_a.set_bone_pose_scale(sk_a.get_bone_parent(limb.up_i), Vector3.ONE * (0.001 if away else 1.0))
	var cb: Basis = m.cam.global_basis
	for s in ["R", "L"]:
		var limb: Limb = right if s == "R" else left
		if goals.has(s):
			var out := (cb.x * (0.55 if s == "R" else -0.55) + Vector3.DOWN).normalized()
			limb.solve(goals[s][0], goals[s][1], out, w[s])
		limb.curl(jobs[s].pose if jobs[s].size() > 0 and jobs[s].left > 0.0 else "rest", 1.0 - exp(-14.0 * dt))
