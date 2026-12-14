extends Node3D
## The harbour: a sixth area. A stone quay with sheds and stacked fishing gear, a long
## wooden jetty out over calm water, a little moored fishing boat and a flock of gulls.
##
## Tasks: tip over the bait bucket on the jetty, hop aboard and ring the boat's bell,
## scatter the gulls, sneak the fisher's spare cap off the barrel (they want it back),
## topple the stack of lobster pots, push the float off the jetty into the sea, then nap
## on the warm coil of rope at the end of the jetty.

const NpcScript := preload("res://scripts/npc.gd")
const GullScript := preload("res://scripts/gulls.gd")
const TASKS := ["bucket", "boatbell", "gulls", "cap", "pots", "buoy", "nap"]
const SPAWN := Vector3(0, 0.2, 6.5)

const STONE := Color(0.78, 0.76, 0.72)
const STONE2 := Color(0.7, 0.68, 0.65)
const PLANK := Color(0.72, 0.56, 0.42)
const PLANK2 := Color(0.65, 0.5, 0.38)
const SEA := Color(0.38, 0.6, 0.76)
const QUAY_Z := -2.0  # where the land ends and the water begins
const JETTY_END := -13.0
const WATER_Y := -0.4
const CAT_WALL := 8  # physics layer only the cat and the fisher bump into

var main: Node
var world: Node3D
var fisher: CharacterBody3D
var bucket: RigidBody3D
var cap: RigidBody3D
var buoy: RigidBody3D
var pots: Array[RigidBody3D] = []
var gulls: Node3D
var bell_post: StaticBody3D
var _bell: Node3D
var _boat: Node3D
var _sardines: Array[Node3D] = []
var _t := 0.0

func build() -> void:
	world = main.world
	_land_and_sea()
	_jetty()
	_boat_at(Vector3(2.75, 0, -8.5))
	_sheds()
	_pots_at(Vector3(-5, 0, 3.5))
	_fisher_and_cap(Vector3(6.5, 0, 2.5))
	_gulls()
	_decor()
	main._nap_spot(Vector3(0, 0, -11.6))
	_rope_coil(Vector3(0, 0, -11.6))

func after_cat(cat: CharacterBody3D) -> void:
	fisher.cat = cat
	gulls.cat = cat
	cat.collision_mask |= CAT_WALL

func chasers() -> Array:
	return [fisher]

func hear_meow(pos: Vector3) -> void:
	gulls.hear_meow(pos)
	if fisher.global_position.distance_to(pos) < 4.0:
		fisher.charmed()

func net_effect(id: String) -> void:
	match id:
		"gulls":
			gulls.scatter()
		"boatbell":
			_ring_bell()

func _startle_near(pos: Vector3, radius: float) -> void:
	if fisher.global_position.distance_to(pos) < radius:
		fisher.startle(pos)

# ---------------------------------------------------------------- per frame

func _process(delta: float) -> void:
	_t += delta
	if _boat:
		_boat.rotation.z = sin(_t * 0.9) * 0.025
		_boat.position.y = sin(_t * 1.3) * 0.03
	if _bell:
		_bell.rotation.z = lerp(_bell.rotation.z, 0.0, 2.5 * delta)
	if buoy and buoy.freeze and buoy.has_meta("afloat"):
		buoy.global_position.y = WATER_Y + 0.05 + sin(_t * 1.6) * 0.06
	if main.cat == null or not main.playing:
		return
	if not bucket.has_meta("tipped"):
		var to: Vector3 = bucket.global_position - main.cat.global_position
		to.y = 0
		var spd: float = Vector2(main.cat.velocity.x, main.cat.velocity.z).length()
		if to.length() < 0.7 and spd > 1.0:
			bucket.set_meta("tipped", true)
			bucket.sleeping = false
			bucket.apply_impulse(to.normalized() * 0.9, Vector3(0, 0.3, 0))
	if not main.done.has("bucket") and bucket.global_transform.basis.y.dot(Vector3.UP) < 0.4:
		Sfx.play("clatter", 1.4, -2.0)
		Sfx.play("splash", 1.5, -8.0)
		Fx.word(world, bucket.global_position + Vector3(0, 1.0, 0), "SPLOSH!", Color(0.6, 0.8, 1.0))
		_spill_sardines(bucket.global_position)
		main.complete("bucket")
		_startle_near(bucket.global_position, 8.0)
	if not main.done.has("cap") and main.cat.carrying == cap and cap.global_position.distance_to(cap.get_meta("home_pos")) > 3.0:
		Fx.word(world, cap.global_position + Vector3(0, 1.0, 0), "AHOY!", Color(0.6, 0.75, 1.0), 0.8)
		main.complete("cap")
	if not main.done.has("pots"):
		var top := pots[pots.size() - 1]
		if top.global_position.y < 0.9 and top.linear_velocity.length() < 3.0:
			Sfx.play("clatter", 0.9)
			Fx.word(world, top.global_position + Vector3(0, 1.2, 0), "CLONK!", Color(1.0, 0.7, 0.4))
			main.complete("pots")
			_startle_near(top.global_position, 8.0)
	if not buoy.has_meta("afloat") and buoy.global_position.y < WATER_Y - 0.1 and main.cat.carrying != buoy:
		_float_buoy()

