extends Node3D
## Third-person follow camera. Right stick, Z/C keys or right-mouse drag rotate it.

var target: Node3D:
	set(v):
		target = v
		if arm and v is CollisionObject3D:
			arm.add_excluded_object(v.get_rid())
var yaw := 0.0
var pitch := -0.68
var arm: SpringArm3D
var camera: Camera3D
var intro := false
## Player's chosen distance (mouse wheel); the smart camera adds to it when needed.
var zoom := 7.5
var _manual_t := 10.0

func _ready() -> void:
	arm = SpringArm3D.new()
	arm.spring_length = 7.5
	arm.margin = 0.2
	arm.collision_mask = 1
	var s := SphereShape3D.new()
	s.radius = 0.25
	arm.shape = s
	add_child(arm)
	camera = Camera3D.new()
	camera.fov = 48.0
	camera.current = true
	arm.add_child(camera)

func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion and (e.button_mask & MOUSE_BUTTON_MASK_RIGHT):
		_manual_t = 0.0
		yaw -= e.relative.x * 0.006
		pitch = clamp(pitch - e.relative.y * 0.004, -1.1, -0.1)
	elif e is InputEventMouseButton and e.pressed:
		if e.button_index == MOUSE_BUTTON_WHEEL_UP:
			zoom = max(4.0, zoom - 0.5)
		elif e.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			zoom = min(13.0, zoom + 0.5)

func _process(delta: float) -> void:
	if target == null:
		return
	var turn := Input.get_axis("cam_left", "cam_right")
	yaw -= turn * 2.4 * delta
	var tilt := Input.get_axis("cam_up", "cam_down")
	pitch = clamp(pitch - tilt * 1.5 * delta, -1.1, -0.1)
	_manual_t = 0.0 if (absf(turn) > 0.1 or absf(tilt) > 0.1) else _manual_t + delta
	var goal := target.global_position + Vector3(0, 0.7, 0)
	# Smart camera: peek a little ahead of where the cat is running, pull back while it
	# carries something or someone is after it, and drift back behind the cat when the
	# player hasn't touched the camera for a while.
	var extra := 0.0
	if "velocity" in target:
		var v: Vector3 = target.velocity
		v.y = 0
		goal += v.limit_length(6.0) * 0.18
		if v.length() > 2.0 and _manual_t > 2.5:
			var want := atan2(-v.x, -v.z)  # camera yaw that sits behind the movement
			var diff := angle_difference(yaw, want)
			if absf(diff) < deg_to_rad(50.0):
				yaw = lerp_angle(yaw, want, min(1.0, 0.5 * delta))
	if "carrying" in target and target.carrying != null:
		extra += 1.3
	if "main" in target and target.main and target.main.has_method("chasers") and target.main.playing:
		for n in target.main.chasers():
			if n.state == n.S.ALERT or n.state == n.S.CHASE:
				extra += 1.2
				break
	arm.spring_length = lerp(arm.spring_length, zoom + extra, min(1.0, 2.5 * delta))
	global_position = global_position.lerp(goal, min(1.0, 8.0 * delta))
	rotation = Vector3(0, yaw, 0)
	arm.rotation = Vector3(pitch, 0, 0)

## Jump straight to a distance (used by screenshots).
func snap_zoom(v: float) -> void:
	zoom = v
	arm.spring_length = v
