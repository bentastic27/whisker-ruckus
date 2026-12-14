extends Node3D
## The snowy hill: a tenth area. A log cabin with a smoking chimney, a sledging hill, a
## frozen pond, pine trees, a snowman and gently falling snow, in cool soft colours.
##
## Tasks: bat the snowman so his head rolls off, ride the sledge down the hill, skate
## across the frozen pond, sneak a mitten off the bench (the walker wants it back),
## knock over the pile of snowballs, jingle the sleigh bells on the gate, then nap on
## the blanket by the fire.

const NpcScript := preload("res://scripts/npc.gd")
const TASKS := ["snowman", "sledge", "ice", "mitten", "snowballs", "sleighbells", "nap"]
const SPAWN := Vector3(0, 0.2, 6)

const SNOW := Color(0.7, 0.75, 0.83)
const SNOW2 := Color(0.64, 0.69, 0.78)
const ICE := Color(0.5, 0.68, 0.8)
const PINE := Color(0.32, 0.5, 0.45)
const LOG := Color(0.6, 0.44, 0.34)
const POND := Vector3(-7.0, 0, -3.0)
const HILL := Vector3(9.0, 0, -5.0)
const HILL_H := 1.6
const RUN := 6.0  # length of the sledging slope, running south from the hill top

var main: Node
var world: Node3D
var walker: CharacterBody3D
var mitten: RigidBody3D
var head: RigidBody3D
var snowman: StaticBody3D
var sledge: Node3D
var bells: StaticBody3D
var snowballs: Array[RigidBody3D] = []
var _flames: Array[Node3D] = []
var _riding := -1.0  # seconds into the sledge ride, or -1 when nobody is riding
var _ride_cat: CharacterBody3D
var _t := 0.0

func build() -> void:
	world = main.world
	_ground_and_trees()
	_cabin(Vector3(0, 0, -11.5))
	_hill()
	_pond()
	_snowman(Vector3(2.5, 0, -4.0))
	_bench_and_walker(Vector3(-2.0, 0, -7.6))
	_snowball_pile(Vector3(-3.0, 0, 2.5))
	_gate(Vector3(-6.5, 0, 8.5))
	_fire_nap(Vector3(3.5, 0, 10.0))
	_snowfall()

func after_cat(cat: CharacterBody3D) -> void:
	walker.cat = cat
	main.paws.ground_col = Color(0.5, 0.56, 0.7, 0.55)  # little prints in the snow

func chasers() -> Array:
	return [walker]

func hear_meow(pos: Vector3) -> void:
	if walker.global_position.distance_to(pos) < 4.0:
		walker.charmed()

func net_effect(id: String) -> void:
	match id:
		"snowman":
			_bump_snowman(Vector3(0, 0, 1))
		"sledge":
			_start_ride(null)
		"sleighbells":
			_jingle()

func _startle_near(pos: Vector3, radius: float) -> void:
	if walker.global_position.distance_to(pos) < radius:
		walker.startle(pos)

# ---------------------------------------------------------------- per frame

func _process(delta: float) -> void:
	_t += delta
	for i in _flames.size():
		var f := _flames[i]
		f.scale = Vector3.ONE * (1.0 + sin(_t * (7.0 + i * 2.3) + i) * 0.12)
	if main.cat == null or not main.playing:
		return
	if not main.done.has("mitten") and main.cat.carrying == mitten and mitten.global_position.distance_to(mitten.get_meta("home_pos")) > 3.0:
		Fx.word(world, mitten.global_position + Vector3(0, 1.0, 0), "MITTEN!", Color(1.0, 0.7, 0.75), 0.8)
		main.complete("mitten")
	if not main.done.has("snowman") and head.global_position.y < 0.8:
		Sfx.play("bonk", 0.8, -2.0)
		Fx.dust(world, head.global_position, 12)
		Fx.word(world, head.global_position + Vector3(0, 1.2, 0), "PLOP!", Color(0.85, 0.92, 1.0))
		main.complete("snowman")
		_startle_near(head.global_position, 8.0)
	if not main.done.has("snowballs"):
		var moved := 0
		for b in snowballs:
			if b.global_position.distance_to(b.get_meta("home_pos")) > 0.5:
				moved += 1
		if moved >= 3:
			Sfx.play("pop", 0.9)
			Fx.word(world, snowballs[0].global_position + Vector3(0, 1.2, 0), "FLUMP!", Color(0.85, 0.92, 1.0))
			main.complete("snowballs")
			_startle_near(snowballs[0].global_position, 8.0)

