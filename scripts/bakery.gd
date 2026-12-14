extends Node3D
## The bakery and café: a seventh area. A bakery with the roof left off (like the house)
## and a sunny café terrace out front, in warm cream and soft pink.
##
## Tasks: bat the flour sack and leave floury paw prints, topple the tower of loaves,
## sneak a croissant off the counter (the baker wants it back), spin the café umbrella,
## push a cup off a café table, hop on the crate and ring the shop's door bell, then nap
## in the sunny window display.

const NpcScript := preload("res://scripts/npc.gd")
const TASKS := ["flour", "bread", "croissant", "umbrella", "cup", "shopbell", "nap"]
const SPAWN := Vector3(0, 0.2, 5.5)

const FLOOR := Color(0.86, 0.7, 0.52)
const BOARD := Color(0.74, 0.58, 0.42)
const WALL := Color(1.0, 0.92, 0.84)
const BAND := Color(0.95, 0.68, 0.68)
const TRIM := Color(1.0, 0.98, 0.94)
const COBBLE := Color(0.74, 0.7, 0.64)
const FRONT_Z := -0.6  # the shop front (a low wall with the door in the middle)

var main: Node
var world: Node3D
var baker: CharacterBody3D
var croissant: RigidBody3D
var cup: RigidBody3D
var loaves: Array[RigidBody3D] = []
var sack: StaticBody3D
var umbrella: StaticBody3D
var shop_bell: StaticBody3D
var flour_patch: Node3D
var _canopy: Node3D
var _bell: Node3D
var _spin := 0.0
var _t := 0.0

func build() -> void:
	world = main.world
	_shop_room()
	_counter(Vector3(0, 0, -6.5))
	_bread_tower(Vector3(-7.5, 0, -4.5))
	_flour_corner(Vector3(8.2, 0, -8.8))
	_window_display(Vector3(-6.5, 0, -1.6))
	_door_bell()
	_terrace()
	_umbrella_table(Vector3(-5.5, 0, 5.0))
	_cup_table(Vector3(5.0, 0, 4.5))
	_plain_table(Vector3(5.5, 0, 9.0))

func after_cat(cat: CharacterBody3D) -> void:
	baker.cat = cat

func chasers() -> Array:
	return [baker]

func hear_meow(pos: Vector3) -> void:
	if baker.global_position.distance_to(pos) < 4.0:
		baker.charmed()

func net_effect(id: String) -> void:
	match id:
		"umbrella":
			_spin = 14.0
		"shopbell":
			_ring_bell()
		"flour":
			_spill_flour()

func _startle_near(pos: Vector3, radius: float) -> void:
	if baker.global_position.distance_to(pos) < radius:
		baker.startle(pos)

# ---------------------------------------------------------------- per frame

func _process(delta: float) -> void:
	_t += delta
	if _canopy:
		_canopy.rotation.y += _spin * delta
		_spin = move_toward(_spin, 0.0, delta * 3.0)
	if _bell:
		_bell.rotation.z = lerp(_bell.rotation.z, 0.0, 2.5 * delta)
	if main.cat == null or not main.playing:
		return
	if not main.done.has("croissant") and main.cat.carrying == croissant and croissant.global_position.distance_to(croissant.get_meta("home_pos")) > 3.0:
		Fx.word(world, croissant.global_position + Vector3(0, 1.0, 0), "MUNCH!", Color(1.0, 0.8, 0.45), 0.8)
		main.complete("croissant")
	if not main.done.has("bread"):
		var top := loaves[loaves.size() - 1]
		if top.global_position.y < 0.6 and top.linear_velocity.length() < 3.0:
			Sfx.play("clatter", 0.7, -2.0)
			Fx.word(world, top.global_position + Vector3(0, 1.2, 0), "FLUMP!", Color(1.0, 0.75, 0.45))
			main.complete("bread")
			_startle_near(top.global_position, 8.0)
	if not main.done.has("cup") and cup.global_position.y < 0.3 and main.cat.carrying != cup:
		Sfx.play("bonk", 1.4)
		Sfx.play("splash", 1.6, -8.0)
		Fx.word(world, cup.global_position + Vector3(0, 1.0, 0), "CLINK!", Color(0.7, 0.85, 1.0))
		main.complete("cup")

