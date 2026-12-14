extends Node3D
## The park: a fifth area with a duck pond, a little playground, a grassy hill and a
## bandstand, all in soft spring greens.
##
## Tasks: whizz down the slide, push the swing (twice, to get it going), ring the
## bandstand chimes, sneak a sandwich off the picnic blanket (the picnicker wants it
## back), splash into the pond by the ducks, roll the big ball down the hill, then nap.

const NpcScript := preload("res://scripts/npc.gd")
const TASKS := ["slide", "swing", "chime", "sandwich", "ducks", "ball", "nap"]
const SPAWN := Vector3(-3, 0.2, 10)

const GRASS := Color(0.5, 0.74, 0.42)
const GRASS2 := Color(0.46, 0.7, 0.39)
const PATH := Color(0.86, 0.8, 0.68)
const HEDGE := Color(0.33, 0.58, 0.36)
const WOOD := Color(0.72, 0.52, 0.36)
const METAL := Color(0.55, 0.62, 0.72)

const POND := Vector3(-7, 0, -6)
const POND_R := 3.2
const BAND := Vector3(3, 0, 7.5)
const BAND_H := 0.45

var main: Node
var rain: Node3D
var world: Node3D
var picnicker: CharacterBody3D
var sandwich: RigidBody3D
var ball: RigidBody3D
var swing_seat: StaticBody3D
var chimes: StaticBody3D
var slide_top: Area3D
var slide_bottom: Area3D
var ducks: Array[Node3D] = []
var _swing_pivot: Node3D
var _swing_amp := 0.0
var _swing_pushes := 0
var _chime_bars: Array[Node3D] = []
var _on_top_t := -100.0
var _duck_flee := 0.0
var _duck_ang := 0.0
var _t := 0.0

func build() -> void:
	world = main.world
	_ground_and_hedge()
	_paths()
	_pond()
	_slide(Vector3(8, 0, -8))
	_swing(Vector3(2.5, 0, -8))
	_hill(Vector3(11, 0, 1.5))
	_bandstand()
	_picnic(Vector3(-7.5, 0, 4.5))
	_decor()
	main._nap_spot(Vector3(-1.0, 0, 1.5))

func after_cat(cat: CharacterBody3D) -> void:
	picnicker.cat = cat
	# Now and then a gentle shower passes over.
	rain = preload("res://scripts/rain.gd").new()
	rain.main = main
	world.add_child(rain)

func chasers() -> Array:
	return [picnicker]

func hear_meow(pos: Vector3) -> void:
	if picnicker.global_position.distance_to(pos) < 4.0:
		picnicker.charmed()
	if pos.distance_to(POND) < POND_R + 2.0:
		_quack()

func net_effect(id: String) -> void:
	match id:
		"ducks":
			_scatter_ducks()
		"swing":
			_swing_amp = 0.9
		"chime":
			_ring_chimes()

func _startle_near(pos: Vector3, radius: float) -> void:
	if picnicker.global_position.distance_to(pos) < radius:
		picnicker.startle(pos)

# ---------------------------------------------------------------- per frame

func _process(delta: float) -> void:
	_t += delta
	_update_swing(delta)
	_update_ducks(delta)
	for i in _chime_bars.size():
		var bar := _chime_bars[i]
		bar.rotation.z = lerp(bar.rotation.z, 0.0, 3.0 * delta)
	if main.cat == null or not main.playing:
		return
	if not main.done.has("sandwich") and main.cat.carrying == sandwich and sandwich.global_position.distance_to(sandwich.get_meta("home_pos")) > 3.0:
		Fx.word(world, sandwich.global_position + Vector3(0, 1.0, 0), "YUM!", Color(1.0, 0.85, 0.5), 0.8)
		main.complete("sandwich")
	if not main.done.has("ball") and ball.global_position.y < 0.9 and ball.global_position.distance_to(ball.get_meta("home_pos")) > 2.5:
		Sfx.play("boing", 0.8)
		Fx.word(world, ball.global_position + Vector3(0, 1.2, 0), "WHEEE!", Color(1.0, 0.6, 0.5))
		main.complete("ball")
		_startle_near(ball.global_position, 8.0)

# ---------------------------------------------------------------- ground

