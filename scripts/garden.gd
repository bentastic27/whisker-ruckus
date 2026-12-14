extends Node3D
## The back garden: a second area with its own picture tasks and a cool green palette.
## Reached from the "Where to?" page. Built in code like the town square.
##
## Tasks: steal a sock off the washing line (the gardener wants it back), turn on the
## sprinkler at the garden tap, chase the butterflies, roll the big pumpkin into the pond,
## jump into the leaf pile, knock over the garden gnome, then nap in the hay barrow.

const NpcScript := preload("res://scripts/npc.gd")
const TASKS := ["sock", "hose", "butterflies", "pumpkin", "leaves", "gnome", "nap"]
const SPAWN := Vector3(0, 0.2, 9)

var main: Node
var rain: Node3D
var _tap: StaticBody3D
var world: Node3D
var gardener: CharacterBody3D
var socks: Array[RigidBody3D] = []
var pumpkin: RigidBody3D
var gnome: RigidBody3D
var butterflies: Array[Node3D] = []
var _bf_home := Vector3(-6, 0, -1)
var _bf_flee := 0.0
var _spray: CPUParticles3D
var _leaf_pile: Node3D
var _leaves_done := false
var _t := 0.0

# Cool greens with lilac and teal accents.
const LAWN := Color(0.24, 0.6, 0.3)
const LAWN2 := Color(0.2, 0.53, 0.27)
const FENCE := Color(0.35, 0.72, 0.7)
const PATH := Color(0.72, 0.66, 0.56)

func build() -> void:
	world = main.world
	_ground_and_fence()
	_house_wall()
	_washing_line(Vector3(-5, 0, -7))
	_tap_and_sprinkler(Vector3(3.2, 0, -10.6), Vector3(4.5, 0, -4.5))
	_flower_bed(_bf_home)
	_butterflies(5)
	_pond(Vector3(6.5, 0, 4.5))
	_pumpkin_patch(Vector3(2.8, 0, 2.2))
	_leaf_pile_at(Vector3(-7, 0, 6))
	_gnome_at(Vector3(8.5, 0, -6.5))
	_shed(Vector3(-9.5, 0, -9.5))
	_veg_patch(Vector3(-1, 0, -3))
	main._nap_spot(Vector3(-2.5, 0, 10.5))
	_hay_barrow(Vector3(-2.5, 0, 10.5))
	_gardener(Vector3(-1.5, 0, -1.2))

## LAN play: a friend did this task, show it here too.
func net_effect(id: String) -> void:
	match id:
		"hose":
			if _tap:
				_tap.poked.emit()
		"butterflies":
			_scatter_butterflies()
		"leaves":
			if not _leaves_done:
				_burst_leaves()

func after_cat(cat: CharacterBody3D) -> void:
	gardener.cat = cat
	# Now and then a gentle shower passes over.
	rain = preload("res://scripts/rain.gd").new()
	rain.main = main
	world.add_child(rain)
	cat.grabbed.connect(func(item):
		if socks.has(item):
			main.complete("sock"))
	main.paws.add_splat(Vector3(6.5, 0, 4.5), 2.0, Color(0.35, 0.6, 0.95))

func chasers() -> Array:
	return [gardener]

# ---------------------------------------------------------------- per frame

func _process(delta: float) -> void:
	_t += delta
	if main.cat == null:
		return
	_update_butterflies(delta)
	if not main.playing:
		return
	if gnome and not gnome.has_meta("tipped"):
		var to: Vector3 = gnome.global_position - main.cat.global_position
		to.y = 0
		var spd: float = Vector2(main.cat.velocity.x, main.cat.velocity.z).length()
		if to.length() < 0.75 and spd > 1.0:
			# Bumped at a walking pace: give it a push up high so it topples over.
			gnome.set_meta("tipped", true)
			gnome.sleeping = false
			gnome.apply_impulse(to.normalized() * 1.1, Vector3(0, 0.35, 0))
	if not main.done.has("gnome") and gnome and gnome.global_transform.basis.y.dot(Vector3.UP) < 0.45:
		Sfx.play("bonk", 0.8)
		Fx.word(world, gnome.global_position + Vector3(0, 1.0, 0), "BONK!", Color(1.0, 0.8, 0.2))
		main.complete("gnome")
		_startle_near(gnome.global_position, 9.0)
	if not _leaves_done and main.cat.global_position.distance_to(_leaf_pile.global_position) < 1.2:
		_burst_leaves()