func _physics_process(delta: float) -> void:
	if _riding < 0.0:
		return
	_riding += delta
	var u: float = clamp(_riding / 2.4, 0.0, 1.0)
	_place_sledge(u)
	if _ride_cat:
		_ride_cat.global_position = sledge.global_position + Vector3(0, 0.15, 0)
		_ride_cat.velocity = Vector3.ZERO
		_ride_cat.rotation.y = PI  # facing down the hill, toward the camera
	if u >= 1.0:
		_riding = -1.0
		if _ride_cat:
			_ride_cat.controls_enabled = true
			_ride_cat.global_position += Vector3(0.9, 0.1, 0.3)
			_ride_cat = null

# ---------------------------------------------------------------- ground and trees

func _ground_and_trees() -> void:
	B.solid_box(world, Vector3(70, 1, 70), SNOW, Vector3(0, -0.5, 0))
	# A trodden path from the gate up to the cabin door.
	for k in 9:
		B.cyl(world, 0.9, 0.9, 0.02, SNOW2, Vector3(-5.5 + k * 0.7, 0.01, 7.5 - k * 2.0), Vector3.ZERO, 14)
	for w in [[Vector3(31, 4, 1), Vector3(0, 2, 14.0)], [Vector3(1, 4, 31), Vector3(-13.5, 2, 0)], [Vector3(1, 4, 31), Vector3(13.5, 2, 0)], [Vector3(31, 4, 1), Vector3(0, 2, -14.0)]]:
		var sb := StaticBody3D.new()
		sb.add_to_group("bounds")  # the camera ignores invisible walls
		world.add_child(sb)
		B.add_box_shape(sb, w[0], w[1])
	var spots := [Vector3(-12, 0, -12), Vector3(-9.5, 0, -12.5), Vector3(-12.5, 0, -8), Vector3(-12, 0, 3), Vector3(-12.5, 0, 9), Vector3(12, 0, -12), Vector3(12.5, 0, 1.5), Vector3(12, 0, 10), Vector3(6, 0, -12.5), Vector3(-7, 0, 13), Vector3(8, 0, 13)]
	for i in spots.size():
		_pine(spots[i], 0.85 + (i % 3) * 0.2)
	# Soft snow drifts here and there.
	for d in [Vector3(-10, 0, 5), Vector3(6, 0, 3.5), Vector3(-1, 0, 12.5), Vector3(11, 0, 6)]:
		B.sphere(world, 1.2, SNOW, d + Vector3(0, -0.7, 0), Vector3(1.6, 0.7, 1.0))

func _pine(p: Vector3, s: float) -> void:
	var tree := StaticBody3D.new()
	tree.position = p
	world.add_child(tree)
	B.cyl(tree, 0.15 * s, 0.18 * s, 0.8 * s, LOG, Vector3(0, 0.4 * s, 0))
	for k in 3:
		var r := (1.3 - k * 0.35) * s
		var y := (0.8 + k * 0.9) * s
		B.cyl(tree, 0.02, r, 1.3 * s, PINE, Vector3(0, y + 0.65 * s, 0), Vector3.ZERO, 10)
		B.cyl(tree, 0.01, r * 0.55, 0.5 * s, SNOW, Vector3(0, y + 1.15 * s, 0), Vector3.ZERO, 10)
	B.add_cyl_shape(tree, 0.4 * s, 2.0, Vector3(0, 1.0, 0))

# ---------------------------------------------------------------- cabin

