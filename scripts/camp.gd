extends Node3D
## The campsite: a fourteenth area. A clearing in the woods by a lake: a tent, a campfire
## with log benches, a canoe pulled up on the shore, a lantern on a post, a woodpile, an
## owl up a tree and a hammock strung between two trees.
##
## Tasks: sneak into the tent, sneak the marshmallow stick (the camper wants it back), hop
## into the canoe, bat the lantern so it swings and glows, meow at the owl so it hoots,
## topple the woodpile, then nap in the hammock.

const NpcScript := preload("res://scripts/npc.gd")
const TASKS := ["tent", "marshmallow", "canoe", "lantern", "owl", "firewood", "nap"]
const SPAWN := Vector3(0, 0.2, 6.5)

const GRASS := Color(0.5, 0.68, 0.44)
const DIRT := Color(0.66, 0.56, 0.44)
const LAKE := Color(0.42, 0.6, 0.72)
const BARK := Color(0.52, 0.4, 0.32)
const LEAF := Color(0.38, 0.58, 0.42)
const TENT := Color(0.86, 0.58, 0.4)
const SHORE_Z := -6.2
const OWL_TREE := Vector3(9.0, 0, -2.0)
const CAT_WALL := 8  # physics layer only the cat and the camper bump into

var main: Node
var world: Node3D
var camper: CharacterBody3D
var marshmallow: RigidBody3D
var lantern: StaticBody3D
var tent_area: Area3D
var canoe_area: Area3D
var logs: Array[RigidBody3D] = []
var _canoe: Node3D
var _owl: Node3D
var _owl_wings: Array[Node3D] = []
var _owl_awake := false
var _flames: Array[Node3D] = []
var _glow: OmniLight3D
var _swing := 0.0
var _rock := 0.0
var _t := 0.0

func build() -> void:
	world = main.world
	_ground_and_lake()
	_trees()
	_tent(Vector3(-6.0, 0, -2.0))
	_campfire(Vector3(0.0, 0, -1.0))
	_canoe_on_shore(Vector3(4.0, 0, -5.2))
	_lantern_post(Vector3(3.5, 0, 2.0))
	_woodpile(Vector3(-4.0, 0, 4.5))
	_owl_in_tree()
	_hammock(Vector3(8.0, 0, 7.0))

func after_cat(cat: CharacterBody3D) -> void:
	camper.cat = cat
	cat.collision_mask |= CAT_WALL

func chasers() -> Array:
	return [camper]

func hear_meow(pos: Vector3) -> void:
	if camper.global_position.distance_to(pos) < 4.0:
		camper.charmed()
	if Vector2(pos.x - OWL_TREE.x, pos.z - OWL_TREE.z).length() < 5.0:
		_wake_owl()
		if not main.done.has("owl") and main.playing:
			main.complete("owl")
			_startle_near(pos, 8.0)

func net_effect(id: String) -> void:
	match id:
		"owl":
			_wake_owl()
		"lantern":
			_swing_lantern()
		"canoe":
			_rock = 2.0

func _startle_near(pos: Vector3, radius: float) -> void:
	if camper.global_position.distance_to(pos) < radius:
		camper.startle(pos)

# ---------------------------------------------------------------- per frame

func _process(delta: float) -> void:
	_t += delta
	for i in _flames.size():
		_flames[i].scale = Vector3.ONE * (1.0 + sin(_t * (7.0 + i * 2.3) + i) * 0.12)
	if _swing > 0.0:
		_swing -= delta
		lantern.get_child(0).rotation.z = sin(_swing * 7.0) * 0.5 * clamp(_swing / 2.0, 0.0, 1.0)
	if _rock > 0.0:
		_rock -= delta
		_canoe.rotation.z = sin(_rock * 8.0) * 0.08 * clamp(_rock, 0.0, 1.0)
	if _owl_awake:
		for i in _owl_wings.size():
			_owl_wings[i].rotation.z = (0.2 + abs(sin(_t * 10.0)) * 0.9) * (1.0 if i == 0 else -1.0) * clamp(1.5 - (_t - float(_owl.get_meta("woke"))), 0.0, 1.0)
	if main.cat == null or not main.playing:
		return
	if not main.done.has("marshmallow") and main.cat.carrying == marshmallow and marshmallow.global_position.distance_to(marshmallow.get_meta("home_pos")) > 3.0:
		Fx.word(world, marshmallow.global_position + Vector3(0, 1.0, 0), "SQUISHY!", Color(1.0, 0.95, 0.9), 0.8)
		main.complete("marshmallow")
	if not main.done.has("firewood"):
		var moved := 0
		for l in logs:
			if l.global_position.distance_to(l.get_meta("home_pos")) > 0.5:
				moved += 1
		if moved >= 3:
			Sfx.play("clatter", 0.8)
			Fx.word(world, logs[0].global_position + Vector3(0, 1.2, 0), "CLONK!", Color(0.95, 0.8, 0.6))
			main.complete("firewood")
			_startle_near(logs[0].global_position, 8.0)