func hear_meow(pos: Vector3) -> void:
	if pos.distance_to(_bf_home) < 5.0:
		_scatter_butterflies()
	var d: float = gardener.global_position.distance_to(pos)
	if d < 4.0:
		gardener.charmed()

func _startle_near(pos: Vector3, radius: float) -> void:
	if gardener.global_position.distance_to(pos) < radius:
		gardener.startle(pos)

# ---------------------------------------------------------------- ground

func _ground_and_fence() -> void:
	B.solid_box(world, Vector3(60, 1, 60), LAWN, Vector3(0, -0.5, 0))
	var rng := RandomNumberGenerator.new()
	rng.seed = 21
	# Mown stripes and a stepping-stone path from the back door to the gate.
	for i in 12:
		B.box(world, Vector3(2.0, 0.01, 26), LAWN2 if i % 2 == 0 else LAWN, Vector3(-11 + i * 2.0, 0.004, 0))
	for i in 9:
		var p := Vector3(rng.randf_range(-0.3, 0.3), 0.02, -9.5 + i * 2.2)
		B.cyl(world, 0.45, 0.45, 0.04, PATH, p, Vector3.ZERO, 10)
	# Picket fence all round (with solid invisible walls behind it).
	for side in 4:
		for k in 25:
			var t := -12.0 + k
			var p: Vector3
			match side:
				0: p = Vector3(t, 0, -12.5)
				1: p = Vector3(t, 0, 12.5)
				2: p = Vector3(-12.5, 0, t)
				3: p = Vector3(12.5, 0, t)
			if side == 0 and abs(t) < 4.5:
				continue  # the house wall is here
			B.box(world, Vector3(0.22, 1.1, 0.08), FENCE, p + Vector3(0, 0.55, 0), Vector3(0, 90 if side >= 2 else 0, 0))
			B.prism(world, Vector3(0.22, 0.18, 0.08), FENCE, p + Vector3(0, 1.19, 0), Vector3(0, 90 if side >= 2 else 0, 0))
	for w in [[Vector3(26, 4, 1), Vector3(0, 2, 13.2)], [Vector3(26, 4, 1), Vector3(0, 2, -13.2)], [Vector3(1, 4, 26), Vector3(-13.2, 2, 0)], [Vector3(1, 4, 26), Vector3(13.2, 2, 0)]]:
		var sb := StaticBody3D.new()
		sb.add_to_group("bounds")  # the camera ignores invisible walls
		world.add_child(sb)
		B.add_box_shape(sb, w[0], w[1])
	for z in [-12.5, 12.5]:
		B.box(world, Vector3(25, 0.1, 0.06), FENCE.darkened(0.15), Vector3(0, 0.75, z))
	for x in [-12.5, 12.5]:
		B.box(world, Vector3(0.06, 0.1, 25), FENCE.darkened(0.15), Vector3(x, 0.75, 0))
	# Trees beyond the fence.
	for p in [Vector3(-15, 0, -6), Vector3(-15.5, 0, 5), Vector3(15, 0, -3), Vector3(15.5, 0, 8), Vector3(-6, 0, 15.5), Vector3(7, 0, 15)]:
		main._tree(p, rng.randf_range(1.0, 1.3))

