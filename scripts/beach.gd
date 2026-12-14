extends Node3D
## The beach: a ninth area. Soft sand, gentle waves, a lifeguard hut, beach towels, a
## rock pool with crabs and an ice-cream van, in sunny pale colours.
##
## Tasks: squash the sandcastle, sneak a flip-flop off the towel (the sunbather wants it
## back), bump the beach ball off the towel, honk the ice-cream van's horn, send the crabs
## scuttling into their rock pool, dig in the soft sand (three paws) to find a shell,
## then nap on the towel under the parasol.

const NpcScript := preload("res://scripts/npc.gd")
const TASKS := ["castle", "flipflop", "beachball", "vanhorn", "crabs", "dig", "nap"]
const SPAWN := Vector3(0, 0.2, 6)

const SAND := Color(0.84, 0.72, 0.52)
const WET := Color(0.74, 0.62, 0.47)
const SEA := Color(0.42, 0.66, 0.8)
const SHORE_Z := -8.0
const POOL := Vector3(-8.5, 0, -4.5)
const CAT_WALL := 8  # physics layer only the cat and the sunbather bump into

var main: Node
var world: Node3D
var sunbather: CharacterBody3D
var flipflop: RigidBody3D
var beachball: RigidBody3D
var castle: Node3D
var horn: StaticBody3D
var mound: StaticBody3D
var crabs: Array[Node3D] = []
var _crab_home: Array[Vector3] = []
var _crabs_hidden := false
var _digs := 0
var _waves: Array[Node3D] = []
var _t := 0.0

func build() -> void:
	world = main.world
	_sand_and_sea()
	_lifeguard_hut(Vector3(9.5, 0, -4.0))
	_sunbather_towels(Vector3(-4.5, 0, 1.5))
	_sandcastle(Vector3(2.0, 0, -3.5))
	_van(Vector3(8.0, 0, 5.0))
	_rock_pool()
	_dig_mound(Vector3(5.0, 0, -6.0))
	_parasol_nap(Vector3(-7.0, 0, 8.0))

func after_cat(cat: CharacterBody3D) -> void:
	sunbather.cat = cat
	cat.collision_mask |= CAT_WALL
	main.paws.ground_col = Color(0.66, 0.54, 0.38, 0.55)  # little prints in the sand

func chasers() -> Array:
	return [sunbather]

func hear_meow(pos: Vector3) -> void:
	if sunbather.global_position.distance_to(pos) < 4.0:
		sunbather.charmed()
	if pos.distance_to(POOL) < 4.0:
		_hide_crabs()

func net_effect(id: String) -> void:
	match id:
		"castle":
			_squash_castle()
		"crabs":
			_hide_crabs()
		"vanhorn":
			_honk()
		"dig":
			_digs = 2
			_dig()

func _startle_near(pos: Vector3, radius: float) -> void:
	if sunbather.global_position.distance_to(pos) < radius:
		sunbather.startle(pos)

# ---------------------------------------------------------------- per frame

func _process(delta: float) -> void:
	_t += delta
	for i in _waves.size():
		_waves[i].position.z = SHORE_Z - 0.6 + sin(_t * 0.8 + i * 0.7) * 0.35
	_update_crabs(delta)
	if main.cat == null or not main.playing:
		return
	if not main.done.has("flipflop") and main.cat.carrying == flipflop and flipflop.global_position.distance_to(flipflop.get_meta("home_pos")) > 3.0:
		Fx.word(world, flipflop.global_position + Vector3(0, 1.0, 0), "FLIP FLOP!", Color(1.0, 0.7, 0.6), 0.8)
		main.complete("flipflop")
	if not main.done.has("beachball") and beachball.global_position.distance_to(beachball.get_meta("home_pos")) > 2.5 and main.cat.carrying != beachball:
		Sfx.play("boing", 1.0)
		Fx.word(world, beachball.global_position + Vector3(0, 1.2, 0), "BOING!", Color(0.6, 0.8, 1.0))
		main.complete("beachball")
		_startle_near(beachball.global_position, 8.0)
	if not _crabs_hidden and main.cat.global_position.distance_to(POOL) < 3.2:
		_hide_crabs()

