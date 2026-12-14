extends Node3D
## The house: a fourth area, a cosy living room and kitchen in warm indoor tones.
## The roof is left off (like a doll's house) so the camera can see in.
##
## Tasks: sneak the milk carton off the kitchen counter (the cook wants it back), knock
## the flower vase off the side table, scratch the sofa, push over the toy block tower,
## play a tune on the floor piano mat, catch the wind-up mouse, then nap on the window seat.

const NpcScript := preload("res://scripts/npc.gd")
const TASKS := ["milk", "vase", "sofa", "blocks", "piano", "mouse", "nap"]
const SPAWN := Vector3(0, 0.2, 8)
const NOTES := ["DO", "RE", "MI", "FA", "SO", "LA", "TI", "DO!"]
const PITCH := [1.0, 1.122, 1.26, 1.335, 1.498, 1.682, 1.888, 2.0]

var main: Node
var world: Node3D
var cook: CharacterBody3D
var milk: RigidBody3D
var vase: RigidBody3D
var sofa: StaticBody3D
var blocks: Array[RigidBody3D] = []
var keys: Array[Node3D] = []
var mouse: RigidBody3D
var _mouse_body: Node3D
var _mouse_key: Node3D
var _mouse_dir := 0.0
var _mouse_t := 0.0
var _scratches := 0
var _keys_played := {}
var _t := 0.0

const FLOOR := Color(0.84, 0.56, 0.36)
const PLANK := Color(0.74, 0.47, 0.3)
const WALL := Color(1.0, 0.88, 0.72)
const WAINSCOT := Color(0.55, 0.8, 0.68)
const TRIM := Color(1.0, 0.97, 0.9)

func build() -> void:
	world = main.world
	_room()
	_kitchen(Vector3(3.5, 0, -10.1))
	_kitchen_table(Vector3(-5.5, 0, -6.5))
	_sofa_corner(Vector3(-9.3, 0, 2.5))
	_block_tower(Vector3(1.5, 0, 0.5))
	_piano_mat(Vector3(6.5, 0, 1.5))
	_windup_mouse(Vector3(-1.5, 0.2, 4.5))
	_window_seat(Vector3(8.6, 0, 8.2))
	_decor()

func after_cat(cat: CharacterBody3D) -> void:
	cook.cat = cat

func chasers() -> Array:
	return [cook]

func hear_meow(pos: Vector3) -> void:
	if cook.global_position.distance_to(pos) < 4.0:
		cook.charmed()

func _startle_near(pos: Vector3, radius: float) -> void:
	if cook.global_position.distance_to(pos) < radius:
		cook.startle(pos)

func _process(delta: float) -> void:
	_t += delta
	if _mouse_key:
		_mouse_key.rotation.z += delta * (9.0 if _mouse_t < 3.5 else 1.0)
	if main.cat == null or not main.playing:
		return
	if not main.done.has("milk") and main.cat.carrying == milk and milk.global_position.distance_to(milk.get_meta("home_pos")) > 3.0:
		Fx.word(world, milk.global_position + Vector3(0, 1.0, 0), "ZOOM!", Color(0.6, 0.8, 1.0), 0.8)
		main.complete("milk")
	if not main.done.has("vase") and vase.global_position.y < 0.35 and main.cat.carrying != vase:
		Sfx.play("bonk", 0.7)
		Sfx.play("splash", 1.3, -6.0)
		Fx.word(world, vase.global_position + Vector3(0, 1.0, 0), "BONK!", Color(0.5, 0.8, 1.0))
		main.complete("vase")
		_startle_near(vase.global_position, 8.0)
	if not main.done.has("blocks"):
		var top := blocks[blocks.size() - 1]
		if top.global_position.y < 1.0 and top.linear_velocity.length() < 3.0:
			Sfx.play("clatter", 1.2)
			Fx.word(world, top.global_position + Vector3(0, 1.2, 0), "CRASH!", Color(1.0, 0.6, 0.3))
			main.complete("blocks")
			_startle_near(top.global_position, 8.0)
	if not main.done.has("mouse") and main.cat.carrying == mouse:
		Sfx.play("meow", 1.3)
		Fx.word(world, mouse.global_position + Vector3(0, 1.0, 0), "GOTCHA!", Color(1.0, 0.75, 0.85))
		main.complete("mouse")