func _house_wall() -> void:
	# The back of a house, with the door the cat came out of.
	var sb := B.solid_box(world, Vector3(9, 5.5, 1), Color(0.75, 0.85, 1.0), Vector3(0, 2.75, -13))
	B.box(sb, Vector3(1.3, 2.2, 0.1), Color(0.55, 0.45, 0.8), Vector3(0, -1.65, 0.52))
	B.sphere(sb, 0.07, Color(1, 0.85, 0.3), Vector3(0.45, -1.7, 0.6))
	for x in [-3.0, 3.0]:
		B.box(sb, Vector3(1.3, 1.2, 0.06), Color.WHITE, Vector3(x, 0.3, 0.52))
		B.box(sb, Vector3(1.1, 1.0, 0.08), Color(0.6, 0.85, 1.0), Vector3(x, 0.3, 0.53))
	B.prism(sb, Vector3(9.6, 1.6, 1.6), Color(0.3, 0.45, 0.75), Vector3(0, 3.5, 0))
	B.box(sb, Vector3(2, 0.15, 1.2), Color(0.85, 0.8, 0.75), Vector3(0, -2.68, 1.0))  # step

func _shed(p: Vector3) -> void:
	var sb := B.solid_box(world, Vector3(3.2, 2.6, 2.4), Color(0.55, 0.8, 0.55), p + Vector3(0, 1.3, 0))
	B.prism(sb, Vector3(3.6, 1.0, 2.8), Color(0.45, 0.3, 0.55), Vector3(0, 1.8, 0))
	B.box(sb, Vector3(1.0, 1.8, 0.08), Color(0.4, 0.6, 0.4), Vector3(0.6, -0.4, 1.22))
	B.box(sb, Vector3(0.7, 0.6, 0.06), Color(0.6, 0.85, 1.0), Vector3(-0.8, 0.2, 1.22))

func _veg_patch(p: Vector3) -> void:
	var sb := B.solid_box(world, Vector3(4.4, 0.25, 1.6), Color(0.5, 0.35, 0.25), p + Vector3(0, 0.125, 0))
	B.box(sb, Vector3(4.2, 0.05, 1.4), Color(0.35, 0.24, 0.17), Vector3(0, 0.13, 0))
	for i in 7:
		var x := -1.8 + i * 0.6
		B.cyl(sb, 0.07, 0.02, 0.25, Color(1.0, 0.55, 0.15), Vector3(x, 0.12, -0.3))  # carrot tops poking out
		for k in 3:
			B.prism(sb, Vector3(0.08, 0.3, 0.02), Color(0.3, 0.8, 0.3), Vector3(x + (k - 1) * 0.05, 0.38, -0.3), Vector3(0, k * 60, (k - 1) * 20))
		B.sphere(sb, 0.16, Color(0.4, 0.85, 0.35), Vector3(x + 0.1, 0.25, 0.35), Vector3(1, 0.8, 1))  # lettuces

# ---------------------------------------------------------------- tasks