func _ground_and_hedge() -> void:
	B.solid_box(world, Vector3(70, 1, 70), GRASS, Vector3(0, -0.5, 0))
	for i in 8:
		B.box(world, Vector3(3.5, 0.01, 29), GRASS2 if i % 2 == 0 else GRASS, Vector3(-12.25 + i * 3.5, 0.004, 0))
	# A low clipped hedge all round, with invisible walls just behind it.
	for seg in [[Vector3(29, 0.9, 0.8), Vector3(0, 0.45, -14.4)], [Vector3(29, 0.9, 0.8), Vector3(0, 0.45, 14.4)], [Vector3(0.8, 0.9, 29), Vector3(-14.4, 0.45, 0)], [Vector3(0.8, 0.9, 29), Vector3(14.4, 0.45, 0)]]:
		var h := B.solid_box(world, seg[0], HEDGE, seg[1])
		B.box(h, seg[0] + Vector3(0.1, -0.7, 0.1), HEDGE.darkened(0.08), Vector3(0, 0.1, 0))
	for w in [[Vector3(31, 4, 1), Vector3(0, 2, 15.2)], [Vector3(31, 4, 1), Vector3(0, 2, -15.2)], [Vector3(1, 4, 31), Vector3(-15.2, 2, 0)], [Vector3(1, 4, 31), Vector3(15.2, 2, 0)]]:
		var sb := StaticBody3D.new()
		sb.add_to_group("bounds")  # the camera ignores invisible walls
		world.add_child(sb)
		B.add_box_shape(sb, w[0], w[1])
	# Big old trees beyond the hedge.
	var rng := RandomNumberGenerator.new()
	rng.seed = 55
	for p in [Vector3(-17, 0, -10), Vector3(-17.5, 0, 2), Vector3(-16.5, 0, 12), Vector3(17, 0, -11), Vector3(17.5, 0, 9), Vector3(-6, 0, -17), Vector3(6, 0, -17.5), Vector3(-9, 0, 17), Vector3(9, 0, 17.5)]:
		main._tree(p, rng.randf_range(1.1, 1.4))

func _paths() -> void:
	# Pale gravel paths: one from the gate up the middle, one across, loops round the pond.
	B.box(world, Vector3(2.0, 0.02, 26), PATH, Vector3(-3, 0.012, 0))
	B.box(world, Vector3(26, 0.02, 1.8), PATH, Vector3(0, 0.014, 0))
	B.cyl(world, POND_R + 1.1, POND_R + 1.1, 0.02, PATH, POND + Vector3(0, 0.016, 0), Vector3.ZERO, 32)
	B.cyl(world, 2.8, 2.8, 0.02, PATH, Vector3(-3, 0.018, 0), Vector3.ZERO, 28)
	# A round flower bed where the paths meet.
	B.cyl(world, 1.3, 1.4, 0.25, Color(0.6, 0.45, 0.35), Vector3(-3, 0.12, 0), Vector3.ZERO, 20)
	var fcols := [Color(1.0, 0.6, 0.65), Color(1.0, 0.9, 0.55), Color(0.75, 0.65, 1.0), Color(1.0, 1.0, 1.0)]
	for i in 14:
		var a := i * TAU / 14.0
		var r := 0.5 + (i % 3) * 0.3
		B.sphere(world, 0.13, fcols[i % 4], Vector3(-3 + cos(a) * r, 0.36, sin(a) * r))
	var bed := StaticBody3D.new()
	world.add_child(bed)
	B.add_cyl_shape(bed, 1.35, 0.25, Vector3(-3, 0.12, 0))

# ---------------------------------------------------------------- pond and ducks

