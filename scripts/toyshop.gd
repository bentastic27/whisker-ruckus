extends Node3D
## The toy shop: a twelfth area. A big toy shop with the roof left off (like the house
## and the bakery): shelves of toys, a counter, a ball pit, a rocking horse, a wind-up
## robot, a music box, a giant spinning top and a little train going round its track.
##
## Tasks: wind up the robot so it marches off, ride the rocking horse, open the music box,
## sneak the teddy bear (the shopkeeper wants it back), dive into the ball pit, set the
## big top spinning, then nap on the big cushion in the reading corner.

const NpcScript := preload("res://scripts/npc.gd")
const TASKS := ["robot", "horse", "musicbox", "teddy", "ballpit", "spintop", "nap"]
const SPAWN := Vector3(0, 0.2, 5.5)

const FLOOR := Color(0.82, 0.7, 0.58)
const BOARD := Color(0.72, 0.6, 0.48)
const WALL := Color(0.76, 0.79, 0.9)
const BAND := Color(0.6, 0.72, 0.9)
const TRIM := Color(1.0, 0.98, 0.94)
const WOOD := Color(0.74, 0.58, 0.44)
const TOYS := [Color(0.95, 0.55, 0.55), Color(0.55, 0.75, 0.95), Color(1.0, 0.82, 0.4), Color(0.6, 0.82, 0.55), Color(0.8, 0.62, 0.92)]
const FRONT_Z := 12.0
const PIT := Vector3(-6.5, 0, -5.0)

var main: Node
var world: Node3D
var keeper: CharacterBody3D
var teddy: RigidBody3D
var robot: StaticBody3D
var music_box: StaticBody3D
var top: StaticBody3D
var horse: StaticBody3D
var pit_area: Area3D
var horse_area: Area3D
var _lid: Node3D
var _dancer: Node3D
var _train: Node3D
var _robot_arms: Array[Node3D] = []
var _robot_go := -1.0
var _robot_from := Vector3.ZERO
var _top_spin := 0.0
var _rock := 0.0
var _music := 0.0
var _t := 0.0

func build() -> void:
	world = main.world
	_room()
	_shelves()
	_counter_and_keeper(Vector3(0, 0, -8.5))
	_ball_pit()
	_rocking_horse(Vector3(6.5, 0, -4.0))
	_robot(Vector3(3.5, 0, 1.0))
	_music_box(Vector3(-6.5, 0, 1.5))
	_spinning_top(Vector3(0.5, 0, -2.5))
	_train_set(Vector3(-6.0, 0, 7.5))
	_reading_corner(Vector3(7.5, 0, 7.0))
	_dolls_house(Vector3(9.4, 0, -7.5))
	_big_blocks()

func after_cat(cat: CharacterBody3D) -> void:
	keeper.cat = cat

func chasers() -> Array:
	return [keeper]

func hear_meow(pos: Vector3) -> void:
	if keeper.global_position.distance_to(pos) < 4.0:
		keeper.charmed()

func net_effect(id: String) -> void:
	match id:
		"robot":
			_wind_robot()
		"musicbox":
			_open_music_box()
		"spintop":
			_spin_top()
		"horse":
			_rock = 3.0
		"ballpit":
			_pit_splash(PIT)

func _startle_near(pos: Vector3, radius: float) -> void:
	if keeper.global_position.distance_to(pos) < radius:
		keeper.startle(pos)

# ---------------------------------------------------------------- per frame