func _washing_line(p: Vector3) -> void:
	# Low line, so a little cat can reach the socks without jumping.
	for x in [-3.0, 3.0]:
		B.solid_box(world, Vector3(0.14, 1.8, 0.14), Color(0.85, 0.85, 0.9), p + Vector3(x, 0.9, 0))
	B.cyl(world, 0.012, 0.012, 6.0, Color(0.95, 0.95, 0.95), p + Vector3(0, 1.62, 0), Vector3(0, 0, 90))
	# A big striped shirt and a towel just for show.
	var shirt := Node3D.new()
	shirt.position = p + Vector3(-1.8, 1.2, 0)
	world.add_child(shirt)
	B.box(shirt, Vector3(0.9, 0.8, 0.04), Color(0.95, 0.55, 0.7), Vector3.ZERO)
	B.box(shirt, Vector3(0.4, 0.3, 0.04), Color(0.95, 0.55, 0.7), Vector3(-0.6, 0.22, 0), Vector3(0, 0, 25))
	B.box(shirt, Vector3(0.4, 0.3, 0.04), Color(0.95, 0.55, 0.7), Vector3(0.6, 0.22, 0), Vector3(0, 0, -25))
	main.wind.add(shirt, Vector3(0.18, 0.0, 0.04), 1.8)
	var towel := Node3D.new()
	towel.position = p + Vector3(1.9, 1.15, 0)
	world.add_child(towel)
	B.box(towel, Vector3(0.8, 0.95, 0.03), Color(0.45, 0.75, 1.0), Vector3.ZERO)
	B.box(towel, Vector3(0.8, 0.08, 0.035), Color.WHITE, Vector3(0, -0.3, 0))
	main.wind.add(towel, Vector3(0.2, 0.0, 0.03), 1.6)
	# Three socks the cat can pinch. They hang frozen on the line until grabbed.
	var cols := [Color(1.0, 0.85, 0.2), Color(0.55, 0.85, 0.35), Color(0.6, 0.5, 1.0)]
	for i in 3:
		var hp: Vector3 = p + Vector3(-0.6 + i * 0.6, 1.3, 0)
		var s: RigidBody3D = main._prop(hp, 0.2)
		s.add_to_group("grabbable")
		s.set_meta("keep_frozen", true)
		var c: Color = cols[i]
		B.box(s, Vector3(0.14, 0.42, 0.06), c, Vector3(0, 0.05, 0))
		B.box(s, Vector3(0.26, 0.13, 0.06), c, Vector3(0.06, -0.16, 0))
		B.box(s, Vector3(0.15, 0.06, 0.065), Color.WHITE, Vector3(0, 0.24, 0))  # cuff
		B.box(s, Vector3(0.04, 0.1, 0.08), Color(0.9, 0.3, 0.3), Vector3(0, 0.3, 0))  # peg
		B.add_box_shape(s, Vector3(0.26, 0.5, 0.1), Vector3.ZERO)
		s.set_meta("hold_offset", Vector3(0, -0.12, -0.05))
		s.freeze = true
		Fx.accent(s)
		socks.append(s)
	main.markers["sock"] = main._marker(world, p + Vector3(0, 2.3, 0))

func _tap_and_sprinkler(tap_pos: Vector3, spr_pos: Vector3) -> void:
	# Garden tap on the house wall: poke it to start the sprinkler.
	var tap := StaticBody3D.new()
	tap.position = tap_pos
	world.add_child(tap)
	B.cyl(tap, 0.05, 0.05, 0.8, Color(0.6, 0.6, 0.65), Vector3(0, 0.4, 0))
	var handle := Node3D.new()
	handle.position = Vector3(0, 0.85, 0.05)
	tap.add_child(handle)
	B.cyl(handle, 0.14, 0.14, 0.05, Color(0.9, 0.25, 0.3), Vector3.ZERO, Vector3(90, 0, 0), 8)
	Fx.accent(handle)
	B.add_box_shape(tap, Vector3(0.4, 1.0, 0.4), Vector3(0, 0.5, 0))
	# Hose snaking over the lawn to the sprinkler.
	var a := tap_pos + Vector3(0, 0.05, 0.3)
	var b := spr_pos + Vector3(0, 0.05, 0)
	var n := 8
	for i in n:
		var t0 := float(i) / n
		var t1 := float(i + 1) / n
		var p0 := a.lerp(b, t0) + Vector3(sin(t0 * PI * 2.0) * 0.8, 0, 0)
		var p1 := a.lerp(b, t1) + Vector3(sin(t1 * PI * 2.0) * 0.8, 0, 0)
		var mid := (p0 + p1) / 2.0
		var seg := B.cyl(world, 0.05, 0.05, p0.distance_to(p1) + 0.05, Color(0.2, 0.7, 0.35), mid)
		seg.look_at_from_position(mid, p1, Vector3.UP)
		seg.rotate_object_local(Vector3.RIGHT, PI / 2.0)
	var spr := Node3D.new()
	spr.position = spr_pos
	world.add_child(spr)
	B.cyl(spr, 0.25, 0.3, 0.12, Color(0.95, 0.8, 0.2), Vector3(0, 0.06, 0))
	B.cyl(spr, 0.05, 0.05, 0.25, Color(0.6, 0.6, 0.65), Vector3(0, 0.2, 0))
	_spray = CPUParticles3D.new()
	_spray.position = Vector3(0, 0.35, 0)
	_spray.emitting = false
	_spray.amount = 120
	_spray.lifetime = 1.1
	_spray.direction = Vector3.UP
	_spray.spread = 55.0
	_spray.initial_velocity_min = 3.5
	_spray.initial_velocity_max = 5.0
	_spray.gravity = Vector3(0, -9.8, 0)
	var dm := SphereMesh.new()
	dm.radius = 0.04
	dm.height = 0.08
	dm.radial_segments = 6
	dm.rings = 3
	_spray.mesh = dm
	var wm := StandardMaterial3D.new()
	wm.albedo_color = Color(0.5, 0.8, 1.0, 0.8)
	wm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_spray.material_override = wm
	spr.add_child(_spray)
	tap.add_to_group("pokeable")
	tap.set_script(preload("res://scripts/pokeable.gd"))
	_tap = tap
	tap.poked.connect(func():
		Sfx.play("splash", 1.4)
		var tw := handle.create_tween()
		tw.tween_property(handle, "rotation:z", TAU, 0.4)
		tw.tween_property(handle, "rotation:z", 0.0, 0.0)
		_spray.emitting = true
		Fx.word(world, spr_pos + Vector3(0, 2.2, 0), "SPLOOSH!", Color(0.45, 0.8, 1.0))
		get_tree().create_timer(4.0).timeout.connect(func(): _spray.emitting = false)
		main.complete("hose")
		_startle_near(spr_pos, 7.0))
	main.markers["hose"] = main._marker(tap, Vector3(0, 1.6, 0))