func _pond() -> void:
	# A shallow pond: the cat can paddle in (wet paws), the ducks paddle round.
	B.cyl(world, POND_R + 0.25, POND_R + 0.25, 0.05, Color(0.62, 0.6, 0.55), POND + Vector3(0, 0.025, 0), Vector3.ZERO, 32)
	B.cyl(world, POND_R, POND_R, 0.05, Color(0.4, 0.62, 0.78), POND + Vector3(0, 0.04, 0), Vector3.ZERO, 32)
	for k in 4:
		var a := 0.6 + k * 1.4
		var lp := POND + Vector3(cos(a) * 2.2, 0.075, sin(a) * 2.2)
		B.cyl(world, 0.32, 0.32, 0.02, Color(0.4, 0.68, 0.4), lp, Vector3.ZERO, 10)
		if k % 2 == 0:
			B.sphere(world, 0.08, Color(1.0, 0.85, 0.9), lp + Vector3(0.05, 0.05, 0))
	# Reeds at the back.
	for i in 9:
		var a := PI + 0.3 + i * 0.16
		var p := POND + Vector3(cos(a) * (POND_R + 0.1), 0, sin(a) * (POND_R + 0.1))
		B.cyl(world, 0.03, 0.03, 0.9 + (i % 3) * 0.2, Color(0.45, 0.62, 0.35), p + Vector3(0, 0.5, 0))
		if i % 2 == 0:
			B.capsule(world, 0.05, 0.25, Color(0.55, 0.4, 0.3), p + Vector3(0, 1.05 + (i % 3) * 0.2, 0))
	for i in 3:
		ducks.append(_duck(i == 0))
	var area := Area3D.new()
	area.collision_mask = 4
	area.position = POND + Vector3(0, 0.4, 0)
	world.add_child(area)
	B.add_cyl_shape(area, POND_R - 0.4, 0.8, Vector3.ZERO)
	area.body_entered.connect(func(b):
		if b != main.cat:
			return
		Sfx.play("splash", 1.1)
		Fx.word(world, b.global_position + Vector3(0, 1.2, 0), "SPLASH!", Color(0.5, 0.8, 1.0), 0.8)
		main.paws.add_splat(b.global_position, 0.6, Color(0.35, 0.6, 0.95))
		_scatter_ducks()
		if not main.done.has("ducks") and main.playing:
			main.complete("ducks")
			_startle_near(POND, 8.0))
	main.markers["ducks"] = main._marker(world, POND + Vector3(0, 1.6, 0))

func _duck(mum: bool) -> Node3D:
	var d := Node3D.new()
	world.add_child(d)
	var s := 1.0 if mum else 0.6
	var body_col := Color(0.92, 0.9, 0.84) if mum else Color(1.0, 0.88, 0.55)
	B.sphere(d, 0.2 * s, body_col, Vector3(0, 0.12 * s, 0), Vector3(1.0, 0.75, 1.5))
	B.box(d, Vector3(0.08, 0.06, 0.12) * s, body_col.darkened(0.08), Vector3(0, 0.2 * s, 0.28 * s), Vector3(-30, 0, 0))
	var head := Node3D.new()
	head.name = "Head"
	head.position = Vector3(0, 0.34 * s, -0.2 * s)
	d.add_child(head)
	B.sphere(head, 0.11 * s, Color(0.45, 0.62, 0.5) if mum else body_col, Vector3.ZERO)
	B.box(head, Vector3(0.09, 0.03, 0.1) * s, Color(0.95, 0.68, 0.35), Vector3(0, -0.02 * s, -0.12 * s))
	for side in [-1.0, 1.0]:
		B.sphere(head, 0.018 * s, Color(0.1, 0.1, 0.12), Vector3(0.07 * side * s, 0.03 * s, -0.06 * s))
		var w := Node3D.new()
		w.name = "WingL" if side < 0 else "WingR"
		w.position = Vector3(0.17 * side * s, 0.17 * s, 0.02)
		d.add_child(w)
		B.box(w, Vector3(0.16, 0.03, 0.26) * s, body_col.darkened(0.12), Vector3(0.06 * side * s, 0, 0))
	return d

func _update_ducks(delta: float) -> void:
	_duck_flee = maxf(0.0, _duck_flee - delta)
	var fleeing := _duck_flee > 0.0
	_duck_ang += delta * (1.2 if fleeing else 0.25)
	for i in ducks.size():
		var d := ducks[i]
		# Mum leads; the ducklings follow in a little line behind her.
		var a := _duck_ang - i * 0.35
		var r := 2.0 + (0.5 if fleeing else 0.0)
		var target := POND + Vector3(cos(a) * r, 0.07, sin(a) * r)
		if fleeing:
			target.y += absf(sin(_t * 9.0 + i)) * 0.15
		d.position = d.position.lerp(target, clampf(delta * 4.0, 0.0, 1.0)) if d.position != Vector3.ZERO else target
		d.rotation.y = -a + PI  # face along the circle
		var flap := sin(_t * 28.0 + i) * 0.8 if fleeing else 0.0
		d.get_node("WingL").rotation.z = flap
		d.get_node("WingR").rotation.z = -flap
		d.get_node("Head").position.y = (0.34 if i == 0 else 0.2) + sin(_t * 2.0 + i) * 0.01