func _physics_process(delta: float) -> void:
	_move_mouse(delta)

# ---------------------------------------------------------------- the room

func _room() -> void:
	B.solid_box(world, Vector3(60, 1, 60), Color(0.55, 0.75, 0.45), Vector3(0, -0.5, 0))  # lawn outside
	B.box(world, Vector3(22, 0.04, 22), FLOOR, Vector3(0, 0.02, 0))
	for i in 11:
		B.box(world, Vector3(0.05, 0.045, 22), PLANK, Vector3(-10 + i * 2, 0.022, 0))
	# Tall walls on three sides; a low half-wall to the south so the camera sees over it.
	var h := 3.4
	for w in [[Vector3(22.6, h, 0.6), Vector3(0, h / 2, -11.3), Vector3(0, 0, 1)], [Vector3(0.6, h, 22.6), Vector3(-11.3, h / 2, 0), Vector3(1, 0, 0)], [Vector3(0.6, h, 22.6), Vector3(11.3, h / 2, 0), Vector3(-1, 0, 0)]]:
		var sb := B.solid_box(world, w[0], WALL, w[1])
		var n: Vector3 = w[2]
		var along := Vector3(w[0].x - 0.6, 0, 0) if n.z != 0 else Vector3(0, 0, w[0].z - 0.6)
		var band := Vector3(maxf(along.x, 0.04), 1.0, maxf(along.z, 0.04))
		B.box(sb, band, WAINSCOT, n * 0.32 + Vector3(0, 0.5 - h / 2, 0))
		B.box(sb, Vector3(maxf(along.x, 0.06), 0.08, maxf(along.z, 0.06)), TRIM, n * 0.33 + Vector3(0, 1.0 - h / 2, 0))
		B.box(sb, Vector3(maxf(along.x, 0.06), 0.12, maxf(along.z, 0.06)), TRIM, n * 0.33 + Vector3(0, 0.06 - h / 2, 0))
		B.box(sb, Vector3(maxf(along.x, 0.7), 0.18, maxf(along.z, 0.7)), Color(0.95, 0.5, 0.45), Vector3(0, h / 2 + 0.09, 0))
	for x in [-6.5, 6.5]:
		var hw := B.solid_box(world, Vector3(9.0, 0.8, 0.5), WAINSCOT, Vector3(x, 0.4, 11.3))
		B.box(hw, Vector3(9.2, 0.1, 0.6), TRIM, Vector3(0, 0.45, 0))
		for k in 3:
			var px: float = -3.0 + k * 3.0
			B.cyl(hw, 0.22, 0.17, 0.35, Color(0.9, 0.5, 0.35), Vector3(px, 0.67, 0))
			B.sphere(hw, 0.28, Color(0.35, 0.75, 0.35), Vector3(px, 1.0, 0), Vector3(1, 0.9, 1))
	var sb2 := StaticBody3D.new()  # invisible fence over the doorway gap
	sb2.add_to_group("bounds")
	world.add_child(sb2)
	B.add_box_shape(sb2, Vector3(4, 3, 0.5), Vector3(0, 1.5, 11.6))
	B.box(world, Vector3(1.8, 0.03, 1.0), Color(0.85, 0.35, 0.4), Vector3(0, 0.05, 10.4))  # door mat
	# Big stripy rug in the middle of the room.
	B.box(world, Vector3(7.0, 0.03, 5.0), Color(0.45, 0.6, 0.95), Vector3(0.5, 0.045, 2.5))
	B.box(world, Vector3(6.4, 0.035, 4.4), Color(0.6, 0.75, 1.0), Vector3(0.5, 0.05, 2.5))
	for k in 4:
		B.box(world, Vector3(6.4, 0.04, 0.25), Color(1.0, 0.95, 0.8), Vector3(0.5, 0.052, 0.9 + k * 1.05))
	_window(Vector3(-4.5, 1.9, -10.95), 0.0)
	_window(Vector3(-10.95, 1.9, -3.5), 90.0)
	_window(Vector3(10.95, 1.9, -4.0), -90.0)
	_window(Vector3(10.95, 1.9, 8.2), -90.0)