# ---------------------------------------------------------------- land, sea and jetty

func _land_and_sea() -> void:
	# The quay: stone paving from the water's edge back to the sheds.
	B.solid_box(world, Vector3(70, 1, 40), STONE, Vector3(0, -0.5, QUAY_Z + 20))
	for i in 14:
		B.box(world, Vector3(0.05, 0.012, 16), STONE2, Vector3(-13 + i * 2, 0.006, QUAY_Z + 8))
	for i in 8:
		B.box(world, Vector3(28, 0.012, 0.05), STONE2, Vector3(0, 0.007, QUAY_Z + 1 + i * 2))
	B.box(world, Vector3(70, 0.25, 0.6), STONE.lightened(0.08), Vector3(0, 0.12, QUAY_Z + 0.3))  # edge kerb
	# The sea floor (so dropped things stop) and the calm water surface above it.
	B.solid_box(world, Vector3(70, 1, 40), Color(0.55, 0.62, 0.6), Vector3(0, -1.7, QUAY_Z - 20))
	B.box(world, Vector3(70, 0.05, 40), SEA, Vector3(0, WATER_Y, QUAY_Z - 20))
	# Soft white wave lines.
	var rng := RandomNumberGenerator.new()
	rng.seed = 4
	for i in 18:
		var p := Vector3(rng.randf_range(-14, 14), WATER_Y + 0.03, rng.randf_range(-15, -3))
		if absf(p.x) < 2.5:
			continue
		B.box(world, Vector3(rng.randf_range(0.6, 1.4), 0.01, 0.06), Color(0.9, 0.95, 1.0), p)
	# Cat-only walls along the water's edge (things can still be pushed into the sea).
	_cat_wall(Vector3(-8.25, 1.0, QUAY_Z - 0.05), Vector3(13.5, 2.0, 0.1))
	_cat_wall(Vector3(8.25, 1.0, QUAY_Z - 0.05), Vector3(13.5, 2.0, 0.1))
	# Solid walls round the land.
	for w in [[Vector3(31, 4, 1), Vector3(0, 2, 13.0)], [Vector3(1, 4, 31), Vector3(-15.2, 2, 0)], [Vector3(1, 4, 31), Vector3(15.2, 2, 0)], [Vector3(31, 4, 1), Vector3(0, 2, -15.2)]]:
		var sb := StaticBody3D.new()
		sb.add_to_group("bounds")  # the camera ignores invisible walls
		world.add_child(sb)
		B.add_box_shape(sb, w[0], w[1])
	# A lighthouse on a rock out at sea, and the far harbour wall.
	B.cyl(world, 1.6, 2.0, 1.4, Color(0.6, 0.6, 0.58), Vector3(-11, WATER_Y + 0.3, -13), Vector3.ZERO, 10)
	B.cyl(world, 0.55, 0.75, 4.2, Color(1, 1, 1), Vector3(-11, 2.6, -13), Vector3.ZERO, 14)
	for k in 2:
		B.cyl(world, 0.66 - k * 0.12, 0.7 - k * 0.12, 0.6, Color(0.95, 0.5, 0.45), Vector3(-11, 1.6 + k * 1.6, -13), Vector3.ZERO, 14)
	B.cyl(world, 0.5, 0.5, 0.6, Color(1.0, 0.95, 0.7), Vector3(-11, 5.0, -13), Vector3.ZERO, 12)
	B.cyl(world, 0.05, 0.62, 0.5, Color(0.95, 0.5, 0.45), Vector3(-11, 5.55, -13), Vector3.ZERO, 12)
	B.box(world, Vector3(10, 1.4, 1.2), STONE2, Vector3(9, WATER_Y + 0.5, -14.5))