func _scatter_ducks() -> void:
	if _duck_flee > 1.0:
		return
	_duck_flee = 3.0
	Sfx.play("flap", 1.2)
	_quack()

func _quack() -> void:
	Sfx.play("chirp", 0.45, -2.0)
	Fx.word(world, ducks[0].global_position + Vector3(0, 1.0, 0), "QUACK!", Color(1.0, 0.9, 0.55), 0.7)

# ---------------------------------------------------------------- playground

func _slide(p: Vector3) -> void:
	# A ladder of easy hops at the back, a platform, and a long gentle chute toward +Z.
	B.solid_box(world, Vector3(1.2, 0.45, 0.7), Color(0.95, 0.75, 0.45), p + Vector3(0, 0.225, -2.1))
	B.solid_box(world, Vector3(1.2, 0.9, 0.7), Color(0.95, 0.7, 0.4), p + Vector3(0, 0.45, -1.4))
	var plat := B.solid_box(world, Vector3(1.4, 0.12, 1.4), WOOD, p + Vector3(0, 1.4, 0))
	for c in [Vector3(-0.6, -0.7, -0.6), Vector3(0.6, -0.7, -0.6), Vector3(-0.6, -0.7, 0.6), Vector3(0.6, -0.7, 0.6)]:
		B.cyl(plat, 0.05, 0.05, 1.4, METAL, c)
	for s in [-1.0, 1.0]:
		B.box(plat, Vector3(0.05, 0.5, 1.4), Color(0.95, 0.55, 0.5), Vector3(0.68 * s, 0.3, 0))
		B.cyl(plat, 0.05, 0.05, 1.3, METAL, Vector3(0.68 * s, 0.6, -0.6))
	# The chute: from the platform's front edge down to the grass, 3.6 m long.
	var top := p + Vector3(0, 1.46, 0.7)
	var bottom := p + Vector3(0, 0.06, 3.9)
	var mid := (top + bottom) / 2.0
	var length := top.distance_to(bottom)
	var tilt := rad_to_deg(atan2(top.y - bottom.y, bottom.z - top.z))
	var chute := StaticBody3D.new()
	chute.position = mid
	chute.rotation_degrees.x = tilt
	world.add_child(chute)
	B.box(chute, Vector3(1.0, 0.08, length), Color(0.95, 0.85, 0.45), Vector3.ZERO)
	for s in [-1.0, 1.0]:
		B.box(chute, Vector3(0.08, 0.22, length), Color(0.95, 0.6, 0.5), Vector3(0.52 * s, 0.1, 0))
	B.add_box_shape(chute, Vector3(1.0, 0.08, length), Vector3.ZERO)
	B.box(world, Vector3(1.2, 0.03, 1.0), Color(0.85, 0.7, 0.55), p + Vector3(0, 0.02, 4.5))  # landing patch
	slide_top = Area3D.new()
	slide_top.collision_mask = 4
	world.add_child(slide_top)
	B.add_box_shape(slide_top, Vector3(1.4, 1.0, 1.6), p + Vector3(0, 1.95, 0.2))
	slide_top.body_entered.connect(func(b):
		if b == main.cat:
			_on_top_t = _t)
	slide_bottom = Area3D.new()
	slide_bottom.collision_mask = 4
	world.add_child(slide_bottom)
	B.add_box_shape(slide_bottom, Vector3(1.6, 1.0, 1.4), p + Vector3(0, 0.5, 4.4))
	slide_bottom.body_entered.connect(func(b):
		if b == main.cat and _t - _on_top_t < 6.0:
			_on_top_t = -100.0
			Sfx.play("boing", 1.2)
			Fx.word(world, b.global_position + Vector3(0, 1.2, 0), "WHEE!", Color(1.0, 0.75, 0.4), 0.9)
			if main.playing and not main.done.has("slide"):
				main.complete("slide")
				_startle_near(b.global_position, 7.0))
	main.markers["slide"] = main._marker(world, p + Vector3(0, 2.6, 0))