# ---------------------------------------------------------------- the shop

func _shop_room() -> void:
	B.solid_box(world, Vector3(70, 1, 70), COBBLE, Vector3(0, -0.5, 0))
	B.box(world, Vector3(22, 0.04, 10.4), FLOOR, Vector3(0, 0.02, -5.8))
	for i in 11:
		B.box(world, Vector3(0.05, 0.045, 10.4), BOARD, Vector3(-10 + i * 2, 0.022, -5.8))
	# Tall walls at the back and sides; a low shop front with the door in the middle.
	var h := 3.2
	for w in [[Vector3(22.6, h, 0.6), Vector3(0, h / 2, -11.3)], [Vector3(0.6, h, 11.0), Vector3(-11.3, h / 2, -5.8)], [Vector3(0.6, h, 11.0), Vector3(11.3, h / 2, -5.8)]]:
		var sb := B.solid_box(world, w[0], WALL, w[1])
		B.box(sb, w[0] + Vector3(0.02, -h + 0.9, 0.02), BAND, Vector3(0, 0.45 - h / 2, 0))
		B.box(sb, Vector3(w[0].x + 0.1, 0.16, w[0].z + 0.1), Color(0.95, 0.55, 0.55), Vector3(0, h / 2 + 0.08, 0))
	for x in [-6.5, 6.5]:
		var fw := B.solid_box(world, Vector3(9.0, 0.8, 0.5), BAND, Vector3(x, 0.4, FRONT_Z))
		B.box(fw, Vector3(9.2, 0.1, 0.6), TRIM, Vector3(0, 0.45, 0))
	# Door posts and a sign over the door.
	for s in [-1.0, 1.0]:
		B.solid_box(world, Vector3(0.3, 2.4, 0.5), TRIM, Vector3(2.1 * s, 1.2, FRONT_Z))
	B.box(world, Vector3(4.5, 0.3, 0.14), Color(0.95, 0.6, 0.6), Vector3(0, 2.55, FRONT_Z))
	B.sphere(world, 0.18, Color(1.0, 0.85, 0.55), Vector3(-0.5, 2.6, FRONT_Z + 0.26), Vector3(1.4, 0.8, 0.3))  # a little loaf
	B.cyl(world, 0.16, 0.16, 0.05, Color(0.95, 0.75, 0.55), Vector3(0.5, 2.6, FRONT_Z + 0.27), Vector3(90, 0, 0))  # a bun
	# Oven and shelves of bread against the back wall.
	var oven := B.solid_box(world, Vector3(2.6, 2.0, 1.2), Color(0.85, 0.55, 0.45), Vector3(-6.5, 1.0, -10.4))
	B.box(oven, Vector3(1.4, 0.8, 0.05), Color(0.35, 0.25, 0.25), Vector3(0, -0.1, 0.61))
	B.box(oven, Vector3(1.2, 0.6, 0.06), Color(1.0, 0.7, 0.35), Vector3(0, -0.1, 0.62))
	var shelf := B.solid_box(world, Vector3(4.0, 2.2, 0.6), Color(0.78, 0.6, 0.45), Vector3(3.0, 1.1, -10.7))
	for row in 3:
		B.box(shelf, Vector3(4.0, 0.06, 0.62), Color(0.68, 0.5, 0.38), Vector3(0, -0.7 + row * 0.7, 0))
		for k in 6:
			var col: Color = [Color(0.95, 0.75, 0.5), Color(0.85, 0.6, 0.4), Color(1.0, 0.85, 0.6)][(k + row) % 3]
			B.sphere(shelf, 0.17, col, Vector3(-1.6 + k * 0.64, -0.55 + row * 0.7, 0.05), Vector3(1.5, 0.8, 1.0))
	# Lights hanging over the counter that glow in the evening.
	for x in [-3.0, 0.0, 3.0]:
		B.cyl(world, 0.01, 0.01, 0.6, Color(0.4, 0.4, 0.45), Vector3(x, 2.9, -6.5))
		B.cyl(world, 0.05, 0.3, 0.22, Color(0.95, 0.6, 0.6), Vector3(x, 2.5, -6.5))
		var bulb := B.sphere(world, 0.1, Color(1.0, 0.95, 0.75), Vector3(x, 2.38, -6.5))
		var bm: StandardMaterial3D = bulb.material_override.duplicate()
		bm.emission_enabled = true
		bm.emission = Color(1.0, 0.85, 0.45)
		bm.emission_energy_multiplier = 0.0
		bulb.material_override = bm
		bulb.add_to_group("lamp_bulb")