func _cat_wall(pos: Vector3, size: Vector3) -> void:
	var sb := StaticBody3D.new()
	sb.collision_layer = CAT_WALL
	sb.collision_mask = 0
	world.add_child(sb)
	B.add_box_shape(sb, size, pos)

func _jetty() -> void:
	var jetty_len := QUAY_Z - JETTY_END
	var mid := (QUAY_Z + JETTY_END) / 2.0
	var deck := B.solid_box(world, Vector3(3.0, 0.2, jetty_len), PLANK, Vector3(0, -0.1, mid))
	for i in int(jetty_len / 0.5):
		B.box(deck, Vector3(3.02, 0.012, 0.04), PLANK2, Vector3(0, 0.1, -jetty_len / 2.0 + 0.25 + i * 0.5))
	for z in [QUAY_Z - 1.0, mid, JETTY_END + 0.3]:
		for x in [-1.35, 1.35]:
			B.cyl(world, 0.13, 0.13, 1.6, PLANK2, Vector3(x, -0.75, z))
			B.cyl(world, 0.14, 0.14, 0.4, PLANK2, Vector3(x, 0.2, z))  # mooring posts above the deck
	# Rope rail along the west side, and cat-only walls round the deck (a gap for the boat).
	B.cyl(world, 0.02, 0.02, jetty_len, Color(0.9, 0.85, 0.7), Vector3(-1.35, 0.35, mid), Vector3(90, 0, 0))
	_cat_wall(Vector3(-1.55, 1.0, mid), Vector3(0.1, 2.0, jetty_len))
	_cat_wall(Vector3(1.55, 1.0, (QUAY_Z - 6.4) / 2.0), Vector3(0.1, 2.0, QUAY_Z + 6.4))
	_cat_wall(Vector3(1.55, 1.0, (-10.6 + JETTY_END) / 2.0), Vector3(0.1, 2.0, -10.6 - JETTY_END))
	_cat_wall(Vector3(0, 1.0, JETTY_END - 0.05), Vector3(3.2, 2.0, 0.1))
	# The bait bucket, full of sardines.
	bucket = main._prop(Vector3(-0.7, 0.26, -5.0), 0.5)
	B.cyl(bucket, 0.22, 0.17, 0.42, Color(0.55, 0.7, 0.9), Vector3.ZERO, Vector3.ZERO, 14)
	B.cyl(bucket, 0.2, 0.2, 0.02, Color(0.45, 0.6, 0.75), Vector3(0, 0.2, 0), Vector3.ZERO, 14)
	for k in 3:
		var f := B.sphere(bucket, 0.05, Color(0.75, 0.8, 0.85), Vector3(-0.07 + k * 0.07, 0.22, (k % 2) * 0.05), Vector3(0.6, 0.6, 2.0))
		f.rotation.x = 0.8
	B.cyl(bucket, 0.008, 0.008, 0.46, Color(0.4, 0.4, 0.45), Vector3(0, 0.28, 0), Vector3(0, 0, 90))
	B.add_cyl_shape(bucket, 0.2, 0.42, Vector3.ZERO)
	bucket.center_of_mass_mode = RigidBody3D.CENTER_OF_MASS_MODE_CUSTOM
	bucket.center_of_mass = Vector3(0, -0.05, 0)
	main.markers["bucket"] = main._marker(bucket, Vector3(0, 0.95, 0))
	# The float, a big red-and-white ball waiting at the jetty's end.
	buoy = main._prop(Vector3(1.0, 0.35, JETTY_END + 0.7), 0.35)
	buoy.physics_material_override.friction = 0.5
	B.sphere(buoy, 0.32, Color(1, 1, 1), Vector3.ZERO)
	B.cyl(buoy, 0.325, 0.325, 0.2, Color(0.95, 0.45, 0.4), Vector3.ZERO, Vector3.ZERO, 18)
	B.cyl(buoy, 0.04, 0.04, 0.2, Color(0.95, 0.45, 0.4), Vector3(0, 0.38, 0))
	var sh := SphereShape3D.new()
	sh.radius = 0.32
	var cs := CollisionShape3D.new()
	cs.shape = sh
	buoy.add_child(cs)
	Fx.accent(buoy)
	main.markers["buoy"] = main._marker(buoy, Vector3(0, 1.0, 0))