func _window(p: Vector3, yaw: float) -> void:
	var w := Node3D.new()
	w.position = p
	w.rotation_degrees.y = yaw
	world.add_child(w)
	B.box(w, Vector3(2.2, 1.5, 0.05), Color(0.6, 0.85, 1.0), Vector3.ZERO)
	for f in [[Vector3(2.4, 0.14, 0.12), Vector3(0, 0.8, 0)], [Vector3(2.4, 0.14, 0.12), Vector3(0, -0.8, 0)], [Vector3(0.14, 1.7, 0.12), Vector3(-1.15, 0, 0)], [Vector3(0.14, 1.7, 0.12), Vector3(1.15, 0, 0)], [Vector3(0.08, 1.5, 0.08), Vector3.ZERO], [Vector3(2.2, 0.08, 0.08), Vector3.ZERO]]:
		B.box(w, f[0], TRIM, f[1])
	B.box(w, Vector3(2.6, 0.1, 0.3), TRIM, Vector3(0, -0.88, 0.12))
	for s in [-1.0, 1.0]:
		var c := Node3D.new()
		c.position = Vector3(1.45 * s, 0.85, 0.15)
		w.add_child(c)
		B.box(c, Vector3(0.5, 2.0, 0.06), Color(0.95, 0.45, 0.55), Vector3(0, -1.0, 0))
		B.box(c, Vector3(0.52, 0.12, 0.07), Color(1.0, 0.85, 0.35), Vector3(0, -1.1, 0.01))
		main.wind.add(c, Vector3(0.02, 0.0, 0.03), 0.9)

# ---------------------------------------------------------------- kitchen

func _kitchen(p: Vector3) -> void:
	var counter := B.solid_box(world, Vector3(11, 0.95, 1.1), Color(0.45, 0.75, 0.85), p + Vector3(0, 0.475, 0))
	B.box(counter, Vector3(11.1, 0.08, 1.2), Color(1.0, 0.95, 0.85), Vector3(0, 0.5, 0))
	for i in 6:
		B.box(counter, Vector3(1.6, 0.7, 0.03), Color(0.55, 0.82, 0.9), Vector3(-4.5 + i * 1.8, -0.02, 0.56))
		B.sphere(counter, 0.05, Color(1.0, 0.8, 0.3), Vector3(-4.5 + i * 1.8, 0.2, 0.6))
	# Stove with a steaming pot, a sink, a fridge with drawings on it.
	B.box(counter, Vector3(1.4, 0.04, 0.9), Color(0.25, 0.25, 0.3), Vector3(2.8, 0.56, 0))
	B.cyl(counter, 0.35, 0.3, 0.4, Color(0.9, 0.3, 0.3), Vector3(2.8, 0.78, 0))
	B.box(counter, Vector3(1.2, 0.05, 0.7), Color(0.75, 0.85, 0.9), Vector3(-3.0, 0.55, 0))
	B.cyl(counter, 0.04, 0.04, 0.4, Color(0.8, 0.8, 0.85), Vector3(-3.0, 0.75, -0.4))
	var fridge := B.solid_box(world, Vector3(1.3, 2.5, 1.2), Color(0.95, 0.97, 1.0), Vector3(10.2, 1.25, -10.1))
	B.box(fridge, Vector3(1.32, 0.05, 1.22), Color(0.7, 0.8, 0.9), Vector3(0, 0.35, 0))
	for k in 3:
		B.box(fridge, Vector3(0.3, 0.35, 0.02), [Color(1.0, 0.9, 0.4), Color(0.6, 0.9, 0.6), Color(1.0, 0.6, 0.7)][k], Vector3(-0.35 + k * 0.33, 0.8 - (k % 2) * 0.25, 0.61))
	# Little step stool so the counter is an easy hop.
	B.solid_box(world, Vector3(0.7, 0.45, 0.6), Color(1.0, 0.7, 0.3), p + Vector3(-1.5, 0.225, 1.3))
	# The milk carton.
	milk = main._prop(p + Vector3(-1.5, 1.2, 0.1), 0.3)
	milk.add_to_group("grabbable")
	B.box(milk, Vector3(0.22, 0.34, 0.22), Color(1, 1, 1), Vector3.ZERO)
	B.box(milk, Vector3(0.225, 0.12, 0.225), Color(0.35, 0.6, 1.0), Vector3(0, 0.02, 0))
	B.prism(milk, Vector3(0.22, 0.1, 0.22), Color(0.35, 0.6, 1.0), Vector3(0, 0.22, 0))
	B.add_box_shape(milk, Vector3(0.22, 0.4, 0.22), Vector3(0, 0.02, 0))
	milk.set_meta("hold_offset", Vector3(0, -0.1, -0.05))
	Fx.accent(milk)
	cook = _npc(p + Vector3(1.6, 0, 1.4), Color(0.95, 0.55, 0.3), Color(0.3, 0.35, 0.55), "chef", Color(1, 1, 1), Color(0.45, 0.28, 0.15), Color(1, 1, 1))
	cook.rotation.y = 0.35
	cook.guarded.assign([milk])
	main.markers["milk"] = main._marker(milk, Vector3(0, 1.0, 0))