func _swing(p: Vector3) -> void:
	# An A-frame with one seat on two chains. The seat swings higher with each push.
	for s in [-1.0, 1.0]:
		for f in [-1.0, 1.0]:
			B.cyl(world, 0.06, 0.06, 2.7, METAL, p + Vector3(1.1 * s, 1.25, 0.45 * f), Vector3(14.0 * f, 0, 0))
		var foot := StaticBody3D.new()
		world.add_child(foot)
		B.add_box_shape(foot, Vector3(0.15, 2.5, 1.0), p + Vector3(1.1 * s, 1.25, 0))
	B.cyl(world, 0.07, 0.07, 2.4, METAL, p + Vector3(0, 2.55, 0), Vector3(0, 0, 90))
	_swing_pivot = Node3D.new()
	_swing_pivot.position = p + Vector3(0, 2.5, 0)
	world.add_child(_swing_pivot)
	for s in [-1.0, 1.0]:
		B.cyl(_swing_pivot, 0.015, 0.015, 2.0, Color(0.7, 0.7, 0.75), Vector3(0.28 * s, -1.0, 0))
	B.box(_swing_pivot, Vector3(0.7, 0.06, 0.32), Color(0.95, 0.55, 0.5), Vector3(0, -2.0, 0))
	# What the cat bats at: a still collider where the seat hangs at rest.
	swing_seat = StaticBody3D.new()
	swing_seat.position = p + Vector3(0, 0.5, 0)  # pokes are found by the body's position
	world.add_child(swing_seat)
	B.add_box_shape(swing_seat, Vector3(0.7, 0.3, 0.32), Vector3.ZERO)
	swing_seat.collision_layer = 1
	swing_seat.set_script(preload("res://scripts/pokeable.gd"))
	swing_seat.add_to_group("pokeable")
	swing_seat.poked.connect(_push_swing)
	main.markers["swing"] = main._marker(world, p + Vector3(0, 3.1, 0))

func _push_swing() -> void:
	_swing_amp = minf(_swing_amp + 0.45, 0.95)
	_swing_pushes += 1
	Sfx.play("flap", 0.8, -6.0)
	Fx.word(world, _swing_pivot.global_position + Vector3(0, -1.0, 0.6), "PUSH!", Color(1.0, 0.7, 0.65), 0.7)
	if _swing_pushes >= 2 and not main.done.has("swing"):
		Fx.word(world, _swing_pivot.global_position + Vector3(0, 0.2, 0), "SWOOSH!", Color(1.0, 0.8, 0.5), 1.0)
		main.complete("swing")
		_startle_near(_swing_pivot.global_position, 7.0)

func _update_swing(delta: float) -> void:
	if _swing_pivot == null:
		return
	_swing_amp = maxf(0.0, _swing_amp - delta * 0.04)
	_swing_pivot.rotation.x = sin(_t * 2.2) * _swing_amp

func _hill(p: Vector3) -> void:
	# A grassy mound: a flat top reached by a gentle ramp from the west.
	var h := 1.3
	var top := B.solid_box(world, Vector3(4.0, h, 6.0), GRASS2, p + Vector3(0, h / 2.0, 0))
	B.box(top, Vector3(4.02, 0.06, 6.02), GRASS, Vector3(0, h / 2.0, 0))
	var run := 4.6
	var length := sqrt(run * run + h * h)
	var ramp := StaticBody3D.new()
	ramp.position = p + Vector3(-2.0 - run / 2.0, h / 2.0 - 0.02, 0)
	ramp.rotation.z = atan2(h, run)
	world.add_child(ramp)
	B.add_box_shape(ramp, Vector3(length, 0.1, 6.0), Vector3.ZERO)
	# The visible slope: a wedge that rises toward the flat top.
	var wedge := B.prism(world, Vector3(run, h, 6.0), GRASS2.lightened(0.04), p + Vector3(-2.0 - run / 2.0, h / 2.0, 0))
	(wedge.mesh as PrismMesh).left_to_right = 1.0
	for k in 5:
		B.sphere(world, 0.12, [Color(1, 1, 1), Color(1.0, 0.9, 0.5)][k % 2], p + Vector3(-1.2 + (k % 3) * 0.9, h + 0.05, -2.2 + k * 1.0), Vector3(1, 0.5, 1))
	# The big striped ball, waiting at the top edge.
	ball = main._prop(p + Vector3(-1.3, h + 0.42, 0), 0.6)
	ball.physics_material_override.friction = 0.6
	ball.physics_material_override.bounce = 0.35
	ball.angular_damp = 0.2
	B.sphere(ball, 0.4, Color(1.0, 0.95, 0.9), Vector3.ZERO)
	for k in 3:
		B.cyl(ball, 0.405, 0.405, 0.1, [Color(1.0, 0.55, 0.5), Color(0.5, 0.7, 1.0), Color(1.0, 0.85, 0.4)][k], Vector3.ZERO, Vector3(0, k * 60, 90), 20)
	var sh := SphereShape3D.new()
	sh.radius = 0.4
	var cs := CollisionShape3D.new()
	cs.shape = sh
	ball.add_child(cs)
	Fx.accent(ball)
	main.markers["ball"] = main._marker(ball, Vector3(0, 1.1, 0))