func _float_buoy() -> void:
	buoy.set_meta("afloat", true)
	buoy.freeze = true
	buoy.rotation = Vector3.ZERO
	Sfx.play("splash", 1.0)
	Fx.word(world, Vector3(buoy.global_position.x, 0.8, buoy.global_position.z), "PLOP!", Color(0.5, 0.8, 1.0))
	if not main.done.has("buoy"):
		main.complete("buoy")
		_startle_near(buoy.global_position, 9.0)

func _spill_sardines(p: Vector3) -> void:
	for k in 4:
		var f := Node3D.new()
		world.add_child(f)
		f.global_position = Vector3(p.x, 0.06, p.z) + Vector3(randf_range(-0.6, 0.6), 0, randf_range(-0.6, 0.6))
		f.rotation.y = randf() * TAU
		B.sphere(f, 0.06, Color(0.75, 0.8, 0.85), Vector3.ZERO, Vector3(0.6, 0.5, 2.2))
		B.prism(f, Vector3(0.1, 0.06, 0.02), Color(0.65, 0.7, 0.78), Vector3(0, 0, 0.14), Vector3(90, 0, 0))
		_sardines.append(f)

# ---------------------------------------------------------------- the boat

func _boat_at(p: Vector3) -> void:
	# A little fishing boat moored beside the jetty. Its deck is a short hop up.
	var hull := StaticBody3D.new()
	hull.position = p
	world.add_child(hull)
	B.add_box_shape(hull, Vector3(2.4, 0.4, 4.4), Vector3(0, 0.1, 0))
	_boat = Node3D.new()
	hull.add_child(_boat)
	B.box(_boat, Vector3(2.4, 1.0, 4.4), Color(0.4, 0.55, 0.8), Vector3(0, -0.2, 0))
	B.box(_boat, Vector3(2.42, 0.18, 4.42), Color(1, 1, 1), Vector3(0, 0.22, 0))
	B.prism(_boat, Vector3(2.4, 1.0, 1.2), Color(0.4, 0.55, 0.8), Vector3(0, -0.2, -2.8), Vector3(-90, 0, 0))
	B.box(_boat, Vector3(2.2, 0.04, 4.2), PLANK, Vector3(0, 0.3, 0))
	# A small wheelhouse at the back, and the bell on a post at the front.
	var wh := B.box(_boat, Vector3(1.6, 1.2, 1.2), Color(1.0, 0.95, 0.88), Vector3(0, 0.9, 1.4))
	B.box(wh, Vector3(1.8, 0.12, 1.4), Color(0.95, 0.5, 0.45), Vector3(0, 0.66, 0))
	B.box(wh, Vector3(1.2, 0.45, 0.04), Color(0.6, 0.82, 0.95), Vector3(0, 0.15, -0.61))
	B.add_box_shape(hull, Vector3(1.6, 1.2, 1.2), Vector3(0, 0.9, 1.4))
	bell_post = StaticBody3D.new()
	bell_post.position = p + Vector3(0, 0.3, -1.2)
	world.add_child(bell_post)
	B.cyl(bell_post, 0.05, 0.05, 1.1, PLANK2, Vector3(0, 0.55, 0))
	B.box(bell_post, Vector3(0.5, 0.06, 0.06), PLANK2, Vector3(0.2, 1.1, 0))
	_bell = Node3D.new()
	_bell.position = Vector3(0.4, 1.08, 0)
	bell_post.add_child(_bell)
	B.cyl(_bell, 0.08, 0.16, 0.24, Color(1.0, 0.82, 0.4), Vector3(0, -0.14, 0), Vector3.ZERO, 14)
	B.sphere(_bell, 0.04, Color(0.8, 0.6, 0.25), Vector3(0, -0.28, 0))
	B.add_cyl_shape(bell_post, 0.15, 1.1, Vector3(0, 0.55, 0))
	bell_post.set_script(preload("res://scripts/pokeable.gd"))
	bell_post.add_to_group("pokeable")
	bell_post.poked.connect(func():
		_ring_bell()
		if not main.done.has("boatbell"):
			Fx.word(world, bell_post.global_position + Vector3(0, 1.8, 0), "DING DING!", Color(1.0, 0.85, 0.4), 1.0)
			main.complete("boatbell")
			_startle_near(bell_post.global_position, 9.0))
	main.markers["boatbell"] = main._marker(bell_post, Vector3(0.4, 1.8, 0))
	# Cat-only walls round the boat's three open sides.
	_cat_wall(p + Vector3(1.25, 1.0, 0), Vector3(0.1, 2.0, 4.5))
	_cat_wall(p + Vector3(0, 1.0, -2.25), Vector3(2.5, 2.0, 0.1))
	_cat_wall(p + Vector3(0, 1.0, 2.25), Vector3(2.5, 2.0, 0.1))
	# Ropes to the jetty posts.
	B.cyl(world, 0.02, 0.02, 1.2, Color(0.9, 0.85, 0.7), p + Vector3(-1.2, 0.35, -1.8), Vector3(0, 0, 90))