func _kitchen_table(p: Vector3) -> void:
	var t := B.solid_box(world, Vector3(2.4, 0.08, 1.4), Color(0.95, 0.75, 0.45), p + Vector3(0, 0.8, 0))
	for c in [Vector3(-1.05, -0.4, -0.55), Vector3(1.05, -0.4, -0.55), Vector3(-1.05, -0.4, 0.55), Vector3(1.05, -0.4, 0.55)]:
		B.box(t, Vector3(0.1, 0.8, 0.1), Color(0.8, 0.55, 0.3), c)
	B.add_box_shape(t, Vector3(2.4, 0.8, 1.4), Vector3(0, -0.4, 0))
	B.box(t, Vector3(2.0, 0.01, 1.1), Color(1.0, 0.55, 0.55), Vector3(0, 0.045, 0))
	B.cyl(t, 0.12, 0.1, 0.2, Color(0.4, 0.7, 1.0), Vector3(0.5, 0.14, 0))
	B.cyl(t, 0.25, 0.25, 0.04, Color(1, 1, 1), Vector3(-0.4, 0.06, 0.1))
	for s in [-1.0, 1.0]:
		var ch := B.solid_box(world, Vector3(0.6, 0.08, 0.6), Color(0.55, 0.8, 0.65), p + Vector3(0, 0.5, 1.2 * s))
		B.box(ch, Vector3(0.6, 0.8, 0.08), Color(0.55, 0.8, 0.65), Vector3(0, 0.4, 0.28 * s))
		for c in [Vector3(-0.25, -0.25, -0.25), Vector3(0.25, -0.25, -0.25), Vector3(-0.25, -0.25, 0.25), Vector3(0.25, -0.25, 0.25)]:
			B.box(ch, Vector3(0.06, 0.5, 0.06), Color(0.8, 0.55, 0.3), c)
		B.add_box_shape(ch, Vector3(0.6, 0.5, 0.6), Vector3(0, -0.25, 0))

# ---------------------------------------------------------------- living room

