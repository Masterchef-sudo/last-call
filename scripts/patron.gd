class_name Patron
extends Node3D
## One regular. The body plays a recording, the code only corrects it: hands lie on the real table,
## the head turns to you, and now and then the bottle goes up.
const GRIP := 0.105 # how high up the bottle is held
const NECK := 0.245
const WALL_Z := -1.5
var m
var id := ""
var spot := {}
var body: Node3D
var sk: Skeleton3D
var ap: AnimationPlayer
var right: Limb
var left: Limb
var head_i := -1
var base := "sit"
var extra: Array = []
var next_extra := 5.0
var next_drink := 8.0
var sip := -1.0 # seconds since the hand went for the bottle, -1 = it stands on the table
var bottle: Node3D
var in_hand := false # until you see a standing person for the first time, the bottle has no place: it stood on the floor of the pub
var home := Transform3D.IDENTITY
var look := Vector2.ZERO
var notice := 0.0
var focus := Vector3.ZERO
var focus_t := 0.0
var said := -1
var clap_in := -1.0

func setup(main, id_: String, s: Dictionary, lib: AnimationLibrary) -> void:
	m = main
	id = id_
	spot = s
	base = s["do"]
	position = s.at
	rotation.y = deg_to_rad(s.yaw)
	scale = Vector3.ONE * s.size
	process_priority = 30 # after the recording
	body = load("res://assets/models/%s.glb" % id).instantiate()
	add_child(body)
	for q in body.find_children("*", "MeshInstance3D", true, false):
		q.extra_cull_margin = 0.5
		for k in q.mesh.get_surface_count():
			var mt: BaseMaterial3D = q.mesh.surface_get_material(k).duplicate()
			mt.metallic = 0.0
			mt.metallic_specular = 0.18 if mt.resource_name.ends_with("body") else 0.11 # or lamps in front of you burn white spots in the hair
			mt.roughness = 0.82
			mt.albedo_color = Color(0.86, 0.82, 0.78)
			if mt.resource_name.ends_with("hair"):
				mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
				mt.alpha_scissor_threshold = 0.45
				mt.cull_mode = BaseMaterial3D.CULL_DISABLED
			q.set_surface_override_material(k, mt)
	sk = body.find_children("*", "Skeleton3D", true, false)[0]
	for a in body.find_children("*", "AnimationPlayer", true, false):
		a.free()
	ap = AnimationPlayer.new()
	body.add_child(ap)
	ap.root_node = ap.get_path_to(body)
	ap.add_animation_library("", lib)
	ap.playback_default_blend_time = 0.5
	right = Limb.new(sk, "R")
	left = Limb.new(sk, "L")
	head_i = sk.find_bone("Bip01 Head")
	extra = ["look", "face", "think"].filter(func(x): return lib.has_animation(x)) if base == "sit" else (["drink"] if base == "hold" else [])
	ap.play(base)
	ap.seek(randf() * ap.current_animation_length, true)
	said = randi() % 100 # not the same first sentence every evening
	next_extra = randf_range(4.0, 12.0)
	next_drink = randf_range(5.0, 16.0)
	if s.drink != "":
		bottle = m.prop("bottles:" + s.drink, Vector3.ZERO, 1.0, 0, m)
		bottle.get_child(0).scale *= 0.80 # a small one, for one person
		bottle.top_level = true
		if base == "sit":
			var b := global_transform.basis.orthonormalized()
			home = Transform3D(Basis(Vector3.UP, 0.7), Vector3(position.x, s.table, position.z) + b * Vector3(-0.17, 0, 0.47 * s.size))
			bottle.global_transform = home
			in_hand = true

func look_at_for(p: Vector3, secs: float) -> void:
	focus = p
	focus_t = secs

func clap(wait: float) -> void:
	if base != "hold" and sip < 0.0:
		clap_in = wait

func _process(dt: float) -> void:
	if bottle:
		bottle.visible = visible and in_hand
	focus_t = maxf(0.0, focus_t - dt)
	notice = maxf(0.0, notice - dt)
	var cam: Camera3D = m.cam
	var seen: bool = visible and in_picture()
	if ap.active != seen:
		ap.active = seen
	if not seen:
		if clap_in >= 0.0: # he claps on time, also when you do not look
			clap_in -= dt
		return
	dt = minf(dt, 0.05)
	play_on(dt)
	hands(dt)
	head(dt, cam)

## Could you see him from here? The wall to the hall is open only on the left.
func in_picture() -> bool:
	var c: Vector3 = m.cam.global_position
	var to := global_position + Vector3(0, 1.0, 0) - c
	if to.length() < 2.0:
		return true
	if to.length() > 11.0 or to.normalized().dot(-m.cam.global_basis.z) < 0.2:
		return false
	if (c.z - WALL_Z) * (global_position.z - WALL_Z) < 0.0:
		return c.x + to.x * (WALL_Z - c.z) / to.z < 1.6
	return true

func play_on(dt: float) -> void:
	if clap_in >= 0.0:
		clap_in -= dt
		if clap_in < 0.0:
			ap.play("clap" if base == "stand" else "sit_clap", 0.35)
			next_extra = 20.0
	if not ap.is_playing():
		ap.play(base, 0.6)
	next_extra -= dt
	if next_extra < 0.0 and ap.current_animation == base and sip < 0.0 and extra.size() > 0:
		ap.play(extra.pick_random(), 0.6)
		next_extra = randf_range(14.0, 32.0)