# ---------------------------------------------------------------- ground, lake and trees

func _ground_and_lake() -> void:
	B.solid_box(world, Vector3(70, 1, 40), GRASS, Vector3(0, -0.5, SHORE_Z + 20))
	B.box(world, Vector3(70, 0.03, 1.6), Color(0.78, 0.7, 0.55), Vector3(0, 0.01, SHORE_Z + 0.6))  # pebbly shore
	B.solid_box(world, Vector3(70, 1, 40), DIRT.darkened(0.2), Vector3(0, -1.2, SHORE_Z - 20))
	B.box(world, Vector3(70, 0.05, 40), LAKE, Vector3(0, -0.12, SHORE_Z - 20.1))
	# A dirt clearing round the fire.
	B.cyl(world, 4.0, 4.0, 0.02, DIRT, Vector3(0, 0.012, -0.5), Vector3.ZERO, 24)
	var rng := RandomNumberGenerator.new()
	rng.seed = 21
	for i in 16:
		var p := Vector3(rng.randf_range(-12, 12), 0.03, rng.randf_range(SHORE_Z + 0.3, SHORE_Z + 1.3))
		B.sphere(world, rng.randf_range(0.08, 0.16), Color(0.66, 0.66, 0.68), p, Vector3(1.3, 0.5, 1.0))
	for i in 10:
		var rp := Vector3(rng.randf_range(-12, 12), 0, SHORE_Z - rng.randf_range(0.3, 0.9))
		for k in 3:
			B.cyl(world, 0.02, 0.02, 0.9, Color(0.5, 0.62, 0.4), rp + Vector3(k * 0.08, 0.3, 0), Vector3(0, 0, -8 + k * 8))
	# Cat-only wall along the water; solid invisible walls round the rest.
	var lake_wall := StaticBody3D.new()
	lake_wall.collision_layer = CAT_WALL
	lake_wall.collision_mask = 0
	world.add_child(lake_wall)
	B.add_box_shape(lake_wall, Vector3(30, 2, 0.2), Vector3(0, 1, SHORE_Z - 0.2))
	for w in [[Vector3(31, 4, 1), Vector3(0, 2, 13.5)], [Vector3(1, 4, 31), Vector3(-13.5, 2, 0)], [Vector3(1, 4, 31), Vector3(13.5, 2, 0)], [Vector3(31, 4, 1), Vector3(0, 2, -13.5)]]:
		var sb := StaticBody3D.new()
		sb.add_to_group("bounds")  # the camera ignores invisible walls
		world.add_child(sb)
		B.add_box_shape(sb, w[0], w[1])
	# Hills of forest across the lake.
	for h in [[Vector3(-10, -2, -24), 7.0], [Vector3(2, -3, -26), 9.0], [Vector3(13, -2, -22), 6.0]]:
		B.sphere(world, h[1], Color(0.4, 0.58, 0.45), h[0], Vector3(1.6, 0.9, 1.0))

func _tree(p: Vector3, s: float) -> void:
	var t := StaticBody3D.new()
	t.position = p
	world.add_child(t)
	B.cyl(t, 0.18 * s, 0.24 * s, 2.4 * s, BARK, Vector3(0, 1.2 * s, 0))
	B.sphere(t, 1.3 * s, LEAF, Vector3(0, 3.0 * s, 0), Vector3(1, 1.1, 1))
	B.sphere(t, 0.9 * s, LEAF.lightened(0.06), Vector3(0.5 * s, 3.6 * s, 0.3 * s))
	B.add_cyl_shape(t, 0.3 * s, 2.4 * s, Vector3(0, 1.2 * s, 0))

