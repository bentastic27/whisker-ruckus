extends Node3D
## The farm: an eighth area. A barn, a hen coop, a tractor, a hay trailer, a pig pen,
## a water trough and a vegetable patch with a scarecrow, in soft meadow colours.
##
## Tasks: sneak an egg from the basket by the coop (the farmer wants it back), hop up on
## the tractor seat, splash in the water trough, meow to wake the sleepy pig, push a hay
## bale off the trailer, bat the scarecrow's hat off, then nap in the hay by the barn.

const NpcScript := preload("res://scripts/npc.gd")
const ChickenScript := preload("res://scripts/chickens.gd")
const TASKS := ["egg", "tractor", "trough", "pig", "hay", "scarecrow", "nap"]
const SPAWN := Vector3(0, 0.2, 6)

const GRASS := Color(0.55, 0.75, 0.42)
const DIRT := Color(0.72, 0.6, 0.45)
const BARN := Color(0.85, 0.45, 0.4)
const WOOD := Color(0.72, 0.55, 0.4)
const HAY := Color(0.95, 0.82, 0.45)
const PIG_POS := Vector3(7.5, 0, 5.5)

var main: Node
var world: Node3D
var farmer: CharacterBody3D
var egg: RigidBody3D
var bale: RigidBody3D
var hens: Node3D
var scarecrow: StaticBody3D
var tractor_seat: Area3D
var trough_area: Area3D
var pig: Node3D
var _hat: Node3D
var _pig_awake := false
var _zzz: Label3D
var _t := 0.0

func build() -> void:
	world = main.world
	_ground_and_fence()
	_barn(Vector3(0, 0, -10))
	_coop_and_eggs(Vector3(3.0, 0, -3.5))
	_tractor(Vector3(8.0, 0, -4.0))
	_trailer(Vector3(-6.5, 0, -4.5))
	_trough(Vector3(-6.5, 0, 3.5))
	_pig_pen()
	_veg_patch(Vector3(-7.0, 0, 9.0))
	_hay_nap(Vector3(8.5, 0, -10.0))

func after_cat(cat: CharacterBody3D) -> void:
	farmer.cat = cat
	hens.cat = cat

func chasers() -> Array:
	return [farmer]

func hear_meow(pos: Vector3) -> void:
	hens.hear_meow(pos)
	if farmer.global_position.distance_to(pos) < 4.0:
		farmer.charmed()
	if pos.distance_to(PIG_POS) < 4.5:
		_wake_pig()

func net_effect(id: String) -> void:
	match id:
		"pig":
			_wake_pig()
		"scarecrow":
			_knock_hat()
		"tractor":
			_honk()

func _startle_near(pos: Vector3, radius: float) -> void:
	if farmer.global_position.distance_to(pos) < radius:
		farmer.startle(pos)

# ---------------------------------------------------------------- per frame

func _process(delta: float) -> void:
	_t += delta
	if _zzz:
		_zzz.position.y = 1.0 + sin(_t * 1.5) * 0.08
	if pig and not _pig_awake:
		pig.scale = Vector3.ONE * (1.0 + sin(_t * 1.6) * 0.02)  # sleepy breathing
	if main.cat == null or not main.playing:
		return
	if not main.done.has("egg") and main.cat.carrying == egg and egg.global_position.distance_to(egg.get_meta("home_pos")) > 3.0:
		Fx.word(world, egg.global_position + Vector3(0, 1.0, 0), "EGGS-CELLENT!", Color(1.0, 0.95, 0.75), 0.8)
		main.complete("egg")
	if not main.done.has("hay") and bale.global_position.y < 0.6 and main.cat.carrying != bale:
		Sfx.play("bonk", 0.6)
		Fx.dust(world, bale.global_position, 12)
		Fx.word(world, bale.global_position + Vector3(0, 1.2, 0), "THUMP!", Color(1.0, 0.85, 0.45))
		main.complete("hay")
		_startle_near(bale.global_position, 8.0)

