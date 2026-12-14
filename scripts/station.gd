extends Node3D
## The train station: an eleventh area. A little country platform with a parked train (a
## round green engine, a closed carriage and an open wagon with benches), a ticket kiosk,
## lamp posts, a platform clock, a luggage trolley and the station cat's own basket.
##
## Tasks: toot the engine's whistle, hop into the open wagon, topple the stack of
## suitcases, sneak the guard's green flag (the guard wants it back), scatter the tickets
## from the rack, push the luggage trolley along the platform, then nap in the station
## cat's basket.

const NpcScript := preload("res://scripts/npc.gd")
const TASKS := ["whistle", "wagon", "suitcases", "flag", "tickets", "trolley", "nap"]
const SPAWN := Vector3(0, 0.2, 5.5)

const PAVING := Color(0.76, 0.72, 0.66)
const GRAVEL := Color(0.6, 0.58, 0.56)
const ENGINE := Color(0.42, 0.6, 0.52)
const CREAM := Color(0.95, 0.9, 0.78)
const MAROON := Color(0.68, 0.38, 0.4)
const DARK := Color(0.3, 0.3, 0.34)
const WOOD := Color(0.68, 0.52, 0.4)
const TRACK_Z := -6.0

var main: Node
var world: Node3D
var guard: CharacterBody3D
var flag: RigidBody3D
var trolley: RigidBody3D
var cord: StaticBody3D
var rack: StaticBody3D
var wagon_area: Area3D
var suitcases: Array[RigidBody3D] = []
var _chimney: Vector3
var _tickets_out := false

func build() -> void:
	world = main.world
	_ground_and_track()
	_engine(Vector3(8.5, 0, TRACK_Z))
	_carriage(Vector3(3.1, 0, TRACK_Z))
	_wagon(Vector3(-3.2, 0, TRACK_Z))
	_kiosk_and_tickets(Vector3(-10.5, 0, 1.5))
	_platform_things()
	_suitcase_stack(Vector3(3.0, 0, 1.0))
	_trolley(Vector3(-3.0, 0, 2.0))
	_guard_and_flag(Vector3(5.2, 0, -2.0))
	_cat_basket(Vector3(7.0, 0, 6.5))

func after_cat(cat: CharacterBody3D) -> void:
	guard.cat = cat

func chasers() -> Array:
	return [guard]

func hear_meow(pos: Vector3) -> void:
	if guard.global_position.distance_to(pos) < 4.0:
		guard.charmed()

func net_effect(id: String) -> void:
	match id:
		"whistle":
			_toot()
		"tickets":
			_scatter_tickets()

func _startle_near(pos: Vector3, radius: float) -> void:
	if guard.global_position.distance_to(pos) < radius:
		guard.startle(pos)

# ---------------------------------------------------------------- per frame

func _process(_delta: float) -> void:
	if main.cat == null or not main.playing:
		return
	if not main.done.has("flag") and main.cat.carrying == flag and flag.global_position.distance_to(flag.get_meta("home_pos")) > 3.0:
		Fx.word(world, flag.global_position + Vector3(0, 1.0, 0), "ALL ABOARD!", Color(0.6, 0.9, 0.6), 0.8)
		main.complete("flag")
	if not main.done.has("trolley") and trolley.global_position.distance_to(trolley.get_meta("home_pos")) > 2.5:
		Sfx.play("clatter", 1.3, -4.0)
		Fx.word(world, trolley.global_position + Vector3(0, 1.3, 0), "RATTLE!", Color(1.0, 0.85, 0.5))
		main.complete("trolley")
		_startle_near(trolley.global_position, 8.0)
	if not main.done.has("suitcases"):
		var top := suitcases[suitcases.size() - 1]
		if top.global_position.y < 0.6 or top.global_position.distance_to(top.get_meta("home_pos")) > 1.2:
			Sfx.play("bonk", 0.7)
			Fx.dust(world, top.global_position, 10)
			Fx.word(world, top.global_position + Vector3(0, 1.2, 0), "BUMP!", Color(1.0, 0.8, 0.6))
			main.complete("suitcases")
			_startle_near(top.global_position, 8.0)