func _counter(p: Vector3) -> void:
	# A long counter with a glass case of cakes; the croissant waits on a plate on top.
	var c := B.solid_box(world, Vector3(8.0, 0.95, 1.1), Color(0.95, 0.85, 0.75), p + Vector3(0, 0.475, 0))
	B.box(c, Vector3(8.1, 0.08, 1.2), TRIM, Vector3(0, 0.5, 0))
	B.box(c, Vector3(7.8, 0.6, 0.03), Color(0.95, 0.65, 0.65), Vector3(0, -0.05, 0.56))
	var glass := B.box(c, Vector3(3.0, 0.45, 0.8), Color(0.8, 0.92, 1.0), Vector3(-2.0, 0.77, 0))
	var gm: StandardMaterial3D = glass.material_override.duplicate()
	gm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	gm.albedo_color.a = 0.35
	glass.material_override = gm
	for k in 4:
		B.cyl(c, 0.17, 0.17, 0.16, [Color(1.0, 0.7, 0.75), Color(0.75, 0.55, 0.45), Color(1.0, 0.95, 0.85), Color(0.7, 0.85, 0.6)][k], Vector3(-3.1 + k * 0.72, 0.63, 0), Vector3.ZERO, 14)
	B.box(c, Vector3(0.5, 0.35, 0.4), Color(0.55, 0.7, 0.85), Vector3(2.8, 0.7, -0.1))  # till
	# A stool in front so the counter is an easy hop.
	B.cyl(world, 0.28, 0.28, 0.5, Color(0.95, 0.6, 0.6), p + Vector3(1.6, 0.25, 1.2))
	var st := StaticBody3D.new()
	world.add_child(st)
	B.add_cyl_shape(st, 0.28, 0.5, p + Vector3(1.6, 0.25, 1.2))
	B.cyl(world, 0.24, 0.24, 0.02, Color(1, 1, 1), p + Vector3(1.5, 0.97, 0.1), Vector3.ZERO, 16)
	croissant = main._prop(p + Vector3(1.5, 1.1, 0.1), 0.15)
	croissant.add_to_group("grabbable")
	var gold := Color(0.95, 0.72, 0.4)
	for k in 5:
		var a := -0.9 + k * 0.45
		var r := 0.07 if k in [0, 4] else 0.1
		B.sphere(croissant, r, gold.darkened(0.06 * (k % 2)), Vector3(sin(a) * 0.14, 0, -cos(a) * 0.08 + 0.04), Vector3(1.0, 0.8, 1.2))
	B.add_box_shape(croissant, Vector3(0.36, 0.16, 0.2), Vector3.ZERO)
	croissant.set_meta("hold_offset", Vector3(0, -0.04, -0.1))
	Fx.accent(croissant)
	baker = NpcScript.new()
	baker.main = main
	baker.shirt = Color(1.0, 0.98, 0.95)
	baker.apron = Color(0.95, 0.65, 0.65)
	baker.pants = Color(0.4, 0.4, 0.5)
	baker.hat = "chef"
	baker.hat_color = Color(1, 1, 1)
	baker.hair = Color(0.3, 0.2, 0.15)
	baker.skin = Color(0.62, 0.45, 0.35)
	world.add_child(baker)
	baker.global_position = p + Vector3(0.8, 0, -1.4)
	baker.rotation.y = PI  # facing the counter and the shop
	baker.setup()
	baker.guarded.assign([croissant])
	main.markers["croissant"] = main._marker(croissant, Vector3(0, 0.85, 0))