func _ring_bell() -> void:
	_bell.rotation.z = 0.6
	Sfx.play("ding", 1.1, -2.0)
	Sfx.play("ding", 1.65, -8.0)

# ---------------------------------------------------------------- the quay

func _sheds() -> void:
	# A row of small harbour sheds along the back, in soft seaside colours.
	var cols := [Color(0.95, 0.75, 0.65), Color(0.7, 0.82, 0.95), Color(0.98, 0.9, 0.65), Color(0.75, 0.9, 0.8)]
	for i in 4:
		var x := -9.0 + i * 6.0
		var s := B.solid_box(world, Vector3(4.2, 3.0, 3.0), cols[i], Vector3(x, 1.5, 14.6))
		B.prism(s, Vector3(4.6, 1.2, 3.4), Color(0.6, 0.55, 0.55), Vector3(0, 2.1, 0))
		B.box(s, Vector3(1.2, 2.0, 0.05), cols[i].darkened(0.25), Vector3(-0.8, -0.5, -1.51))
		B.box(s, Vector3(0.9, 0.7, 0.05), Color(0.6, 0.82, 0.95), Vector3(1.0, 0.3, -1.51))
	# Crates, barrels and a lamp post or two.
	for c in [[Vector3(-11.5, 0, 7.5), 0.0], [Vector3(-10.6, 0, 8.3), 20.0], [Vector3(11.2, 0, 7.0), -10.0]]:
		var cr := B.solid_box(world, Vector3(0.9, 0.9, 0.9), Color(0.8, 0.62, 0.42), c[0] + Vector3(0, 0.45, 0), c[1])
		B.box(cr, Vector3(0.92, 0.12, 0.92), Color(0.7, 0.52, 0.35), Vector3(0, 0.2, 0))
	for lp in [Vector3(-3.2, 0, -0.8), Vector3(3.2, 0, -0.8), Vector3(-9, 0, 6), Vector3(9, 0, 6)]:
		var lamp := StaticBody3D.new()
		lamp.position = lp
		world.add_child(lamp)
		B.cyl(lamp, 0.06, 0.08, 2.6, Color(0.35, 0.45, 0.55), Vector3(0, 1.3, 0))
		B.box(lamp, Vector3(0.32, 0.4, 0.32), Color(0.35, 0.45, 0.55), Vector3(0, 2.75, 0))
		var bulb := B.sphere(lamp, 0.13, Color(1.0, 0.95, 0.75), Vector3(0, 2.72, 0))
		var bm: StandardMaterial3D = bulb.material_override.duplicate()
		bm.emission_enabled = true
		bm.emission = Color(1.0, 0.85, 0.45)
		bm.emission_energy_multiplier = 0.0
		bulb.material_override = bm
		bulb.add_to_group("lamp_bulb")
		B.add_cyl_shape(lamp, 0.1, 2.6, Vector3(0, 1.3, 0))