# ---------------------------------------------------------------- ground, track, scenery

func _ground_and_track() -> void:
	B.solid_box(world, Vector3(70, 1, 70), Color(0.58, 0.74, 0.46), Vector3(0, -0.5, 0))
	B.box(world, Vector3(30, 0.03, 13.0), PAVING, Vector3(0, 0.01, 2.0))
	B.box(world, Vector3(30, 0.035, 0.18), Color(0.98, 0.85, 0.4), Vector3(0, 0.012, -3.9))  # mind the gap
	B.box(world, Vector3(30, 0.03, 4.2), GRAVEL, Vector3(0, 0.008, TRACK_Z))
	for k in 30:
		B.box(world, Vector3(0.3, 0.06, 2.4), WOOD.darkened(0.15), Vector3(-14.5 + k * 1.0, 0.04, TRACK_Z))
	for s in [-0.72, 0.72]:
		B.box(world, Vector3(30, 0.08, 0.08), Color(0.55, 0.55, 0.6), Vector3(0, 0.1, TRACK_Z + s))
	for w in [[Vector3(31, 4, 1), Vector3(0, 2, 13.5)], [Vector3(1, 4, 31), Vector3(-13.5, 2, 0)], [Vector3(1, 4, 31), Vector3(13.5, 2, 0)], [Vector3(31, 4, 1), Vector3(0, 2, -9.5)]]:
		var sb := StaticBody3D.new()
		sb.add_to_group("bounds")  # the camera ignores invisible walls
		world.add_child(sb)
		B.add_box_shape(sb, w[0], w[1])
	# A hedge behind the line and soft hills beyond.
	for x in range(-13, 14, 2):
		B.sphere(world, 0.9, Color(0.4, 0.6, 0.42), Vector3(x, 0.5, -9.2), Vector3(1.3, 1.0, 0.8))
	for h in [[Vector3(-9, -3, -20), 8.0], [Vector3(4, -4, -22), 10.0], [Vector3(15, -3, -18), 7.0]]:
		B.sphere(world, h[1], Color(0.56, 0.72, 0.5), h[0], Vector3(1.6, 0.8, 1.0))
	# Flower tubs along the front edge of the platform.
	for x in [-6.0, 0.0, 10.0]:
		B.cyl(world, 0.4, 0.32, 0.5, WOOD, Vector3(x, 0.25, 7.9), Vector3.ZERO, 12)
		for k in 5:
			B.sphere(world, 0.13, [Color(0.95, 0.6, 0.65), Color(1.0, 0.85, 0.45), Color(0.8, 0.65, 0.95)][k % 3], Vector3(x - 0.2 + (k % 3) * 0.2, 0.6, 7.9 - 0.12 + (k / 3) * 0.24))

func _wheels(p: Vector3, xs: Array, r: float) -> void:
	for x in xs:
		for s in [-1.0, 1.0]:
			B.cyl(world, r, r, 0.12, DARK, p + Vector3(x, r, s * 0.82), Vector3(90, 0, 0), 14)
			B.cyl(world, r * 0.4, r * 0.4, 0.13, Color(0.85, 0.4, 0.38), p + Vector3(x, r, s * 0.82), Vector3(90, 0, 0), 10)

# ---------------------------------------------------------------- the train