# ---------------------------------------------------------------- bandstand

func _bandstand() -> void:
	# An open round bandstand: a low platform, eight slim posts and a ring of bunting,
	# with the chimes hanging from a crossbeam in the middle (no roof, so we can see in).
	var base := StaticBody3D.new()
	base.position = BAND
	world.add_child(base)
	B.cyl(base, 2.6, 2.7, BAND_H, Color(0.95, 0.92, 0.85), Vector3(0, BAND_H / 2.0, 0), Vector3.ZERO, 8)
	B.cyl(base, 2.5, 2.5, 0.04, Color(0.8, 0.65, 0.5), Vector3(0, BAND_H + 0.01, 0), Vector3.ZERO, 8)
	B.add_cyl_shape(base, 2.6, BAND_H, Vector3(0, BAND_H / 2.0, 0))
	B.solid_box(world, Vector3(1.2, 0.22, 0.6), Color(0.9, 0.88, 0.82), BAND + Vector3(0, 0.11, 2.95))  # step
	var top_y := 2.9
	for i in 8:
		var a := i * TAU / 8.0 + TAU / 16.0
		var pp := Vector3(cos(a) * 2.35, 0, sin(a) * 2.35)
		B.cyl(base, 0.07, 0.07, top_y - BAND_H, Color(1, 1, 1), pp + Vector3(0, (top_y + BAND_H) / 2.0, 0))
		var post := StaticBody3D.new()
		world.add_child(post)
		B.add_cyl_shape(post, 0.08, top_y, BAND + pp + Vector3(0, top_y / 2.0, 0))
		# A slim beam and some bunting between this post and the next.
		var a2 := (i + 1) * TAU / 8.0 + TAU / 16.0
		var q := Vector3(cos(a2) * 2.35, 0, sin(a2) * 2.35)
		var beam := B.box(base, Vector3(0.1, 0.1, pp.distance_to(q) + 0.1), Color(1, 1, 1), (pp + q) / 2.0 + Vector3(0, top_y, 0))
		beam.rotation.y = atan2((q - pp).x, (q - pp).z)
		for f in 3:
			var fp := pp.lerp(q, (f + 1) / 4.0) + Vector3(0, top_y - 0.25 - sin((f + 1) / 4.0 * PI) * 0.15, 0)
			var flag := B.prism(base, Vector3(0.2, 0.25, 0.02), [Color(1.0, 0.6, 0.6), Color(0.6, 0.75, 1.0), Color(1.0, 0.88, 0.5)][(i + f) % 3], fp, Vector3(180, rad_to_deg(-a2) + 90 - 22.5, 0))
			flag.name = "Flag"
	B.box(base, Vector3(4.7, 0.1, 0.1), Color(1, 1, 1), Vector3(0, top_y, 0))
	# The chimes: five pastel bars of different lengths.
	chimes = StaticBody3D.new()
	chimes.position = BAND + Vector3(0, BAND_H, 0)
	world.add_child(chimes)
	var cols := [Color(1.0, 0.6, 0.6), Color(1.0, 0.8, 0.5), Color(0.75, 0.9, 0.6), Color(0.6, 0.8, 1.0), Color(0.8, 0.65, 1.0)]
	for i in 5:
		var bar := Node3D.new()
		bar.position = Vector3(-0.5 + i * 0.25, top_y - BAND_H - 0.05, 0)
		chimes.add_child(bar)
		var bar_len := 1.0 - i * 0.1
		B.cyl(bar, 0.004, 0.004, 0.3, Color(0.6, 0.6, 0.65), Vector3(0, -0.15, 0))
		B.cyl(bar, 0.045, 0.045, bar_len, cols[i], Vector3(0, -0.3 - bar_len / 2.0, 0), Vector3.ZERO, 10)
		_chime_bars.append(bar)
	B.add_box_shape(chimes, Vector3(1.4, 0.9, 0.4), Vector3(0, 0.75, 0))
	chimes.set_script(preload("res://scripts/pokeable.gd"))
	chimes.add_to_group("pokeable")
	chimes.poked.connect(func():
		_ring_chimes()
		if not main.done.has("chime"):
			Fx.word(world, BAND + Vector3(0, 2.2, 0), "TING-A-LING!", Color(0.85, 0.75, 1.0), 1.0)
			main.complete("chime")
			_startle_near(BAND, 8.0))
	main.markers["chime"] = main._marker(world, BAND + Vector3(0, 3.5, 0))

