extends Node3D
## The fairground: a thirteenth area. A little travelling fair on the grass: a carousel
## that really turns, a big wheel, a strongman bell, a coconut shy, a bumper car rink and a
## candyfloss cart, under strings of bunting.
##
## Tasks: hop onto the turning carousel, knock a coconut off the shy, sneak the candyfloss
## (the seller wants it back), bump the bumper car across the rink, bat the strongman pad
## to ring the bell, meow at the big wheel to light it up, then nap in the deckchair.

const NpcScript := preload("res://scripts/npc.gd")
const TASKS := ["carousel", "coconut", "candyfloss", "bumper", "strongman", "wheel", "nap"]
const SPAWN := Vector3(0, 0.2, 6.5)

const GRASS := Color(0.55, 0.74, 0.45)
const PATH := Color(0.8, 0.72, 0.6)
const WOOD := Color(0.72, 0.56, 0.42)
const STRIPES := [Color(0.95, 0.55, 0.55), Color(1.0, 0.96, 0.9)]
const BRIGHT := [Color(0.95, 0.55, 0.55), Color(0.55, 0.75, 0.95), Color(1.0, 0.82, 0.4), Color(0.6, 0.82, 0.55), Color(0.8, 0.62, 0.92)]
const CAROUSEL := Vector3(-5.5, 0, -3.0)
const WHEEL := Vector3(6.0, 0, -9.0)

var main: Node
var world: Node3D
var seller: CharacterBody3D
var candyfloss: RigidBody3D
var bumper: RigidBody3D
var coconuts: Array[RigidBody3D] = []
var carousel: AnimatableBody3D
var pad: StaticBody3D
var _wheel: Node3D
var _bulbs: Array[MeshInstance3D] = []
var _puck: Node3D
var _lit := false
var _t := 0.0

func build() -> void:
	world = main.world
	_ground()
	_carousel()
	_big_wheel()
	_strongman(Vector3(1.5, 0, -6.5))
	_coconut_shy(Vector3(6.5, 0, -1.5))
	_bumper_rink(Vector3(6.0, 0, 5.0))
	_candyfloss_cart(Vector3(-6.0, 0, 5.5))
	_deckchair(Vector3(-1.5, 0, 10.5))
	_bunting()

func after_cat(cat: CharacterBody3D) -> void:
	seller.cat = cat

func chasers() -> Array:
	return [seller]

func hear_meow(pos: Vector3) -> void:
	if seller.global_position.distance_to(pos) < 4.0:
		seller.charmed()
	if Vector2(pos.x - WHEEL.x, pos.z - WHEEL.z).length() < 6.0:
		_light_wheel()
		if not main.done.has("wheel") and main.playing:
			Fx.word(world, WHEEL + Vector3(0, 4.5, 2.0), "TWINKLE!", Color(1.0, 0.9, 0.5), 1.0)
			main.complete("wheel")
			_startle_near(pos, 8.0)

func net_effect(id: String) -> void:
	match id:
		"wheel":
			_light_wheel()
		"strongman":
			_ring_bell()

func _startle_near(pos: Vector3, radius: float) -> void:
	if seller.global_position.distance_to(pos) < radius:
		seller.startle(pos)

# ---------------------------------------------------------------- per frame

func _physics_process(delta: float) -> void:
	carousel.rotation.y += delta * 0.6

func _process(delta: float) -> void:
	_t += delta
	_wheel.rotation.z += delta * 0.15
	for b in _wheel.get_children():
		if b.has_meta("car"):
			b.rotation.z = -_wheel.rotation.z  # cars hang level
	# Carousel horses bob up and down.
	for h in carousel.get_children():
		if h.has_meta("bob"):
			h.position.y = 0.9 + sin(_t * 2.5 + float(h.get_meta("bob"))) * 0.12
	if _lit:
		for i in _bulbs.size():
			_bulbs[i].visible = int(_t * 4.0 + i) % 3 != 0
	if main.cat == null or not main.playing:
		return
	if not main.done.has("candyfloss") and main.cat.carrying == candyfloss and candyfloss.global_position.distance_to(candyfloss.get_meta("home_pos")) > 3.0:
		Fx.word(world, candyfloss.global_position + Vector3(0, 1.0, 0), "FLUFFY!", Color(1.0, 0.75, 0.85), 0.8)
		main.complete("candyfloss")
	if not main.done.has("bumper") and bumper.global_position.distance_to(bumper.get_meta("home_pos")) > 2.5:
		Sfx.play("boing", 0.6)
		Fx.word(world, bumper.global_position + Vector3(0, 1.2, 0), "BUMP!", Color(0.7, 0.85, 1.0))
		main.complete("bumper")
		_startle_near(bumper.global_position, 8.0)
	if not main.done.has("coconut"):
		for c in coconuts:
			if c.global_position.y < 0.45:
				Sfx.play("bonk", 0.9)
				Fx.word(world, c.global_position + Vector3(0, 1.2, 0), "CONK!", Color(0.95, 0.8, 0.6))
				main.complete("coconut")
				_startle_near(c.global_position, 8.0)
				break