# ---------------------------------------------------------------- sand and sea

func _sand_and_sea() -> void:
	B.solid_box(world, Vector3(70, 1, 40), SAND, Vector3(0, -0.5, SHORE_Z + 20))
	B.box(world, Vector3(70, 0.02, 2.0), WET, Vector3(0, 0.005, SHORE_Z + 1.0))
	B.solid_box(world, Vector3(70, 1, 40), WET.darkened(0.1), Vector3(0, -1.0, SHORE_Z - 20))
	B.box(world, Vector3(70, 0.05, 40), SEA, Vector3(0, -0.12, SHORE_Z - 20.2))
	for i in 6:
		var w := Node3D.new()
		w.position = Vector3(-12.5 + i * 5.0, 0.0, SHORE_Z - 0.6)
		world.add_child(w)
		B.box(w, Vector3(4.2, 0.03, 0.25), Color(0.95, 0.97, 1.0), Vector3.ZERO)
		_waves.append(w)
	# Shells and pebbles dotted about.
	var rng := RandomNumberGenerator.new()
	rng.seed = 31
	for i in 22:
		var p := Vector3(rng.randf_range(-12, 12), 0.03, rng.randf_range(SHORE_Z + 0.5, 12))
		if rng.randf() < 0.5:
			B.sphere(world, 0.07, [Color(1.0, 0.85, 0.85), Color(1, 1, 0.95), Color(0.95, 0.85, 0.7)][i % 3], p, Vector3(1.2, 0.4, 1.0))
		else:
			B.sphere(world, 0.09, Color(0.7, 0.7, 0.72), p, Vector3(1.3, 0.5, 1.0))
	# Cat-only wall along the water; solid invisible walls round the rest.
	var sea_wall := StaticBody3D.new()
	sea_wall.collision_layer = CAT_WALL
	sea_wall.collision_mask = 0
	world.add_child(sea_wall)
	B.add_box_shape(sea_wall, Vector3(30, 2, 0.2), Vector3(0, 1, SHORE_Z - 0.2))
	for w in [[Vector3(31, 4, 1), Vector3(0, 2, 14.0)], [Vector3(1, 4, 31), Vector3(-13.5, 2, 0)], [Vector3(1, 4, 31), Vector3(13.5, 2, 0)], [Vector3(31, 4, 1), Vector3(0, 2, -14.0)]]:
		var sb := StaticBody3D.new()
		sb.add_to_group("bounds")  # the camera ignores invisible walls
		world.add_child(sb)
		B.add_box_shape(sb, w[0], w[1])
	# Dunes with tufts of grass along the back.
	for x in range(-12, 13, 4):
		B.sphere(world, 2.2, SAND.darkened(0.04), Vector3(x, -1.2, 13.5), Vector3(1.3, 0.8, 0.8))
		for k in 3:
			B.cyl(world, 0.02, 0.02, 0.5, Color(0.55, 0.7, 0.45), Vector3(x - 0.4 + k * 0.4, 0.4, 12.3), Vector3(0, 0, -12 + k * 12))

func _lifeguard_hut(p: Vector3) -> void:
	# A little striped hut on stilts (just to look at), with a ladder.
	for x in [-0.8, 0.8]:
		for z in [-0.8, 0.8]:
			B.cyl(world, 0.07, 0.07, 1.8, Color(0.85, 0.8, 0.72), p + Vector3(x, 0.9, z))
	var hut := B.solid_box(world, Vector3(2.0, 1.6, 2.0), Color(1, 1, 1), p + Vector3(0, 2.6, 0))
	for k in 3:
		B.box(hut, Vector3(2.02, 0.25, 2.02), Color(0.95, 0.55, 0.5), Vector3(0, -0.5 + k * 0.5, 0))
	B.prism(hut, Vector3(2.4, 0.8, 2.4), Color(0.95, 0.55, 0.5), Vector3(0, 1.2, 0))
	B.box(hut, Vector3(1.0, 0.6, 0.05), Color(0.6, 0.82, 0.95), Vector3(0, 0.2, 1.01))
	var legs := StaticBody3D.new()
	world.add_child(legs)
	B.add_box_shape(legs, Vector3(1.8, 1.8, 1.8), p + Vector3(0, 0.9, 0))