func _engine(p: Vector3) -> void:
	var body := StaticBody3D.new()
	body.position = p
	world.add_child(body)
	B.add_box_shape(body, Vector3(4.2, 2.6, 2.1), Vector3(0, 1.3, 0))
	B.box(body, Vector3(4.2, 0.3, 2.0), DARK, Vector3(0, 0.75, 0))
	B.box(body, Vector3(0.15, 0.4, 2.1), Color(0.85, 0.4, 0.38), Vector3(2.1, 0.75, 0))  # buffer beam
	B.cyl(body, 0.75, 0.75, 2.6, ENGINE, Vector3(0.6, 1.65, 0), Vector3(0, 0, 90), 18)
	B.cyl(body, 0.77, 0.77, 0.5, DARK, Vector3(1.75, 1.65, 0), Vector3(0, 0, 90), 18)  # smokebox
	B.cyl(body, 0.7, 0.7, 0.06, DARK.lightened(0.1), Vector3(2.0, 1.65, 0), Vector3(0, 0, 90), 18)
	B.cyl(body, 0.12, 0.12, 0.08, Color(1.0, 0.9, 0.55), Vector3(2.05, 2.05, 0), Vector3(0, 0, 90), 10)  # lamp
	B.cyl(body, 0.2, 0.16, 0.7, DARK, Vector3(1.6, 2.6, 0), Vector3.ZERO, 12)  # chimney
	B.cyl(body, 0.26, 0.26, 0.1, DARK, Vector3(1.6, 2.95, 0), Vector3.ZERO, 12)
	B.sphere(body, 0.3, Color(0.95, 0.8, 0.45), Vector3(0.4, 2.4, 0), Vector3(1, 0.8, 1))  # brass dome
	for k in 3:
		B.cyl(body, 0.765, 0.765, 0.06, Color(0.95, 0.8, 0.45), Vector3(-0.4 + k * 0.6, 1.65, 0), Vector3(0, 0, 90), 18)
	# The cab at the back.
	var cab := B.box(body, Vector3(1.4, 1.7, 2.1), ENGINE.darkened(0.08), Vector3(-1.35, 1.75, 0))
	B.box(cab, Vector3(1.6, 0.1, 2.3), DARK, Vector3(0, 0.9, 0))
	for s in [-1.0, 1.0]:
		B.box(cab, Vector3(0.6, 0.55, 0.04), Color(0.75, 0.88, 0.95), Vector3(0, 0.35, s * 1.06))
	B.box(cab, Vector3(1.3, 0.12, 0.04), Color(0.95, 0.8, 0.45), Vector3(0, -0.25, 1.07))
	_chimney = p + Vector3(1.6, 3.1, 0)
	# A brass whistle on the cab roof, with a cord hanging down by the step: bat it.
	B.cyl(body, 0.06, 0.08, 0.3, Color(0.95, 0.8, 0.45), Vector3(-0.8, 2.85, 0.6), Vector3.ZERO, 10)
	cord = StaticBody3D.new()
	cord.position = p + Vector3(-1.35, 0.85, 1.15)
	world.add_child(cord)
	B.box(cord, Vector3(0.3, 0.12, 0.1), DARK, Vector3(0, -0.3, 0))  # the step
	B.cyl(cord, 0.015, 0.015, 1.4, Color(0.95, 0.9, 0.8), Vector3(0.25, 0.5, 0.0))
	B.sphere(cord, 0.06, Color(0.85, 0.4, 0.38), Vector3(0.25, -0.2, 0.0))
	B.add_box_shape(cord, Vector3(0.4, 0.4, 0.2), Vector3(0, 0, 0))
	cord.collision_layer = 0
	cord.set_script(preload("res://scripts/pokeable.gd"))
	cord.add_to_group("pokeable")
	cord.poked.connect(func():
		_toot()
		if not main.done.has("whistle"):
			Fx.word(world, cord.global_position + Vector3(0, 2.4, 0), "TOOT TOOT!", Color(1.0, 0.95, 0.8), 1.0)
			main.complete("whistle")
			_startle_near(cord.global_position, 9.0))
	main.markers["whistle"] = main._marker(cord, Vector3(0, 1.6, 0.3))
	_wheels(p, [-1.3, 0.0, 1.3], 0.45)

func _toot() -> void:
	Sfx.play("toot", 1.0)
	Fx.steam(world, _chimney)
	Fx.jiggle(cord, 0.4)