func _bread_tower(p: Vector3) -> void:
	# Round loaves stacked on a board: an easy shove topples them.
	B.box(world, Vector3(1.2, 0.08, 1.0), BOARD.darkened(0.1), p + Vector3(0, 0.04, 0))
	var cols := [Color(0.85, 0.6, 0.38), Color(0.95, 0.75, 0.48), Color(0.8, 0.55, 0.35), Color(0.95, 0.78, 0.5), Color(0.9, 0.65, 0.4)]
	for i in 5:
		var l: RigidBody3D = main._prop(p + Vector3(0, 0.22 + i * 0.27, 0), 0.25)
		l.rotation.y = (i % 2) * 0.6
		B.sphere(l, 0.25, cols[i], Vector3.ZERO, Vector3(1.4, 0.5, 1.0))
		for k in 3:
			B.box(l, Vector3(0.04, 0.02, 0.3), cols[i].lightened(0.2), Vector3(-0.15 + k * 0.15, 0.11, 0))
		B.add_box_shape(l, Vector3(0.62, 0.24, 0.44), Vector3.ZERO)
		loaves.append(l)
	main.markers["bread"] = main._marker(loaves[4], Vector3(0, 0.8, 0))

func _flour_corner(p: Vector3) -> void:
	# A plump flour sack that puffs and spills when batted. Walk through the spill for
	# a trail of white paw prints.
	sack = StaticBody3D.new()
	sack.position = p + Vector3(0, 0.45, 0)
	world.add_child(sack)
	B.sphere(sack, 0.45, Color(0.95, 0.92, 0.85), Vector3(0, -0.05, 0), Vector3(1.0, 1.1, 0.85))
	B.cyl(sack, 0.12, 0.22, 0.25, Color(0.95, 0.92, 0.85), Vector3(0, 0.5, 0))
	B.cyl(sack, 0.13, 0.13, 0.05, Color(0.85, 0.55, 0.5), Vector3(0, 0.45, 0))
	B.box(sack, Vector3(0.36, 0.28, 0.02), Color(0.75, 0.82, 0.95), Vector3(0, -0.05, 0.39))
	B.add_cyl_shape(sack, 0.42, 0.95, Vector3.ZERO)
	sack.set_script(preload("res://scripts/pokeable.gd"))
	sack.add_to_group("pokeable")
	sack.poked.connect(_spill_flour)
	# More sacks to keep it company.
	B.sphere(world, 0.38, Color(0.92, 0.88, 0.8), p + Vector3(-1.0, 0.35, -0.2), Vector3(1.0, 0.95, 0.85))
	var sb := StaticBody3D.new()
	world.add_child(sb)
	B.add_cyl_shape(sb, 0.38, 0.75, p + Vector3(-1.0, 0.37, -0.2))
	main.markers["flour"] = main._marker(sack, Vector3(0, 1.3, 0))
	# The spill (hidden until the sack is batted).
	flour_patch = Node3D.new()
	flour_patch.position = p + Vector3(-1.6, 0, 2.0)
	flour_patch.visible = false
	world.add_child(flour_patch)
	B.cyl(flour_patch, 1.0, 1.0, 0.02, Color(1, 1, 1), Vector3(0, 0.05, 0), Vector3.ZERO, 18)
	for k in 5:
		var a := k * TAU / 5.0
		B.cyl(flour_patch, 0.35, 0.35, 0.02, Color(1, 1, 1), Vector3(cos(a) * 0.9, 0.05, sin(a) * 0.8), Vector3.ZERO, 10)