# ---------------------------------------------------------------- towels and sunbather

func _towel(p: Vector3, col: Color, yaw: float) -> void:
	var t := Node3D.new()
	t.position = p
	t.rotation.y = yaw
	world.add_child(t)
	B.box(t, Vector3(1.0, 0.02, 2.0), col, Vector3(0, 0.02, 0))
	for k in 3:
		B.box(t, Vector3(1.0, 0.025, 0.2), Color(1, 1, 1), Vector3(0, 0.022, -0.6 + k * 0.6))

func _sunbather_towels(p: Vector3) -> void:
	_towel(p, Color(0.55, 0.75, 0.95), 0.0)
	_towel(p + Vector3(1.6, 0, 0.3), Color(0.95, 0.65, 0.7), 0.15)
	# A cool box, sun cream and the flip-flops.
	var cool := B.solid_box(world, Vector3(0.7, 0.5, 0.45), Color(0.4, 0.7, 0.9), p + Vector3(-1.1, 0.25, -0.6))
	B.box(cool, Vector3(0.72, 0.1, 0.47), Color(1, 1, 1), Vector3(0, 0.22, 0))
	B.cyl(world, 0.05, 0.05, 0.18, Color(1.0, 0.85, 0.4), p + Vector3(0.3, 0.1, 0.7))
	B.box(world, Vector3(0.12, 0.03, 0.3), Color(1.0, 0.55, 0.5), p + Vector3(0.45, 0.03, -0.75), Vector3(0, 20, 0))  # the other flip-flop
	flipflop = main._prop(p + Vector3(0.2, 0.08, -0.8), 0.1)
	flipflop.add_to_group("grabbable")
	B.box(flipflop, Vector3(0.12, 0.03, 0.3), Color(1.0, 0.55, 0.5), Vector3.ZERO)
	B.box(flipflop, Vector3(0.1, 0.02, 0.02), Color(1, 1, 1), Vector3(0, 0.03, -0.05), Vector3(30, 0, 0))
	B.add_box_shape(flipflop, Vector3(0.14, 0.06, 0.32), Vector3.ZERO)
	flipflop.set_meta("hold_offset", Vector3(0, -0.04, -0.12))
	Fx.accent(flipflop)
	main.markers["flipflop"] = main._marker(flipflop, Vector3(0, 0.7, 0))
	beachball = main._prop(p + Vector3(1.6, 0.4, 0.5), 0.25)
	beachball.physics_material_override.bounce = 0.5
	B.sphere(beachball, 0.35, Color(1, 1, 1), Vector3.ZERO)
	for k in 3:
		B.cyl(beachball, 0.355, 0.355, 0.12, [Color(1.0, 0.55, 0.5), Color(0.5, 0.75, 1.0), Color(1.0, 0.85, 0.4)][k], Vector3.ZERO, Vector3(0, k * 60, 90), 18)
	var sh := SphereShape3D.new()
	sh.radius = 0.35
	var cs := CollisionShape3D.new()
	cs.shape = sh
	beachball.add_child(cs)
	main.markers["beachball"] = main._marker(beachball, Vector3(0, 1.0, 0))
	sunbather = NpcScript.new()
	sunbather.main = main
	sunbather.shirt = Color(0.95, 0.85, 0.45)
	sunbather.pants = Color(0.45, 0.65, 0.85)
	sunbather.hat = "straw"
	sunbather.hat_color = Color(0.95, 0.9, 0.75)
	sunbather.hair = Color(0.2, 0.15, 0.12)
	sunbather.skin = Color(0.55, 0.38, 0.28)
	world.add_child(sunbather)
	sunbather.global_position = p + Vector3(-0.6, 0, 1.6)
	sunbather.rotation.y = 0.3
	sunbather.setup()
	sunbather.collision_mask |= CAT_WALL
	sunbather.guarded.assign([flipflop])