## Recorded hands know a normal table. Ours is higher, so low hands come up to it and raised hands stay free.
func hands(dt: float) -> void:
	if base == "hold":
		if bottle:
			var f := world_hand(right)
			bottle.global_transform = held(right.wrist(), f)
			in_hand = true
			bottle.visible = true
		right.curl("glass", 1.0)
		return
	if base != "sit":
		return
	var top: float = spot.table + 0.045
	var claps: bool = ap.current_animation == "sit_clap"
	for l in [right, left]:
		if claps:
			break
		var w: Vector3 = l.wrist()
		var rec: float = position.y + 0.79 * float(spot.size) + 0.02 # the table in the recording
		var free := smoothstep(0.03, 0.22, w.y - rec)
		var t := Vector3(w.x, w.y + (top - rec) * (1.0 - free), w.z)
		t.y = maxf(t.y, top - 0.01) if free < 0.5 else t.y
		l.solve(t, world_hand(l), side(l) * 0.7 + Vector3.DOWN)
	if bottle == null:
		return
	next_drink -= dt
	if sip < 0.0 and next_drink < 0.0 and ap.current_animation == base:
		sip = 0.0
	if sip < 0.0:
		return
	sip += dt
	var b := global_transform.basis.orthonormalized()
	var fwd := b.z
	var rgt := -b.x
	var mouth := sk.global_transform * sk.get_bone_global_pose(head_i).origin + (fwd * 0.115 + Vector3.UP * 0.035) * float(spot.size)
	var up := smoothstep(0.7, 1.7, sip) * (1.0 - smoothstep(3.0, 4.0, sip))
	var tilt := up * lerpf(0.6, 1.0, smoothstep(1.5, 2.1, sip) * (1.0 - smoothstep(2.7, 3.1, sip)))
	var on := smoothstep(0.0, 0.6, sip) * (1.0 - smoothstep(4.2, 4.9, sip))
	var rot := Basis(rgt, tilt * 1.75)
	var u := rot * Vector3.UP
	var fingers := rot * (fwd * 0.93 - rgt * 0.36).normalized()
	var palm := rot * (-rgt * 0.93 - fwd * 0.36).normalized()
	var grip := (home.origin + Vector3.UP * GRIP).lerp(mouth - u * (NECK - GRIP), up)
	var wr := grip - (fingers * 0.095 + palm * 0.045) * float(spot.size)
	var f := Limb.hand(fingers, palm)
	right.solve(wr, f, rgt * 0.8 + Vector3.DOWN * 0.6, on)
	right.curl("glass", 1.0 - exp(-10.0 * dt))
	if sip > 0.6 and sip < 4.2:
		bottle.global_transform = Transform3D(Basis(rgt, tilt * 1.75) * home.basis, grip - u * GRIP)
	else:
		bottle.global_transform = home
	if sip > 4.9:
		sip = -1.0
		next_drink = randf_range(14.0, 34.0)

func side(l: Limb) -> Vector3:
	return global_transform.basis.orthonormalized().x * (-1.0 if l.side == "R" else 1.0)

func world_hand(l: Limb) -> Basis:
	return l.now().orthonormalized() # already in the world

## Where a bottle is when this hand holds it: through the fist, up along the thumb.
func held(w: Vector3, f: Basis) -> Transform3D:
	var grip := w + (-f.z * 0.095 - f.y * 0.045) * float(spot.size)
	var u := -f.x
	return Transform3D(Basis(Quaternion(Vector3.UP, u)), grip - u * GRIP)

func head(dt: float, cam: Camera3D) -> void:
	var eye := sk.global_transform * sk.get_bone_global_pose(head_i).origin
	var at := focus if focus_t > 0.0 else cam.global_position
	var near: bool = focus_t > 0.0 or notice > 0.0 or (m.view == "walk" and eye.distance_to(at) < 1.9)
	var want := Vector2.ZERO
	if near and sip < 0.0:
		var v := global_transform.basis.orthonormalized().inverse() * (at - eye)
		var yaw := atan2(v.x, v.z)
		if absf(yaw) < 1.9:
			want = Vector2(clampf(yaw, -1.05, 1.05), clampf(atan2(v.y, Vector2(v.x, v.z).length()), -0.35, 0.35))
	look = look.lerp(want, 1.0 - exp(-3.2 * dt))
	if look.length() < 0.01:
		return
	var inv := sk.global_transform.basis.orthonormalized().inverse() * global_transform.basis.orthonormalized()
	var add := Basis(Vector3.UP, look.x * 0.85) * Basis(Vector3.RIGHT, -look.y)
	var now := sk.get_bone_global_pose(head_i).basis.orthonormalized()
	var par := sk.get_bone_global_pose(sk.get_bone_parent(head_i)).basis.orthonormalized()
	sk.set_bone_pose_rotation(head_i, (par.inverse() * (inv * add * inv.inverse()) * now).orthonormalized().get_rotation_quaternion())