func _flower_bed(c: Vector3) -> void:
	var sb := B.solid_box(world, Vector3(4.0, 0.3, 2.0), Color(0.45, 0.32, 0.25), c + Vector3(0, 0.15, 0))
	var cols := [Color(0.75, 0.55, 1.0), Color(1.0, 0.6, 0.8), Color(1.0, 0.95, 0.4), Color(0.55, 0.75, 1.0)]
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for i in 16:
		var stem := Node3D.new()
		stem.position = Vector3(rng.randf_range(-1.7, 1.7), 0.15, rng.randf_range(-0.8, 0.8))
		sb.add_child(stem)
		B.cyl(stem, 0.015, 0.015, 0.4, Color(0.25, 0.6, 0.3), Vector3(0, 0.2, 0))
		B.sphere(stem, 0.1, cols[i % cols.size()], Vector3(0, 0.42, 0), Vector3(1, 0.6, 1))
		B.sphere(stem, 0.04, Color(1, 0.85, 0.3), Vector3(0, 0.47, 0))
		main.wind.add(stem, Vector3(0.12, 0.0, 0.2), 2.3)

func _butterflies(count: int) -> void:
	var cols := [Color(1.0, 0.6, 0.15), Color(0.5, 0.75, 1.0), Color(1.0, 0.55, 0.85), Color(1.0, 0.9, 0.3), Color(0.7, 0.5, 1.0)]
	for i in count:
		var b := Node3D.new()
		world.add_child(b)
		b.position = _bf_home + Vector3(randf_range(-1.5, 1.5), 1.0, randf_range(-0.7, 0.7))
		var c: Color = cols[i % cols.size()]
		B.capsule(b, 0.02, 0.14, Color(0.2, 0.15, 0.2), Vector3.ZERO, Vector3(90, 0, 0))
		for s in [-1, 1]:
			var w := Node3D.new()
			w.name = "W" + str(s)
			b.add_child(w)
			B.box(w, Vector3(0.16, 0.01, 0.14), c, Vector3(0.09 * s, 0, -0.02))
			B.box(w, Vector3(0.11, 0.01, 0.1), c.lightened(0.25), Vector3(0.07 * s, 0, 0.08))
		b.set_meta("phase", randf() * TAU)
		butterflies.append(b)
	main.markers["butterflies"] = main._marker(world, _bf_home + Vector3(0, 2.4, 0))