# ---------------------------------------------------------------- ground

func _ground_and_fence() -> void:
	B.solid_box(world, Vector3(70, 1, 70), GRASS, Vector3(0, -0.5, 0))
	B.cyl(world, 7.5, 7.5, 0.02, DIRT, Vector3(1, 0.01, -3), Vector3.ZERO, 28)  # the yard
	B.box(world, Vector3(2.2, 0.02, 10), DIRT, Vector3(0, 0.012, 7))  # track from the gate
	# A wooden post-and-rail fence round the edge, with invisible walls behind it.
	for side in 4:
		for k in 14:
			var t := -13.0 + k * 2.0
			var p: Vector3
			match side:
				0: p = Vector3(t, 0, -13.5)
				1: p = Vector3(t, 0, 13.5)
				2: p = Vector3(-13.5, 0, t)
				3: p = Vector3(13.5, 0, t)
			B.box(world, Vector3(0.18, 1.1, 0.18), WOOD, p + Vector3(0, 0.55, 0))
	for z in [-13.5, 13.5]:
		for y in [0.45, 0.9]:
			B.box(world, Vector3(27, 0.1, 0.08), WOOD.lightened(0.1), Vector3(0, y, z))
	for x in [-13.5, 13.5]:
		for y in [0.45, 0.9]:
			B.box(world, Vector3(0.08, 0.1, 27), WOOD.lightened(0.1), Vector3(x, y, 0))
	for w in [[Vector3(31, 4, 1), Vector3(0, 2, 14.3)], [Vector3(31, 4, 1), Vector3(0, 2, -14.3)], [Vector3(1, 4, 31), Vector3(-14.3, 2, 0)], [Vector3(1, 4, 31), Vector3(14.3, 2, 0)]]:
		var sb := StaticBody3D.new()
		sb.add_to_group("bounds")  # the camera ignores invisible walls
		world.add_child(sb)
		B.add_box_shape(sb, w[0], w[1])
	# Rolling hills and trees beyond the fence.
	for h in [[Vector3(-22, -3, -24), 12.0], [Vector3(4, -4, -28), 15.0], [Vector3(26, -3, -12), 11.0]]:
		B.sphere(world, h[1], GRASS.darkened(0.05), h[0], Vector3(1.6, 0.5, 1.0))
	var rng := RandomNumberGenerator.new()
	rng.seed = 12
	for p in [Vector3(-17, 0, -4), Vector3(-16.5, 0, 8), Vector3(17, 0, 3), Vector3(16.5, 0, 12), Vector3(-6, 0, 17), Vector3(9, 0, 17)]:
		main._tree(p, rng.randf_range(1.0, 1.3))

# ---------------------------------------------------------------- barn and hay

func _barn(p: Vector3) -> void:
	var b := B.solid_box(world, Vector3(8.0, 4.0, 5.0), BARN, p + Vector3(0, 2.0, 0))
	B.prism(b, Vector3(8.6, 2.2, 5.4), Color(0.6, 0.55, 0.55), Vector3(0, 3.1, 0))
	# Big doors with white crosses, and a hay loft window.
	B.box(b, Vector3(3.0, 3.0, 0.05), BARN.darkened(0.15), Vector3(0, -0.5, 2.51))
	for s in [-1.0, 1.0]:
		B.box(b, Vector3(1.5, 0.12, 0.06), Color(1, 1, 1), Vector3(-0.75 * s + 0.0, -0.5, 2.53), Vector3(0, 0, 45 * s))
		B.box(b, Vector3(1.5, 0.12, 0.06), Color(1, 1, 1), Vector3(0.75 * s, -0.5, 2.53), Vector3(0, 0, -45 * s))
	B.box(b, Vector3(3.1, 0.15, 0.08), Color(1, 1, 1), Vector3(0, 1.0, 2.53))
	B.box(b, Vector3(1.0, 0.8, 0.05), Color(0.35, 0.25, 0.22), Vector3(0, 2.4, 2.51))
	B.sphere(b, 0.3, HAY, Vector3(0, 2.15, 2.5), Vector3(1.4, 0.5, 0.5))