func _cabin(p: Vector3) -> void:
	var cabin := B.solid_box(world, Vector3(6.0, 2.6, 4.0), LOG, p + Vector3(0, 1.3, 0))
	for k in 6:
		B.cyl(cabin, 0.16, 0.16, 6.1, LOG.darkened(0.08), Vector3(0, -1.1 + k * 0.45, 2.02), Vector3(0, 0, 90), 8)
	B.box(cabin, Vector3(1.1, 1.8, 0.06), Color(0.45, 0.6, 0.72), Vector3(0, -0.4, 2.2))  # door
	B.sphere(cabin, 0.05, Color(0.95, 0.8, 0.4), Vector3(0.35, -0.4, 2.25))
	for x in [-1.9, 1.9]:
		B.box(cabin, Vector3(1.0, 0.8, 0.06), Color(1.0, 0.88, 0.6), Vector3(x, 0.1, 2.2))
		B.box(cabin, Vector3(1.1, 0.08, 0.1), Color(0.95, 0.95, 0.95), Vector3(x, -0.32, 2.24))
	var roof := B.prism(cabin, Vector3(6.8, 1.6, 4.6), SNOW, Vector3(0, 2.1, 0))
	(roof.mesh as PrismMesh).left_to_right = 0.5
	var chimney := B.box(cabin, Vector3(0.6, 1.6, 0.6), Color(0.7, 0.62, 0.6), Vector3(1.8, 2.4, -0.6))
	B.box(chimney, Vector3(0.7, 0.12, 0.7), SNOW, Vector3(0, 0.8, 0))
	var smoke := CPUParticles3D.new()
	smoke.position = p + Vector3(1.8, 4.6, -0.6)
	var m := SphereMesh.new()
	m.radius = 0.22
	m.height = 0.44
	m.radial_segments = 12
	m.rings = 6
	smoke.mesh = m
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.85, 0.87, 0.92, 0.55)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	smoke.material_override = mat
	smoke.amount = 10
	smoke.lifetime = 3.0
	smoke.direction = Vector3(0.3, 1, 0)
	smoke.spread = 12.0
	smoke.initial_velocity_min = 0.5
	smoke.initial_velocity_max = 0.8
	smoke.gravity = Vector3(0.15, 0.1, 0)
	var curve := Curve.new()
	curve.add_point(Vector2(0, 0.4))
	curve.add_point(Vector2(0.6, 1.0))
	curve.add_point(Vector2(1, 0.0))
	smoke.scale_amount_curve = curve
	smoke.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	world.add_child(smoke)
	# Firewood stacked by the wall.
	for k in 5:
		B.cyl(world, 0.13, 0.13, 0.9, LOG.lightened(0.1), p + Vector3(-3.6, 0.13 + (k % 3) * 0.24, 1.0 - (k / 3) * 0.3 + (k % 3) * 0.0), Vector3(90, 0, 0), 8)

# ---------------------------------------------------------------- hill and sledge

func _hill() -> void:
	# A flat-topped hill with one long gentle slope running south: walk up, hop in the
	# sledge at the top, and whoosh down.
	var top := B.solid_box(world, Vector3(4.0, HILL_H, 5.0), SNOW2, HILL + Vector3(0, HILL_H / 2.0, 0))
	B.box(top, Vector3(4.02, 0.06, 5.02), SNOW, Vector3(0, HILL_H / 2.0, 0))
	var length := sqrt(RUN * RUN + HILL_H * HILL_H)
	var slope := StaticBody3D.new()
	slope.position = HILL + Vector3(0, HILL_H / 2.0 - 0.02, 2.5 + RUN / 2.0)
	slope.rotation.x = atan2(HILL_H, RUN)
	world.add_child(slope)
	B.add_box_shape(slope, Vector3(4.0, 0.1, length), Vector3.ZERO)
	var wedge := B.prism(world, Vector3(RUN, HILL_H, 4.0), SNOW, HILL + Vector3(0, HILL_H / 2.0, 2.5 + RUN / 2.0), Vector3(0, 90, 0))
	(wedge.mesh as PrismMesh).left_to_right = 1.0
	# Little flags along the run.
	for k in 3:
		var fp := HILL + Vector3(-2.2, HILL_H * (1.0 - k / 2.0) + 0.5, 2.5 + k * RUN / 2.0)
		B.cyl(world, 0.02, 0.02, 1.0, Color(0.9, 0.9, 0.9), fp)
		B.prism(world, Vector3(0.35, 0.25, 0.02), [Color(0.95, 0.55, 0.5), Color(0.5, 0.7, 0.95), Color(1.0, 0.82, 0.4)][k], fp + Vector3(0.18, 0.38, 0), Vector3(0, 0, -90))
	sledge = Node3D.new()
	world.add_child(sledge)
	B.box(sledge, Vector3(0.7, 0.06, 1.2), Color(0.85, 0.45, 0.4), Vector3(0, 0.18, 0))
	for x in [-0.32, 0.32]:
		B.box(sledge, Vector3(0.05, 0.05, 1.3), Color(0.75, 0.75, 0.8), Vector3(x, 0.03, 0))
		B.box(sledge, Vector3(0.05, 0.16, 0.05), Color(0.75, 0.75, 0.8), Vector3(x, 0.1, -0.35))
		B.box(sledge, Vector3(0.05, 0.16, 0.05), Color(0.75, 0.75, 0.8), Vector3(x, 0.1, 0.35))
		B.cyl(sledge, 0.08, 0.08, 0.05, Color(0.75, 0.75, 0.8), Vector3(x, 0.1, 0.62), Vector3(0, 0, 90), 10)
	_place_sledge(0.0)
	var area := Area3D.new()
	area.collision_mask = 4
	sledge.add_child(area)
	B.add_box_shape(area, Vector3(0.8, 0.8, 1.2), Vector3(0, 0.4, 0))
	area.body_entered.connect(func(b):
		if b == main.cat and not main.done.has("sledge"):
			_start_ride(b))
	main.markers["sledge"] = main._marker(sledge, Vector3(0, 1.1, 0))