# ---------------------------------------------------------------- ground and bunting

func _ground() -> void:
	B.solid_box(world, Vector3(70, 1, 70), GRASS, Vector3(0, -0.5, 0))
	B.box(world, Vector3(3.0, 0.03, 24), PATH, Vector3(0, 0.01, 1.0))
	B.box(world, Vector3(24, 0.03, 3.0), PATH, Vector3(0, 0.012, 1.5))
	for w in [[Vector3(31, 4, 1), Vector3(0, 2, 13.5)], [Vector3(1, 4, 31), Vector3(-13.5, 2, 0)], [Vector3(1, 4, 31), Vector3(13.5, 2, 0)], [Vector3(31, 4, 1), Vector3(0, 2, -13.5)]]:
		var sb := StaticBody3D.new()
		sb.add_to_group("bounds")  # the camera ignores invisible walls
		world.add_child(sb)
		B.add_box_shape(sb, w[0], w[1])
	# A low picket fence round the edge, with hedges and trees beyond.
	for k in 26:
		var x := -12.5 + k * 1.0
		B.box(world, Vector3(0.08, 0.6, 0.08), Color(0.96, 0.94, 0.9), Vector3(x, 0.3, -13.0))
	B.box(world, Vector3(26, 0.08, 0.05), Color(0.96, 0.94, 0.9), Vector3(0, 0.45, -13.0))
	for p in [Vector3(-12, 0, -11), Vector3(12, 0, 9), Vector3(-12, 0, 11), Vector3(12, 0, -3)]:
		B.cyl(world, 0.15, 0.2, 1.4, WOOD.darkened(0.15), p + Vector3(0, 0.7, 0))
		B.sphere(world, 1.3, Color(0.45, 0.66, 0.45), p + Vector3(0, 2.2, 0), Vector3(1, 0.9, 1))

func _bunting() -> void:
	var poles := [Vector3(-11, 0, 0), Vector3(-2.2, 0, 0), Vector3(2.2, 0, 0), Vector3(11, 0, 0)]
	for p in poles:
		B.cyl(world, 0.06, 0.06, 3.6, Color(0.96, 0.94, 0.9), p + Vector3(0, 1.8, 0))
		var sb := StaticBody3D.new()
		world.add_child(sb)
		B.add_cyl_shape(sb, 0.1, 3.6, p + Vector3(0, 1.8, 0))
	for i in poles.size() - 1:
		var a: Vector3 = poles[i] + Vector3(0, 3.5, 0)
		var b: Vector3 = poles[i + 1] + Vector3(0, 3.5, 0)
		var n := int(a.distance_to(b) / 0.6)
		for k in n:
			var u := (k + 0.5) / n
			var pos := a.lerp(b, u) + Vector3(0, -sin(u * PI) * 0.5, 0)
			B.prism(world, Vector3(0.35, 0.35, 0.03), BRIGHT[k % BRIGHT.size()], pos + Vector3(0, -0.18, 0), Vector3(0, 0, 180))

# ---------------------------------------------------------------- carousel