# ---------------------------------------------------------------- sandcastle

func _sandcastle(p: Vector3) -> void:
	castle = Node3D.new()
	castle.position = p
	world.add_child(castle)
	var c := SAND.darkened(0.08)
	B.box(castle, Vector3(1.4, 0.35, 1.4), c, Vector3(0, 0.17, 0))
	for x in [-0.55, 0.55]:
		for z in [-0.55, 0.55]:
			B.cyl(castle, 0.2, 0.24, 0.7, c, Vector3(x, 0.35, z), Vector3.ZERO, 10)
			B.cyl(castle, 0.02, 0.24, 0.18, c, Vector3(x, 0.79, z), Vector3.ZERO, 10)
	B.cyl(castle, 0.3, 0.35, 0.9, c, Vector3(0, 0.6, 0), Vector3.ZERO, 12)
	B.cyl(castle, 0.01, 0.01, 0.4, Color(0.6, 0.5, 0.4), Vector3(0, 1.25, 0))
	B.box(castle, Vector3(0.25, 0.15, 0.02), Color(1.0, 0.55, 0.5), Vector3(0.13, 1.38, 0))
	B.sphere(castle, 0.06, Color(1.0, 0.85, 0.85), Vector3(0.3, 0.4, 0.72), Vector3(1, 0.5, 1))
	# A bucket and spade beside it.
	B.cyl(world, 0.15, 0.12, 0.25, Color(0.45, 0.7, 0.95), p + Vector3(1.2, 0.12, 0.4))
	B.box(world, Vector3(0.08, 0.02, 0.5), Color(1.0, 0.8, 0.4), p + Vector3(1.1, 0.03, -0.4), Vector3(0, 30, 0))
	var area := Area3D.new()
	area.collision_mask = 4
	castle.add_child(area)
	B.add_box_shape(area, Vector3(1.4, 1.0, 1.4), Vector3(0, 0.5, 0))
	area.body_entered.connect(func(b):
		if b == main.cat:
			_squash_castle())
	main.markers["castle"] = main._marker(castle, Vector3(0, 1.9, 0))

func _squash_castle() -> void:
	if castle.has_meta("squashed"):
		return
	castle.set_meta("squashed", true)
	var tw := castle.create_tween()
	tw.tween_property(castle, "scale", Vector3(1.3, 0.25, 1.3), 0.25).set_trans(Tween.TRANS_BACK)
	Fx.dust(world, castle.global_position + Vector3(0, 0.3, 0), 14)
	Sfx.play("splash", 0.6, -4.0)
	Fx.word(world, castle.global_position + Vector3(0, 1.4, 0), "SQUISH!", Color(1.0, 0.85, 0.5))
	if not main.done.has("castle"):
		main.complete("castle")
		_startle_near(castle.global_position, 8.0)

# ---------------------------------------------------------------- ice-cream van

