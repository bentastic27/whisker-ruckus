extends Node3D
## Paw prints: gentle hint trails and painty footprints.
## - If no task gets finished for a while, a trail of glowing paw prints walks from the cat
##   toward the nearest unfinished task, then fades. It repeats every so often until a task
##   is done (no penalty, no text, just a nudge).
## - Stepping in the painter's paint splats or the fountain gives the cat painty/wet paws
##   for a few seconds, leaving coloured prints that slowly fade.

const HINT_AFTER := 60.0     # seconds without a finished task before the first trail
const HINT_REPEAT := 25.0    # then again this often
const STEP := 0.75           # metres between prints in a hint trail
const PRINT_LIFE := 8.0

var main: Node
var cat: CharacterBody3D
var idle := 0.0
var _next_hint := HINT_AFTER
var _paint_col := Color.TRANSPARENT
var _paint_left := 0.0
var _last_print := Vector3.INF
var _left_foot := false
var _mats := {}
var _pad_mesh: CylinderMesh
var _toe_mesh: CylinderMesh
var _splats: Array = []  # [center: Vector3, radius: float, color: Color]
## Soft ground (sand, snow) that always takes a paw print; transparent means none.
var ground_col := Color.TRANSPARENT

func _ready() -> void:
	_pad_mesh = CylinderMesh.new()
	_pad_mesh.top_radius = 0.085
	_pad_mesh.bottom_radius = 0.085
	_pad_mesh.height = 0.01
	_pad_mesh.radial_segments = 12
	_pad_mesh.rings = 1
	_toe_mesh = CylinderMesh.new()
	_toe_mesh.top_radius = 0.035
	_toe_mesh.bottom_radius = 0.035
	_toe_mesh.height = 0.01
	_toe_mesh.radial_segments = 8
	_toe_mesh.rings = 1

func _mat(c: Color, glow: bool) -> StandardMaterial3D:
	var key := c.to_html() + ("g" if glow else "")
	if _mats.has(key):
		return _mats[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	if glow:
		m.albedo_color = Color(c.r * 1.4, c.g * 1.4, c.b * 1.4, c.a)
	_mats[key] = m
	return m

## One flat paw print on the ground, facing dir. Fades away after life seconds.
func print_at(pos: Vector3, dir: Vector3, col: Color, glow := false, life := PRINT_LIFE, delay := 0.0) -> Node3D:
	var p := Node3D.new()
	add_child(p)
	p.global_position = Vector3(pos.x, 0.02, pos.z)
	p.rotation.y = atan2(-dir.x, -dir.z)
	var m := _mat(col, glow).duplicate() as StandardMaterial3D
	var pad := MeshInstance3D.new()
	pad.mesh = _pad_mesh
	pad.material_override = m
	pad.scale = Vector3(1.0, 1.0, 0.85)
	pad.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.add_child(pad)
	for t in 4:
		var toe := MeshInstance3D.new()
		toe.mesh = _toe_mesh
		toe.material_override = m
		toe.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var a := -0.9 + t * 0.6
		toe.position = Vector3(sin(a) * 0.12, 0.0, -cos(a) * 0.12 - 0.02)
		p.add_child(toe)
	p.scale = Vector3.ZERO
	var tw := p.create_tween()
	if delay > 0.0:
		tw.tween_interval(delay)
	tw.tween_property(p, "scale", Vector3.ONE * (1.3 if glow else 1.0), 0.18).set_trans(Tween.TRANS_BACK)
	if glow:
		tw.tween_property(p, "scale", Vector3.ONE, 0.15)
	tw.tween_interval(life)
	tw.tween_property(m, "albedo_color:a", 0.0, 1.5)
	tw.tween_callback(p.queue_free)
	return p

func add_splat(center: Vector3, radius: float, col: Color) -> void:
	_splats.append([center, radius, col])

func task_done() -> void:
	idle = 0.0
	_next_hint = HINT_AFTER

func _physics_process(delta: float) -> void:
	if cat == null or not main.playing or main.won:
		return
	idle += delta
	if idle >= _next_hint:
		_next_hint = idle + HINT_REPEAT
		show_hint()
	_paint_steps(delta)

## Glowing trail from the cat toward the nearest thing still to do.
func show_hint() -> bool:
	var target = _nearest_target()
	if target == null:
		return false
	var from := Vector3(cat.global_position.x, 0, cat.global_position.z)
	var to := Vector3(target.x, 0, target.z)
	var d := from.distance_to(to)
	if d < 1.5:
		return false
	var dir := (to - from) / d
	var side := dir.cross(Vector3.UP).normalized()
	var n := mini(int((d - 0.8) / STEP), 40)
	for i in n:
		var p := from + dir * (0.9 + i * STEP) + side * (0.1 if i % 2 == 0 else -0.1)
		print_at(p, dir, Color(1.0, 0.45, 0.1, 0.95), true, 5.0, i * 0.12)
	Sfx.play("chime", 1.6, -10.0)
	return true

func _nearest_target():
	var best = null
	var best_d := INF
	for id in main.TASKS:
		if main.done.has(id):
			continue
		var p = _target_for(id)
		if p == null:
			continue
		var d: float = cat.global_position.distance_to(p)
		if d < best_d:
			best_d = d
			best = p
	return best

func _target_for(id: String):
	match id:
		"nap":
			return main.nap_spot.global_position if main.nap_spot.visible else null
		"pot":
			return main.pot_hint_spot  # the crates you hop up
		"fish":
			if cat.carrying and cat.carrying.is_in_group("fish"):
				return main.basket_spot
	var m = main.markers.get(id)
	if m != null and is_instance_valid(m):
		return m.global_position
	return null

func _paint_steps(delta: float) -> void:
	var pos := cat.global_position
	if cat.is_on_floor() and pos.y < 0.3:
		for s in _splats:
			if Vector2(pos.x - s[0].x, pos.z - s[0].z).length() < s[1]:
				_paint_col = s[2]
				_paint_left = 5.0
	var soft := false
	if _paint_left <= 0.0:
		if ground_col.a <= 0.0:
			return
		soft = true
	else:
		_paint_left -= delta
	if not cat.is_on_floor() or pos.y > 0.3:
		return
	var flat := Vector3(pos.x, 0, pos.z)
	if _last_print == Vector3.INF or flat.distance_to(_last_print) > 0.45:
		var vel := Vector3(cat.velocity.x, 0, cat.velocity.z)
		if vel.length() < 0.3:
			return
		var dir := vel.normalized()
		var side := dir.cross(Vector3.UP).normalized()
		_left_foot = not _left_foot
		var c := _paint_col
		c.a = clampf(_paint_left / 5.0, 0.25, 0.9)
		if soft:
			c = ground_col
		print_at(flat + side * (0.09 if _left_foot else -0.09), dir, c, false, 12.0 if soft else PRINT_LIFE)
		_last_print = flat