func _carousel() -> void:
	carousel = AnimatableBody3D.new()
	carousel.position = CAROUSEL
	world.add_child(carousel)
	B.cyl(carousel, 3.0, 3.0, 0.35, Color(0.86, 0.76, 0.64), Vector3(0, 0.175, 0), Vector3.ZERO, 28)
	B.cyl(carousel, 3.02, 3.02, 0.12, STRIPES[0], Vector3(0, 0.12, 0), Vector3.ZERO, 28)
	B.add_cyl_shape(carousel, 3.0, 0.35, Vector3(0, 0.175, 0))
	B.cyl(carousel, 0.35, 0.35, 3.4, Color(0.95, 0.8, 0.45), Vector3(0, 2.0, 0), Vector3.ZERO, 14)
	B.add_cyl_shape(carousel, 0.4, 3.4, Vector3(0, 2.0, 0))
	# The roof: a striped cone on top of the centre pole.
	B.cyl(carousel, 0.02, 3.2, 1.1, STRIPES[0], Vector3(0, 4.05, 0), Vector3.ZERO, 24)
	for k in 24:
		var a := k * TAU / 24.0
		B.box(carousel, Vector3(0.82, 0.32, 0.05), STRIPES[k % 2], Vector3(cos(a) * 3.15, 3.38, sin(a) * 3.15), Vector3(0, -rad_to_deg(a) - 90, 0))
	B.sphere(carousel, 0.2, Color(1.0, 0.85, 0.4), Vector3(0, 4.7, 0))
	# Horses on poles round the edge.
	for k in 6:
		var a := k * TAU / 6.0
		var pos := Vector3(cos(a) * 2.2, 0, sin(a) * 2.2)
		B.cyl(carousel, 0.03, 0.03, 3.2, Color(0.95, 0.8, 0.45), pos + Vector3(0, 1.9, 0))
		var h := Node3D.new()
		h.position = pos + Vector3(0, 0.9, 0)
		h.rotation.y = -a
		h.set_meta("bob", k * 1.1)
		carousel.add_child(h)
		var col: Color = BRIGHT[k % BRIGHT.size()]
		B.box(h, Vector3(0.25, 0.3, 0.8), Color(0.98, 0.96, 0.92), Vector3.ZERO)
		B.box(h, Vector3(0.27, 0.06, 0.35), col, Vector3(0, 0.17, 0))
		B.box(h, Vector3(0.15, 0.4, 0.15), Color(0.98, 0.96, 0.92), Vector3(0, 0.25, 0.42), Vector3(25, 0, 0))
		B.box(h, Vector3(0.15, 0.15, 0.3), Color(0.98, 0.96, 0.92), Vector3(0, 0.45, 0.55))
		for s in [-1.0, 1.0]:
			B.box(h, Vector3(0.06, 0.4, 0.06), Color(0.98, 0.96, 0.92), Vector3(0.07 * s, -0.3, 0.3 * s))
	var area := Area3D.new()
	area.collision_mask = 4
	carousel.add_child(area)
	B.add_cyl_shape(area, 2.9, 0.8, Vector3(0, 0.75, 0))
	area.body_entered.connect(func(b):
		if b == main.cat and not main.done.has("carousel") and main.playing:
			Sfx.play("chime", 1.0)
			Fx.word(world, b.global_position + Vector3(0, 1.3, 0), "ROUND AND ROUND!", Color(1.0, 0.85, 0.6))
			main.complete("carousel")
			_startle_near(CAROUSEL, 8.0))
	main.markers["carousel"] = main._marker(world, CAROUSEL + Vector3(0, 5.4, 0))

# ---------------------------------------------------------------- big wheel

func _big_wheel() -> void:
	var r := 4.0
	var hub := WHEEL + Vector3(0, r + 0.8, 0)
	for s in [-1.0, 1.0]:
		for lean in [-1.0, 1.0]:
			B.box(world, Vector3(0.18, r + 1.2, 0.18), Color(0.85, 0.88, 0.95), WHEEL + Vector3(lean * 1.3, (r + 0.8) / 2.0, s * 0.6), Vector3(0, 0, lean * 17.0))
	var legs := StaticBody3D.new()
	world.add_child(legs)
	B.add_box_shape(legs, Vector3(3.4, 1.5, 1.4), WHEEL + Vector3(0, 0.75, 0))
	_wheel = Node3D.new()
	_wheel.position = hub
	world.add_child(_wheel)
	for rr in [r, r * 0.55]:
		var tm := TorusMesh.new()
		tm.inner_radius = rr - 0.08
		tm.outer_radius = rr + 0.08
		tm.rings = 48
		tm.ring_segments = 8
		B._mi(_wheel, tm, Color(0.88, 0.9, 0.98), Vector3.ZERO, Vector3(90, 0, 0))
	B.cyl(_wheel, 0.35, 0.35, 1.3, Color(0.95, 0.8, 0.45), Vector3.ZERO, Vector3(90, 0, 0), 12)
	for k in 8:
		var a := k * TAU / 8.0
		B.box(_wheel, Vector3(0.08, r, 0.08), Color(0.95, 0.95, 1.0), Vector3(cos(a), sin(a), 0) * r / 2.0, Vector3(0, 0, rad_to_deg(a) - 90))
		var car := Node3D.new()
		car.position = Vector3(cos(a), sin(a), 0) * r
		car.set_meta("car", true)
		_wheel.add_child(car)
		B.box(car, Vector3(0.7, 0.55, 0.7), BRIGHT[k % BRIGHT.size()], Vector3(0, -0.4, 0.2))
		B.box(car, Vector3(0.8, 0.06, 0.8), Color(0.98, 0.96, 0.92), Vector3(0, -0.1, 0.2))
	for k in 24:
		var a := k * TAU / 24.0
		var bulb := B.sphere(_wheel, 0.1, Color(1.0, 0.95, 0.75), Vector3(cos(a), sin(a), 0.08) * Vector3(r, r, 1))
		_bulbs.append(bulb)
	main.markers["wheel"] = main._marker(world, WHEEL + Vector3(0, 2.2, 2.0))