func _carriage(p: Vector3) -> void:
	var c := B.solid_box(world, Vector3(5.2, 1.9, 2.1), CREAM, p + Vector3(0, 1.6, 0))
	B.box(c, Vector3(5.22, 0.75, 2.12), MAROON, Vector3(0, -0.6, 0))
	B.box(c, Vector3(5.4, 0.2, 2.3), MAROON.darkened(0.1), Vector3(0, 1.02, 0))
	B.cyl(c, 1.1, 1.1, 5.3, CREAM.darkened(0.05), Vector3(0, 1.0, 0), Vector3(0, 0, 90), 16)
	for k in 4:
		for s in [-1.0, 1.0]:
			B.box(c, Vector3(0.8, 0.6, 0.04), Color(0.75, 0.88, 0.95), Vector3(-1.8 + k * 1.2, 0.3, s * 1.06))
	B.box(c, Vector3(5.3, 0.25, 2.0), DARK, Vector3(0, -1.0, 0))
	_wheels(p, [-1.8, 1.8], 0.38)

func _wagon(p: Vector3) -> void:
	# An open wagon with benches: hop up the step and climb aboard.
	var floor_y := 0.95
	var w := StaticBody3D.new()
	w.position = p
	world.add_child(w)
	B.box(w, Vector3(5.6, 0.15, 2.1), WOOD, Vector3(0, floor_y - 0.075, 0))
	B.add_box_shape(w, Vector3(5.6, 0.95, 2.1), Vector3(0, floor_y / 2.0, 0))
	B.box(w, Vector3(5.6, 0.3, 2.0), DARK, Vector3(0, 0.65, 0))
	var sides := [[Vector3(5.6, 0.55, 0.1), Vector3(0, floor_y + 0.27, -1.0)], [Vector3(0.1, 0.55, 2.1), Vector3(-2.75, floor_y + 0.27, 0)], [Vector3(0.1, 0.55, 2.1), Vector3(2.75, floor_y + 0.27, 0)], [Vector3(2.0, 0.55, 0.1), Vector3(-1.8, floor_y + 0.27, 1.0)], [Vector3(2.4, 0.55, 0.1), Vector3(1.6, floor_y + 0.27, 1.0)]]
	for sd in sides:
		B.box(w, sd[0], MAROON, sd[1])
		B.add_box_shape(w, sd[0], sd[1])
	for x in [-1.6, 1.6]:
		B.box(w, Vector3(1.2, 0.08, 1.6), WOOD.lightened(0.1), Vector3(x, floor_y + 0.35, 0))
		B.box(w, Vector3(1.2, 0.35, 0.08), WOOD.lightened(0.1), Vector3(x, floor_y + 0.17, 0))
	_wheels(p, [-1.8, 1.8], 0.38)
	B.solid_box(world, Vector3(0.9, 0.45, 0.7), WOOD.darkened(0.1), p + Vector3(-0.4, 0.225, 1.6))  # the step
	wagon_area = Area3D.new()
	wagon_area.collision_mask = 4
	wagon_area.position = p + Vector3(0, floor_y + 0.5, 0)
	world.add_child(wagon_area)
	B.add_box_shape(wagon_area, Vector3(5.2, 0.9, 1.8), Vector3.ZERO)
	wagon_area.body_entered.connect(func(b):
		if b == main.cat and not main.done.has("wagon") and main.playing:
			Sfx.play("chirp", 1.2)
			Fx.word(world, b.global_position + Vector3(0, 1.3, 0), "ALL ABOARD!", Color(0.95, 0.85, 0.6))
			main.complete("wagon")
			_startle_near(b.global_position, 8.0))
	main.markers["wagon"] = main._marker(world, p + Vector3(0, 2.4, 0))

# ---------------------------------------------------------------- kiosk and tickets

