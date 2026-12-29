class_name Player
extends CharacterBody3D
## First-person body. Movement loop follows the GodotPrompter "player-controller" skill (MIT).
signal stepped
@export var speed := 2.4
@export var accel := 9.0
@export var friction := 10.0
const EYE := 1.56
var held_t := 0.0
var yaw := 0.0
var pitch := 0.0
var enabled := false
var sens := 0.0022
var bob := 0.0
var bob_amt := 0.0
var lean := 0.0
var drunk := 0.0
var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")

func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_ON
	collision_layer = 2
	collision_mask = 1
	floor_snap_length = 0.35
	var c := CollisionShape3D.new()
	var s := CapsuleShape3D.new()
	s.radius = 0.2
	s.height = 1.6
	c.shape = s
	c.position.y = 0.8
	add_child(c)

func look(rel: Vector2) -> void:
	yaw -= rel.x * sens
	pitch = clampf(pitch - rel.y * sens, -1.35, 1.35)

func _physics_process(dt: float) -> void:
	var i := Vector2.ZERO
	if enabled:
		i.x = float(Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT)) - float(Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT))
		i.y = float(Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN)) - float(Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP))
		i = i.limit_length(1.0)
	var dir := Basis(Vector3.UP, yaw) * Vector3(i.x, 0, i.y)
	if drunk > 0.3 and i != Vector2.ZERO:
		dir = dir.rotated(Vector3.UP, sin(Time.get_ticks_msec() * 0.0013) * 0.45 * drunk)
	var sp := speed * (1.45 if Input.is_physical_key_pressed(KEY_SHIFT) else 1.0)
	var flat := Vector3(velocity.x, 0, velocity.z)
	flat = flat.lerp(dir * sp, 1.0 - exp(-(accel if i != Vector2.ZERO else friction) * dt))
	velocity.x = flat.x
	velocity.z = flat.z
	velocity.y = 0.0 if is_on_floor() else velocity.y - _gravity * dt
	var was := global_position
	move_and_slide()
	# A corner between two walls can hold the feet for ever: keys are down and nothing moves. Step up 1 cm, once,
	# or somebody who leans on a flat wall would shake.
	var gone := Vector2(global_position.x - was.x, global_position.z - was.z).length()
	held_t = held_t + dt if i != Vector2.ZERO and gone < 0.0005 else 0.0
	if held_t > 0.12:
		held_t = -INF
		global_position.y += 0.01
	lean = lerpf(lean, -i.x * 0.012, 8 * dt)

func head(dt: float) -> Transform3D:
	var v := Vector2(velocity.x, velocity.z).length()
	var old := int(floor(bob / PI))
	bob += v * dt * 3.2 # 2.4 steps a second at a walk
	if int(floor(bob / PI)) != old and v > 0.5:
		stepped.emit()
	bob_amt = lerpf(bob_amt, clampf(v / speed, 0, 1.3), 1.0 - exp(-9.0 * dt))
	var b := Basis.from_euler(Vector3(pitch, yaw, lean + sin(bob) * 0.003 * bob_amt))
	var o := get_global_transform_interpolated().origin + Vector3.UP * (EYE - absf(sin(bob)) * 0.028 * bob_amt)
	return Transform3D(b, o + b.x * cos(bob) * 0.012 * bob_amt)

func place(p: Vector3, y: float) -> void:
	global_position = p
	velocity = Vector3.ZERO
	yaw = y
	pitch = -0.08
	reset_physics_interpolation()

## Turns the head towards a point.
func face(p: Vector3, time := 0.45) -> void:
	var d := p - (global_position + Vector3.UP * EYE)
	var ty := yaw + wrapf(atan2(-d.x, -d.z) - yaw, -PI, PI)
	var tp := atan2(d.y, Vector2(d.x, d.z).length())
	var tw := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(self, "yaw", ty, time)
	tw.tween_property(self, "pitch", tp, time)
