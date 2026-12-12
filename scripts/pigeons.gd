extends Node3D
## A little flock of pigeons that pecks around and flutters off when the cat comes close.

signal scattered

var cat: Node3D
var birds: Array[Node3D] = []
var flying := false
var fly_t := 0.0
var spots: Array[Vector3] = []
var _offsets: Array[Vector3] = []

func setup(count: int, landing_spots: Array[Vector3]) -> void:
	spots = landing_spots
	for i in count:
		var b := _make_bird()
		var off := Vector3(randf_range(-1.6, 1.6), 0, randf_range(-1.6, 1.6))
		b.position = off
		b.rotation.y = randf() * TAU
		_offsets.append(off)
		add_child(b)
		birds.append(b)

func _make_bird() -> Node3D:
	var b := Node3D.new()
	var grey := Color(0.62, 0.64, 0.72)
	B.sphere(b, 0.14, grey, Vector3(0, 0.16, 0), Vector3(1.0, 0.9, 1.4))
	var head := B.sphere(b, 0.08, Color(0.5, 0.52, 0.62), Vector3(0, 0.3, -0.13))
	head.name = "Head"
	B.sphere(b, 0.06, Color(0.45, 0.7, 0.6), Vector3(0, 0.23, -0.12), Vector3(1.1, 0.8, 0.8))
	B.prism(head, Vector3(0.04, 0.06, 0.04), Color(0.95, 0.7, 0.3), Vector3(0, -0.01, -0.09), Vector3(-90, 0, 0))
	for s in [-1, 1]:
		B.sphere(head, 0.015, Color.BLACK, Vector3(0.05 * s, 0.02, -0.04))
		var wing := Node3D.new()
		wing.name = "WingL" if s < 0 else "WingR"
		wing.position = Vector3(0.1 * s, 0.2, 0)
		b.add_child(wing)
		B.box(wing, Vector3(0.22, 0.03, 0.22), grey.darkened(0.15), Vector3(0.1 * s, 0, 0.02))
		B.cyl(b, 0.012, 0.012, 0.1, Color(0.9, 0.5, 0.4), Vector3(0.05 * s, 0.04, 0))
	B.box(b, Vector3(0.12, 0.03, 0.14), grey.darkened(0.3), Vector3(0, 0.18, 0.2), Vector3(-15, 0, 0))
	return b

func _process(delta: float) -> void:
	var t := Time.get_ticks_msec() * 0.001
	if not flying:
		for i in birds.size():
			var b := birds[i]
			var h := b.get_node("Head")
			h.position.y = 0.3 - max(0.0, sin(t * 4.0 + i * 1.7)) * 0.12
			b.position.y = lerp(b.position.y, 0.0, 6.0 * delta)
			for w in ["WingL", "WingR"]:
				b.get_node(w).rotation.z = lerp(b.get_node(w).rotation.z, 0.0, 8.0 * delta)
		if cat and cat.global_position.distance_to(global_position) < 2.6:
			scatter()
	else:
		fly_t += delta
		for i in birds.size():
			var b := birds[i]
			var ang := t * 1.6 + i * TAU / birds.size()
			var up: float = min(fly_t * 3.0, 5.0)
			var target := Vector3(cos(ang) * 3.0, up + sin(t * 3.0 + i) * 0.4, sin(ang) * 3.0)
			if fly_t > 5.0:
				target = _offsets[i] + Vector3(0, max(0.0, 5.0 - (fly_t - 5.0) * 3.0), 0)
			b.position = b.position.lerp(target, min(1.0, 3.0 * delta))
			var flap := sin(t * 30.0 + i) * 0.9
			b.get_node("WingL").rotation.z = flap
			b.get_node("WingR").rotation.z = -flap
			if fly_t < 5.0:
				b.rotation.y = -ang
		if fly_t > 6.8:
			flying = false

func scatter() -> void:
	if flying:
		return
	flying = true
	fly_t = 0.0
	Sfx.play("flap")
	Fx.word(get_parent(), global_position + Vector3(0, 1.4, 0), "FLAP FLAP!", Color(0.75, 0.9, 1.0), 0.9)
	# Relocate the flock's landing spot so they come down somewhere else.
	if spots.size() > 0:
		var old := global_position
		var next := spots[randi() % spots.size()]
		if next.distance_to(old) < 1.0:
			next = spots[(spots.find(next) + 1) % spots.size()]
		var shift := next - old
		global_position = next
		for b in birds:
			b.position -= shift
	scattered.emit()

func hear_meow(pos: Vector3) -> void:
	if pos.distance_to(global_position) < 6.0:
		scatter()