func _update_butterflies(delta: float) -> void:
	_bf_flee = max(0.0, _bf_flee - delta)
	var cat_pos: Vector3 = main.cat.global_position
	if _bf_flee <= 0.0 and Vector2(cat_pos.x - _bf_home.x, cat_pos.z - _bf_home.z).length() < 2.4 and main.playing:
		_scatter_butterflies()
	for b in butterflies:
		var ph: float = b.get_meta("phase")
		var flap := sin(_t * 18.0 + ph) * 0.9
		b.get_node("W-1").rotation.z = flap
		b.get_node("W1").rotation.z = -flap
		var goal: Vector3
		if _bf_flee > 0.0:
			goal = _bf_home + Vector3(cos(ph + _t * 0.6) * 4.0, 3.2 + sin(_t + ph), sin(ph + _t * 0.6) * 4.0)
		else:
			goal = _bf_home + Vector3(cos(ph + _t * 0.7) * 1.4, 0.9 + sin(_t * 1.3 + ph) * 0.3, sin(ph * 1.7 + _t * 0.5) * 0.7)
		var prev := b.position
		b.position = b.position.lerp(goal, min(1.0, delta * (2.5 if _bf_flee > 0.0 else 1.2)))
		var mv := b.position - prev
		if Vector2(mv.x, mv.z).length() > 0.001:
			b.rotation.y = atan2(-mv.x, -mv.z)

func _scatter_butterflies() -> void:
	if _bf_flee > 0.0:
		return
	_bf_flee = 6.0
	Sfx.play("flap", 1.6, -4.0)
	Fx.word(world, _bf_home + Vector3(0, 2.0, 0), "FLUTTER!", Color(1.0, 0.7, 0.95), 0.9)
	main.complete("butterflies")

func _pond(c: Vector3) -> void:
	var water := B.cyl(world, 2.2, 2.2, 0.04, Color(0.35, 0.65, 0.95), c + Vector3(0, 0.03, 0), Vector3.ZERO, 24)
	var wm := StandardMaterial3D.new()
	wm.albedo_color = Color(0.35, 0.7, 1.0, 0.85)
	wm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	wm.roughness = 0.1
	water.material_override = wm
	# Rounded stones around the back half only, so things can roll in from the front.
	var gap := atan2(2.2 - c.z, 2.8 - c.x)  # towards the pumpkin
	for i in 11:
		var a := gap + deg_to_rad(55.0) + i * deg_to_rad(250.0) / 10.0
		B.sphere(world, 0.32, Color(0.7, 0.72, 0.78), c + Vector3(cos(a) * 2.35, 0.12, sin(a) * 2.35), Vector3(1.2, 0.6, 1.0))
	for k in 3:
		var lp := c + Vector3(randf_range(-1.2, 1.2), 0.06, randf_range(-1.2, 1.2))
		B.cyl(world, 0.3, 0.3, 0.02, Color(0.3, 0.75, 0.35), lp, Vector3.ZERO, 10)  # lily pads
		if k == 0:
			B.sphere(world, 0.08, Color(1.0, 0.75, 0.85), lp + Vector3(0.05, 0.06, 0))
	var area := Area3D.new()
	area.collision_mask = 6
	area.position = c + Vector3(0, 0.3, 0)
	world.add_child(area)
	B.add_cyl_shape(area, 2.1, 0.6, Vector3.ZERO)
	area.body_entered.connect(func(b):
		Sfx.play("splash", 0.9 if b == pumpkin else 1.1)
		Fx.word(world, b.global_position + Vector3(0, 1.2, 0), "SPLASH!", Color(0.4, 0.8, 1.0), 1.0 if b == pumpkin else 0.7)
		if b == pumpkin and not main.done.has("pumpkin"):
			main.complete("pumpkin")
			_startle_near(c, 9.0)
			# Bob gently in the pond instead of sinking.
			var tw := pumpkin.create_tween()
			tw.tween_interval(0.6)
			tw.tween_callback(func():
				pumpkin.freeze = true
				pumpkin.global_position = Vector3(pumpkin.global_position.x, 0.25, pumpkin.global_position.z))
			tw.tween_property(pumpkin, "position:y", 0.35, 0.8).set_trans(Tween.TRANS_SINE)
			tw.tween_property(pumpkin, "position:y", 0.25, 0.8).set_trans(Tween.TRANS_SINE))