func _sofa_corner(p: Vector3) -> void:
	var col := Color(0.4, 0.5, 0.9)
	sofa = StaticBody3D.new()
	sofa.position = p
	world.add_child(sofa)
	B.box(sofa, Vector3(1.3, 0.5, 3.4), col, Vector3(0.1, 0.25, 0))
	B.box(sofa, Vector3(0.4, 1.15, 3.4), col.darkened(0.1), Vector3(-0.45, 0.58, 0))
	for z in [-1.85, 1.85]:
		B.box(sofa, Vector3(1.3, 0.8, 0.35), col.darkened(0.05), Vector3(0.1, 0.4, z))
	for z in [-0.8, 0.8]:
		B.box(sofa, Vector3(1.0, 0.2, 1.5), col.lightened(0.15), Vector3(0.2, 0.6, z))
	B.box(sofa, Vector3(0.25, 0.45, 0.45), Color(1.0, 0.8, 0.3), Vector3(-0.1, 0.9, -1.1), Vector3(0, 0, -15))
	B.box(sofa, Vector3(0.25, 0.45, 0.45), Color(1.0, 0.5, 0.6), Vector3(-0.1, 0.9, 1.1), Vector3(0, 0, -15))
	B.add_box_shape(sofa, Vector3(1.3, 0.7, 3.9), Vector3(0.1, 0.35, 0))
	B.add_box_shape(sofa, Vector3(0.4, 1.15, 3.4), Vector3(-0.45, 0.58, 0))
	sofa.set_script(preload("res://scripts/pokeable.gd"))
	sofa.add_to_group("pokeable")
	sofa.poked.connect(_scratch_sofa)
	main.markers["sofa"] = main._marker(sofa, Vector3(0.3, 1.9, 0))
	# Round rug and a side table with the flower vase.
	B.cyl(world, 2.0, 2.0, 0.03, Color(1.0, 0.75, 0.4), p + Vector3(3.2, 0.03, 0), Vector3.ZERO, 28)
	B.cyl(world, 1.4, 1.4, 0.035, Color(0.95, 0.5, 0.45), p + Vector3(3.2, 0.04, 0), Vector3.ZERO, 28)
	var st := B.solid_box(world, Vector3(0.7, 0.06, 0.7), Color(0.95, 0.75, 0.45), p + Vector3(0.1, 0.72, 2.6))
	B.box(st, Vector3(0.12, 0.7, 0.12), Color(0.8, 0.55, 0.3), Vector3(0, -0.36, 0))
	B.cyl(st, 0.25, 0.3, 0.05, Color(0.8, 0.55, 0.3), Vector3(0, -0.7, 0))
	B.add_box_shape(st, Vector3(0.4, 0.72, 0.4), Vector3(0, -0.36, 0))
	vase = main._prop(p + Vector3(0.1, 0.99, 2.6), 0.4)
	B.cyl(vase, 0.1, 0.14, 0.4, Color(0.35, 0.75, 0.95), Vector3.ZERO, Vector3.ZERO, 12)
	B.cyl(vase, 0.12, 0.1, 0.06, Color(0.3, 0.65, 0.85), Vector3(0, 0.2, 0), Vector3.ZERO, 12)
	for k in 3:
		var a := k * TAU / 3.0
		B.cyl(vase, 0.012, 0.012, 0.35, Color(0.3, 0.65, 0.3), Vector3(cos(a) * 0.05, 0.35, sin(a) * 0.05))
		B.sphere(vase, 0.08, [Color(1.0, 0.4, 0.5), Color(1.0, 0.85, 0.3), Color(0.8, 0.5, 1.0)][k], Vector3(cos(a) * 0.07, 0.55, sin(a) * 0.07))
	B.add_cyl_shape(vase, 0.13, 0.4, Vector3.ZERO)
	vase.center_of_mass_mode = RigidBody3D.CENTER_OF_MASS_MODE_CUSTOM
	vase.center_of_mass = Vector3(0, 0.1, 0)
	main.markers["vase"] = main._marker(vase, Vector3(0, 1.0, 0))
	# Steps up to the table: a pouffe.
	B.cyl(world, 0.35, 0.35, 0.4, Color(0.95, 0.55, 0.7), p + Vector3(1.0, 0.2, 3.5))
	var pf := StaticBody3D.new()
	world.add_child(pf)
	B.add_cyl_shape(pf, 0.35, 0.4, p + Vector3(1.0, 0.2, 3.5))

func _scratch_sofa() -> void:
	if main.done.has("sofa"):
		return
	_scratches += 1
	var side := sofa.global_position + Vector3(0.78, 0.0, -0.7 + _scratches * 0.35)
	for k in 3:
		B.box(world, Vector3(0.02, 0.3, 0.025), Color(0.9, 0.92, 1.0), side + Vector3(0, 0.22 + k * 0.02, k * 0.06), Vector3(0, 0, 0))
	Fx.dust(world, side + Vector3(0.1, 0.4, 0), 8)
	Fx.jiggle(sofa, 0.5)
	Sfx.play("flap", 1.6, -4.0)
	Fx.word(world, side + Vector3(0.3, 1.2, 0), "SCRITCH!", Color(0.75, 0.8, 1.0), 0.8)
	if _scratches >= 3:
		main.complete("sofa")
		_startle_near(sofa.global_position, 9.0)

