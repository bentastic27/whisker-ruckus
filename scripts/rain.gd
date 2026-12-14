extends Node3D
## A gentle passing shower: every so often soft rain falls around the camera for half a
## minute, with the odd pitter-patter, then stops again. Just for atmosphere.

const FIRST := 90.0   # seconds before the first shower
const EVERY := 150.0  # then one this often
const LASTS := 30.0

var main: Node
var drops: CPUParticles3D
var raining := false
var _next := FIRST
var _left := 0.0
var _pat := 0.0

func _ready() -> void:
	drops = CPUParticles3D.new()
	var m := BoxMesh.new()
	m.size = Vector3(0.02, 0.38, 0.02)
	drops.mesh = m
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.82, 0.88, 1.0, 0.6)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	drops.material_override = mat
	drops.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	drops.amount = 350
	drops.lifetime = 1.1
	drops.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	drops.emission_box_extents = Vector3(12, 0.3, 12)
	drops.direction = Vector3(0.05, -1, 0)
	drops.spread = 2.0
	drops.initial_velocity_min = 9.0
	drops.initial_velocity_max = 11.0
	drops.gravity = Vector3.ZERO
	drops.emitting = false
	add_child(drops)

func start() -> void:
	raining = true
	_left = LASTS
	drops.emitting = true

func stop() -> void:
	raining = false
	drops.emitting = false
	_next = EVERY

func _process(delta: float) -> void:
	if main and main.cam:
		var c: Vector3 = main.cam.global_position
		drops.global_position = Vector3(c.x, 10.0, c.z)
	if raining:
		_left -= delta
		_pat -= delta
		if _pat <= 0.0:
			_pat = randf_range(0.25, 0.6)
			Sfx.play("splash", randf_range(2.2, 3.0), -24.0)
		if _left <= 0.0:
			stop()
	elif main and main.playing:
		_next -= delta
		if _next <= 0.0:
			start()