func _light_wheel() -> void:
	if _lit:
		return
	_lit = true
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(1.0, 0.85, 0.35)
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	for b in _bulbs:
		b.material_override = m
	Sfx.play("chime", 1.3)

# ---------------------------------------------------------------- strongman

func _strongman(p: Vector3) -> void:
	var h := 3.6
	var pole := B.solid_box(world, Vector3(0.4, h, 0.25), Color(0.98, 0.96, 0.92), p + Vector3(0, h / 2.0, 0))
	for k in 6:
		B.box(pole, Vector3(0.42, 0.25, 0.27), BRIGHT[k % BRIGHT.size()], Vector3(0, -h / 2.0 + 0.5 + k * 0.55, 0))
	B.sphere(world, 0.3, Color(1.0, 0.82, 0.4), p + Vector3(0, h + 0.2, 0.05), Vector3(1, 0.8, 1))  # the bell
	B.box(world, Vector3(0.05, 0.05, 0.3), Color(0.3, 0.3, 0.34), p + Vector3(0, h + 0.15, 0.25))
	_puck = Node3D.new()
	_puck.position = p + Vector3(0, 0.4, 0.2)
	world.add_child(_puck)
	B.cyl(_puck, 0.14, 0.14, 0.12, Color(0.95, 0.45, 0.45), Vector3.ZERO, Vector3(90, 0, 0), 12)
	pad = StaticBody3D.new()
	pad.position = p + Vector3(0, 0.12, 0.7)
	world.add_child(pad)
	B.box(pad, Vector3(0.7, 0.16, 0.5), Color(0.95, 0.55, 0.55), Vector3.ZERO)
	B.box(pad, Vector3(0.5, 0.04, 0.35), Color(1.0, 0.85, 0.4), Vector3(0, 0.09, 0))
	B.add_box_shape(pad, Vector3(0.7, 0.16, 0.5), Vector3.ZERO)
	pad.set_script(preload("res://scripts/pokeable.gd"))
	pad.add_to_group("pokeable")
	pad.poked.connect(func():
		_ring_bell()
		if not main.done.has("strongman"):
			main.complete("strongman")
			_startle_near(pad.global_position, 9.0))
	main.markers["strongman"] = main._marker(pad, Vector3(0, 1.1, 0))

func _ring_bell() -> void:
	Fx.jiggle(pad, 0.6)
	var base: Vector3 = pad.global_position + Vector3(0, 0.28, -0.5)
	var top := base + Vector3(0, 3.2, 0)
	var tw := _puck.create_tween()
	tw.tween_property(_puck, "global_position", top, 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_callback(func():
		Sfx.play("ding", 1.0)
		Sfx.play("ding", 1.25, -4.0)
		Fx.word(world, top + Vector3(0, 0.8, 0.4), "DING!", Color(1.0, 0.85, 0.4), 1.1))
	tw.tween_property(_puck, "global_position", base, 0.6).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)

# ---------------------------------------------------------------- coconut shy

