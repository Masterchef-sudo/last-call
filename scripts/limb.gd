class_name Limb
extends RefCounted
## One arm of a Rocketbox skeleton: two-bone reach, hand direction and finger curl.
## All points go in as world points. Used by the player's body and by the fortune teller.
const CURL := { # index, other fingers, thumb (radians for each joint)
	"rest": [0.22, 0.30, 0.10],
	"ball": [0.62, 0.70, 0.42],
	"grip": [1.10, 1.20, 0.62],
	"point": [0.03, 1.25, 0.75],
	"pinch": [0.62, 0.95, 0.48],
	"flat": [0.06, 0.10, 0.05],
	"glass": [0.72, 0.78, 0.45],
}
var sk: Skeleton3D
var side := "R"
var up_i: int
var fo_i: int
var ha_i: int
var len_a: float
var len_b: float
var fingers: Array = [] # [bone, local axis, which curl]
var hand_frame: Basis # the hand's own directions in the rest pose: x = side, y = back of the hand, z = to the wrist
var hand_rest: Basis
var pose := [0.22, 0.30, 0.10]

func _init(s: Skeleton3D, which := "R") -> void:
	sk = s
	side = which
	up_i = b("UpperArm")
	fo_i = b("Forearm")
	ha_i = b("Hand")
	var a := sk.get_bone_global_rest(up_i).origin
	var e := sk.get_bone_global_rest(fo_i).origin
	var h := sk.get_bone_global_rest(ha_i).origin
	len_a = a.distance_to(e)
	len_b = e.distance_to(h)
	hand_rest = sk.get_bone_global_rest(ha_i).basis.orthonormalized()
	var tip := sk.get_bone_global_rest(b("Finger2")).origin
	var i1 := sk.get_bone_global_rest(b("Finger1")).origin
	var i4 := sk.get_bone_global_rest(b("Finger4")).origin
	var fwd := (tip - h).normalized()
	var across := (i1 - i4).normalized() # little finger to first finger
	var back := (fwd.cross(across) if side == "R" else across.cross(fwd)).normalized()
	hand_frame = Basis(back.cross(-fwd).normalized(), back, -fwd).orthonormalized()
	# fingers bend towards the palm, around the line across the hand
	var axis := fwd.cross(-back).normalized()
	for f in 5:
		for j in ["", "1", "2"]:
			var i := b("Finger%d%s" % [f, j])
			if i < 0:
				continue
			var ax := axis
			if f == 0: # the thumb closes across the palm
				var th := (sk.get_bone_global_rest(b("Finger01")).origin - sk.get_bone_global_rest(b("Finger0")).origin).normalized()
				ax = th.cross((-back - across * 0.6).normalized()).normalized()
			fingers.append([i, (sk.get_bone_global_rest(i).basis.orthonormalized().inverse() * ax).normalized(), 2 if f == 0 else (0 if f == 1 else 1)])

func b(n: String) -> int:
	return sk.find_bone("Bip01 %s %s" % [side, n])

func shoulder() -> Vector3:
	return sk.global_transform * sk.get_bone_global_pose(up_i).origin

func wrist() -> Vector3:
	return sk.global_transform * sk.get_bone_global_pose(ha_i).origin

func reach() -> float:
	return (len_a + len_b) * sk.global_transform.basis.get_scale().x

## The basis for a hand whose fingers point to `fwd` and whose palm looks to `palm` (world directions).
static func hand(fwd: Vector3, palm: Vector3) -> Basis:
	var z := -fwd.normalized()
	var y := -(palm - z * palm.dot(z)).normalized()
	return Basis(y.cross(z).normalized(), y, z)

func now() -> Basis:
	var inv := sk.global_transform.basis.orthonormalized()
	return inv * (sk.get_bone_global_pose(ha_i).basis.orthonormalized() * hand_rest.inverse() * hand_frame)

func turn(i: int, q: Basis) -> void:
	var p := sk.get_bone_parent(i)
	var par := sk.get_bone_global_pose(p).basis.orthonormalized()
	sk.set_bone_pose_rotation(i, (par.inverse() * q).orthonormalized().get_rotation_quaternion())

static func arc(from: Vector3, to: Vector3) -> Basis:
	var a := from.normalized()
	var c := to.normalized()
	if a.dot(c) > 0.99999:
		return Basis.IDENTITY
	if a.dot(c) < -0.9999:
		return Basis(a.cross(Vector3.UP if absf(a.y) < 0.9 else Vector3.RIGHT).normalized(), PI)
	return Basis(Quaternion(a, c))

## Puts the wrist on `target` with the elbow towards `elbow`. `w` 0..1 mixes from the pose it has now.
func solve(target: Vector3, dir: Basis, elbow: Vector3, w := 1.0) -> void:
	if w <= 0.001:
		return
	var inv := sk.global_transform.affine_inverse()
	var a := sk.get_bone_global_pose(up_i).origin
	var t := sk.get_bone_global_pose(ha_i).origin.lerp(inv * target, w)
	var was := now()
	var pole := (inv.basis * elbow).normalized()
	var d := clampf(a.distance_to(t), absf(len_a - len_b) + 0.5, (len_a + len_b) * 0.998)
	var ax := (t - a).normalized()
	t = a + ax * d
	var along := (len_a * len_a - len_b * len_b + d * d) / (2.0 * d)
	var off := sqrt(maxf(0.0, len_a * len_a - along * along))
	var out := (pole - ax * pole.dot(ax)).normalized()
	# the elbow leaves its old place softly, too
	var e0 := sk.get_bone_global_pose(fo_i).origin
	var o0 := (e0 - a) - ax * (e0 - a).dot(ax)
	if o0.length() > 1.0:
		out = o0.normalized().slerp(out, w) if o0.normalized().dot(out) > -0.95 else out
	var e := a + ax * along + out * off
	turn(up_i, arc(e0 - a, e - a) * sk.get_bone_global_pose(up_i).basis.orthonormalized())
	var e1 := sk.get_bone_global_pose(fo_i).origin
	var h1 := sk.get_bone_global_pose(ha_i).origin
	turn(fo_i, arc(h1 - e1, t - e1) * sk.get_bone_global_pose(fo_i).basis.orthonormalized())
	# half of the hand's twist is done by the lower arm, like in a real one
	var want := (was.orthonormalized().get_rotation_quaternion().slerp(dir.orthonormalized().get_rotation_quaternion(), w))
	var world := sk.global_transform.basis.orthonormalized()
	var g := world.inverse() * Basis(want) * hand_frame.inverse() * hand_rest
	var fx := (t - e).normalized()
	var rel := (g * sk.get_bone_global_pose(ha_i).basis.orthonormalized().inverse()).get_rotation_quaternion()
	var tw := 2.0 * atan2(Vector3(rel.x, rel.y, rel.z).dot(fx), rel.w)
	tw = wrapf(tw, -PI, PI)
	turn(fo_i, Basis(fx, tw * 0.5) * sk.get_bone_global_pose(fo_i).basis.orthonormalized())
	turn(ha_i, g)

func curl(name_: String, speed := 1.0) -> void:
	var c: Array = CURL[name_]
	for i in 3:
		pose[i] = lerpf(pose[i], c[i], speed)
	for f in fingers:
		sk.set_bone_pose_rotation(f[0], sk.get_bone_rest(f[0]).basis.get_rotation_quaternion() * Quaternion(f[1], pose[f[2]]))