func _trees() -> void:
	for p in [Vector3(-12, 0, -4), Vector3(-12.5, 0, 3), Vector3(-11, 0, 10), Vector3(-6, 0, 12.5), Vector3(12.5, 0, 3), Vector3(12, 0, 11.5), Vector3(-9.5, 0, -5.2), Vector3(1, 0, 12.8)]:
		_tree(p, 0.9 + fmod(abs(p.x * 0.37 + p.z * 0.21), 0.4))

# ---------------------------------------------------------------- tent

func _tent(p: Vector3) -> void:
	var w := 2.4
	var d := 2.8
	var h := 1.7
	var t := B.prism(world, Vector3(w, h, d), TENT, p + Vector3(0, h / 2.0, 0))
	(t.mesh as PrismMesh).left_to_right = 0.5
	# The open front: a darker doorway triangle, with the flaps tied back.
	B.prism(world, Vector3(1.3, 1.1, 0.04), TENT.darkened(0.45), p + Vector3(0, 0.55, d / 2.0 + 0.01))
	B.cyl(world, 0.03, 0.03, 0.4, BARK, p + Vector3(0, h + 0.15, d / 2.0))
	B.prism(world, Vector3(0.3, 0.2, 0.02), Color(0.55, 0.75, 0.95), p + Vector3(0.15, h + 0.28, d / 2.0), Vector3(0, 0, -90))
	var walls := StaticBody3D.new()
	walls.position = p
	world.add_child(walls)
	for s in [-1.0, 1.0]:
		B.add_box_shape(walls, Vector3(0.15, 1.0, d), Vector3(s * (w / 2.0 - 0.15), 0.5, 0))
	B.add_box_shape(walls, Vector3(w, h, 0.15), Vector3(0, h / 2.0, -d / 2.0))
	B.add_box_shape(walls, Vector3(w, 0.2, d), Vector3(0, h - 0.1, 0))
	# A sleeping bag inside.
	B.box(world, Vector3(0.8, 0.12, 1.8), Color(0.55, 0.65, 0.88), p + Vector3(0.2, 0.06, -0.3))
	tent_area = Area3D.new()
	tent_area.collision_mask = 4
	tent_area.position = p
	world.add_child(tent_area)
	B.add_box_shape(tent_area, Vector3(1.4, 0.8, d - 0.8), Vector3(0, 0.4, -0.2))
	tent_area.body_entered.connect(func(b):
		if b == main.cat and not main.done.has("tent") and main.playing:
			Sfx.play("flap", 1.0, -4.0)
			Fx.word(world, p + Vector3(0, h + 0.8, 0), "COSY!", Color(1.0, 0.85, 0.6))
			main.complete("tent")
			_startle_near(p, 8.0))
	main.markers["tent"] = main._marker(world, p + Vector3(0, h + 1.0, 0.6))

# ---------------------------------------------------------------- campfire and camper