func _ring_chimes() -> void:
	for i in _chime_bars.size():
		_chime_bars[i].rotation.z = 0.35 * (1.0 if i % 2 == 0 else -1.0)
		Sfx.play("ding", 1.4 + i * 0.15, -8.0)

# ---------------------------------------------------------------- picnic

func _picnic(p: Vector3) -> void:
	# A checked blanket with a basket, cups and the sandwich on a plate.
	B.box(world, Vector3(2.6, 0.02, 2.0), Color(1.0, 0.95, 0.9), p + Vector3(0, 0.02, 0))
	for i in 5:
		B.box(world, Vector3(0.26, 0.024, 2.0), Color(0.95, 0.6, 0.6), p + Vector3(-1.04 + i * 0.52, 0.022, 0))
		B.box(world, Vector3(2.6, 0.026, 0.25), Color(0.95, 0.6, 0.6), p + Vector3(0, 0.023, -0.8 + i * 0.4))
	var basket := B.solid_box(world, Vector3(0.6, 0.4, 0.4), Color(0.85, 0.68, 0.42), p + Vector3(0.8, 0.2, -0.5))
	B.box(basket, Vector3(0.62, 0.05, 0.42), Color(0.75, 0.58, 0.35), Vector3(0, 0.2, 0))
	B.cyl(basket, 0.03, 0.03, 0.5, Color(0.75, 0.58, 0.35), Vector3(0, 0.4, 0), Vector3(90, 0, 90))
	for k in 2:
		B.cyl(world, 0.05, 0.045, 0.12, [Color(0.6, 0.8, 1.0), Color(1.0, 0.85, 0.5)][k], p + Vector3(-0.8 + k * 0.25, 0.08, 0.6))
	B.cyl(world, 0.24, 0.24, 0.02, Color(1, 1, 1), p + Vector3(-0.2, 0.04, -0.1), Vector3.ZERO, 16)
	sandwich = main._prop(p + Vector3(-0.2, 0.15, -0.1), 0.2)
	sandwich.add_to_group("grabbable")
	B.box(sandwich, Vector3(0.3, 0.05, 0.22), Color(0.98, 0.9, 0.7), Vector3(0, -0.04, 0))
	B.box(sandwich, Vector3(0.32, 0.03, 0.24), Color(0.6, 0.8, 0.45), Vector3(0, 0.0, 0))
	B.box(sandwich, Vector3(0.31, 0.03, 0.23), Color(1.0, 0.75, 0.65), Vector3(0, 0.025, 0))
	B.box(sandwich, Vector3(0.3, 0.05, 0.22), Color(0.98, 0.9, 0.7), Vector3(0, 0.065, 0))
	B.add_box_shape(sandwich, Vector3(0.3, 0.16, 0.22), Vector3(0, 0.01, 0))
	sandwich.set_meta("hold_offset", Vector3(0, -0.05, -0.08))
	Fx.accent(sandwich)
	picnicker = NpcScript.new()
	picnicker.main = main
	picnicker.shirt = Color(0.95, 0.75, 0.55)
	picnicker.pants = Color(0.45, 0.55, 0.75)
	picnicker.hat = "straw"
	picnicker.hat_color = Color(1.0, 0.75, 0.75)
	picnicker.hair = Color(0.35, 0.22, 0.15)
	picnicker.skin = Color(0.75, 0.55, 0.42)
	world.add_child(picnicker)
	picnicker.global_position = p + Vector3(1.8, 0, 0.6)
	picnicker.rotation.y = PI / 2.0 + 0.3  # looking over the blanket
	picnicker.setup()
	picnicker.guarded.assign([sandwich])
	main.markers["sandwich"] = main._marker(sandwich, Vector3(0, 0.9, 0))