func _block_tower(p: Vector3) -> void:
	var cols := [Color(0.95, 0.3, 0.3), Color(0.3, 0.6, 1.0), Color(1.0, 0.85, 0.2), Color(0.4, 0.85, 0.4), Color(0.85, 0.45, 1.0)]
	for i in 5:
		var b: RigidBody3D = main._prop(p + Vector3(0, 0.21 + i * 0.41, 0), 0.25)
		b.rotation.y = (i % 2) * 0.2
		B.box(b, Vector3(0.4, 0.4, 0.4), cols[i], Vector3.ZERO)
		B.box(b, Vector3(0.2, 0.2, 0.41), Color(1, 1, 1, 1), Vector3.ZERO)
		B.add_box_shape(b, Vector3(0.4, 0.4, 0.4), Vector3.ZERO)
		blocks.append(b)
	main.markers["blocks"] = main._marker(blocks[4], Vector3(0, 0.7, 0))
	# A toy box beside it.
	var tb := B.solid_box(world, Vector3(1.0, 0.6, 0.7), Color(0.95, 0.6, 0.25), p + Vector3(-1.6, 0.3, -0.8))
	B.box(tb, Vector3(1.02, 0.12, 0.72), Color(1.0, 0.85, 0.35), Vector3(0, 0.15, 0))
	B.sphere(tb, 0.16, Color(0.3, 0.6, 1.0), Vector3(-0.2, 0.38, 0))
	B.sphere(tb, 0.12, Color(1.0, 0.4, 0.5), Vector3(0.25, 0.36, 0.1))

func _piano_mat(p: Vector3) -> void:
	var cols := [Color(1.0, 0.35, 0.35), Color(1.0, 0.6, 0.25), Color(1.0, 0.88, 0.3), Color(0.45, 0.85, 0.4), Color(0.3, 0.8, 0.85), Color(0.35, 0.55, 1.0), Color(0.65, 0.45, 1.0), Color(1.0, 0.5, 0.8)]
	B.box(world, Vector3(8 * 0.6 + 0.3, 0.03, 2.0), Color(0.2, 0.2, 0.25), p + Vector3(0, 0.03, 0))
	for i in 8:
		var k := Node3D.new()
		k.position = p + Vector3(-2.1 + i * 0.6, 0.06, 0.1)
		world.add_child(k)
		B.box(k, Vector3(0.52, 0.04, 1.6), cols[i], Vector3.ZERO)
		if i not in [2, 6]:
			B.box(k, Vector3(0.3, 0.05, 0.8), Color(0.15, 0.15, 0.2), Vector3(0.3, 0.01, -0.45))
		var area := Area3D.new()
		area.collision_mask = 4
		k.add_child(area)
		B.add_box_shape(area, Vector3(0.5, 0.6, 1.6), Vector3(0, 0.3, 0))
		var idx := i
		area.body_entered.connect(func(b):
			if b == main.cat:
				_play_key(idx))
		keys.append(k)
	main.markers["piano"] = main._marker(world, p + Vector3(0, 1.6, 0))

func _play_key(i: int) -> void:
	var k := keys[i]
	Sfx.play("ding", PITCH[i] * 0.8, -3.0)
	var tw := k.create_tween()
	tw.tween_property(k, "position:y", 0.03, 0.06)
	tw.tween_property(k, "position:y", 0.06, 0.2)
	Fx.word(world, k.global_position + Vector3(0, 1.1, 0), NOTES[i], Color(1.0, 0.85, 0.4), 0.6)
	_keys_played[i] = true
	if _keys_played.size() >= 5 and not main.done.has("piano"):
		Fx.word(world, k.global_position + Vector3(0, 2.0, 0), "BRAVO!", Color(1.0, 0.6, 0.85), 1.1)
		main.complete("piano")
		_startle_near(k.global_position, 8.0)