func _pumpkin_patch(p: Vector3) -> void:
	pumpkin = main._prop(p + Vector3(0, 0.5, 0), 0.9)
	pumpkin.physics_material_override.friction = 0.5
	pumpkin.angular_damp = 0.3
	var r := 0.48
	for i in 6:
		var seg := B.sphere(pumpkin, r * 0.62, Color(1.0, 0.55, 0.12), Vector3(cos(i * TAU / 6) * r * 0.42, 0, sin(i * TAU / 6) * r * 0.42), Vector3(1.0, 1.25, 1.0))
		seg.name = "Seg%d" % i
	B.cyl(pumpkin, 0.05, 0.07, 0.2, Color(0.35, 0.6, 0.25), Vector3(0, r * 0.82, 0))
	B.box(pumpkin, Vector3(0.25, 0.02, 0.12), Color(0.35, 0.75, 0.3), Vector3(0.12, r * 0.78, 0), Vector3(0, 30, 15))
	var sh := SphereShape3D.new()
	sh.radius = r
	var cs := CollisionShape3D.new()
	cs.shape = sh
	pumpkin.add_child(cs)
	main.markers["pumpkin"] = main._marker(pumpkin, Vector3(0, 1.2, 0))
	# A couple of little pumpkins that stay put, for company.
	for o in [Vector3(-1.0, 0, -0.6), Vector3(-0.6, 0, 0.8)]:
		B.sphere(world, 0.22, Color(1.0, 0.65, 0.2), p + o + Vector3(0, 0.18, 0), Vector3(1.2, 0.85, 1.2))

func _leaf_pile_at(p: Vector3) -> void:
	_leaf_pile = Node3D.new()
	_leaf_pile.position = p
	world.add_child(_leaf_pile)
	var cols := [Color(1.0, 0.55, 0.15), Color(0.95, 0.3, 0.2), Color(1.0, 0.8, 0.2), Color(0.75, 0.45, 0.2)]
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	for i in 70:
		var a := rng.randf() * TAU
		var d := sqrt(rng.randf()) * 1.1
		var h := (1.1 - d) * 0.55 + rng.randf() * 0.08
		var leaf := B.box(_leaf_pile, Vector3(0.22, 0.02, 0.16), cols[i % cols.size()], Vector3(cos(a) * d, h, sin(a) * d), Vector3(rng.randf_range(-30, 30), rng.randf() * 360, rng.randf_range(-30, 30)))
		leaf.set_meta("launch", Vector3(cos(a) * rng.randf_range(1.5, 3.5), rng.randf_range(2.5, 4.5), sin(a) * rng.randf_range(1.5, 3.5)))
	# A rake leaning nearby.
	B.box(world, Vector3(0.05, 1.6, 0.05), Color(0.6, 0.42, 0.25), p + Vector3(1.6, 0.75, -0.8), Vector3(0, 0, 18))
	B.box(world, Vector3(0.45, 0.06, 0.06), Color(0.5, 0.5, 0.55), p + Vector3(1.85, 1.5, -0.8), Vector3(0, 0, 18))
	main.markers["leaves"] = main._marker(_leaf_pile, Vector3(0, 1.6, 0))