func _spill_flour() -> void:
	if flour_patch.visible:
		return
	flour_patch.visible = true
	flour_patch.scale = Vector3(0.05, 1, 0.05)
	flour_patch.create_tween().tween_property(flour_patch, "scale", Vector3.ONE, 0.4).set_trans(Tween.TRANS_BACK)
	Fx.dust(world, sack.global_position + Vector3(-0.4, 0.3, 0.6), 18)
	Fx.jiggle(sack, 0.6)
	Sfx.play("flap", 0.6, -2.0)
	Fx.word(world, sack.global_position + Vector3(0, 1.4, 0), "POOF!", Color(0.95, 0.95, 1.0))
	main.paws.add_splat(flour_patch.global_position, 1.3, Color(1, 1, 1))
	var area := Area3D.new()
	area.collision_mask = 4
	flour_patch.add_child(area)
	B.add_cyl_shape(area, 1.1, 1.0, Vector3(0, 0.5, 0))
	area.body_entered.connect(func(b):
		if b == main.cat and not main.done.has("flour") and main.playing:
			Fx.word(world, b.global_position + Vector3(0, 1.2, 0), "PITTER-PAT!", Color(1, 1, 1), 0.8)
			main.complete("flour")
			_startle_near(flour_patch.global_position, 8.0))
	if main.markers.has("flour") and is_instance_valid(main.markers["flour"]):
		main.markers["flour"].queue_free()
	main.markers["flour"] = main._marker(flour_patch, Vector3(0, 1.0, 0))

func _window_display(p: Vector3) -> void:
	# A sunny display shelf just inside the shop front: cakes at the ends, a cosy space
	# in the middle for the nap.
	var d := B.solid_box(world, Vector3(3.6, 0.4, 1.4), TRIM, p + Vector3(0, 0.2, 0))
	B.box(d, Vector3(3.7, 0.06, 1.5), Color(0.95, 0.7, 0.7), Vector3(0, 0.2, 0))
	for x in [-1.45, 1.45]:
		B.cyl(d, 0.22, 0.22, 0.03, Color(1, 1, 1), Vector3(x, 0.23, 0), Vector3.ZERO, 14)
		B.cyl(d, 0.18, 0.2, 0.3, Color(1.0, 0.85, 0.88), Vector3(x, 0.4, 0), Vector3.ZERO, 14)
		B.sphere(d, 0.05, Color(0.95, 0.4, 0.45), Vector3(x, 0.58, 0))
	main._nap_spot(p + Vector3(0, 0.4, 0))

func _door_bell() -> void:
	# A brass bell over the door, with a crate beside the door to hop up for it.
	shop_bell = StaticBody3D.new()
	shop_bell.position = Vector3(0, 1.6, FRONT_Z + 0.2)
	world.add_child(shop_bell)
	B.box(shop_bell, Vector3(0.06, 0.06, 0.4), Color(0.5, 0.4, 0.35), Vector3(0, 0.7, -0.15))
	B.cyl(shop_bell, 0.01, 0.01, 0.4, Color(0.5, 0.4, 0.35), Vector3(0, 0.5, 0))
	_bell = Node3D.new()
	_bell.position = Vector3(0, 0.3, 0)
	shop_bell.add_child(_bell)
	B.cyl(_bell, 0.07, 0.15, 0.22, Color(1.0, 0.82, 0.4), Vector3(0, -0.11, 0), Vector3.ZERO, 14)
	B.sphere(_bell, 0.035, Color(0.8, 0.6, 0.25), Vector3(0, -0.24, 0))
	B.add_cyl_shape(shop_bell, 0.15, 0.25, Vector3.ZERO)
	shop_bell.collision_layer = 0  # just a poke target; the cat walks under it
	shop_bell.set_script(preload("res://scripts/pokeable.gd"))
	shop_bell.add_to_group("pokeable")
	shop_bell.poked.connect(func():
		_ring_bell()
		if not main.done.has("shopbell"):
			Fx.word(world, shop_bell.global_position + Vector3(0, 1.0, 0.4), "TING!", Color(1.0, 0.85, 0.4), 1.0)
			main.complete("shopbell")
			_startle_near(shop_bell.global_position, 9.0))
	main.markers["shopbell"] = main._marker(shop_bell, Vector3(0, 1.0, 0.3))
	var crate := B.solid_box(world, Vector3(0.8, 0.6, 0.6), Color(0.8, 0.62, 0.42), Vector3(-1.1, 0.3, FRONT_Z + 0.65))
	B.box(crate, Vector3(0.82, 0.1, 0.62), Color(0.7, 0.52, 0.35), Vector3(0, 0.15, 0))
	for k in 3:
		B.sphere(crate, 0.1, [Color(1.0, 0.6, 0.55), Color(0.95, 0.85, 0.45), Color(0.6, 0.8, 0.5)][k], Vector3(-0.22 + k * 0.22, 0.33, 0))