func _hay_nap(p: Vector3) -> void:
	# A loose heap of hay to nap in, beside the barn.
	for k in 7:
		var a := k * TAU / 7.0
		B.sphere(world, 0.5, HAY.darkened(0.04 * (k % 3)), p + Vector3(cos(a) * 1.1, 0.15, sin(a) * 1.1), Vector3(1.3, 0.5, 1.1))
	main._nap_spot(p)

func _trailer(p: Vector3) -> void:
	# A flat hay trailer with square bales; the end bale can be shoved off.
	var bed := B.solid_box(world, Vector3(3.4, 0.15, 1.8), WOOD, p + Vector3(0, 0.9, 0))
	for x in [-1.1, 1.1]:
		for z in [-0.95, 0.95]:
			B.cyl(bed, 0.38, 0.38, 0.2, Color(0.3, 0.3, 0.35), Vector3(x, -0.45, z), Vector3(90, 0, 0), 14)
			B.cyl(bed, 0.18, 0.18, 0.22, Color(0.85, 0.75, 0.4), Vector3(x, -0.45, z), Vector3(90, 0, 0), 10)
	var under := StaticBody3D.new()
	world.add_child(under)
	B.add_box_shape(under, Vector3(3.4, 0.85, 1.8), p + Vector3(0, 0.42, 0))
	B.box(bed, Vector3(0.1, 0.1, 1.4), Color(0.4, 0.4, 0.45), Vector3(-2.0, -0.2, 0))  # tow bar
	for k in 2:
		_square_bale(bed, Vector3(-0.9 + k * 1.0, 0.45, -0.3), true)
	bale = main._prop(p + Vector3(1.15, 1.35, 0.3), 0.4)
	_square_bale(bale, Vector3.ZERO, false)
	B.add_box_shape(bale, Vector3(0.9, 0.6, 0.6), Vector3.ZERO)
	main.markers["hay"] = main._marker(bale, Vector3(0, 0.9, 0))
	# A crate to hop up from.
	B.solid_box(world, Vector3(0.7, 0.5, 0.7), Color(0.8, 0.62, 0.42), p + Vector3(0.5, 0.25, 1.45))

func _square_bale(parent: Node3D, pos: Vector3, solid: bool) -> void:
	B.box(parent, Vector3(0.9, 0.6, 0.6), HAY, pos)
	for x in [-0.25, 0.25]:
		B.box(parent, Vector3(0.03, 0.62, 0.62), Color(0.75, 0.55, 0.4), pos + Vector3(x, 0, 0))
	if solid:
		B.add_box_shape(parent as CollisionObject3D, Vector3(0.9, 0.6, 0.6), pos)

# ---------------------------------------------------------------- hens and eggs