## Where the sledge is at ride progress u (0 = waiting at the top, 1 = stopped at the bottom).
func _place_sledge(u: float) -> void:
	var top := HILL + Vector3(0, HILL_H, 1.6)
	var edge := HILL + Vector3(0, HILL_H, 2.5)
	var foot := HILL + Vector3(0, 0, 2.5 + RUN)
	var stop := foot + Vector3(0, 0, 3.5)
	var angle := atan2(HILL_H, RUN)
	if u < 0.15:
		sledge.position = top.lerp(edge, u / 0.15)
		sledge.rotation.x = 0.0
	elif u < 0.65:
		var k := (u - 0.15) / 0.5
		sledge.position = edge.lerp(foot, k * k)  # speeding up down the slope
		sledge.rotation.x = angle
	else:
		var k := (u - 0.65) / 0.35
		sledge.position = foot.lerp(stop, 1.0 - (1.0 - k) * (1.0 - k))  # gliding to a stop
		sledge.rotation.x = 0.0
	sledge.rotation.y = PI

func _start_ride(cat: CharacterBody3D) -> void:
	if _riding >= 0.0 or sledge.has_meta("ridden"):
		return
	sledge.set_meta("ridden", true)
	_riding = 0.0
	_ride_cat = cat
	if cat:
		cat.controls_enabled = false
		if cat.carrying:
			cat.drop()
	Sfx.play("whoosh", 0.8)
	Fx.word(world, sledge.global_position + Vector3(0, 1.4, 0), "WHEEE!", Color(0.7, 0.85, 1.0), 1.0)
	if not main.done.has("sledge") and cat:
		main.complete("sledge")
		_startle_near(HILL + Vector3(0, 0, 6), 8.0)

# ---------------------------------------------------------------- frozen pond

func _pond() -> void:
	B.cyl(world, 3.2, 3.2, 0.04, ICE, POND + Vector3(0, 0.02, 0), Vector3.ZERO, 24)
	B.cyl(world, 2.4, 2.4, 0.045, ICE.lightened(0.15), POND + Vector3(0.4, 0.022, -0.3), Vector3.ZERO, 20)
	for k in 3:
		B.box(world, Vector3(1.2, 0.05, 0.03), Color(0.92, 0.96, 1.0), POND + Vector3(-1.0 + k * 0.9, 0.05, -0.8 + k * 0.7), Vector3(0, 30 + k * 40, 0))  # skate marks
	for i in 12:
		var a := i * TAU / 12.0
		B.sphere(world, 0.35, SNOW, POND + Vector3(cos(a) * 3.4, 0.05, sin(a) * 3.4), Vector3(1.4, 0.5, 1.0))
	var area := Area3D.new()
	area.collision_mask = 4
	area.position = POND
	world.add_child(area)
	B.add_cyl_shape(area, 2.6, 1.0, Vector3(0, 0.5, 0))
	area.body_entered.connect(func(b):
		if b == main.cat and not main.done.has("ice"):
			_skate(b))
	main.markers["ice"] = main._marker(world, POND + Vector3(0, 1.3, 0))