func _coconut_shy(p: Vector3) -> void:
	# A striped stall with three coconuts on short posts in front of it.
	var back := B.solid_box(world, Vector3(3.6, 2.4, 0.2), Color(0.98, 0.96, 0.92), p + Vector3(0, 1.2, -1.4))
	for k in 6:
		B.box(back, Vector3(0.6, 2.4, 0.22), STRIPES[k % 2], Vector3(-1.5 + k * 0.6, 0, 0))
	for x in [-1.8, 1.8]:
		B.solid_box(world, Vector3(0.12, 2.6, 0.12), WOOD, p + Vector3(x, 1.3, 0.2))
	B.box(world, Vector3(3.9, 0.12, 2.0), STRIPES[0], p + Vector3(0, 2.66, -0.6))
	for k in 3:
		var pp := p + Vector3(-1.0 + k * 1.0, 0, -0.5)
		B.solid_box(world, Vector3(0.12, 0.7, 0.12), WOOD.darkened(0.1), pp + Vector3(0, 0.35, 0))
		B.cyl(world, 0.11, 0.08, 0.06, Color(0.95, 0.8, 0.45), pp + Vector3(0, 0.73, 0), Vector3.ZERO, 10)
		var c: RigidBody3D = main._prop(pp + Vector3(0, 0.9, 0), 0.25)
		B.sphere(c, 0.15, Color(0.55, 0.4, 0.3), Vector3.ZERO)
		var sh := SphereShape3D.new()
		sh.radius = 0.15
		var cs := CollisionShape3D.new()
		cs.shape = sh
		c.add_child(cs)
		c.sleeping = true
		coconuts.append(c)
	B.box(world, Vector3(1.6, 0.4, 0.05), Color(0.98, 0.96, 0.92), p + Vector3(0, 2.3, 0.25))
	main.markers["coconut"] = main._marker(world, p + Vector3(0, 1.8, -0.5))

# ---------------------------------------------------------------- bumper cars

func _bumper_rink(p: Vector3) -> void:
	B.box(world, Vector3(5.0, 0.04, 4.0), Color(0.62, 0.66, 0.75), p + Vector3(0, 0.02, 0))
	var rim := StaticBody3D.new()
	rim.position = p
	world.add_child(rim)
	for r in [[Vector3(5.2, 0.3, 0.2), Vector3(0, 0.15, -2.0)], [Vector3(5.2, 0.3, 0.2), Vector3(0, 0.15, 2.0)], [Vector3(0.2, 0.3, 4.0), Vector3(-2.5, 0.15, 0)], [Vector3(0.2, 0.3, 4.0), Vector3(2.5, 0.15, 0)]]:
		B.box(rim, r[0], Color(1.0, 0.82, 0.4), r[1])
		B.add_box_shape(rim, r[0], r[1])
	var parked := [[Vector3(1.4, 0, -1.0), 2, 40.0], [Vector3(-1.5, 0, 1.1), 4, -20.0]]
	for pk in parked:
		var car := Node3D.new()
		car.position = p + pk[0]
		car.rotation_degrees.y = pk[2]
		world.add_child(car)
		_bumper_shape(car, BRIGHT[pk[1]])
	bumper = main._prop(p + Vector3(-0.6, 0.25, -0.6), 0.8)
	bumper.physics_material_override.friction = 0.1
	bumper.physics_material_override.bounce = 0.5
	bumper.axis_lock_angular_x = true
	bumper.axis_lock_angular_z = true
	bumper.angular_damp = 2.0
	_bumper_shape(bumper, BRIGHT[1], -0.25)
	B.add_box_shape(bumper, Vector3(0.8, 0.45, 1.1), Vector3(0, 0.0, 0))
	Fx.accent(bumper)
	main.markers["bumper"] = main._marker(bumper, Vector3(0, 1.2, 0))

func _bumper_shape(n: Node3D, col: Color, y := 0.0) -> void:
	B.box(n, Vector3(0.8, 0.3, 1.1), col, Vector3(0, y + 0.2, 0))
	B.box(n, Vector3(0.9, 0.12, 1.2), Color(0.3, 0.3, 0.34), Vector3(0, y + 0.08, 0))
	B.box(n, Vector3(0.5, 0.25, 0.1), col.darkened(0.1), Vector3(0, y + 0.45, 0.35))
	B.cyl(n, 0.02, 0.02, 1.0, Color(0.6, 0.6, 0.65), Vector3(0, y + 0.85, 0.4))

# ---------------------------------------------------------------- candyfloss cart