func _ring_bell() -> void:
	_bell.rotation.z = 0.6
	Sfx.play("ding", 1.8, -3.0)
	Sfx.play("ding", 2.2, -9.0)

# ---------------------------------------------------------------- the café terrace

func _terrace() -> void:
	# Pale cobbles, planters along the edge and invisible walls round the street.
	var rng := RandomNumberGenerator.new()
	rng.seed = 8
	for i in 40:
		var p := Vector3(rng.randf_range(-10.5, 10.5), 0.01, rng.randf_range(0.5, 10.5))
		B.box(world, Vector3(rng.randf_range(0.4, 0.8), 0.015, rng.randf_range(0.3, 0.6)), COBBLE.darkened(0.1), p, Vector3(0, rng.randf_range(0, 90), 0))
	for x in range(-10, 11, 4):
		var pl := B.solid_box(world, Vector3(1.6, 0.6, 0.7), Color(0.9, 0.7, 0.6), Vector3(x, 0.3, 11.6))
		B.sphere(pl, 0.55, Color(0.45, 0.68, 0.45), Vector3(0, 0.45, 0), Vector3(1.4, 0.7, 0.8))
		for k in 3:
			B.sphere(pl, 0.1, [Color(1.0, 0.6, 0.65), Color(1, 1, 1), Color(1.0, 0.85, 0.5)][k], Vector3(-0.4 + k * 0.4, 0.75, 0.1))
	for w in [[Vector3(31, 4, 1), Vector3(0, 2, 14.0)], [Vector3(1, 4, 31), Vector3(-12.2, 2, 0)], [Vector3(1, 4, 31), Vector3(12.2, 2, 0)]]:
		var sb := StaticBody3D.new()
		sb.add_to_group("bounds")  # the camera ignores invisible walls
		world.add_child(sb)
		B.add_box_shape(sb, w[0], w[1])
	# Lamp posts along the street side.
	for x in [-9.0, 9.0]:
		var lamp := StaticBody3D.new()
		lamp.position = Vector3(x, 0, 10.6)
		world.add_child(lamp)
		B.cyl(lamp, 0.06, 0.08, 2.6, Color(0.45, 0.45, 0.5), Vector3(0, 1.3, 0))
		var bulb := B.sphere(lamp, 0.2, Color(1.0, 0.95, 0.75), Vector3(0, 2.75, 0))
		var bm: StandardMaterial3D = bulb.material_override.duplicate()
		bm.emission_enabled = true
		bm.emission = Color(1.0, 0.85, 0.45)
		bm.emission_energy_multiplier = 0.0
		bulb.material_override = bm
		bulb.add_to_group("lamp_bulb")
		B.add_cyl_shape(lamp, 0.1, 2.6, Vector3(0, 1.3, 0))

func _chair(p: Vector3, yaw: float) -> void:
	var ch := StaticBody3D.new()
	ch.position = p
	ch.rotation.y = yaw
	world.add_child(ch)
	B.box(ch, Vector3(0.5, 0.06, 0.5), Color(0.95, 0.7, 0.65), Vector3(0, 0.45, 0))
	B.box(ch, Vector3(0.5, 0.5, 0.05), Color(0.95, 0.7, 0.65), Vector3(0, 0.72, 0.23))
	for c in [Vector3(-0.2, 0.22, -0.2), Vector3(0.2, 0.22, -0.2), Vector3(-0.2, 0.22, 0.2), Vector3(0.2, 0.22, 0.2)]:
		B.box(ch, Vector3(0.04, 0.45, 0.04), Color(0.45, 0.45, 0.5), c)
	B.add_box_shape(ch, Vector3(0.5, 0.48, 0.5), Vector3(0, 0.24, 0))