func _skate(cat: CharacterBody3D) -> void:
	# A happy little twirl on the ice.
	var tw := cat.create_tween()
	tw.tween_property(cat.model, "rotation:y", cat.model.rotation.y + TAU, 0.6).set_trans(Tween.TRANS_SINE)
	Sfx.play("whoosh", 1.3)
	Fx.word(world, cat.global_position + Vector3(0, 1.3, 0), "SWOOSH!", Color(0.75, 0.9, 1.0))
	main.complete("ice")
	_startle_near(POND, 8.0)

# ---------------------------------------------------------------- snowman

func _snowman(p: Vector3) -> void:
	snowman = StaticBody3D.new()
	snowman.position = p + Vector3(0, 0.5, 0)
	world.add_child(snowman)
	var white := Color(0.78, 0.82, 0.9)
	B.sphere(snowman, 0.62, white, Vector3(0, 0.05, 0))
	B.sphere(snowman, 0.44, white, Vector3(0, 0.85, 0))
	for k in 3:
		B.sphere(snowman, 0.05, Color(0.25, 0.25, 0.3), Vector3(0, 0.7 + k * 0.17, -0.42 + abs(k - 1) * 0.03))
	B.cyl(snowman, 0.38, 0.4, 0.14, Color(0.85, 0.4, 0.42), Vector3(0, 1.22, 0), Vector3.ZERO, 14)  # scarf
	B.box(snowman, Vector3(0.14, 0.5, 0.05), Color(0.85, 0.4, 0.42), Vector3(0.2, 0.95, -0.36), Vector3(0, 0, 10))
	for s in [-1.0, 1.0]:
		B.cyl(snowman, 0.025, 0.025, 0.8, LOG, Vector3(0.65 * s, 1.0, 0), Vector3(0, 0, -55 * s), 6)
	B.add_cyl_shape(snowman, 0.55, 1.3, Vector3(0, 0.15, 0))
	snowman.set_script(preload("res://scripts/pokeable.gd"))
	snowman.add_to_group("pokeable")
	snowman.poked.connect(func():
		var away := Vector3(0, 0, 1)
		if main.cat:
			away = (snowman.global_position - main.cat.global_position) * Vector3(1, 0, 1)
		_bump_snowman(away))
	head = main._prop(p + Vector3(0, 1.97, 0), 0.4)
	head.freeze = true
	head.physics_material_override.friction = 0.5
	B.sphere(head, 0.32, white, Vector3.ZERO)
	for s in [-1.0, 1.0]:
		B.sphere(head, 0.045, Color(0.2, 0.2, 0.25), Vector3(0.11 * s, 0.08, -0.28))
	B.cyl(head, 0.0, 0.06, 0.3, Color(1.0, 0.6, 0.3), Vector3(0, 0.0, -0.42), Vector3(-90, 0, 0), 8)  # carrot nose
	B.cyl(head, 0.2, 0.2, 0.3, Color(0.3, 0.3, 0.38), Vector3(0, 0.38, 0), Vector3.ZERO, 12)
	B.cyl(head, 0.3, 0.3, 0.03, Color(0.3, 0.3, 0.38), Vector3(0, 0.24, 0), Vector3.ZERO, 14)
	var sh := SphereShape3D.new()
	sh.radius = 0.32
	var cs := CollisionShape3D.new()
	cs.shape = sh
	head.add_child(cs)
	main.markers["snowman"] = main._marker(snowman, Vector3(0, 2.6, 0))

func _bump_snowman(away: Vector3) -> void:
	Fx.jiggle(snowman, 0.5)
	if not head.freeze:
		return
	head.freeze = false
	head.sleeping = false
	var dir := away.normalized() if away.length() > 0.01 else Vector3(0, 0, 1)
	head.apply_central_impulse((dir * 1.6 + Vector3(0, 0.6, 0)) * head.mass)

# ---------------------------------------------------------------- bench, walker and mitten