func _van(p: Vector3) -> void:
	var van := B.solid_box(world, Vector3(2.2, 2.0, 4.0), Color(0.96, 0.86, 0.8), p + Vector3(0, 1.15, 0))
	B.box(van, Vector3(2.22, 0.5, 4.02), Color(0.95, 0.65, 0.72), Vector3(0, -0.65, 0))
	B.box(van, Vector3(2.22, 0.15, 4.02), Color(0.6, 0.8, 0.95), Vector3(0, 0.6, 0))
	B.box(van, Vector3(0.05, 0.8, 1.6), Color(0.35, 0.3, 0.3), Vector3(-1.11, 0.1, 0.3))  # serving hatch
	B.box(van, Vector3(0.3, 0.06, 1.7), Color(1, 1, 1), Vector3(-1.25, -0.3, 0.3))
	B.box(van, Vector3(2.0, 0.8, 0.05), Color(0.6, 0.82, 0.95), Vector3(0, 0.3, -2.01))  # windscreen
	# A big cone on the roof.
	B.cyl(van, 0.3, 0.02, 0.7, Color(0.9, 0.7, 0.45), Vector3(0, 1.35, 0.6), Vector3(180, 0, 0), 12)
	B.sphere(van, 0.32, Color(1.0, 0.8, 0.85), Vector3(0, 1.75, 0.6))
	for x in [-0.9, 0.9]:
		for z in [-1.3, 1.3]:
			B.cyl(world, 0.35, 0.35, 0.25, Color(0.3, 0.3, 0.35), p + Vector3(x * 1.13, 0.35, z), Vector3(0, 0, 90), 14)
	# The horn button on the front bumper: bat it.
	horn = StaticBody3D.new()
	horn.position = p + Vector3(0, 0.45, -2.15)
	world.add_child(horn)
	B.box(horn, Vector3(2.0, 0.2, 0.2), Color(0.85, 0.85, 0.88), Vector3.ZERO)
	B.cyl(horn, 0.1, 0.1, 0.06, Color(1.0, 0.75, 0.4), Vector3(0.5, 0.0, -0.11), Vector3(90, 0, 0), 12)
	B.add_box_shape(horn, Vector3(2.0, 0.2, 0.2), Vector3.ZERO)
	horn.set_script(preload("res://scripts/pokeable.gd"))
	horn.add_to_group("pokeable")
	horn.poked.connect(func():
		_honk()
		if not main.done.has("vanhorn"):
			Fx.word(world, horn.global_position + Vector3(0, 1.6, 0), "PARP PARP!", Color(1.0, 0.75, 0.8), 1.0)
			main.complete("vanhorn")
			_startle_near(horn.global_position, 9.0))
	main.markers["vanhorn"] = main._marker(horn, Vector3(0, 1.2, 0))

func _honk() -> void:
	Sfx.play("boing", 0.5, -2.0)
	Sfx.play("ding", 0.75, -6.0)
	Fx.jiggle(horn, 0.4)

# ---------------------------------------------------------------- rock pool and crabs

func _rock_pool() -> void:
	B.cyl(world, 1.8, 1.8, 0.04, Color(0.45, 0.66, 0.78), POOL + Vector3(0, 0.03, 0), Vector3.ZERO, 18)
	for i in 9:
		var a := i * TAU / 9.0
		var r := 0.3 + (i % 3) * 0.08
		var rp := POOL + Vector3(cos(a) * 2.0, r * 0.4, sin(a) * 2.0)
		B.sphere(world, r, Color(0.66, 0.66, 0.68), rp, Vector3(1.3, 0.7, 1.0))
	B.sphere(world, 0.15, Color(1.0, 0.6, 0.55), POOL + Vector3(0.5, 0.06, 0.3), Vector3(1, 0.3, 1))  # a starfish
	for i in 3:
		var home := POOL + Vector3(2.6 + i * 0.7, 0, -0.8 + i * 0.9)
		var crab := Node3D.new()
		crab.position = home
		world.add_child(crab)
		var red := Color(0.95, 0.5, 0.42)
		B.sphere(crab, 0.16, red, Vector3(0, 0.1, 0), Vector3(1.4, 0.6, 1.0))
		for s in [-1.0, 1.0]:
			B.sphere(crab, 0.07, red, Vector3(0.24 * s, 0.12, -0.12))
			B.cyl(crab, 0.012, 0.012, 0.1, red, Vector3(0.05 * s, 0.2, -0.08))
			B.sphere(crab, 0.025, Color(0.1, 0.1, 0.12), Vector3(0.05 * s, 0.25, -0.08))
			for k in 3:
				B.cyl(crab, 0.012, 0.012, 0.16, red, Vector3(0.2 * s, 0.06, -0.04 + k * 0.08), Vector3(0, 0, 60 * s))
		crabs.append(crab)
		_crab_home.append(home)
	main.markers["crabs"] = main._marker(world, POOL + Vector3(3.3, 1.2, 0))

