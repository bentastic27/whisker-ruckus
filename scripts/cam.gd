extends Node3D
## Third-person follow camera. Right stick, Z/C keys or right-mouse drag rotate it.

var target: Node3D:
	set(v):
		target = v
		if arm and v is CollisionObject3D:
			arm.add_excluded_object(v.get_rid())
var yaw := 0.0
var pitch := -0.42
var arm: SpringArm3D
var camera: Camera3D
var intro := false

func _ready() -> void:
	arm = SpringArm3D.new()
	arm.spring_length = 5.0
	arm.margin = 0.2
	arm.collision_mask = 1
	var s := SphereShape3D.new()
	s.radius = 0.25
	arm.shape = s
	add_child(arm)
	camera = Camera3D.new()
	camera.fov = 62.0
	camera.current = true
	arm.add_child(camera)

func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion and (e.button_mask & MOUSE_BUTTON_MASK_RIGHT):
		yaw -= e.relative.x * 0.006
		pitch = clamp(pitch - e.relative.y * 0.004, -1.1, -0.1)
	elif e is InputEventMouseButton and e.pressed:
		if e.button_index == MOUSE_BUTTON_WHEEL_UP:
			arm.spring_length = max(3.0, arm.spring_length - 0.4)
		elif e.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			arm.spring_length = min(9.0, arm.spring_length + 0.4)

func _process(delta: float) -> void:
	if target == null:
		return
	var turn := Input.get_axis("cam_left", "cam_right")
	yaw -= turn * 2.4 * delta
	var tilt := Input.get_axis("cam_up", "cam_down")
	pitch = clamp(pitch - tilt * 1.5 * delta, -1.1, -0.1)
	var goal := target.global_position + Vector3(0, 0.7, 0)
	global_position = global_position.lerp(goal, min(1.0, 8.0 * delta))
	rotation = Vector3(0, yaw, 0)
	arm.rotation = Vector3(pitch, 0, 0)