func _bench_and_walker(p: Vector3) -> void:
	var bench := B.solid_box(world, Vector3(1.8, 0.1, 0.55), LOG, p + Vector3(0, 0.45, 0))
	B.box(bench, Vector3(1.8, 0.5, 0.08), LOG, Vector3(0, 0.3, -0.28))
	B.box(bench, Vector3(1.8, 0.05, 0.57), SNOW, Vector3(0.3, 0.07, 0))
	for x in [-0.75, 0.75]:
		B.box(world, Vector3(0.08, 0.42, 0.5), LOG.darkened(0.15), p + Vector3(x, 0.21, 0))
	mitten = main._prop(p + Vector3(-0.4, 0.58, 0.05), 0.1)
	mitten.add_to_group("grabbable")
	var red := Color(0.85, 0.42, 0.45)
	B.box(mitten, Vector3(0.18, 0.06, 0.24), red, Vector3.ZERO)
	B.box(mitten, Vector3(0.07, 0.06, 0.1), red, Vector3(0.12, 0, -0.03), Vector3(0, -25, 0))
	B.box(mitten, Vector3(0.19, 0.065, 0.05), Color(0.95, 0.95, 0.95), Vector3(0, 0, 0.12))
	B.add_box_shape(mitten, Vector3(0.22, 0.08, 0.26), Vector3.ZERO)
	mitten.set_meta("hold_offset", Vector3(0, -0.04, -0.12))
	Fx.accent(mitten)
	main.markers["mitten"] = main._marker(mitten, Vector3(0, 0.7, 0))
	walker = NpcScript.new()
	walker.main = main
	walker.shirt = Color(0.45, 0.6, 0.8)
	walker.pants = Color(0.35, 0.35, 0.45)
	walker.hat = "beanie"
	walker.hat_color = Color(0.85, 0.42, 0.45)
	walker.hair = Color(0.55, 0.35, 0.22)
	walker.skin = Color(0.93, 0.78, 0.66)
	world.add_child(walker)
	walker.global_position = p + Vector3(1.6, 0, 1.0)
	walker.rotation.y = -0.6  # admiring the pond
	walker.setup()
	walker.guarded.assign([mitten])

# ---------------------------------------------------------------- snowballs

func _snowball_pile(p: Vector3) -> void:
	var r := 0.18
	var rows := [[3, 0.0], [2, 1.0], [1, 2.0]]
	for row in rows:
		var n: int = row[0]
		var level: float = row[1]
		for i in n:
			var x := (i - (n - 1) / 2.0) * r * 2.05
			var b: RigidBody3D = main._prop(p + Vector3(x, r + level * r * 1.75, 0), 0.25)
			b.physics_material_override.friction = 0.9
			B.sphere(b, r, Color(0.8, 0.84, 0.92), Vector3.ZERO)
			var sh := SphereShape3D.new()
			sh.radius = r
			var cs := CollisionShape3D.new()
			cs.shape = sh
			b.add_child(cs)
			b.sleeping = true
			snowballs.append(b)
	# A spade stuck in the snow beside them.
	B.box(world, Vector3(0.05, 0.8, 0.05), LOG, p + Vector3(0.9, 0.4, 0.2), Vector3(0, 0, 10))
	B.box(world, Vector3(0.2, 0.25, 0.03), Color(0.5, 0.65, 0.8), p + Vector3(0.85, 0.1, 0.2))
	main.markers["snowballs"] = main._marker(world, p + Vector3(0, 1.3, 0))

# ---------------------------------------------------------------- gate and bells

func _gate(p: Vector3) -> void:
	for x in [-1.2, 1.2]:
		B.solid_box(world, Vector3(0.18, 1.3, 0.18), LOG, p + Vector3(x, 0.65, 0))
		B.box(world, Vector3(0.24, 0.12, 0.24), SNOW, p + Vector3(x, 1.36, 0))
	for k in 2:
		B.box(world, Vector3(2.2, 0.1, 0.06), LOG.lightened(0.08), p + Vector3(0, 0.45 + k * 0.45, 0.05))
	# Fence running off either side.
	for s in [-1.0, 1.0]:
		for k in 3:
			var fx: float = p.x + s * (2.4 + k * 1.2)
			if abs(fx) < 13.0:
				B.box(world, Vector3(0.12, 0.9, 0.12), LOG, Vector3(fx, 0.45, p.z))
		B.box(world, Vector3(3.6, 0.08, 0.05), LOG, p + Vector3(s * 3.6, 0.65, 0))
	# The bells hang from a strap on the right-hand post.
	bells = StaticBody3D.new()
	bells.position = p + Vector3(1.2, 0.85, 0.2)
	world.add_child(bells)
	B.box(bells, Vector3(0.08, 0.5, 0.03), Color(0.55, 0.35, 0.3), Vector3.ZERO)
	for k in 3:
		B.sphere(bells, 0.07, Color(1.0, 0.8, 0.35), Vector3(0, -0.18 + k * 0.17, 0.06))
	B.add_box_shape(bells, Vector3(0.2, 0.5, 0.2), Vector3.ZERO)
	bells.collision_layer = 0
	bells.set_script(preload("res://scripts/pokeable.gd"))
	bells.add_to_group("pokeable")
	bells.poked.connect(func():
		_jingle()
		if not main.done.has("sleighbells"):
			Fx.word(world, bells.global_position + Vector3(0, 1.2, 0), "JINGLE!", Color(1.0, 0.85, 0.45), 1.0)
			main.complete("sleighbells")
			_startle_near(bells.global_position, 9.0))
	main.markers["sleighbells"] = main._marker(bells, Vector3(0, 1.0, 0))