func _pots_at(p: Vector3) -> void:
	# Lobster pots: half-round wooden traps, stacked three high (an easy shove).
	for i in 3:
		var pot: RigidBody3D = main._prop(p + Vector3(0, 0.26 + i * 0.52, 0), 0.3)
		pot.rotation.y = (i % 2) * 0.25
		B.box(pot, Vector3(0.8, 0.08, 0.6), Color(0.7, 0.55, 0.4), Vector3(0, -0.22, 0))
		for k in 4:
			B.box(pot, Vector3(0.05, 0.46, 0.6), Color(0.75, 0.6, 0.45), Vector3(-0.36 + k * 0.24, 0.0, 0))
		B.box(pot, Vector3(0.8, 0.05, 0.62), Color(0.4, 0.55, 0.7), Vector3(0, 0.1, 0))
		B.box(pot, Vector3(0.82, 0.04, 0.62), Color(0.75, 0.6, 0.45), Vector3(0, 0.23, 0))
		B.add_box_shape(pot, Vector3(0.8, 0.5, 0.6), Vector3.ZERO)
		pots.append(pot)
	main.markers["pots"] = main._marker(pots[2], Vector3(0, 0.75, 0))
	# A pile of nets beside them.
	B.sphere(world, 0.7, Color(0.55, 0.7, 0.65), p + Vector3(1.4, 0.2, 0.4), Vector3(1.2, 0.4, 1.0))
	B.sphere(world, 0.12, Color(0.95, 0.6, 0.5), p + Vector3(1.2, 0.48, 0.2))
	B.sphere(world, 0.12, Color(0.95, 0.85, 0.5), p + Vector3(1.7, 0.42, 0.6))

func _fisher_and_cap(p: Vector3) -> void:
	# A barrel with the fisher's spare cap on top, and the fisher mending a net beside it.
	var barrel := StaticBody3D.new()
	barrel.position = p + Vector3(-1.4, 0, -0.3)
	world.add_child(barrel)
	B.cyl(barrel, 0.36, 0.36, 0.85, Color(0.72, 0.52, 0.36), Vector3(0, 0.425, 0))
	B.cyl(barrel, 0.4, 0.4, 0.92, Color(0.72, 0.52, 0.36), Vector3(0, 0.425, 0), Vector3.ZERO, 16)
	for y in [0.15, 0.7]:
		B.cyl(barrel, 0.41, 0.41, 0.05, Color(0.45, 0.45, 0.5), Vector3(0, y, 0))
	B.add_cyl_shape(barrel, 0.4, 0.9, Vector3(0, 0.45, 0))
	# A crate as a step up to the barrel.
	B.solid_box(world, Vector3(0.6, 0.45, 0.6), Color(0.8, 0.62, 0.42), p + Vector3(-1.4, 0.225, 0.6))
	cap = main._prop(p + Vector3(-1.4, 1.0, -0.3), 0.15)
	cap.add_to_group("grabbable")
	B.sphere(cap, 0.17, Color(0.3, 0.4, 0.65), Vector3(0, 0, 0), Vector3(1.0, 0.55, 1.0))
	B.box(cap, Vector3(0.24, 0.02, 0.16), Color(0.25, 0.3, 0.5), Vector3(0, -0.06, -0.2))
	B.sphere(cap, 0.03, Color(1, 1, 1), Vector3(0, 0.1, 0))
	B.add_box_shape(cap, Vector3(0.32, 0.14, 0.4), Vector3(0, 0, -0.04))
	cap.set_meta("hold_offset", Vector3(0, -0.02, -0.12))
	Fx.accent(cap)
	fisher = NpcScript.new()
	fisher.main = main
	fisher.shirt = Color(0.95, 0.75, 0.3)
	fisher.apron = Color(0.35, 0.5, 0.7)
	fisher.pants = Color(0.3, 0.35, 0.45)
	fisher.hat = "cap"
	fisher.hat_color = Color(0.3, 0.4, 0.65)
	fisher.hair = Color(0.6, 0.6, 0.62)
	fisher.skin = Color(0.85, 0.65, 0.52)
	world.add_child(fisher)
	fisher.global_position = p
	fisher.rotation.y = PI / 2.0 + 0.4  # facing the barrel
	fisher.setup()
	fisher.collision_mask |= CAT_WALL
	fisher.guarded.assign([cap])
	main.markers["cap"] = main._marker(cap, Vector3(0, 0.8, 0))