func _campfire(p: Vector3) -> void:
	for i in 9:
		var a := i * TAU / 9.0
		B.sphere(world, 0.2, Color(0.6, 0.6, 0.64), p + Vector3(cos(a) * 0.7, 0.08, sin(a) * 0.7), Vector3(1.2, 0.7, 1.0))
	for k in 3:
		B.cyl(world, 0.08, 0.08, 0.9, BARK, p + Vector3(0, 0.12, 0), Vector3(90, k * 60, 0), 8)
	for i in 3:
		var f := Node3D.new()
		f.position = p + Vector3(cos(i * 2.1) * 0.12, 0.2, sin(i * 2.1) * 0.12)
		world.add_child(f)
		B.cyl(f, 0.0, 0.17 - i * 0.03, 0.6 - i * 0.1, [Color(1.0, 0.62, 0.35), Color(1.0, 0.78, 0.4), Color(1.0, 0.9, 0.55)][i], Vector3(0, 0.27, 0), Vector3.ZERO, 8)
		_flames.append(f)
	var block := StaticBody3D.new()
	block.position = p
	world.add_child(block)
	B.add_cyl_shape(block, 0.85, 0.6, Vector3(0, 0.3, 0))
	var glow := OmniLight3D.new()
	glow.position = p + Vector3(0, 0.8, 0)
	glow.light_color = Color(1.0, 0.75, 0.5)
	glow.light_energy = 0.3
	glow.omni_range = 4.0
	world.add_child(glow)
	# Log benches round the fire.
	for b in [[Vector3(-2.0, 0, 0.6), 60.0], [Vector3(1.9, 0, -2.2), 50.0]]:
		var bench := B.solid_box(world, Vector3(1.6, 0.4, 0.45), BARK.lightened(0.08), p + b[0] + Vector3(0, 0.2, 0), b[1])
		B.box(bench, Vector3(1.62, 0.06, 0.3), BARK.lightened(0.2), Vector3(0, 0.2, 0))
	# The marshmallow stick waiting on the near bench.
	marshmallow = main._prop(p + Vector3(-2.0, 0.47, 0.6), 0.08)
	marshmallow.rotation_degrees.y = 60.0
	marshmallow.add_to_group("grabbable")
	B.cyl(marshmallow, 0.012, 0.012, 0.7, BARK.darkened(0.2), Vector3(0, 0, 0), Vector3(0, 0, 90), 6)
	for k in 2:
		B.cyl(marshmallow, 0.05, 0.05, 0.08, Color(1.0, 0.97, 0.92), Vector3(0.28 + k * 0.09, 0, 0), Vector3(0, 0, 90), 10)
	B.add_box_shape(marshmallow, Vector3(0.72, 0.08, 0.1), Vector3.ZERO)
	marshmallow.set_meta("hold_offset", Vector3(0, -0.04, -0.15))
	Fx.accent(marshmallow)
	main.markers["marshmallow"] = main._marker(marshmallow, Vector3(0, 0.8, 0))
	camper = NpcScript.new()
	camper.main = main
	camper.shirt = Color(0.55, 0.65, 0.5)
	camper.pants = Color(0.45, 0.42, 0.4)
	camper.hat = "beanie"
	camper.hat_color = Color(0.95, 0.7, 0.4)
	camper.hair = Color(0.2, 0.15, 0.12)
	camper.skin = Color(0.82, 0.62, 0.5)
	world.add_child(camper)
	camper.global_position = p + Vector3(-0.6, 0, 1.9)
	camper.rotation.y = -0.4  # warming hands at the fire
	camper.setup()
	camper.collision_mask |= CAT_WALL
	camper.guarded.assign([marshmallow])

# ---------------------------------------------------------------- canoe

func _canoe_on_shore(p: Vector3) -> void:
	_canoe = Node3D.new()
	_canoe.position = p
	_canoe.rotation.y = 0.25
	world.add_child(_canoe)
	var red := Color(0.85, 0.48, 0.42)
	B.box(_canoe, Vector3(2.8, 0.12, 0.8), red.darkened(0.1), Vector3(0, 0.1, 0))
	for s in [-1.0, 1.0]:
		B.box(_canoe, Vector3(2.6, 0.32, 0.08), red, Vector3(0, 0.28, 0.38 * s))
		B.prism(_canoe, Vector3(0.5, 0.36, 0.84), red, Vector3(1.5 * s, 0.26, 0), Vector3(0, 0, -90 * s))
	B.box(_canoe, Vector3(0.25, 0.05, 0.78), Color(0.75, 0.6, 0.45), Vector3(-0.5, 0.36, 0))  # seats
	B.box(_canoe, Vector3(0.25, 0.05, 0.78), Color(0.75, 0.6, 0.45), Vector3(0.6, 0.36, 0))
	B.box(_canoe, Vector3(1.4, 0.04, 0.14), Color(0.75, 0.6, 0.45), Vector3(0.1, 0.42, 0.6), Vector3(0, 20, 0))  # paddle
	var hull := StaticBody3D.new()
	_canoe.add_child(hull)
	B.add_box_shape(hull, Vector3(2.8, 0.16, 0.8), Vector3(0, 0.08, 0))
	for s in [-1.0, 1.0]:
		B.add_box_shape(hull, Vector3(2.6, 0.32, 0.08), Vector3(0, 0.28, 0.38 * s))
	canoe_area = Area3D.new()
	canoe_area.collision_mask = 4
	_canoe.add_child(canoe_area)
	B.add_box_shape(canoe_area, Vector3(2.2, 0.6, 0.6), Vector3(0, 0.45, 0))
	canoe_area.body_entered.connect(func(b):
		if b == main.cat and main.playing:
			_rock = 2.0
			if not main.done.has("canoe"):
				Sfx.play("splash", 1.2, -6.0)
				Fx.word(world, b.global_position + Vector3(0, 1.3, 0), "AHOY!", Color(0.75, 0.88, 1.0))
				main.complete("canoe")
				_startle_near(p, 8.0))
	main.markers["canoe"] = main._marker(_canoe, Vector3(0, 1.2, 0))