func _coop_and_eggs(p: Vector3) -> void:
	var coop := B.solid_box(world, Vector3(1.8, 1.2, 1.4), Color(0.95, 0.88, 0.72), p + Vector3(0, 0.6, 0))
	B.prism(coop, Vector3(2.0, 0.7, 1.6), BARN, Vector3(0, 0.95, 0))
	B.box(coop, Vector3(0.45, 0.5, 0.05), Color(0.35, 0.25, 0.22), Vector3(0, -0.3, 0.71))
	B.box(world, Vector3(0.5, 0.05, 1.2), WOOD, p + Vector3(0, 0.15, 1.2), Vector3(20, 0, 0))
	# The egg basket on a crate.
	var crate := B.solid_box(world, Vector3(0.7, 0.55, 0.7), Color(0.8, 0.62, 0.42), p + Vector3(-1.8, 0.275, 1.0))
	B.cyl(crate, 0.3, 0.24, 0.2, Color(0.82, 0.65, 0.42), Vector3(0, 0.38, 0), Vector3.ZERO, 14)
	B.cyl(crate, 0.02, 0.02, 0.6, Color(0.75, 0.58, 0.38), Vector3(0, 0.58, 0), Vector3(90, 0, 90))
	for k in 2:
		B.sphere(crate, 0.07, Color(1.0, 0.95, 0.85), Vector3(-0.1 + k * 0.2, 0.5, 0.05), Vector3(0.85, 1.1, 0.85))
	egg = main._prop(p + Vector3(-1.8, 0.85, 0.95), 0.1)
	egg.add_to_group("grabbable")
	B.sphere(egg, 0.08, Color(1.0, 0.92, 0.8), Vector3.ZERO, Vector3(0.85, 1.15, 0.85))
	var sh := SphereShape3D.new()
	sh.radius = 0.08
	var cs := CollisionShape3D.new()
	cs.shape = sh
	egg.add_child(cs)
	egg.set_meta("hold_offset", Vector3(0, -0.02, -0.1))
	Fx.accent(egg)
	farmer = NpcScript.new()
	farmer.main = main
	farmer.shirt = Color(0.55, 0.7, 0.9)
	farmer.apron = Color(0.4, 0.5, 0.7)
	farmer.pants = Color(0.45, 0.4, 0.35)
	farmer.hat = "straw"
	farmer.hat_color = Color(0.95, 0.85, 0.55)
	farmer.hair = Color(0.75, 0.5, 0.3)
	farmer.skin = Color(0.92, 0.75, 0.62)
	world.add_child(farmer)
	farmer.global_position = p + Vector3(-1.6, 0, 2.6)
	farmer.rotation.y = 0.2  # watching the basket
	farmer.setup()
	farmer.guarded.assign([egg])
	main.markers["egg"] = main._marker(egg, Vector3(0, 0.8, 0))
	hens = ChickenScript.new()
	world.add_child(hens)
	hens.setup(4, p + Vector3(1.5, 0, 2.5), 2.2)

# ---------------------------------------------------------------- tractor

func _tractor(p: Vector3) -> void:
	# A small round-nosed tractor. Hop up the step, then the big wheel, onto the seat.
	var t := StaticBody3D.new()
	t.position = p
	world.add_child(t)
	var green := Color(0.55, 0.78, 0.55)
	B.box(t, Vector3(1.0, 0.8, 2.0), green, Vector3(0, 0.95, -0.4))
	B.cyl(t, 0.08, 0.08, 0.6, Color(0.4, 0.4, 0.45), Vector3(0.25, 1.6, -1.0))  # exhaust
	B.box(t, Vector3(1.1, 0.12, 0.9), green.darkened(0.15), Vector3(0, 0.75, 0.9))
	B.box(t, Vector3(0.6, 0.12, 0.5), Color(0.95, 0.85, 0.5), Vector3(0, 1.25, 0.95))  # seat
	B.box(t, Vector3(0.6, 0.5, 0.1), Color(0.95, 0.85, 0.5), Vector3(0, 1.5, 1.2))
	B.cyl(t, 0.2, 0.2, 0.04, Color(0.3, 0.3, 0.35), Vector3(0, 1.55, 0.45), Vector3(60, 0, 0), 14)
	for s in [-1.0, 1.0]:
		B.cyl(t, 0.6, 0.6, 0.35, Color(0.3, 0.3, 0.35), Vector3(0.75 * s, 0.6, 0.9), Vector3(0, 0, 90), 16)
		B.cyl(t, 0.3, 0.3, 0.37, Color(0.95, 0.85, 0.5), Vector3(0.75 * s, 0.6, 0.9), Vector3(0, 0, 90), 12)
		B.cyl(t, 0.35, 0.35, 0.25, Color(0.3, 0.3, 0.35), Vector3(0.6 * s, 0.35, -1.1), Vector3(0, 0, 90), 14)
		B.sphere(t, 0.1, Color(1.0, 0.95, 0.75), Vector3(0.3 * s, 1.1, -1.42))
	B.add_box_shape(t, Vector3(1.0, 1.35, 2.0), Vector3(0, 0.67, -0.4))
	B.add_box_shape(t, Vector3(1.1, 0.8, 0.9), Vector3(0, 0.4, 0.9))
	for s in [-1.0, 1.0]:
		B.add_cyl_shape(t, 0.6, 0.35, Vector3(0.75 * s, 0.6, 0.9))
	B.solid_box(world, Vector3(0.8, 0.55, 0.8), HAY, p + Vector3(-1.6, 0.275, 1.2))  # step
	tractor_seat = Area3D.new()
	tractor_seat.collision_mask = 4
	t.add_child(tractor_seat)
	B.add_box_shape(tractor_seat, Vector3(1.0, 0.9, 0.9), Vector3(0, 1.3, 0.9))
	tractor_seat.body_entered.connect(func(b):
		if b == main.cat:
			_honk()
			if main.playing and not main.done.has("tractor"):
				Fx.word(world, p + Vector3(0, 2.6, 0.9), "BEEP BEEP!", Color(0.7, 0.9, 0.6), 1.0)
				main.complete("tractor")
				_startle_near(p, 8.0))
	main.markers["tractor"] = main._marker(t, Vector3(0, 2.4, 0.9))