## A clockwork mouse that whirrs about the living room in little bursts, darting away
## when the cat gets close, then stopping to wind down (that's the moment to pounce).
func _windup_mouse(p: Vector3) -> void:
	mouse = main._prop(p, 0.3)
	mouse.add_to_group("grabbable")
	mouse.lock_rotation = true
	_mouse_body = Node3D.new()
	mouse.add_child(_mouse_body)
	var grey := Color(0.7, 0.72, 0.8)
	B.sphere(_mouse_body, 0.17, grey, Vector3(0, 0.0, 0), Vector3(0.9, 0.75, 1.4))
	B.sphere(_mouse_body, 0.08, Color(1.0, 0.65, 0.75), Vector3(0, 0.03, -0.25))
	for s in [-1.0, 1.0]:
		B.cyl(_mouse_body, 0.08, 0.08, 0.02, Color(1.0, 0.7, 0.8), Vector3(0.09 * s, 0.13, -0.12), Vector3(80, 0, 0))
		B.sphere(_mouse_body, 0.022, Color(0.1, 0.1, 0.15), Vector3(0.06 * s, 0.07, -0.2))
	B.cyl(_mouse_body, 0.012, 0.012, 0.35, Color(1.0, 0.65, 0.75), Vector3(0, 0.0, 0.38), Vector3(70, 0, 0))
	_mouse_key = Node3D.new()
	_mouse_key.position = Vector3(0, 0.18, 0.05)
	_mouse_body.add_child(_mouse_key)
	B.cyl(_mouse_key, 0.015, 0.015, 0.1, Color(1.0, 0.8, 0.3), Vector3(0, 0, 0))
	B.box(_mouse_key, Vector3(0.16, 0.06, 0.02), Color(1.0, 0.8, 0.3), Vector3(0, 0.06, 0))
	var sh := SphereShape3D.new()
	sh.radius = 0.15
	var cs := CollisionShape3D.new()
	cs.shape = sh
	mouse.add_child(cs)
	mouse.set_meta("hold_offset", Vector3(0, -0.05, -0.1))
	Fx.accent(mouse)
	main.markers["mouse"] = main._marker(mouse, Vector3(0, 0.9, 0))

func _move_mouse(delta: float) -> void:
	if mouse == null or mouse.freeze or mouse.get_parent() != world:
		return
	_mouse_t = fmod(_mouse_t + delta, 5.0)
	var running := _mouse_t < 3.5
	var v := mouse.linear_velocity
	var spd := 0.0
	if running:
		_mouse_dir += sin(_t * 1.7) * delta * 2.0
		spd = 1.4
		var cat: CharacterBody3D = main.cat
		if cat:
			var away := mouse.global_position - cat.global_position
			away.y = 0
			if away.length() < 2.5:
				_mouse_dir = lerp_angle(_mouse_dir, atan2(-away.x, -away.z), min(1.0, 6.0 * delta))
				spd = 3.2
		var home := Vector3(-1.0, 0, 3.5)
		var off := mouse.global_position - home
		off.y = 0
		if off.length() > 5.5:
			_mouse_dir = lerp_angle(_mouse_dir, atan2(off.x, off.z), min(1.0, 4.0 * delta))
	var dir := Vector3(-sin(_mouse_dir), 0, -cos(_mouse_dir))
	mouse.linear_velocity = Vector3(dir.x * spd, v.y, dir.z * spd)
	_mouse_body.rotation.y = _mouse_dir
	_mouse_body.position.y = absf(sin(_t * 30.0)) * 0.015 if running else 0.0

func _window_seat(p: Vector3) -> void:
	var seat := B.solid_box(world, Vector3(1.4, 0.5, 2.6), Color(0.95, 0.85, 0.65), p + Vector3(1.4, 0.25, 0))
	B.box(seat, Vector3(1.3, 0.15, 2.5), Color(0.6, 0.75, 1.0), Vector3(0, 0.3, 0))
	main._nap_spot(p)