func _process(delta: float) -> void:
	_t += delta
	# The little train goes round and round.
	if _train:
		_train.rotation.y = -_t * 0.6
	# Marching robot.
	if _robot_go >= 0.0:
		_robot_go += delta
		var u: float = clamp(_robot_go / 4.0, 0.0, 1.0)
		robot.position = _robot_from + Vector3(sin(u * PI * 3.0) * 0.4, 0, u * 3.2)
		robot.rotation.y = sin(u * PI * 6.0) * 0.25
		for i in _robot_arms.size():
			_robot_arms[i].rotation.x = sin(_robot_go * 10.0 + i * PI) * 0.7
		if int(_robot_go * 3.0) != int((_robot_go - delta) * 3.0) and u < 1.0:
			Sfx.play("pop", 2.2, -10.0)
		if u >= 1.0:
			_robot_go = -1.0
			_robot_from = robot.position
	# Spinning top: fast, then slowing, wobbling and toppling over.
	if _top_spin > 0.0:
		_top_spin -= delta
		var spd: float = clamp(_top_spin / 4.0, 0.0, 1.0)
		var tp: Node3D = top.get_child(0)
		tp.rotation.y += delta * (4.0 + spd * 20.0)
		top.rotation.z = (1.0 - spd) * sin(_t * 9.0) * 0.18
		if _top_spin <= 0.0:
			var tw := top.create_tween()
			tw.tween_property(top, "rotation:z", 1.2, 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			tw.tween_callback(func(): Sfx.play("bonk", 1.2, -4.0))
	# Rocking horse.
	if _rock > 0.0:
		_rock -= delta
		horse.get_child(0).rotation.z = sin(_rock * 6.0) * 0.2 * clamp(_rock, 0.0, 1.0)
	# Music box dancer.
	if _music > 0.0:
		_music -= delta
		_dancer.rotation.y += delta * 3.0
	if main.cat == null or not main.playing:
		return
	if not main.done.has("teddy") and main.cat.carrying == teddy and teddy.global_position.distance_to(teddy.get_meta("home_pos")) > 3.0:
		Fx.word(world, teddy.global_position + Vector3(0, 1.0, 0), "CUDDLE!", Color(1.0, 0.8, 0.6), 0.8)
		main.complete("teddy")

# ---------------------------------------------------------------- room

func _room() -> void:
	B.solid_box(world, Vector3(70, 1, 70), Color(0.74, 0.7, 0.64), Vector3(0, -0.5, 0))
	B.box(world, Vector3(22.6, 0.04, 23.2), FLOOR, Vector3(0, 0.02, 0.4))
	for i in 11:
		B.box(world, Vector3(0.05, 0.045, 23.2), BOARD, Vector3(-10 + i * 2, 0.022, 0.4))
	# A big soft rug in the middle.
	B.cyl(world, 3.2, 3.2, 0.02, Color(0.58, 0.66, 0.82), Vector3(0, 0.045, 2.0), Vector3.ZERO, 28)
	B.cyl(world, 2.6, 2.6, 0.021, Color(0.68, 0.74, 0.88), Vector3(0, 0.046, 2.0), Vector3.ZERO, 28)
	var h := 3.2
	for w in [[Vector3(22.6, h, 0.6), Vector3(0, h / 2, -11.3)], [Vector3(0.6, h, 23.6), Vector3(-11.3, h / 2, 0.4)], [Vector3(0.6, h, 23.6), Vector3(11.3, h / 2, 0.4)]]:
		var sb := B.solid_box(world, w[0], WALL, w[1])
		B.box(sb, w[0] + Vector3(0.02, -h + 0.9, 0.02), BAND, Vector3(0, 0.45 - h / 2, 0))
		B.box(sb, Vector3(w[0].x + 0.1, 0.16, w[0].z + 0.1), Color(0.95, 0.6, 0.6), Vector3(0, h / 2 + 0.08, 0))
	# A low shop front at the near end, with an invisible wall so the cat stays inside.
	for x in [-6.5, 6.5]:
		var fw := B.solid_box(world, Vector3(9.0, 0.8, 0.5), BAND, Vector3(x, 0.4, FRONT_Z))
		B.box(fw, Vector3(9.2, 0.1, 0.6), TRIM, Vector3(0, 0.45, 0))
	var sb2 := StaticBody3D.new()
	sb2.add_to_group("bounds")
	world.add_child(sb2)
	B.add_box_shape(sb2, Vector3(23, 4, 0.6), Vector3(0, 2, FRONT_Z + 0.2))
	# Bunting zigzagging along the top of the walls.
	for k in 20:
		var x := -10.5 + k * 1.1
		B.prism(world, Vector3(0.4, 0.4, 0.03), TOYS[k % TOYS.size()], Vector3(x, 3.0, -10.95), Vector3(0, 0, 180))
	for k in 18:
		var z := -10.0 + k * 1.2
		B.prism(world, Vector3(0.03, 0.4, 0.4), TOYS[k % TOYS.size()], Vector3(-10.95, 3.0, z), Vector3(180, 0, 0))
		B.prism(world, Vector3(0.03, 0.4, 0.4), TOYS[(k + 2) % TOYS.size()], Vector3(10.95, 3.0, z), Vector3(180, 0, 0))

func _shelves() -> void:
	# Shelves of toys along the back and side walls (just to look at).
	var spots := [[Vector3(-7.0, 0, -10.6), 0.0], [Vector3(7.0, 0, -10.6), 0.0], [Vector3(-10.6, 0, -1.0), 90.0], [Vector3(10.6, 0, 1.0), -90.0]]
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	for sp in spots:
		var shelf := B.solid_box(world, Vector3(4.6, 2.4, 0.6), WOOD, sp[0] + Vector3(0, 1.2, 0), sp[1])
		for row in 3:
			B.box(shelf, Vector3(4.6, 0.06, 0.62), WOOD.darkened(0.12), Vector3(0, -0.75 + row * 0.75, 0))
			var x := -2.0
			while x < 2.0:
				var c: Color = TOYS[rng.randi() % TOYS.size()]
				var kind := rng.randi() % 3
				var base := Vector3(x, -0.72 + row * 0.75, 0.05)
				if kind == 0:
					B.box(shelf, Vector3(0.35, 0.35, 0.3), c, base + Vector3(0.17, 0.18, 0))
					x += 0.45
				elif kind == 1:
					B.sphere(shelf, 0.17, c, base + Vector3(0.17, 0.17, 0))
					x += 0.42
				else:
					B.cyl(shelf, 0.12, 0.12, 0.42, c, base + Vector3(0.14, 0.21, 0), Vector3.ZERO, 10)
					B.sphere(shelf, 0.1, Color(0.98, 0.85, 0.75), base + Vector3(0.14, 0.5, 0))
					x += 0.36

# ---------------------------------------------------------------- counter and keeper

func _counter_and_keeper(p: Vector3) -> void:
	var counter := B.solid_box(world, Vector3(5.0, 1.0, 1.0), Color(0.95, 0.72, 0.72), p + Vector3(0, 0.5, 0))
	B.box(counter, Vector3(5.2, 0.08, 1.15), TRIM, Vector3(0, 0.52, 0))
	B.box(world, Vector3(0.6, 0.35, 0.4), Color(0.6, 0.72, 0.9), p + Vector3(1.6, 1.2, 0))  # till
	B.cyl(world, 0.25, 0.25, 0.4, Color(0.95, 0.85, 0.45), p + Vector3(-1.5, 1.22, 0), Vector3.ZERO, 12)  # jar of sweets
	for k in 6:
		B.sphere(world, 0.06, TOYS[k % TOYS.size()], p + Vector3(-1.6 + (k % 3) * 0.1, 1.3 + (k / 3) * 0.1, 0.05))
	# The teddy on a low display table by the counter.
	var table := B.solid_box(world, Vector3(1.2, 0.5, 0.9), TRIM, p + Vector3(-4.0, 0.25, 3.0))
	B.box(table, Vector3(1.25, 0.05, 0.95), Color(0.95, 0.72, 0.72), Vector3(0, 0.25, 0))
	teddy = main._prop(p + Vector3(-4.0, 0.72, 3.0), 0.15)
	teddy.add_to_group("grabbable")
	var fur := Color(0.78, 0.58, 0.42)
	B.sphere(teddy, 0.16, fur, Vector3(0, -0.04, 0), Vector3(1.0, 1.1, 0.9))
	B.sphere(teddy, 0.12, fur, Vector3(0, 0.17, 0))
	for s in [-1.0, 1.0]:
		B.sphere(teddy, 0.05, fur, Vector3(0.09 * s, 0.27, 0))
		B.sphere(teddy, 0.06, fur, Vector3(0.15 * s, -0.02, -0.04))
		B.sphere(teddy, 0.065, fur, Vector3(0.08 * s, -0.17, -0.06))
		B.sphere(teddy, 0.018, Color(0.15, 0.12, 0.12), Vector3(0.045 * s, 0.2, -0.105))
	B.sphere(teddy, 0.045, fur.lightened(0.25), Vector3(0, 0.15, -0.1))
	B.box(teddy, Vector3(0.2, 0.05, 0.05), Color(0.85, 0.45, 0.5), Vector3(0, 0.07, -0.1))  # bow
	B.add_box_shape(teddy, Vector3(0.32, 0.5, 0.28), Vector3(0, 0.03, 0))
	teddy.set_meta("hold_offset", Vector3(0, -0.12, -0.15))
	Fx.accent(teddy)
	main.markers["teddy"] = main._marker(teddy, Vector3(0, 0.9, 0))
	keeper = NpcScript.new()
	keeper.main = main
	keeper.shirt = Color(0.95, 0.75, 0.55)
	keeper.apron = Color(0.6, 0.72, 0.9)
	keeper.pants = Color(0.4, 0.4, 0.5)
	keeper.hat = "beret"
	keeper.hat_color = Color(0.9, 0.55, 0.6)
	keeper.hair = Color(0.3, 0.2, 0.15)
	keeper.skin = Color(0.62, 0.45, 0.35)
	world.add_child(keeper)
	keeper.global_position = p + Vector3(-2.6, 0, 1.6)
	keeper.rotation.y = 0.4  # tidying the display
	keeper.setup()
	keeper.guarded.assign([teddy])

# ---------------------------------------------------------------- ball pit

func _ball_pit() -> void:
	var size := 3.4
	var rim_h := 0.5
	var pit := StaticBody3D.new()
	pit.position = PIT
	world.add_child(pit)
	for r in [[Vector3(size, rim_h, 0.2), Vector3(0, rim_h / 2, -size / 2)], [Vector3(size, rim_h, 0.2), Vector3(0, rim_h / 2, size / 2)], [Vector3(0.2, rim_h, size), Vector3(-size / 2, rim_h / 2, 0)], [Vector3(0.2, rim_h, size), Vector3(size / 2, rim_h / 2, 0)]]:
		B.box(pit, r[0], Color(0.6, 0.72, 0.9), r[1])
		B.box(pit, Vector3(r[0].x + 0.06, 0.08, r[0].z + 0.06), TRIM, r[1] + Vector3(0, rim_h / 2, 0))
		B.add_box_shape(pit, r[0], r[1])
	B.add_box_shape(pit, Vector3(size, 0.2, size), Vector3(0, 0.1, 0))  # the soft bottom
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for i in 70:
		var bp := Vector3(rng.randf_range(-1.45, 1.45), rng.randf_range(0.14, 0.36), rng.randf_range(-1.45, 1.45))
		B.sphere(pit, 0.13, TOYS[i % TOYS.size()], bp)
	pit_area = Area3D.new()
	pit_area.collision_mask = 4
	pit.add_child(pit_area)
	B.add_box_shape(pit_area, Vector3(size - 0.3, 0.8, size - 0.3), Vector3(0, 0.5, 0))
	pit_area.body_entered.connect(func(b):
		if b == main.cat and not main.done.has("ballpit") and main.playing:
			_pit_splash(b.global_position)
			Fx.word(world, b.global_position + Vector3(0, 1.3, 0), "SPLOOSH!", Color(0.7, 0.85, 1.0))
			main.complete("ballpit")
			_startle_near(PIT, 8.0))
	main.markers["ballpit"] = main._marker(pit, Vector3(0, 1.3, 0))

func _pit_splash(at: Vector3) -> void:
	Fx.confetti(world, at + Vector3(0, 0.3, 0))
	Sfx.play("pop", 1.0)
	Sfx.play("pop", 1.4, -3.0)

# ---------------------------------------------------------------- rocking horse

func _rocking_horse(p: Vector3) -> void:
	horse = StaticBody3D.new()
	horse.position = p
	horse.rotation.y = -0.4
	world.add_child(horse)
	var h := Node3D.new()  # everything that rocks
	horse.add_child(h)
	var white := Color(0.97, 0.94, 0.9)
	for s in [-1.0, 1.0]:
		B.box(h, Vector3(2.0, 0.08, 0.08), Color(0.85, 0.45, 0.45), Vector3(0, 0.08, 0.3 * s))
		for x in [-0.55, 0.55]:
			B.cyl(h, 0.04, 0.04, 0.5, WOOD, Vector3(x, 0.33, 0.25 * s), Vector3(0, 0, 0), 6)
	B.box(h, Vector3(1.2, 0.4, 0.42), white, Vector3(0, 0.75, 0))
	B.box(h, Vector3(0.5, 0.06, 0.46), Color(0.85, 0.45, 0.45), Vector3(0, 0.97, 0))  # saddle
	B.box(h, Vector3(0.25, 0.6, 0.25), white, Vector3(0.62, 1.05, 0), Vector3(0, 0, -25))  # neck
	B.box(h, Vector3(0.45, 0.24, 0.24), white, Vector3(0.85, 1.35, 0), Vector3(0, 0, -15))  # head
	B.box(h, Vector3(0.1, 0.5, 0.06), Color(0.95, 0.8, 0.45), Vector3(0.55, 1.2, 0), Vector3(0, 0, -25))  # mane
	B.sphere(h, 0.035, Color(0.15, 0.15, 0.2), Vector3(0.92, 1.42, 0.13))
	B.sphere(h, 0.035, Color(0.15, 0.15, 0.2), Vector3(0.92, 1.42, -0.13))
	B.box(h, Vector3(0.08, 0.4, 0.08), Color(0.95, 0.8, 0.45), Vector3(-0.65, 0.7, 0), Vector3(0, 0, 30))  # tail
	for c in TOYS.size():
		B.sphere(h, 0.04, TOYS[c], Vector3(-0.4 + c * 0.2, 0.75, 0.22))
	B.add_box_shape(horse, Vector3(1.2, 0.95, 0.45), Vector3(0, 0.475, 0))
	horse_area = Area3D.new()
	horse_area.collision_mask = 4
	horse.add_child(horse_area)
	B.add_box_shape(horse_area, Vector3(0.9, 0.6, 0.5), Vector3(0, 1.25, 0))
	horse_area.body_entered.connect(func(b):
		if b == main.cat and main.playing:
			_rock = 3.0
			if not main.done.has("horse"):
				Sfx.play("boing", 0.7, -4.0)
				Fx.word(world, b.global_position + Vector3(0, 1.3, 0), "GIDDY-UP!", Color(1.0, 0.85, 0.55))
				main.complete("horse")
				_startle_near(horse.global_position, 8.0))
	main.markers["horse"] = main._marker(horse, Vector3(0, 2.1, 0))

# ---------------------------------------------------------------- wind-up robot

func _robot(p: Vector3) -> void:
	robot = StaticBody3D.new()
	robot.position = p
	world.add_child(robot)
	var tin := Color(0.72, 0.78, 0.85)
	B.box(robot, Vector3(0.4, 0.45, 0.3), tin, Vector3(0, 0.45, 0))
	B.box(robot, Vector3(0.3, 0.25, 0.25), tin.lightened(0.1), Vector3(0, 0.82, 0))
	for s in [-1.0, 1.0]:
		B.sphere(robot, 0.045, Color(1.0, 0.85, 0.4), Vector3(0.07 * s, 0.85, 0.13))
		B.box(robot, Vector3(0.12, 0.22, 0.14), tin.darkened(0.1), Vector3(0.1 * s, 0.11, 0))
		var arm := Node3D.new()
		arm.position = Vector3(0.25 * s, 0.6, 0)
		robot.add_child(arm)
		B.box(arm, Vector3(0.08, 0.3, 0.08), tin.darkened(0.15), Vector3(0, -0.15, 0))
		_robot_arms.append(arm)
	B.box(robot, Vector3(0.2, 0.12, 0.02), Color(0.95, 0.55, 0.55), Vector3(0, 0.5, 0.16))
	B.cyl(robot, 0.01, 0.01, 0.18, Color(0.3, 0.3, 0.34), Vector3(0, 1.03, 0))
	B.sphere(robot, 0.04, Color(0.95, 0.55, 0.55), Vector3(0, 1.13, 0))
	# The wind-up key on its back.
	B.cyl(robot, 0.02, 0.02, 0.15, Color(0.95, 0.8, 0.45), Vector3(0, 0.5, -0.22), Vector3(90, 0, 0), 6)
	B.box(robot, Vector3(0.2, 0.1, 0.03), Color(0.95, 0.8, 0.45), Vector3(0, 0.5, -0.3))
	robot.collision_layer = 0
	robot.set_script(preload("res://scripts/pokeable.gd"))
	robot.add_to_group("pokeable")
	robot.poked.connect(func():
		_wind_robot()
		if not main.done.has("robot"):
			Fx.word(world, robot.global_position + Vector3(0, 1.5, 0), "BEEP BOOP!", Color(0.7, 0.85, 1.0), 1.0)
			main.complete("robot")
			_startle_near(robot.global_position, 8.0))
	_robot_from = robot.position
	main.markers["robot"] = main._marker(robot, Vector3(0, 1.5, 0))

func _wind_robot() -> void:
	if _robot_go >= 0.0:
		return
	if robot.position.z > 9.0:
		_robot_from = robot.position - Vector3(0, 0, 9.6)  # back to the start, off it goes again
	_robot_go = 0.0
	Sfx.play("clatter", 2.0, -8.0)

# ---------------------------------------------------------------- music box

func _music_box(p: Vector3) -> void:
	var table := B.solid_box(world, Vector3(1.0, 0.5, 0.8), TRIM, p + Vector3(0, 0.25, 0))
	B.box(table, Vector3(1.05, 0.05, 0.85), Color(0.8, 0.62, 0.92), Vector3(0, 0.25, 0))
	music_box = StaticBody3D.new()
	music_box.position = p + Vector3(0, 0.65, 0)
	world.add_child(music_box)
	B.box(music_box, Vector3(0.5, 0.26, 0.36), Color(0.9, 0.6, 0.68), Vector3.ZERO)
	B.box(music_box, Vector3(0.52, 0.04, 0.38), Color(0.95, 0.8, 0.45), Vector3(0, -0.1, 0))
	_lid = Node3D.new()
	_lid.position = Vector3(0, 0.13, -0.18)
	music_box.add_child(_lid)
	B.box(_lid, Vector3(0.52, 0.05, 0.38), Color(0.95, 0.68, 0.75), Vector3(0, 0.025, 0.19))
	B.box(_lid, Vector3(0.3, 0.06, 0.2), Color(0.95, 0.8, 0.45), Vector3(0, 0.03, 0.19))
	_dancer = Node3D.new()
	_dancer.position = Vector3(0, 0.13, 0)
	_dancer.scale = Vector3(1, 0.01, 1)
	music_box.add_child(_dancer)
	B.cyl(_dancer, 0.0, 0.07, 0.12, Color(1.0, 0.75, 0.8), Vector3(0, 0.08, 0), Vector3.ZERO, 10)
	B.cyl(_dancer, 0.02, 0.02, 0.1, Color(0.98, 0.88, 0.8), Vector3(0, 0.18, 0), Vector3.ZERO, 6)
	B.sphere(_dancer, 0.035, Color(0.98, 0.88, 0.8), Vector3(0, 0.25, 0))
	B.add_box_shape(music_box, Vector3(0.5, 0.3, 0.36), Vector3.ZERO)
	music_box.collision_layer = 0
	music_box.set_script(preload("res://scripts/pokeable.gd"))
	music_box.add_to_group("pokeable")
	music_box.poked.connect(func():
		_open_music_box()
		if not main.done.has("musicbox"):
			Fx.word(world, music_box.global_position + Vector3(0, 1.0, 0), "TINKLE!", Color(1.0, 0.8, 0.9), 1.0)
			main.complete("musicbox")
			_startle_near(music_box.global_position, 8.0))
	main.markers["musicbox"] = main._marker(music_box, Vector3(0, 0.9, 0))

func _open_music_box() -> void:
	Sfx.play("musicbox", 1.0)
	_music = 3.5
	if _lid.rotation.x < -0.5:
		return
	var tw := _lid.create_tween()
	tw.tween_property(_lid, "rotation:x", -1.7, 0.4).set_trans(Tween.TRANS_BACK)
	_dancer.create_tween().tween_property(_dancer, "scale", Vector3.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_delay(0.2)

# ---------------------------------------------------------------- spinning top

func _spinning_top(p: Vector3) -> void:
	top = StaticBody3D.new()
	top.position = p
	world.add_child(top)
	var spinner := Node3D.new()
	top.add_child(spinner)
	B.cyl(spinner, 0.5, 0.02, 0.5, TOYS[1], Vector3(0, 0.27, 0), Vector3.ZERO, 16)
	B.cyl(spinner, 0.5, 0.5, 0.06, TOYS[2], Vector3(0, 0.55, 0), Vector3.ZERO, 16)
	B.cyl(spinner, 0.3, 0.5, 0.25, TOYS[0], Vector3(0, 0.7, 0), Vector3.ZERO, 16)
	for k in 4:
		B.box(spinner, Vector3(0.08, 0.26, 0.04), TOYS[(k + 3) % TOYS.size()], Vector3(cos(k * PI / 2) * 0.42, 0.68, sin(k * PI / 2) * 0.42), Vector3(0, -k * 90, 0))
	B.cyl(spinner, 0.04, 0.04, 0.35, WOOD, Vector3(0, 0.98, 0), Vector3.ZERO, 8)
	B.add_cyl_shape(top, 0.45, 1.0, Vector3(0, 0.5, 0))
	top.set_script(preload("res://scripts/pokeable.gd"))
	top.add_to_group("pokeable")
	top.poked.connect(func():
		_spin_top()
		if not main.done.has("spintop"):
			Fx.word(world, top.global_position + Vector3(0, 1.6, 0), "WHIRR!", Color(0.8, 0.85, 1.0), 1.0)
			main.complete("spintop")
			_startle_near(top.global_position, 8.0))
	main.markers["spintop"] = main._marker(top, Vector3(0, 1.7, 0))

func _spin_top() -> void:
	if _top_spin > 0.0:
		return
	top.rotation.z = 0.0
	_top_spin = 4.0
	Sfx.play("whoosh", 1.6, -4.0)

# ---------------------------------------------------------------- train set and reading corner

func _train_set(p: Vector3) -> void:
	B.cyl(world, 1.6, 1.6, 0.03, Color(0.6, 0.55, 0.5), p + Vector3(0, 0.05, 0), Vector3.ZERO, 32)
	B.cyl(world, 1.35, 1.35, 0.035, FLOOR, p + Vector3(0, 0.055, 0), Vector3.ZERO, 32)
	_train = Node3D.new()
	_train.position = p
	world.add_child(_train)
	for k in 3:
		var a := -k * 0.42
		var car := Node3D.new()
		car.position = Vector3(cos(a) * 1.47, 0.0, sin(a) * 1.47)
		car.rotation.y = -a
		_train.add_child(car)
		B.box(car, Vector3(0.22, 0.2, 0.4), TOYS[k], Vector3(0, 0.17, 0))
		if k == 0:
			B.cyl(car, 0.04, 0.04, 0.12, Color(0.3, 0.3, 0.34), Vector3(0, 0.33, -0.12))

func _reading_corner(p: Vector3) -> void:
	# A big squashy cushion with plush friends and a little bookcase.
	var cushion := StaticBody3D.new()
	cushion.position = p
	world.add_child(cushion)
	B.cyl(cushion, 1.0, 1.05, 0.25, Color(0.7, 0.62, 0.88), Vector3(0, 0.125, 0), Vector3.ZERO, 20)
	B.add_cyl_shape(cushion, 1.0, 0.25, Vector3(0, 0.125, 0))
	var friends := [[Vector3(-1.1, 0, -0.6), TOYS[0]], [Vector3(1.0, 0, -0.8), TOYS[3]], [Vector3(0.2, 0, -1.2), TOYS[2]]]
	for f in friends:
		var fp: Vector3 = p + f[0]
		B.sphere(world, 0.25, f[1], fp + Vector3(0, 0.25, 0))
		B.sphere(world, 0.17, f[1].lightened(0.1), fp + Vector3(0, 0.6, 0))
		B.sphere(world, 0.06, f[1], fp + Vector3(0.12, 0.74, 0))
		B.sphere(world, 0.06, f[1], fp + Vector3(-0.12, 0.74, 0))
	var books := B.solid_box(world, Vector3(1.6, 1.0, 0.4), WOOD, p + Vector3(2.0, 0.5, -1.9))
	for k in 8:
		B.box(books, Vector3(0.14, 0.32, 0.3), TOYS[k % TOYS.size()], Vector3(-0.6 + k * 0.17, 0.2, 0.02))
	main._nap_spot(p + Vector3(0, 0.25, 0))

# ---------------------------------------------------------------- decor

func _dolls_house(p: Vector3) -> void:
	var h := B.solid_box(world, Vector3(1.4, 1.6, 2.2), Color(0.98, 0.9, 0.8), p + Vector3(0, 0.8, 0))
	var roof := B.prism(h, Vector3(1.7, 0.8, 2.4), TOYS[0], Vector3(0, 1.2, 0), Vector3(0, 90, 0))
	(roof.mesh as PrismMesh).left_to_right = 0.5
	for y in [-0.35, 0.35]:
		for z in [-0.5, 0.5]:
			B.box(h, Vector3(0.04, 0.35, 0.4), Color(0.75, 0.88, 0.95), Vector3(-0.71, y, z))
	B.box(h, Vector3(0.04, 0.6, 0.35), TOYS[4], Vector3(-0.71, -0.5, 0))

func _big_blocks() -> void:
	# Giant alphabet blocks near the front (solid, good for hopping on).
	var spots := [[Vector3(-3.2, 0, 9.5), 0, 10.0], [Vector3(-2.3, 0, 9.8), 1, -15.0], [Vector3(-2.8, 0.7, 9.6), 2, 25.0], [Vector3(3.5, 0, 9.4), 3, 5.0]]
	for sp in spots:
		var b := B.solid_box(world, Vector3(0.7, 0.7, 0.7), TOYS[sp[1]], sp[0] + Vector3(0, 0.35, 0), sp[2])
		for f in [Vector3(0, 0, 0.36), Vector3(0.36, 0, 0), Vector3(0, 0.36, 0)]:
			var sz := Vector3(0.5, 0.5, 0.02)
			if f.x != 0.0:
				sz = Vector3(0.02, 0.5, 0.5)
			elif f.y != 0.0:
				sz = Vector3(0.5, 0.02, 0.5)
			B.box(b, sz, TOYS[sp[1]].lightened(0.3), f)