func _burst_leaves() -> void:
	_leaves_done = true
	Sfx.play("flap", 0.7)
	Sfx.play("splash", 1.6, -6.0)
	Fx.word(world, _leaf_pile.global_position + Vector3(0, 1.6, 0), "WHOOSH!", Color(1.0, 0.6, 0.2))
	for leaf in _leaf_pile.get_children():
		if not leaf.has_meta("launch"):
			continue
		var v: Vector3 = leaf.get_meta("launch")
		var start: Vector3 = leaf.position
		var land := start + Vector3(v.x, 0, v.z) * 0.9
		land.y = 0.02 + randf() * 0.03
		var tw := leaf.create_tween().set_parallel()
		tw.tween_property(leaf, "position:x", land.x, 1.3)
		tw.tween_property(leaf, "position:z", land.z, 1.3)
		tw.tween_property(leaf, "position:y", start.y + v.y * 0.35, 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_property(leaf, "rotation", leaf.rotation + Vector3(randf_range(-6, 6), randf_range(-6, 6), randf_range(-6, 6)), 1.3)
		tw.chain().tween_property(leaf, "position:y", land.y, 0.85).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		tw.chain().tween_property(leaf, "rotation:x", 0.0, 0.2)
	main.complete("leaves")
	_startle_near(_leaf_pile.global_position, 8.0)

func _gnome_at(p: Vector3) -> void:
	gnome = main._prop(p + Vector3(0, 0.45, 0), 0.5)
	B.cyl(gnome, 0.2, 0.24, 0.45, Color(0.3, 0.5, 0.95), Vector3(0, -0.15, 0))  # coat
	B.sphere(gnome, 0.15, Color(0.98, 0.82, 0.7), Vector3(0, 0.16, 0))  # face
	B.sphere(gnome, 0.045, Color(1.0, 0.6, 0.55), Vector3(0, 0.15, -0.15))  # nose
	B.prism(gnome, Vector3(0.28, 0.3, 0.12), Color.WHITE, Vector3(0, 0.02, -0.1), Vector3(180, 0, 0))  # beard
	B.cyl(gnome, 0.0, 0.19, 0.42, Color(0.95, 0.25, 0.3), Vector3(0, 0.45, 0), Vector3(-10, 0, 0))  # hat
	for s in [-1, 1]:
		B.sphere(gnome, 0.025, Color(0.1, 0.1, 0.12), Vector3(0.06 * s, 0.2, -0.13))
	B.cyl(gnome, 0.26, 0.26, 0.06, Color(0.6, 0.6, 0.65), Vector3(0, -0.4, 0))  # base
	B.add_cyl_shape(gnome, 0.22, 0.86, Vector3(0, 0.0, 0))
	gnome.center_of_mass_mode = RigidBody3D.CENTER_OF_MASS_MODE_CUSTOM
	gnome.center_of_mass = Vector3(0, 0.05, 0)  # top-heavy enough for a gentle push
	main.markers["gnome"] = main._marker(gnome, Vector3(0, 1.2, 0))

func _hay_barrow(p: Vector3) -> void:
	# A wheelbarrow full of hay next to the sunny nap spot.
	var sb := StaticBody3D.new()
	sb.position = p + Vector3(1.6, 0, 0.3)
	sb.rotation_degrees.y = -20
	world.add_child(sb)
	B.box(sb, Vector3(1.0, 0.4, 0.7), Color(0.85, 0.3, 0.3), Vector3(0, 0.55, 0))
	B.sphere(sb, 0.45, Color(0.98, 0.85, 0.4), Vector3(0, 0.8, 0), Vector3(1.1, 0.45, 0.8))
	B.cyl(sb, 0.22, 0.22, 0.08, Color(0.2, 0.2, 0.22), Vector3(0, 0.22, -0.55), Vector3(0, 0, 90))
	for s in [-1, 1]:
		B.box(sb, Vector3(0.05, 0.05, 0.8), Color(0.6, 0.42, 0.25), Vector3(0.3 * s, 0.4, 0.55))
	B.add_box_shape(sb, Vector3(1.0, 0.8, 1.4), Vector3(0, 0.4, 0))

func _gardener(p: Vector3) -> void:
	gardener = NpcScript.new()
	gardener.main = main
	gardener.shirt = Color(0.35, 0.75, 0.45)
	gardener.apron = Color(0.6, 0.45, 0.3)
	gardener.pants = Color(0.3, 0.35, 0.55)
	gardener.hat = "straw"
	gardener.hat_color = Color(0.98, 0.85, 0.45)
	gardener.hair = Color(0.85, 0.85, 0.85)
	gardener.skin = Color(0.9, 0.72, 0.6)
	world.add_child(gardener)
	gardener.global_position = p
	gardener.rotation.y = 0.0  # facing the veg patch (-Z)
	gardener.setup()
	gardener.guarded.assign(socks)