func _decor() -> void:
	# Bookshelf on the east wall.
	var bs := B.solid_box(world, Vector3(0.5, 2.2, 2.4), Color(0.75, 0.5, 0.3), Vector3(10.7, 1.1, 0.5))
	var bcols := [Color(0.9, 0.3, 0.3), Color(0.3, 0.6, 1.0), Color(1.0, 0.85, 0.3), Color(0.45, 0.8, 0.45), Color(0.85, 0.5, 1.0)]
	for shelf in 3:
		B.box(bs, Vector3(0.52, 0.05, 2.3), Color(0.65, 0.42, 0.25), Vector3(0, -0.6 + shelf * 0.7, 0))
		for b in 8:
			var hgt := 0.4 + (b * 7 % 5) * 0.04
			B.box(bs, Vector3(0.3, hgt, 0.2), bcols[(b + shelf) % 5], Vector3(-0.15, -0.58 + shelf * 0.7 + hgt / 2, -1.0 + b * 0.27))
	# Floor lamp that glows in the evening.
	var lamp := StaticBody3D.new()
	lamp.position = Vector3(-10.2, 0, -0.6)
	world.add_child(lamp)
	B.cyl(lamp, 0.25, 0.28, 0.08, Color(0.3, 0.3, 0.4), Vector3(0, 0.04, 0))
	B.cyl(lamp, 0.03, 0.03, 1.9, Color(0.3, 0.3, 0.4), Vector3(0, 0.95, 0))
	B.cyl(lamp, 0.22, 0.4, 0.45, Color(1.0, 0.8, 0.5), Vector3(0, 2.0, 0))
	var bulb := B.sphere(lamp, 0.16, Color(1.0, 0.92, 0.5), Vector3(0, 1.82, 0))
	var bm: StandardMaterial3D = bulb.material_override.duplicate()
	bm.emission_enabled = true
	bm.emission = Color(1.0, 0.85, 0.45)
	bm.emission_energy_multiplier = 0.0
	bulb.material_override = bm
	bulb.add_to_group("lamp_bulb")
	B.add_cyl_shape(lamp, 0.12, 2.2, Vector3(0, 1.1, 0))
	# Pictures on the walls (simple shapes: a sun, a fish, a house).
	for pic in [[Vector3(-9, 2.1, -10.95), 0.0, Color(1.0, 0.85, 0.3)], [Vector3(-10.95, 2.1, 3.0), 90.0, Color(0.45, 0.65, 0.95)], [Vector3(2.0, 2.2, -10.95), 0.0, Color(0.95, 0.5, 0.6)]]:
		var fr := Node3D.new()
		fr.position = pic[0]
		fr.rotation_degrees.y = pic[1]
		world.add_child(fr)
		B.box(fr, Vector3(1.0, 0.8, 0.05), Color(0.7, 0.45, 0.25), Vector3.ZERO)
		B.box(fr, Vector3(0.84, 0.64, 0.06), Color(1.0, 0.98, 0.92), Vector3.ZERO)
		B.sphere(fr, 0.16, pic[2], Vector3(0, 0, 0.04), Vector3(1, 1, 0.2))
	# Potted plants in the corners and a cat flap rug by the door.
	for c in [Vector3(-10.3, 0, -10.3), Vector3(-10.3, 0, 10.0), Vector3(10.3, 0, 10.2)]:
		B.cyl(world, 0.35, 0.28, 0.55, Color(0.9, 0.5, 0.35), c + Vector3(0, 0.28, 0))
		B.sphere(world, 0.55, Color(0.3, 0.72, 0.35), c + Vector3(0, 1.0, 0), Vector3(1, 1.3, 1))
		var sb := StaticBody3D.new()
		world.add_child(sb)
		B.add_cyl_shape(sb, 0.35, 1.2, c + Vector3(0, 0.6, 0))

func _npc(p: Vector3, shirt: Color, pants: Color, hat: String, hat_col: Color, hair: Color, apron := Color.TRANSPARENT) -> CharacterBody3D:
	var n := NpcScript.new()
	n.apron = apron
	n.main = main
	n.shirt = shirt
	n.pants = pants
	n.hat = hat
	n.hat_color = hat_col
	n.hair = hair
	world.add_child(n)
	n.global_position = p
	n.setup()
	return n