func _jingle() -> void:
	Sfx.play("ding", 1.6, -4.0)
	Sfx.play("ding", 2.0, -6.0)
	Fx.jiggle(bells, 0.6)

# ---------------------------------------------------------------- fire and nap

func _fire_nap(p: Vector3) -> void:
	var pit := p + Vector3(2.2, 0, 0)
	for i in 8:
		var a := i * TAU / 8.0
		B.sphere(world, 0.18, Color(0.6, 0.6, 0.64), pit + Vector3(cos(a) * 0.6, 0.08, sin(a) * 0.6), Vector3(1.2, 0.7, 1.0))
	for k in 3:
		B.cyl(world, 0.08, 0.08, 0.8, LOG, pit + Vector3(0, 0.12, 0), Vector3(90, k * 60, 0), 8)
	for i in 3:
		var f := Node3D.new()
		f.position = pit + Vector3(cos(i * 2.1) * 0.12, 0.2, sin(i * 2.1) * 0.12)
		world.add_child(f)
		B.cyl(f, 0.0, 0.16 - i * 0.03, 0.55 - i * 0.1, [Color(1.0, 0.62, 0.35), Color(1.0, 0.78, 0.4), Color(1.0, 0.9, 0.55)][i], Vector3(0, 0.25, 0), Vector3.ZERO, 8)
		_flames.append(f)
	var glow := OmniLight3D.new()
	glow.position = pit + Vector3(0, 0.8, 0)
	glow.light_color = Color(1.0, 0.75, 0.5)
	glow.light_energy = 0.3
	glow.omni_range = 4.0
	world.add_child(glow)
	var block := StaticBody3D.new()
	block.position = pit
	world.add_child(block)
	B.add_cyl_shape(block, 0.75, 0.6, Vector3(0, 0.3, 0))
	# A tartan-ish blanket to curl up on, and a log to sit on.
	B.box(world, Vector3(1.8, 0.03, 1.4), Color(0.55, 0.62, 0.8), p + Vector3(0, 0.02, 0), Vector3(0, 10, 0))
	for k in 3:
		B.box(world, Vector3(1.8, 0.035, 0.12), Color(0.85, 0.5, 0.5), p + Vector3(0, 0.025, -0.45 + k * 0.45), Vector3(0, 10, 0))
	B.cyl(world, 0.22, 0.22, 1.6, LOG, p + Vector3(0, 0.22, -1.3), Vector3(0, 0, 90), 10)
	main._nap_spot(p)

# ---------------------------------------------------------------- falling snow

func _snowfall() -> void:
	var snow := CPUParticles3D.new()
	snow.position = Vector3(0, 9, 0)
	var m := SphereMesh.new()
	m.radius = 0.04
	m.height = 0.08
	m.radial_segments = 4
	m.rings = 2
	snow.mesh = m
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(1, 1, 1)
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	snow.material_override = mat
	snow.amount = 260
	snow.lifetime = 9.0
	snow.preprocess = 9.0
	snow.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	snow.emission_box_extents = Vector3(15, 0.5, 15)
	snow.direction = Vector3(0, -1, 0)
	snow.spread = 10.0
	snow.initial_velocity_min = 0.6
	snow.initial_velocity_max = 1.0
	snow.gravity = Vector3(0.1, -0.05, 0)
	snow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	world.add_child(snow)