# ---------------------------------------------------------------- decor

func _decor() -> void:
	# Benches along the paths, lamp posts that glow at dusk, a bin and some bushes.
	for b in [[Vector3(-5.2, 0, -1.6), 0.0], [Vector3(-0.8, 0, 6.0), -90.0], [Vector3(1.5, 0, 1.6), 180.0], [Vector3(-5.2, 0, 9.0), 90.0]]:
		_bench(b[0], b[1])
	for lp in [Vector3(-3.6, 0, -3.2), Vector3(-1.6, 0, 4.0), Vector3(3.4, 0, -1.4), Vector3(-4.4, 0, 12.0)]:
		_lamp(lp)
	var rng := RandomNumberGenerator.new()
	rng.seed = 9
	for p in [Vector3(-12.5, 0, -12), Vector3(-12.5, 0, 9), Vector3(12.5, 0, 12.5), Vector3(12.5, 0, -12.5), Vector3(0, 0, -12.8), Vector3(-12.8, 0, 0)]:
		for k in 3:
			var o := Vector3(rng.randf_range(-0.8, 0.8), 0, rng.randf_range(-0.8, 0.8))
			B.sphere(world, rng.randf_range(0.5, 0.75), HEDGE.lightened(rng.randf_range(0.0, 0.15)), p + o + Vector3(0, 0.45, 0), Vector3(1, 0.8, 1))
		var sb := StaticBody3D.new()
		world.add_child(sb)
		B.add_cyl_shape(sb, 0.9, 1.2, p + Vector3(0, 0.6, 0))
	# Two trees inside the park for shade.
	main._tree(Vector3(-10.5, 0, 1.0), 1.1)
	main._tree(Vector3(7.0, 0, 11.0), 1.0)
	# A gate arch at the south entrance.
	for s in [-1.0, 1.0]:
		B.solid_box(world, Vector3(0.3, 2.2, 0.3), Color(0.55, 0.6, 0.7), Vector3(-3 + 1.3 * s, 1.1, 13.9))
	B.box(world, Vector3(2.9, 0.25, 0.25), Color(0.55, 0.6, 0.7), Vector3(-3, 2.3, 13.9))

func _bench(p: Vector3, yaw: float) -> void:
	var b := StaticBody3D.new()
	b.position = p
	b.rotation_degrees.y = yaw
	world.add_child(b)
	B.box(b, Vector3(1.8, 0.07, 0.5), WOOD, Vector3(0, 0.45, 0))
	B.box(b, Vector3(1.8, 0.4, 0.06), WOOD, Vector3(0, 0.75, 0.24))
	for x in [-0.8, 0.8]:
		B.box(b, Vector3(0.07, 0.45, 0.5), METAL.darkened(0.2), Vector3(x, 0.22, 0))
	B.add_box_shape(b, Vector3(1.8, 0.48, 0.5), Vector3(0, 0.24, 0))

func _lamp(p: Vector3) -> void:
	var lamp := StaticBody3D.new()
	lamp.position = p
	world.add_child(lamp)
	B.cyl(lamp, 0.06, 0.08, 2.6, Color(0.4, 0.45, 0.5), Vector3(0, 1.3, 0))
	var bulb := B.sphere(lamp, 0.2, Color(1.0, 0.95, 0.75), Vector3(0, 2.75, 0))
	var bm: StandardMaterial3D = bulb.material_override.duplicate()
	bm.emission_enabled = true
	bm.emission = Color(1.0, 0.85, 0.45)
	bm.emission_energy_multiplier = 0.0
	bulb.material_override = bm
	bulb.add_to_group("lamp_bulb")
	B.cyl(lamp, 0.22, 0.05, 0.12, Color(0.4, 0.45, 0.5), Vector3(0, 2.98, 0))
	B.add_cyl_shape(lamp, 0.1, 2.6, Vector3(0, 1.3, 0))