func _kiosk_and_tickets(p: Vector3) -> void:
	var k := B.solid_box(world, Vector3(3.0, 2.6, 3.4), CREAM, p + Vector3(0, 1.3, 0))
	B.box(k, Vector3(3.02, 0.6, 3.42), MAROON, Vector3(0, -1.0, 0))
	var roof := B.prism(k, Vector3(3.6, 1.0, 3.9), MAROON.darkened(0.1), Vector3(0, 1.8, 0), Vector3(0, 90, 0))
	(roof.mesh as PrismMesh).left_to_right = 0.5
	B.box(k, Vector3(0.05, 0.9, 1.6), Color(0.75, 0.88, 0.95), Vector3(1.51, 0.3, 0))  # ticket window
	B.box(k, Vector3(0.4, 0.06, 1.8), WOOD, Vector3(1.7, -0.15, 0))
	_sign(k, "TICKETS", Vector3(1.53, 0.95, 0), 56, 90.0)
	# The rack of tickets beside the window.
	rack = StaticBody3D.new()
	rack.position = p + Vector3(2.0, 0.35, 2.3)
	world.add_child(rack)
	B.box(rack, Vector3(0.6, 0.7, 0.35), WOOD, Vector3.ZERO)
	for i in 3:
		B.box(rack, Vector3(0.16, 0.24, 0.04), [Color(1.0, 0.85, 0.5), Color(0.6, 0.8, 1.0), Color(1.0, 0.65, 0.7)][i], Vector3(-0.18 + i * 0.18, 0.45, 0.1), Vector3(-15, 0, 0))
	B.add_box_shape(rack, Vector3(0.6, 0.7, 0.35), Vector3.ZERO)
	rack.set_script(preload("res://scripts/pokeable.gd"))
	rack.add_to_group("pokeable")
	rack.poked.connect(func():
		_scatter_tickets()
		if not main.done.has("tickets"):
			main.complete("tickets")
			_startle_near(rack.global_position, 8.0))
	main.markers["tickets"] = main._marker(rack, Vector3(0, 1.2, 0))

func _scatter_tickets() -> void:
	Fx.jiggle(rack, 0.6)
	if _tickets_out:
		return
	_tickets_out = true
	Fx.confetti(world, rack.global_position + Vector3(0, 0.6, 0))
	Sfx.play("flap", 1.4, -4.0)
	Fx.word(world, rack.global_position + Vector3(0, 1.4, 0), "FLUTTER!", Color(1.0, 0.85, 0.55))
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i in 9:
		var t := B.box(world, Vector3(0.16, 0.01, 0.24), [Color(1.0, 0.85, 0.5), Color(0.6, 0.8, 1.0), Color(1.0, 0.65, 0.7)][i % 3], rack.global_position + Vector3(rng.randf_range(-1.4, 1.4), -0.33, rng.randf_range(-0.4, 1.6)), Vector3(0, rng.randf_range(0, 180), 0))
		t.scale = Vector3.ZERO
		t.create_tween().tween_property(t, "scale", Vector3.ONE, 0.6).set_delay(0.3 + i * 0.05)

# ---------------------------------------------------------------- platform things