# ---------------------------------------------------------------- lantern

func _lantern_post(p: Vector3) -> void:
	B.solid_box(world, Vector3(0.12, 1.9, 0.12), BARK, p + Vector3(0, 0.95, 0))
	B.box(world, Vector3(0.6, 0.08, 0.08), BARK, p + Vector3(0.25, 1.85, 0))
	lantern = StaticBody3D.new()
	lantern.position = p + Vector3(0.5, 1.2, 0)  # low enough to bat from the ground
	world.add_child(lantern)
	var swing := Node3D.new()  # pivots at the hook
	swing.position = Vector3(0, 0.6, 0)
	lantern.add_child(swing)
	B.cyl(swing, 0.008, 0.008, 0.35, Color(0.3, 0.3, 0.34), Vector3(0, -0.17, 0))
	B.box(swing, Vector3(0.22, 0.04, 0.22), Color(0.3, 0.3, 0.34), Vector3(0, -0.37, 0))
	B.box(swing, Vector3(0.18, 0.26, 0.18), Color(1.0, 0.92, 0.7), Vector3(0, -0.52, 0))
	B.box(swing, Vector3(0.22, 0.04, 0.22), Color(0.3, 0.3, 0.34), Vector3(0, -0.67, 0))
	_glow = OmniLight3D.new()
	_glow.position = Vector3(0, -0.52, 0)
	_glow.light_color = Color(1.0, 0.85, 0.55)
	_glow.light_energy = 0.0
	_glow.omni_range = 3.0
	swing.add_child(_glow)
	lantern.collision_layer = 0
	lantern.set_script(preload("res://scripts/pokeable.gd"))
	lantern.add_to_group("pokeable")
	lantern.poked.connect(func():
		_swing_lantern()
		if not main.done.has("lantern"):
			Fx.word(world, lantern.global_position + Vector3(0, 0.6, 0), "GLOW!", Color(1.0, 0.9, 0.6), 1.0)
			main.complete("lantern")
			_startle_near(lantern.global_position, 8.0))
	main.markers["lantern"] = main._marker(lantern, Vector3(0, 1.1, 0))

func _swing_lantern() -> void:
	_swing = 2.5
	Sfx.play("ding", 0.7, -8.0)
	_glow.light_energy = 0.5

# ---------------------------------------------------------------- woodpile

func _woodpile(p: Vector3) -> void:
	var rows := [[3, 0.0], [2, 1.0], [1, 2.0]]
	var r := 0.16
	for row in rows:
		var n: int = row[0]
		var level: float = row[1]
		for i in n:
			var x := (i - (n - 1) / 2.0) * r * 2.1
			var l: RigidBody3D = main._prop(p + Vector3(x, r + level * r * 1.8, 0), 0.3)
			B.cyl(l, r, r, 0.8, BARK.lightened(0.08), Vector3.ZERO, Vector3(90, 0, 0), 10)
			B.cyl(l, r * 0.8, r * 0.8, 0.81, Color(0.85, 0.72, 0.55), Vector3.ZERO, Vector3(90, 0, 0), 10)
			var sh := CylinderShape3D.new()
			sh.radius = r
			sh.height = 0.8
			var cs := CollisionShape3D.new()
			cs.shape = sh
			cs.rotation_degrees = Vector3(90, 0, 0)
			l.add_child(cs)
			l.sleeping = true
			logs.append(l)
	# Stakes at each end of the bottom row keep the pile from rolling apart by itself.
	for sx in [-1.0, 1.0]:
		for sz in [-0.3, 0.3]:
			B.solid_box(world, Vector3(0.06, 0.55, 0.06), BARK.darkened(0.2), p + Vector3(sx * (r * 3.1 + 0.05), 0.27, sz))
	# A chopping stump.
	B.cyl(world, 0.3, 0.34, 0.45, BARK, p + Vector3(1.3, 0.22, 0.4), Vector3.ZERO, 12)
	B.cyl(world, 0.28, 0.28, 0.01, Color(0.85, 0.72, 0.55), p + Vector3(1.3, 0.455, 0.4), Vector3.ZERO, 12)
	main.markers["firewood"] = main._marker(world, p + Vector3(0, 1.3, 0))

