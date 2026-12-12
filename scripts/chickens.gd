extends Node3D
## A few round chickens that potter about and hop away, flapping, when the cat comes near.

var cat: Node3D
var area_center := Vector3.ZERO
var area_radius := 3.0
var hens: Array[Node3D] = []
var _targets: Array[Vector3] = []
var _panic: Array[float] = []
var _cluck_cd := 0.0

func setup(count: int, center: Vector3, radius: float) -> void:
	area_center = center
	area_radius = radius
	for i in count:
		var h := _make_hen(i)
		add_child(h)
		h.global_position = center + Vector3(randf_range(-radius, radius), 0, randf_range(-radius, radius)) * 0.6
		hens.append(h)
		_targets.append(h.global_position)
		_panic.append(0.0)

func _make_hen(i: int) -> Node3D:
	var h := Node3D.new()
	var feather: Color = [Color(1, 1, 1), Color(0.85, 0.55, 0.3), Color(1, 0.95, 0.85)][i % 3]
	B.sphere(h, 0.26, feather, Vector3(0, 0.34, 0), Vector3(1.0, 0.95, 1.2))
	var head := Node3D.new()
	head.name = "Head"
	head.position = Vector3(0, 0.62, -0.2)
	h.add_child(head)
	B.sphere(head, 0.15, feather, Vector3.ZERO)
	B.prism(head, Vector3(0.08, 0.12, 0.08), Color(1.0, 0.75, 0.1), Vector3(0, -0.02, -0.17), Vector3(-90, 0, 0))
	B.sphere(head, 0.045, Color(0.95, 0.15, 0.15), Vector3(0, -0.09, -0.12))  # wattle
	for k in 3:
		B.sphere(head, 0.045, Color(0.95, 0.15, 0.15), Vector3(0, 0.15, -0.05 + k * 0.05))  # comb
	for s in [-1, 1]:
		B.sphere(head, 0.025, Color(0.1, 0.1, 0.1), Vector3(0.1 * s, 0.03, -0.09))
		var wing := Node3D.new()
		wing.name = "WingL" if s < 0 else "WingR"
		wing.position = Vector3(0.24 * s, 0.4, 0.02)
		h.add_child(wing)
		B.sphere(wing, 0.14, feather.darkened(0.1), Vector3(0.02 * s, -0.04, 0.02), Vector3(0.4, 0.8, 1.1))
		B.cyl(h, 0.025, 0.025, 0.18, Color(1.0, 0.6, 0.1), Vector3(0.08 * s, 0.09, 0))
		B.box(h, Vector3(0.1, 0.02, 0.12), Color(1.0, 0.6, 0.1), Vector3(0.08 * s, 0.01, -0.03))
	B.prism(h, Vector3(0.2, 0.22, 0.1), feather.darkened(0.15), Vector3(0, 0.5, 0.3), Vector3(-30, 0, 0))  # tail
	return h

func _process(delta: float) -> void:
	_cluck_cd = max(0.0, _cluck_cd - delta)
	var t := Time.get_ticks_msec() * 0.001
	for i in hens.size():
		var h := hens[i]
		var head: Node3D = h.get_node("Head")
		var to_cat := Vector3.ZERO
		if cat:
			to_cat = h.global_position - cat.global_position
			to_cat.y = 0
		if cat and to_cat.length() < 1.8 and _panic[i] <= 0.0:
			_panic[i] = 1.0
			var away := to_cat.normalized() * 2.5
			_targets[i] = _clamp_area(h.global_position + away)
			if _cluck_cd <= 0.0:
				Sfx.play("cluck", randf_range(0.9, 1.2))
				_cluck_cd = 0.4
		var target := _targets[i]
		var d := target - h.global_position
		d.y = 0
		var speed := 3.2 if _panic[i] > 0.0 else 0.7
		if d.length() > 0.1:
			h.global_position += d.normalized() * min(speed * delta, d.length())
			h.rotation.y = lerp_angle(h.rotation.y, atan2(-d.x, -d.z), 8.0 * delta)
		elif randf() < delta * 0.4:
			_targets[i] = _clamp_area(area_center + Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)) * area_radius)
		if _panic[i] > 0.0:
			_panic[i] -= delta
			h.position.y = abs(sin(_panic[i] * 12.0)) * 0.25
			var flap := sin(t * 40.0) * 1.0
			h.get_node("WingL").rotation.z = -abs(flap)
			h.get_node("WingR").rotation.z = abs(flap)
			head.position.y = 0.62
		else:
			h.position.y = 0.0
			h.get_node("WingL").rotation.z = 0.0
			h.get_node("WingR").rotation.z = 0.0
			# Pecking bob while pottering.
			head.position.y = 0.62 - max(0.0, sin(t * 3.0 + i * 2.1)) * 0.2
			head.position.z = -0.2 - max(0.0, sin(t * 3.0 + i * 2.1)) * 0.1

func _clamp_area(p: Vector3) -> Vector3:
	var off := p - area_center
	off.y = 0
	if off.length() > area_radius:
		off = off.normalized() * area_radius
	return area_center + off

func hear_meow(pos: Vector3) -> void:
	for i in hens.size():
		if hens[i].global_position.distance_to(pos) < 4.0:
			_panic[i] = 0.0
			var away := (hens[i].global_position - pos)
			away.y = 0
			_targets[i] = _clamp_area(hens[i].global_position + away.normalized() * 2.0)
			_panic[i] = 1.0
	if _cluck_cd <= 0.0:
		Sfx.play("cluck")
		_cluck_cd = 0.4
		for h in hens:
			if h.global_position.distance_to(pos) < 4.0:
				Fx.word(get_parent(), h.global_position + Vector3(0, 1.0, 0), "BAWK!", Color(1.0, 0.95, 0.75), 0.7)
				break
