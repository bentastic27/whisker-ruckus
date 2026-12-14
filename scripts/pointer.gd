extends Control
## A soft paw arrow at the screen edge that points toward the nearest unfinished
## task's gem, so little players always know which way to wander. It fades out
## when that gem is already on screen.

var main: Node
var target: Node3D  # the gem being pointed at (or null)
var shown := false  # true while the arrow is visible (for the autotest)
var _alpha := 0.0
var _pos := Vector2.ZERO
var _angle := 0.0

const EDGE := 70.0  # how far in from the screen edge the arrow sits
const ON_SCREEN_MARGIN := 40.0

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _nearest() -> Node3D:
	var best: Node3D = null
	var best_d := INF
	var from: Vector3 = main.cat.global_position
	for id in main.markers:
		var m = main.markers[id]
		if main.done.has(id) or not is_instance_valid(m) or m.is_queued_for_deletion():
			continue
		if not m.is_visible_in_tree():
			continue
		var d := from.distance_squared_to(m.global_position)
		if d < best_d:
			best_d = d
			best = m
	return best

func _process(delta: float) -> void:
	var want := false
	target = null
	var cam := get_viewport().get_camera_3d()
	var calm: bool = main != null and main.playing and not main.won \
		and not get_tree().paused and is_instance_valid(main.cat) and cam != null \
		and not (main.photo != null and main.photo.active)
	if calm:
		target = _nearest()
	if target != null:
		var p := target.global_position
		var rect := get_viewport_rect()
		var size := rect.size
		var behind := cam.is_position_behind(p)
		var sp := cam.unproject_position(p)
		var inside: bool = not behind and Rect2(Vector2.ONE * ON_SCREEN_MARGIN,
			size - Vector2.ONE * ON_SCREEN_MARGIN * 2).has_point(sp)
		if not inside:
			want = true
			var c := size * 0.5
			var dir := sp - c
			if behind:
				dir = -dir
				if dir.length() < 1.0:
					dir = Vector2(0, 1)
			# Slide out from the centre until we touch the inset frame.
			var half := c - Vector2.ONE * EDGE
			var sx: float = INF if absf(dir.x) < 0.001 else half.x / absf(dir.x)
			var sy: float = INF if absf(dir.y) < 0.001 else half.y / absf(dir.y)
			var goal := c + dir * minf(sx, sy)
			var goal_angle := dir.angle()
			if _alpha < 0.05:
				_pos = goal
				_angle = goal_angle
			else:
				_pos = _pos.lerp(goal, clampf(delta * 8.0, 0.0, 1.0))
				_angle = lerp_angle(_angle, goal_angle, clampf(delta * 8.0, 0.0, 1.0))
	shown = want
	_alpha = move_toward(_alpha, 1.0 if want else 0.0, delta * 3.0)
	queue_redraw()

func _draw() -> void:
	if _alpha <= 0.01:
		return
	var bob := sin(Time.get_ticks_msec() * 0.004) * 4.0
	var fwd := Vector2.from_angle(_angle)
	var c := _pos + fwd * bob
	var a := _alpha * 0.9
	var fill := Color(0.98, 0.95, 0.88, a)
	var edge := Color(0.55, 0.45, 0.42, a * 0.8)
	var paw := Color(0.62, 0.48, 0.44, a)
	# Arrow tip first, so the round badge sits on top of its base.
	var side := fwd.orthogonal()
	var tip := PackedVector2Array([c + fwd * 46.0, c + fwd * 22.0 + side * 17.0, c + fwd * 22.0 - side * 17.0])
	draw_colored_polygon(tip, edge)
	draw_circle(c, 31.0, edge)
	draw_circle(c, 28.0, fill)
	# A little paw print: one big pad and four toes.
	draw_circle(c + Vector2(0, 5), 9.5, paw)
	for t in [Vector2(-12, -5), Vector2(-4.5, -12), Vector2(4.5, -12), Vector2(12, -5)]:
		draw_circle(c + t, 4.2, paw)