# ---------------------------------------------------------------- owl

func _owl_in_tree() -> void:
	_tree(OWL_TREE, 1.3)
	B.cyl(world, 0.06, 0.08, 1.4, BARK, OWL_TREE + Vector3(-0.7, 2.6, 0.2), Vector3(0, 0, 70))  # branch
	_owl = Node3D.new()
	_owl.position = OWL_TREE + Vector3(-1.1, 2.95, 0.25)
	world.add_child(_owl)
	var brown := Color(0.62, 0.5, 0.4)
	B.sphere(_owl, 0.22, brown, Vector3(0, 0, 0), Vector3(1, 1.25, 0.9))
	B.sphere(_owl, 0.15, brown.lightened(0.25), Vector3(0, -0.04, 0.12), Vector3(1, 1.2, 0.5))
	B.sphere(_owl, 0.17, brown, Vector3(0, 0.3, 0))
	for s in [-1.0, 1.0]:
		B.sphere(_owl, 0.065, Color(1.0, 0.95, 0.85), Vector3(0.07 * s, 0.33, 0.13))
		var lid := B.sphere(_owl, 0.068, brown, Vector3(0.07 * s, 0.34, 0.135), Vector3(1, 0.6, 1))  # sleepy eyelids
		lid.set_meta("lid", true)
		B.prism(_owl, Vector3(0.06, 0.08, 0.02), brown.darkened(0.15), Vector3(0.11 * s, 0.47, 0))  # ear tufts
		var wing := Node3D.new()
		wing.position = Vector3(0.2 * s, 0.1, 0)
		_owl.add_child(wing)
		B.sphere(wing, 0.12, brown.darkened(0.1), Vector3(0.04 * s, -0.08, 0), Vector3(0.5, 1.4, 0.9))
		_owl_wings.append(wing)
	B.prism(_owl, Vector3(0.05, 0.06, 0.03), Color(0.95, 0.75, 0.35), Vector3(0, 0.26, 0.17), Vector3(0, 0, 180))
	main.markers["owl"] = main._marker(world, OWL_TREE + Vector3(-1.1, 1.6, 0.9))

func _wake_owl() -> void:
	if _owl_awake:
		return
	_owl_awake = true
	_owl.set_meta("woke", _t)
	for c in _owl.get_children():
		if c.has_meta("lid"):
			c.visible = false
			var ink := B.sphere(_owl, 0.03, Color(0.12, 0.1, 0.1), c.position + Vector3(0, -0.01, 0.06))
			ink.scale = Vector3.ONE
	Sfx.play("hoot", 1.0)
	Fx.word(world, _owl.global_position + Vector3(0, 0.9, 0), "HOO HOO!", Color(0.95, 0.85, 0.65), 1.0)

# ---------------------------------------------------------------- hammock nap

func _hammock(p: Vector3) -> void:
	for x in [-1.8, 1.8]:
		_tree(p + Vector3(x, 0, 0), 0.8)
	var cloth := Color(0.95, 0.75, 0.55)
	for k in 7:
		var u := (k - 3) / 3.0
		B.box(world, Vector3(0.42, 0.04, 0.9), cloth if k % 2 == 0 else cloth.lightened(0.15), p + Vector3(u * 1.2, 0.8 - (1.0 - u * u) * 0.25, 0), Vector3(0, 0, -u * 18))
	for s in [-1.0, 1.0]:
		B.box(world, Vector3(0.35, 0.02, 0.02), Color(0.9, 0.88, 0.82), p + Vector3(s * 1.55, 0.95, 0), Vector3(0, 0, s * 30))
	var seat := StaticBody3D.new()
	world.add_child(seat)
	B.add_box_shape(seat, Vector3(2.2, 0.1, 0.9), p + Vector3(0, 0.5, 0))
	main._nap_spot(p + Vector3(0, 0.56, 0))