func _honk() -> void:
	Sfx.play("boing", 0.6, -2.0)
	Sfx.play("ding", 0.5, -6.0)

# ---------------------------------------------------------------- trough and pig

func _trough(p: Vector3) -> void:
	var tr := StaticBody3D.new()
	tr.position = p
	world.add_child(tr)
	var grey := Color(0.68, 0.7, 0.72)
	B.box(tr, Vector3(2.4, 0.1, 0.9), grey, Vector3(0, 0.05, 0))
	for s in [-1.0, 1.0]:
		B.box(tr, Vector3(2.4, 0.5, 0.08), grey, Vector3(0, 0.25, 0.41 * s))
		B.box(tr, Vector3(0.08, 0.5, 0.9), grey, Vector3(1.16 * s, 0.25, 0))
		B.add_box_shape(tr, Vector3(2.4, 0.5, 0.08), Vector3(0, 0.25, 0.41 * s))
		B.add_box_shape(tr, Vector3(0.08, 0.5, 0.9), Vector3(1.16 * s, 0.25, 0))
	B.add_box_shape(tr, Vector3(2.4, 0.1, 0.9), Vector3(0, 0.05, 0))
	B.box(tr, Vector3(2.3, 0.03, 0.8), Color(0.45, 0.66, 0.82), Vector3(0, 0.38, 0))
	trough_area = Area3D.new()
	trough_area.collision_mask = 4
	tr.add_child(trough_area)
	B.add_box_shape(trough_area, Vector3(2.2, 0.6, 0.7), Vector3(0, 0.4, 0))
	trough_area.body_entered.connect(func(b):
		if b != main.cat:
			return
		Sfx.play("splash", 1.2)
		Fx.word(world, b.global_position + Vector3(0, 1.2, 0), "SPLISH!", Color(0.5, 0.8, 1.0), 0.8)
		main.paws.add_splat(p, 1.4, Color(0.35, 0.6, 0.95))
		if main.playing and not main.done.has("trough"):
			main.complete("trough")
			_startle_near(p, 8.0))
	main.markers["trough"] = main._marker(tr, Vector3(0, 1.2, 0))