func _update_crabs(delta: float) -> void:
	for i in crabs.size():
		var c := crabs[i]
		if _crabs_hidden:
			var into := POOL + Vector3(cos(i * 2.1) * 0.6, -0.25, sin(i * 2.1) * 0.6)
			c.position = c.position.move_toward(into, delta * 3.0)
		else:
			# Pottering sideways back and forth.
			c.position = _crab_home[i] + Vector3(sin(_t * 1.3 + i * 2.0) * 0.5, 0, 0)

func _hide_crabs() -> void:
	if _crabs_hidden:
		return
	_crabs_hidden = true
	Sfx.play("pop", 1.6)
	Sfx.play("splash", 1.4, -8.0)
	Fx.word(world, POOL + Vector3(2.5, 1.2, 0), "SCUTTLE!", Color(1.0, 0.65, 0.55))
	if not main.done.has("crabs"):
		main.complete("crabs")
		_startle_near(POOL, 8.0)

# ---------------------------------------------------------------- digging

func _dig_mound(p: Vector3) -> void:
	mound = StaticBody3D.new()
	mound.position = p + Vector3(0, 0.15, 0)
	world.add_child(mound)
	B.sphere(mound, 0.7, SAND.darkened(0.03), Vector3(0, -0.1, 0), Vector3(1.0, 0.35, 1.0))
	B.add_cyl_shape(mound, 0.3, 0.2, Vector3(0, 0, 0))
	mound.collision_layer = 0  # a poke target only; the cat can stand on it
	mound.set_script(preload("res://scripts/pokeable.gd"))
	mound.add_to_group("pokeable")
	mound.poked.connect(_dig)
	main.markers["dig"] = main._marker(mound, Vector3(0, 1.0, 0))

func _dig() -> void:
	if main.done.has("dig"):
		return
	_digs += 1
	Fx.dust(world, mound.global_position + Vector3(0, 0.2, 0), 8)
	Sfx.play("flap", 1.5, -6.0)
	Fx.word(world, mound.global_position + Vector3(0.4, 1.0, 0), "DIG!", Color(1.0, 0.85, 0.55), 0.7)
	B.sphere(world, 0.2, SAND.darkened(0.12), mound.global_position + Vector3(0.6 + _digs * 0.15, -0.1, 0.4), Vector3(1, 0.4, 1))
	if _digs >= 3:
		B.cyl(world, 0.45, 0.45, 0.02, SAND.darkened(0.25), mound.global_position + Vector3(0, -0.12, 0), Vector3.ZERO, 14)
		var shell := B.sphere(world, 0.12, Color(1.0, 0.8, 0.85), mound.global_position + Vector3(0, 0.1, 0), Vector3(1.2, 0.5, 1.0))
		shell.create_tween().tween_property(shell, "position:y", shell.position.y + 0.4, 0.5).set_trans(Tween.TRANS_BACK)
		Fx.word(world, mound.global_position + Vector3(0, 1.6, 0), "A SHELL!", Color(1.0, 0.75, 0.8), 1.0)
		main.complete("dig")
		_startle_near(mound.global_position, 8.0)

# ---------------------------------------------------------------- nap spot

func _parasol_nap(p: Vector3) -> void:
	_towel(p, Color(0.95, 0.85, 0.5), 0.4)
	B.cyl(world, 0.03, 0.03, 2.4, Color(0.95, 0.95, 0.95), p + Vector3(0.9, 1.2, 0))
	B.cyl(world, 0.06, 1.4, 0.45, Color(0.6, 0.8, 0.95), p + Vector3(0.9, 2.3, 0), Vector3.ZERO, 8)
	for k in 8:
		var a := k * TAU / 8.0 + TAU / 16.0
		B.sphere(world, 0.15, Color(1, 1, 1) if k % 2 == 0 else Color(0.6, 0.8, 0.95), p + Vector3(0.9 + cos(a) * 1.3, 2.08, sin(a) * 1.3), Vector3(1.4, 0.5, 1.4))
	main._nap_spot(p)