func _platform_things() -> void:
	# Lamp posts, a hanging clock and benches.
	for x in [-6.5, 3.8, 11.0]:
		B.cyl(world, 0.07, 0.09, 3.0, DARK, Vector3(x, 1.5, -2.8))
		B.box(world, Vector3(0.6, 0.06, 0.06), DARK, Vector3(x + 0.25, 2.95, -2.8))
		B.sphere(world, 0.17, Color(1.0, 0.92, 0.7), Vector3(x + 0.5, 2.75, -2.8))
		var sb := StaticBody3D.new()
		world.add_child(sb)
		B.add_cyl_shape(sb, 0.12, 3.0, Vector3(x, 1.5, -2.8))
	var clock := Node3D.new()
	clock.position = Vector3(0.5, 2.35, -2.7)
	world.add_child(clock)
	B.cyl(clock, 0.4, 0.4, 0.14, Color(0.98, 0.96, 0.9), Vector3.ZERO, Vector3(90, 0, 0), 20)
	B.cyl(clock, 0.42, 0.42, 0.1, DARK, Vector3(0, 0, -0.03), Vector3(90, 0, 0), 20)
	B.box(clock, Vector3(0.04, 0.26, 0.02), DARK, Vector3(0, 0.1, 0.08))
	B.box(clock, Vector3(0.2, 0.04, 0.02), DARK, Vector3(0.09, 0, 0.08))
	for x in [-1.0, 11.0]:
		var b := B.solid_box(world, Vector3(1.8, 0.1, 0.55), WOOD, Vector3(x, 0.45, 4.6))
		B.box(b, Vector3(1.8, 0.5, 0.08), WOOD, Vector3(0, 0.3, 0.28))
		for s in [-0.75, 0.75]:
			B.box(world, Vector3(0.08, 0.42, 0.5), DARK, Vector3(x + s, 0.21, 4.6))
	var board := B.box(world, Vector3(3.4, 0.45, 0.06), CREAM, Vector3(0.5, 3.15, -2.8))
	for x in [-1.0, 2.0]:
		B.solid_box(world, Vector3(0.1, 3.4, 0.1), DARK, Vector3(x, 1.7, -2.8))
	_sign(board, "WHISKER JUNCTION", Vector3(0, 0, 0.04), 48, 0.0)

# ---------------------------------------------------------------- suitcases

func _suitcase_stack(p: Vector3) -> void:
	var sizes := [Vector3(0.9, 0.35, 0.6), Vector3(0.75, 0.3, 0.5), Vector3(0.6, 0.28, 0.42), Vector3(0.45, 0.25, 0.32)]
	var cols := [Color(0.6, 0.45, 0.35), Color(0.45, 0.6, 0.75), Color(0.85, 0.55, 0.5), Color(0.9, 0.78, 0.45)]
	var y := 0.0
	for i in sizes.size():
		var sz: Vector3 = sizes[i]
		var s: RigidBody3D = main._prop(p + Vector3(0.04 * (i % 2), y + sz.y / 2.0 + 0.01, 0), 0.35 - i * 0.05)
		B.box(s, sz, cols[i], Vector3.ZERO)
		B.box(s, Vector3(sz.x + 0.01, sz.y * 0.3, 0.05), cols[i].darkened(0.25), Vector3(0, 0, 0))
		B.box(s, Vector3(0.16, 0.05, 0.04), DARK, Vector3(0, sz.y / 2.0 + 0.02, 0))  # handle
		B.add_box_shape(s, sz, Vector3.ZERO)
		s.sleeping = true
		suitcases.append(s)
		y += sz.y
	main.markers["suitcases"] = main._marker(world, p + Vector3(0, y + 0.7, 0))

# ---------------------------------------------------------------- trolley

func _trolley(p: Vector3) -> void:
	trolley = main._prop(p + Vector3(0, 0.32, 0), 1.0)
	trolley.physics_material_override.friction = 0.15
	trolley.angular_damp = 3.0
	B.box(trolley, Vector3(1.6, 0.08, 0.9), WOOD, Vector3(0, 0.05, 0))
	B.box(trolley, Vector3(0.06, 0.8, 0.9), DARK, Vector3(-0.8, 0.45, 0))  # handle frame
	B.cyl(trolley, 0.03, 0.03, 0.9, DARK, Vector3(-0.8, 0.85, 0), Vector3(90, 0, 0), 8)
	for x in [-0.6, 0.6]:
		for z in [-0.4, 0.4]:
			B.cyl(trolley, 0.13, 0.13, 0.06, DARK, Vector3(x, -0.18, z), Vector3(90, 0, 0), 12)
	B.box(trolley, Vector3(0.6, 0.4, 0.5), Color(0.85, 0.75, 0.55), Vector3(0.3, 0.29, 0))  # a parcel
	B.box(trolley, Vector3(0.62, 0.05, 0.06), Color(0.85, 0.4, 0.38), Vector3(0.3, 0.29, 0))
	B.add_box_shape(trolley, Vector3(1.6, 0.6, 0.9), Vector3(0, 0.0, 0))
	trolley.axis_lock_angular_x = true
	trolley.axis_lock_angular_z = true
	Fx.accent(trolley)
	main.markers["trolley"] = main._marker(trolley, Vector3(0, 1.3, 0))