func _pig_pen() -> void:
	# A low-fenced mud pen with a gap to walk in, and a big pink pig fast asleep.
	B.cyl(world, 2.4, 2.4, 0.02, Color(0.55, 0.42, 0.32), PIG_POS + Vector3(0, 0.015, 0), Vector3.ZERO, 20)
	for i in 10:
		var a := i * TAU / 12.0 + PI / 2.0 + PI / 6.0  # leaves a gap facing the yard (-X)
		var q := PIG_POS + Vector3(cos(a) * 3.0, 0, sin(a) * 3.0)
		var post := B.solid_box(world, Vector3(0.15, 0.7, 0.15), WOOD, q + Vector3(0, 0.35, 0))
		var a2 := (i + 1) * TAU / 12.0 + PI / 2.0 + PI / 6.0
		if i < 9:
			var q2 := PIG_POS + Vector3(cos(a2) * 3.0, 0, sin(a2) * 3.0)
			var rail := B.box(world, Vector3(0.06, 0.08, q.distance_to(q2)), WOOD.lightened(0.1), (q + q2) / 2.0 + Vector3(0, 0.5, 0))
			rail.rotation.y = atan2((q2 - q).x, (q2 - q).z)
		post.name = "PenPost"
	pig = Node3D.new()
	pig.position = PIG_POS + Vector3(0.3, 0, 0)
	world.add_child(pig)
	var pink := Color(0.98, 0.58, 0.64)
	var body := Node3D.new()
	body.name = "Body"
	pig.add_child(body)
	B.sphere(body, 0.5, pink, Vector3(0, 0.45, 0), Vector3(1.0, 0.85, 1.5))
	B.sphere(body, 0.3, pink, Vector3(0, 0.55, -0.75))
	B.cyl(body, 0.13, 0.13, 0.08, pink.darkened(0.08), Vector3(0, 0.5, -1.04), Vector3(90, 0, 0), 12)
	for s in [-1.0, 1.0]:
		B.sphere(body, 0.03, Color(0.6, 0.4, 0.4), Vector3(0.05 * s, 0.5, -1.09))
		B.prism(body, Vector3(0.18, 0.18, 0.04), pink.darkened(0.05), Vector3(0.18 * s, 0.85, -0.7), Vector3(-20, 0, 0))
		B.box(body, Vector3(0.08, 0.02, 0.02), Color(0.3, 0.25, 0.25), Vector3(0.12 * s, 0.63, -1.0))  # closed eyes
		for z in [-0.45, 0.45]:
			B.cyl(body, 0.08, 0.08, 0.3, pink.darkened(0.05), Vector3(0.25 * s, 0.12, z))
	B.cyl(body, 0.02, 0.02, 0.18, pink.darkened(0.1), Vector3(0, 0.6, 0.75), Vector3(60, 0, 0))
	body.rotation.z = 1.35  # lying on its side, asleep
	body.position = Vector3(0.35, -0.1, 0)
	var sb := StaticBody3D.new()
	pig.add_child(sb)
	B.add_box_shape(sb, Vector3(0.9, 0.8, 1.8), Vector3(0, 0.4, -0.2))
	_zzz = B.label3d(pig, "z z z", Vector3(0, 1.0, -0.6), 64, Color(0.7, 0.75, 1.0))
	_zzz.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	main.markers["pig"] = main._marker(pig, Vector3(0, 1.8, -0.3))

func _wake_pig() -> void:
	if _pig_awake:
		return
	_pig_awake = true
	pig.scale = Vector3.ONE
	if _zzz:
		_zzz.queue_free()
		_zzz = null
	var body := pig.get_node("Body")
	var tw := body.create_tween()
	tw.tween_property(body, "rotation:z", 0.0, 0.4).set_trans(Tween.TRANS_BACK)
	tw.parallel().tween_property(body, "position", Vector3.ZERO, 0.4)
	tw.tween_property(body, "position:y", 0.25, 0.12)
	tw.tween_property(body, "position:y", 0.0, 0.15)
	Sfx.play("hey", 0.55, -2.0)
	Fx.word(world, pig.global_position + Vector3(0, 1.6, 0), "OINK!", Color(1.0, 0.7, 0.75), 1.0)
	if not main.done.has("pig"):
		main.complete("pig")
		_startle_near(pig.global_position, 7.0)

# ---------------------------------------------------------------- veg patch