func _candyfloss_cart(p: Vector3) -> void:
	var cart := B.solid_box(world, Vector3(1.8, 0.9, 1.0), Color(0.98, 0.85, 0.88), p + Vector3(0, 0.6, 0))
	B.box(cart, Vector3(1.85, 0.2, 1.05), Color(0.6, 0.78, 0.95), Vector3(0, -0.35, 0))
	for x in [-0.7, 0.7]:
		B.cyl(world, 0.2, 0.2, 0.08, Color(0.3, 0.3, 0.34), p + Vector3(x, 0.2, 0.52), Vector3(90, 0, 0), 12)
	for x in [-0.8, 0.8]:
		B.cyl(world, 0.03, 0.03, 1.4, Color(0.96, 0.94, 0.9), p + Vector3(x, 1.75, -0.4))
	B.box(world, Vector3(2.0, 0.1, 1.2), STRIPES[0], p + Vector3(0, 2.45, -0.2))
	for k in 3:
		B.sphere(world, 0.18, [Color(1.0, 0.75, 0.85), Color(0.75, 0.85, 1.0), Color(1.0, 0.75, 0.85)][k], p + Vector3(-0.5 + k * 0.5, 1.3, -0.2), Vector3(1, 1.2, 1))
	# A low stand by the cart with one candyfloss waiting.
	var stand := B.solid_box(world, Vector3(0.5, 0.5, 0.5), Color(0.6, 0.78, 0.95), p + Vector3(1.4, 0.25, 0.6))
	B.box(stand, Vector3(0.55, 0.05, 0.55), Color(0.98, 0.96, 0.92), Vector3(0, 0.25, 0))
	candyfloss = main._prop(p + Vector3(1.4, 0.62, 0.6), 0.08)
	candyfloss.add_to_group("grabbable")
	B.cyl(candyfloss, 0.012, 0.012, 0.3, Color(0.96, 0.94, 0.9), Vector3(0, -0.05, 0), Vector3(0, 0, 90))
	B.sphere(candyfloss, 0.16, Color(1.0, 0.75, 0.85), Vector3(0.2, -0.05, 0), Vector3(1.1, 1, 1))
	B.add_box_shape(candyfloss, Vector3(0.6, 0.12, 0.2), Vector3(0.1, -0.05, 0))
	candyfloss.set_meta("hold_offset", Vector3(0, -0.04, -0.15))
	Fx.accent(candyfloss)
	main.markers["candyfloss"] = main._marker(candyfloss, Vector3(0, 0.8, 0))
	seller = NpcScript.new()
	seller.main = main
	seller.shirt = Color(0.98, 0.85, 0.88)
	seller.apron = Color(0.6, 0.78, 0.95)
	seller.pants = Color(0.4, 0.42, 0.55)
	seller.hat = "straw"
	seller.hat_color = Color(0.98, 0.92, 0.75)
	seller.hair = Color(0.85, 0.65, 0.4)
	seller.skin = Color(0.95, 0.8, 0.68)
	world.add_child(seller)
	seller.global_position = p + Vector3(-0.3, 0, 1.6)
	seller.rotation.y = -0.5
	seller.setup()
	seller.guarded.assign([candyfloss])

# ---------------------------------------------------------------- deckchair nap

func _deckchair(p: Vector3) -> void:
	for x in [-0.4, 0.4]:
		B.box(world, Vector3(0.05, 0.05, 1.2), WOOD, p + Vector3(x, 0.3, 0), Vector3(-15, 0, 0))
		B.box(world, Vector3(0.05, 0.05, 1.0), WOOD, p + Vector3(x, 0.5, -0.5), Vector3(55, 0, 0))
	B.box(world, Vector3(0.8, 0.03, 1.2), STRIPES[0], p + Vector3(0, 0.25, 0.05), Vector3(-10, 0, 0))
	B.box(world, Vector3(0.8, 0.03, 0.8), STRIPES[0], p + Vector3(0, 0.6, -0.65), Vector3(60, 0, 0))
	for k in 3:
		B.box(world, Vector3(0.8, 0.035, 0.12), STRIPES[1], p + Vector3(0, 0.255, -0.4 + k * 0.4), Vector3(-10, 0, 0))
	B.sphere(world, 0.2, Color(0.55, 0.75, 0.95), p + Vector3(0.9, 0.2, 0.3), Vector3(1, 0.4, 1))  # a dropped sunhat
	main._nap_spot(p + Vector3(0, 0, 1.2))