func _table(p: Vector3) -> StaticBody3D:
	var t := StaticBody3D.new()
	t.position = p
	world.add_child(t)
	B.cyl(t, 0.55, 0.55, 0.05, Color(1.0, 0.98, 0.94), Vector3(0, 0.75, 0), Vector3.ZERO, 20)
	B.cyl(t, 0.04, 0.04, 0.72, Color(0.45, 0.45, 0.5), Vector3(0, 0.38, 0))
	B.cyl(t, 0.25, 0.28, 0.04, Color(0.45, 0.45, 0.5), Vector3(0, 0.02, 0))
	B.add_cyl_shape(t, 0.55, 0.78, Vector3(0, 0.39, 0))
	_chair(p + Vector3(0, 0, 0.85), 0.0)
	_chair(p + Vector3(0, 0, -0.85), PI)
	return t

func _umbrella_table(p: Vector3) -> void:
	_table(p)
	# The striped umbrella spins when batted (it's the pole the cat paws at).
	umbrella = StaticBody3D.new()
	umbrella.position = p + Vector3(0, 0.9, 0)
	world.add_child(umbrella)
	B.cyl(umbrella, 0.03, 0.03, 1.6, Color(0.95, 0.95, 0.95), Vector3(0, 0.8, 0))
	_canopy = Node3D.new()
	_canopy.position = Vector3(0, 1.6, 0)
	umbrella.add_child(_canopy)
	B.cyl(_canopy, 0.06, 1.05, 0.42, Color(0.95, 0.6, 0.6), Vector3(0, -0.15, 0), Vector3.ZERO, 8)
	for k in 8:
		var a := k * TAU / 8.0 + TAU / 16.0
		B.sphere(_canopy, 0.13, Color(1, 0.98, 0.94) if k % 2 == 0 else Color(0.95, 0.6, 0.6), Vector3(cos(a) * 0.98, -0.38, sin(a) * 0.98), Vector3(1.4, 0.5, 1.4))
	B.sphere(_canopy, 0.06, Color(0.95, 0.6, 0.6), Vector3(0, 0.08, 0))
	umbrella.collision_layer = 0  # a poke target only
	umbrella.set_script(preload("res://scripts/pokeable.gd"))
	umbrella.add_to_group("pokeable")
	umbrella.poked.connect(func():
		_spin = 14.0
		Sfx.play("flap", 1.3, -3.0)
		if not main.done.has("umbrella"):
			Fx.word(world, p + Vector3(0, 3.0, 0), "WHIRR!", Color(1.0, 0.7, 0.7), 1.0)
			main.complete("umbrella")
			_startle_near(p, 7.0))
	main.markers["umbrella"] = main._marker(world, p + Vector3(0, 3.4, 0))

func _cup_table(p: Vector3) -> void:
	_table(p)
	# A cup and saucer near the edge: hop up the chair, then onto the table.
	B.cyl(world, 0.12, 0.12, 0.015, Color(1, 1, 1), p + Vector3(-0.25, 0.79, 0.1), Vector3.ZERO, 14)
	cup = main._prop(p + Vector3(0.3, 0.86, 0.15), 0.15)
	B.cyl(cup, 0.07, 0.055, 0.12, Color(0.6, 0.78, 0.95), Vector3.ZERO, Vector3.ZERO, 12)
	B.cyl(cup, 0.065, 0.065, 0.01, Color(0.55, 0.38, 0.28), Vector3(0, 0.055, 0), Vector3.ZERO, 12)
	B.cyl(cup, 0.03, 0.03, 0.015, Color(0.6, 0.78, 0.95), Vector3(0.08, 0.0, 0), Vector3(90, 0, 0))
	B.add_cyl_shape(cup, 0.07, 0.12, Vector3.ZERO)
	main.markers["cup"] = main._marker(cup, Vector3(0, 0.75, 0))

func _plain_table(p: Vector3) -> void:
	_table(p)
	B.cyl(world, 0.1, 0.1, 0.25, Color(0.6, 0.8, 0.6), p + Vector3(0, 0.9, 0))
	B.sphere(world, 0.12, Color(1.0, 0.6, 0.65), p + Vector3(0, 1.1, 0))