func _veg_patch(p: Vector3) -> void:
	for r in 4:
		B.box(world, Vector3(4.5, 0.12, 0.6), DIRT.darkened(0.1), p + Vector3(0, 0.06, -1.5 + r * 1.0))
		for k in 6:
			var c := p + Vector3(-1.9 + k * 0.75, 0.2, -1.5 + r * 1.0)
			if r % 2 == 0:
				B.sphere(world, 0.16, Color(0.45, 0.72, 0.4), c, Vector3(1.0, 0.7, 1.0))
			else:
				B.prism(world, Vector3(0.12, 0.25, 0.12), Color(0.95, 0.6, 0.35), c + Vector3(0, -0.05, 0), Vector3(180, 0, 0))
				B.sphere(world, 0.08, Color(0.45, 0.72, 0.4), c + Vector3(0, 0.12, 0))
	# The scarecrow: bat the pole and its hat flies off.
	var sp := p + Vector3(2.9, 0, 0)
	scarecrow = StaticBody3D.new()
	scarecrow.position = sp + Vector3(0, 0.7, 0)
	world.add_child(scarecrow)
	B.cyl(scarecrow, 0.05, 0.05, 2.0, WOOD, Vector3(0, 0.3, 0))
	B.cyl(scarecrow, 0.04, 0.04, 1.4, WOOD, Vector3(0, 0.9, 0), Vector3(0, 0, 90))
	B.box(scarecrow, Vector3(0.6, 0.6, 0.3), Color(0.6, 0.72, 0.9), Vector3(0, 0.75, 0))
	for s in [-1.0, 1.0]:
		B.box(scarecrow, Vector3(0.45, 0.16, 0.16), Color(0.6, 0.72, 0.9), Vector3(0.5 * s, 0.9, 0))
		B.sphere(scarecrow, 0.08, HAY, Vector3(0.76 * s, 0.9, 0))
	B.sphere(scarecrow, 0.22, Color(0.95, 0.88, 0.72), Vector3(0, 1.3, 0))
	B.box(scarecrow, Vector3(0.12, 0.02, 0.02), Color(0.3, 0.25, 0.25), Vector3(0, 1.25, -0.21))
	_hat = Node3D.new()
	_hat.position = Vector3(0, 1.5, 0)
	scarecrow.add_child(_hat)
	B.cyl(_hat, 0.36, 0.36, 0.03, HAY, Vector3.ZERO, Vector3.ZERO, 16)
	B.cyl(_hat, 0.17, 0.2, 0.2, HAY, Vector3(0, 0.1, 0), Vector3.ZERO, 14)
	B.cyl(_hat, 0.205, 0.205, 0.04, Color(0.85, 0.5, 0.5), Vector3(0, 0.04, 0), Vector3.ZERO, 14)
	B.add_cyl_shape(scarecrow, 0.12, 1.6, Vector3(0, 0.1, 0))
	scarecrow.set_script(preload("res://scripts/pokeable.gd"))
	scarecrow.add_to_group("pokeable")
	scarecrow.poked.connect(_knock_hat)
	main.markers["scarecrow"] = main._marker(scarecrow, Vector3(0, 2.3, 0))

func _knock_hat() -> void:
	Fx.jiggle(scarecrow, 0.5)
	if _hat.has_meta("off"):
		return
	_hat.set_meta("off", true)
	var land := Vector3(0.9, -0.66, 0.6)
	var tw := _hat.create_tween()
	tw.tween_property(_hat, "position", Vector3(0.45, 2.3, 0.3), 0.25).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(_hat, "rotation:z", -2.0, 0.5)
	tw.tween_property(_hat, "position", land, 0.35).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(_hat, "rotation:z", -3.1, 0.35)
	Sfx.play("flap", 1.1)
	Fx.word(world, scarecrow.global_position + Vector3(0, 2.2, 0), "WHOOPS!", Color(1.0, 0.85, 0.5), 1.0)
	if not main.done.has("scarecrow"):
		main.complete("scarecrow")
		_startle_near(scarecrow.global_position, 8.0)