# ---------------------------------------------------------------- guard and flag

func _guard_and_flag(p: Vector3) -> void:
	var crate := B.solid_box(world, Vector3(0.7, 0.5, 0.6), WOOD, p + Vector3(0, 0.25, 0))
	B.box(crate, Vector3(0.72, 0.06, 0.62), WOOD.darkened(0.12), Vector3(0, 0.1, 0))
	flag = main._prop(p + Vector3(0, 0.56, 0), 0.12)
	flag.add_to_group("grabbable")
	B.cyl(flag, 0.02, 0.02, 0.7, WOOD.darkened(0.2), Vector3(0, 0, 0), Vector3(0, 0, 90), 6)
	B.box(flag, Vector3(0.3, 0.02, 0.24), Color(0.45, 0.75, 0.5), Vector3(0.18, 0, 0))
	B.add_box_shape(flag, Vector3(0.72, 0.06, 0.26), Vector3(0.0, 0, 0))
	flag.set_meta("hold_offset", Vector3(0, -0.04, -0.15))
	Fx.accent(flag)
	main.markers["flag"] = main._marker(flag, Vector3(0, 0.8, 0))
	guard = NpcScript.new()
	guard.main = main
	guard.shirt = Color(0.3, 0.38, 0.55)
	guard.pants = Color(0.25, 0.28, 0.38)
	guard.hat = "cap"
	guard.hat_color = Color(0.3, 0.36, 0.52)
	guard.hair = Color(0.4, 0.3, 0.25)
	guard.skin = Color(0.75, 0.55, 0.42)
	world.add_child(guard)
	guard.global_position = p + Vector3(1.4, 0, 0.8)
	guard.rotation.y = -0.5  # keeping an eye on the train
	guard.setup()
	guard.guarded.assign([flag])

# ---------------------------------------------------------------- station cat basket

func _cat_basket(p: Vector3) -> void:
	B.cyl(world, 0.85, 0.75, 0.3, Color(0.82, 0.66, 0.45), p + Vector3(0, 0.15, 0), Vector3.ZERO, 18)
	B.cyl(world, 0.7, 0.7, 0.08, Color(0.85, 0.55, 0.6), p + Vector3(0, 0.28, 0), Vector3.ZERO, 18)
	var plaque := B.box(world, Vector3(1.2, 0.4, 0.05), CREAM, p + Vector3(0, 1.1, -1.0))
	_sign(plaque, "STATION CAT", Vector3(0, 0, 0.03), 36, 0.0)
	B.cyl(world, 0.03, 0.03, 0.9, DARK, p + Vector3(-0.5, 0.45, -1.0))
	B.cyl(world, 0.03, 0.03, 0.9, DARK, p + Vector3(0.5, 0.45, -1.0))
	B.cyl(world, 0.12, 0.1, 0.06, Color(0.75, 0.85, 0.95), p + Vector3(0.95, 0.03, 0.4), Vector3.ZERO, 12)  # water bowl
	main._nap_spot(p)

## Flat painted lettering on a sign (not a floating, always-on-top label).
func _sign(parent: Node3D, text: String, pos: Vector3, size: int, yaw_deg: float) -> Label3D:
	var l := B.label3d(parent, text, pos, size, Color(0.35, 0.3, 0.35))
	l.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	l.no_depth_test = false
	l.outline_size = 0
	l.pixel_size = 0.005
	l.rotation_degrees.y = yaw_deg
	return l