func _gulls() -> void:
	gulls = GullScript.new()
	world.add_child(gulls)
	gulls.position = Vector3(-7, 0, 1.0)
	gulls.setup(5, [Vector3(-7, 0, 1.0), Vector3(7.5, 0, -0.5), Vector3(-2.5, 0, 6.5), Vector3(10, 0, 4)] as Array[Vector3])
	gulls.scattered.connect(func(): main.complete("gulls"))
	main.markers["gulls"] = main._marker(gulls, Vector3(0, 1.4, 0))

func _rope_coil(p: Vector3) -> void:
	for k in 3:
		var r := 0.95 + k * 0.12
		for i in 16:
			var a := i * TAU / 16.0
			B.cyl(world, 0.05, 0.05, r * 0.42, Color(0.9, 0.82, 0.6), p + Vector3(cos(a) * r, 0.05 + k * 0.02, sin(a) * r), Vector3(90, -rad_to_deg(a), 0))

func _decor() -> void:
	# Bollards along the edge, flower tubs by the sheds and a bench facing the sea.
	for x in [-12.0, -8.0, -4.0, 4.0, 8.0, 12.0]:
		B.cyl(world, 0.2, 0.25, 0.5, Color(0.35, 0.4, 0.5), Vector3(x, 0.25, QUAY_Z + 0.5))
		B.sphere(world, 0.22, Color(0.35, 0.4, 0.5), Vector3(x, 0.52, QUAY_Z + 0.5), Vector3(1, 0.5, 1))
		var sb := StaticBody3D.new()
		world.add_child(sb)
		B.add_cyl_shape(sb, 0.25, 0.6, Vector3(x, 0.3, QUAY_Z + 0.5))
	for x in [-6.0, 6.0]:
		B.cyl(world, 0.45, 0.38, 0.45, Color(0.9, 0.55, 0.45), Vector3(x, 0.22, 11.6))
		for k in 5:
			B.sphere(world, 0.13, [Color(1.0, 0.6, 0.65), Color(1.0, 0.9, 0.55), Color(1, 1, 1)][k % 3], Vector3(x - 0.25 + (k % 3) * 0.25, 0.52, 11.5 + (k / 3) * 0.25))
		var t := StaticBody3D.new()
		world.add_child(t)
		B.add_cyl_shape(t, 0.45, 0.6, Vector3(x, 0.3, 11.6))
	var b := StaticBody3D.new()
	b.position = Vector3(-8.5, 0, 3.5)
	world.add_child(b)
	B.box(b, Vector3(1.8, 0.07, 0.5), PLANK, Vector3(0, 0.45, 0))
	B.box(b, Vector3(1.8, 0.4, 0.06), PLANK, Vector3(0, 0.75, 0.24))
	for x in [-0.8, 0.8]:
		B.box(b, Vector3(0.07, 0.45, 0.5), Color(0.35, 0.4, 0.5), Vector3(x, 0.22, 0))
	B.add_box_shape(b, Vector3(1.8, 0.48, 0.5), Vector3(0, 0.24, 0))
