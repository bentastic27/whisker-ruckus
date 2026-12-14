extends Node3D
## The market: a third area with warm oranges and terracotta, string lights and stalls.
##
## Tasks: run off with a ball of yarn from the knitting stall (the knitter wants it back),
## let the balloons go at the balloon cart, roll a melon off the fruit table, knock over
## the hat stand, jump on the big drum, hop into the cardboard box, then nap on the rugs.

const NpcScript := preload("res://scripts/npc.gd")
const TASKS := ["yarn", "balloons", "melon", "hats", "drum", "box", "nap"]
const SPAWN := Vector3(0, 0.2, 9)

var main: Node
var _cart: StaticBody3D
var world: Node3D
var knitter: CharacterBody3D
var seller: CharacterBody3D
var yarns: Array[RigidBody3D] = []
var melons: Array[RigidBody3D] = []
var hat_stand: RigidBody3D
var _balloons: Array[Node3D] = []
var _balloons_free := false
var _drum_top: Node3D
var _box_area: Area3D
var _t := 0.0

const GROUND := Color(0.9, 0.6, 0.38)
const GROUND2 := Color(0.84, 0.5, 0.32)
const WALL := Color(1.0, 0.78, 0.5)

func build() -> void:
	world = main.world
	_ground_and_walls()
	_string_lights()
	_knit_stall(Vector3(-7, 0, -5))
	_balloon_cart(Vector3(6.5, 0, -6))
	_fruit_table(Vector3(7, 0, 3))
	_hat_stand_at(Vector3(-8, 0, 4))
	_drum_stall(Vector3(0, 0, -8))
	_box_at(Vector3(-3.5, 0, 6.5))
	_rugs_and_nap(Vector3(3.5, 0, 9.5))
	_crates_and_barrels()

## LAN play: a friend did this task, show it here too.
func net_effect(id: String) -> void:
	if id == "balloons" and _cart:
		_cart.poked.emit()

func after_cat(cat: CharacterBody3D) -> void:
	knitter.cat = cat
	seller.cat = cat

func chasers() -> Array:
	return [knitter]

func _process(delta: float) -> void:
	_t += delta
	if main.cat == null or not main.playing:
		return
	if not main.done.has("yarn"):
		for y in yarns:
			if main.cat.carrying == y and y.global_position.distance_to(y.get_meta("home_pos")) > 3.0:
				Fx.word(world, y.global_position + Vector3(0, 1.0, 0), "ZOOM!", Color(1.0, 0.5, 0.7), 0.8)
				main.complete("yarn")
	if not main.done.has("melon"):
		for m in melons:
			if m.global_position.y < 0.45:
				Sfx.play("bonk", 0.6)
				Fx.word(world, m.global_position + Vector3(0, 1.0, 0), "THUD!", Color(0.5, 0.9, 0.4))
				main.complete("melon")
				_startle_near(m.global_position, 8.0)
				break
	if hat_stand and not hat_stand.has_meta("tipped"):
		var to: Vector3 = hat_stand.global_position - main.cat.global_position
		to.y = 0
		var spd: float = Vector2(main.cat.velocity.x, main.cat.velocity.z).length()
		if to.length() < 0.8 and spd > 1.0:
			hat_stand.set_meta("tipped", true)
			hat_stand.sleeping = false
			hat_stand.apply_impulse(to.normalized() * 1.4, Vector3(0, 0.8, 0))
	if not main.done.has("hats") and hat_stand and hat_stand.global_transform.basis.y.dot(Vector3.UP) < 0.45:
		Sfx.play("clatter", 0.8)
		Fx.word(world, hat_stand.global_position + Vector3(0, 1.2, 0), "CLATTER!", Color(1.0, 0.8, 0.3))
		main.complete("hats")
		_startle_near(hat_stand.global_position, 8.0)
	if _balloons_free:
		for b in _balloons:
			b.position.y += delta * (1.2 + b.get_meta("lift"))
			b.position.x += sin(_t * 1.3 + b.get_meta("lift") * 5.0) * delta * 0.4
	for b in _balloons:
		if not _balloons_free:
			b.rotation.z = sin(_t * 1.5 + b.get_meta("lift") * 9.0) * 0.08

func hear_meow(pos: Vector3) -> void:
	for n in [knitter, seller]:
		if n.global_position.distance_to(pos) < 4.0:
			n.charmed()

func _startle_near(pos: Vector3, radius: float) -> void:
	for n in [knitter, seller]:
		if n.global_position.distance_to(pos) < radius:
			n.startle(pos)

# ---------------------------------------------------------------- layout

func _ground_and_walls() -> void:
	B.solid_box(world, Vector3(60, 1, 60), GROUND, Vector3(0, -0.5, 0))
	# Big terracotta tiles in a checker.
	for x in range(-6, 6):
		for z in range(-6, 6):
			if (x + z) % 2 == 0:
				B.box(world, Vector3(1.96, 0.01, 1.96), GROUND2, Vector3(x * 2 + 1, 0.004, z * 2 + 1))
	# Warm walls of a covered market hall on three sides, open to the south.
	for w in [[Vector3(26, 5, 1), Vector3(0, 2.5, -12.5)], [Vector3(1, 5, 26), Vector3(-12.5, 2.5, 0)], [Vector3(1, 5, 26), Vector3(12.5, 2.5, 0)]]:
		var sb := B.solid_box(world, w[0], WALL, w[1])
		# Arches painted along the wall.
		var along_x: bool = w[0].x > w[0].z
		for k in 5:
			var o := -9.6 + k * 4.8
			var off := Vector3(o, -0.6, 0.52) if along_x else Vector3(0.52 * (-1 if w[1].x > 0 else 1), -0.6, o)
			B.box(sb, Vector3(2.2 if along_x else 0.05, 2.6, 0.05 if along_x else 2.2), Color(0.95, 0.55, 0.3), off)
	var sb2 := StaticBody3D.new()
	sb2.add_to_group("bounds")  # the camera ignores invisible walls
	world.add_child(sb2)
	B.add_box_shape(sb2, Vector3(26, 5, 1), Vector3(0, 2.5, 13.2))
	# Low planters across the open side.
	for x in range(-11, 12, 3):
		B.solid_box(world, Vector3(1.6, 0.5, 0.8), Color(0.8, 0.4, 0.25), Vector3(x, 0.25, 12.4))
		B.sphere(world, 0.55, Color(0.35, 0.75, 0.3), Vector3(x, 0.75, 12.4), Vector3(1.3, 0.8, 0.9))
		B.sphere(world, 0.12, Color(1.0, 0.4, 0.5), Vector3(x + 0.3, 1.05, 12.2))

func _string_lights() -> void:
	var cols := [Color(1.0, 0.85, 0.3), Color(1.0, 0.45, 0.35), Color(0.5, 0.85, 1.0), Color(0.6, 0.95, 0.5)]
	for row in 4:
		var z := -9.0 + row * 5.0
		var a := Vector3(-12, 4.2, z)
		var b := Vector3(12, 4.2, z + 1.0)
		var n := 24
		for i in n + 1:
			var t := float(i) / n
			var p := a.lerp(b, t)
			p.y -= sin(t * PI) * 0.9  # sagging wire
			var bulb := B.sphere(world, 0.06, cols[(i + row) % cols.size()], p)
			var m := StandardMaterial3D.new()
			m.albedo_color = B.soften(cols[(i + row) % cols.size()])
			m.emission_enabled = true
			m.emission = B.soften(cols[(i + row) % cols.size()])
			m.emission_energy_multiplier = 0.35
			bulb.material_override = m
			bulb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _stall(p: Vector3, w: float, c1: Color, c2: Color, table_col: Color) -> StaticBody3D:
	var sb := B.solid_box(world, Vector3(w, 0.85, 1.1), table_col, p + Vector3(0, 0.425, 0))
	var aw := Node3D.new()
	aw.position = p
	world.add_child(aw)
	main._awning(aw, w + 0.2, 1.6, 2.4, c1, c2)
	return sb

func _knit_stall(p: Vector3) -> void:
	_stall(p, 2.8, Color(0.95, 0.45, 0.7), Color.WHITE, Color(0.7, 0.45, 0.3))
	var cols := [Color(0.95, 0.4, 0.55), Color(0.4, 0.65, 1.0), Color(1.0, 0.8, 0.25)]
	for i in 3:
		var y: RigidBody3D = main._prop(p + Vector3(-0.8 + i * 0.8, 1.05, 0.1), 0.3)
		y.add_to_group("grabbable")
		B.sphere(y, 0.17, cols[i], Vector3.ZERO)
		for k in 3:
			B.cyl(y, 0.175, 0.175, 0.02, cols[i].darkened(0.2), Vector3.ZERO, Vector3(k * 60, 0, 30), 12)
		var sh := SphereShape3D.new()
		sh.radius = 0.17
		var cs := CollisionShape3D.new()
		cs.shape = sh
		y.add_child(cs)
		y.set_meta("hold_offset", Vector3(0, -0.05, -0.08))
		Fx.accent(y)
		yarns.append(y)
	# Knitted scarves hanging on the awning poles.
	for x in [-1.3, 1.3]:
		var sc := Node3D.new()
		sc.position = p + Vector3(x, 2.0, -0.7)
		world.add_child(sc)
		B.box(sc, Vector3(0.25, 0.9, 0.04), cols[0] if x < 0 else cols[1], Vector3(0, -0.45, 0))
		main.wind.add(sc, Vector3(0.12, 0.0, 0.05), 1.5)
	knitter = _npc(p + Vector3(1.9, 0, -0.4), Color(0.95, 0.75, 0.3), Color(0.55, 0.35, 0.65), "beret", Color(0.95, 0.45, 0.7), Color(0.6, 0.6, 0.62))
	knitter.rotation.y = PI - 0.5
	knitter.guarded.assign(yarns)
	main.markers["yarn"] = main._marker(world, p + Vector3(0, 2.9, 0))

func _balloon_cart(p: Vector3) -> void:
	var cart := StaticBody3D.new()
	cart.position = p
	world.add_child(cart)
	B.box(cart, Vector3(1.4, 0.7, 0.9), Color(0.3, 0.75, 0.75), Vector3(0, 0.55, 0))
	for x in [-0.55, 0.55]:
		B.cyl(cart, 0.25, 0.25, 0.08, Color(0.25, 0.2, 0.2), Vector3(x, 0.25, 0.48), Vector3(90, 0, 0))
	var lever := Node3D.new()
	lever.position = Vector3(0.75, 0.95, 0)
	cart.add_child(lever)
	B.cyl(lever, 0.03, 0.03, 0.4, Color(0.6, 0.6, 0.65), Vector3(0, 0.2, 0))
	B.sphere(lever, 0.08, Color(0.95, 0.25, 0.3), Vector3(0, 0.42, 0))
	Fx.accent(lever)
	B.add_box_shape(cart, Vector3(1.6, 1.0, 1.0), Vector3(0, 0.5, 0))
	var cols := [Color(1.0, 0.3, 0.35), Color(1.0, 0.8, 0.2), Color(0.35, 0.65, 1.0), Color(0.5, 0.9, 0.4), Color(0.8, 0.45, 1.0), Color(1.0, 0.55, 0.2)]
	for i in 6:
		var bal := Node3D.new()
		var a := i * TAU / 6.0
		bal.position = p + Vector3(cos(a) * 0.4, 2.3 + (i % 2) * 0.35, sin(a) * 0.3)
		world.add_child(bal)
		B.sphere(bal, 0.28, cols[i], Vector3.ZERO, Vector3(1, 1.15, 1))
		B.prism(bal, Vector3(0.08, 0.08, 0.08), cols[i], Vector3(0, -0.33, 0), Vector3(180, 0, 0))
		var string_len := bal.position.y - (p.y + 0.95)
		B.cyl(bal, 0.006, 0.006, string_len, Color(0.95, 0.95, 0.95), Vector3(0, -0.33 - string_len / 2.0, 0))
		bal.set_meta("lift", randf_range(0.0, 0.6))
		_balloons.append(bal)
	cart.add_to_group("pokeable")
	cart.set_script(preload("res://scripts/pokeable.gd"))
	_cart = cart
	cart.poked.connect(func():
		if _balloons_free:
			return
		_balloons_free = true
		Sfx.play("pop", 1.6)
		Sfx.play("ding", 1.3, -6.0)
		var tw := lever.create_tween()
		tw.tween_property(lever, "rotation:z", -0.8, 0.12)
		Fx.word(world, p + Vector3(0, 3.0, 0), "WHEEE!", Color(1.0, 0.6, 0.85))
		main.complete("balloons")
		_startle_near(p, 7.0)
		get_tree().create_timer(9.0).timeout.connect(func():
			for b in _balloons:
				b.queue_free()
			_balloons.clear()))
	seller = _npc(p + Vector3(-1.4, 0, 0.6), Color(0.3, 0.75, 0.75), Color(0.35, 0.3, 0.45), "cap", Color(0.95, 0.55, 0.2), Color(0.2, 0.15, 0.1))
	seller.rotation.y = -PI / 2.0 + 0.3
	main.markers["balloons"] = main._marker(cart, Vector3(0, 3.3, 0))

func _fruit_table(p: Vector3) -> void:
	_stall(p, 3.0, Color(1.0, 0.55, 0.15), Color(1.0, 0.9, 0.6), Color(0.65, 0.42, 0.28))
	for i in 3:
		var m: RigidBody3D = main._prop(p + Vector3(-0.9 + i * 0.9, 1.12, 0.2), 0.6)
		m.physics_material_override.friction = 0.4
		B.sphere(m, 0.27, Color(0.3, 0.7, 0.3), Vector3.ZERO, Vector3(1.25, 1.0, 1.0))
		for k in 4:
			B.box(m, Vector3(0.62, 0.02, 0.05), Color(0.2, 0.5, 0.22), Vector3(0, 0.12 - k * 0.08, 0.2 - k * 0.01), Vector3(0, 0, 0))
		var sh := SphereShape3D.new()
		sh.radius = 0.27
		var cs := CollisionShape3D.new()
		cs.shape = sh
		m.add_child(cs)
		melons.append(m)
	for k in 8:
		B.sphere(world, 0.08, [Color(1.0, 0.55, 0.1), Color(0.95, 0.85, 0.2)][k % 2], p + Vector3(-1.2 + k * 0.32, 0.92, -0.35))
	main.markers["melon"] = main._marker(world, p + Vector3(0, 2.9, 0))

func _hat_stand_at(p: Vector3) -> void:
	hat_stand = main._prop(p + Vector3(0, 0.9, 0), 0.8)
	B.cyl(hat_stand, 0.04, 0.04, 1.8, Color(0.55, 0.35, 0.2), Vector3.ZERO)
	B.cyl(hat_stand, 0.3, 0.3, 0.05, Color(0.55, 0.35, 0.2), Vector3(0, -0.88, 0))
	var hats := [[Color(0.95, 0.3, 0.3), 0.75], [Color(0.3, 0.55, 0.95), 0.4], [Color(1.0, 0.8, 0.2), 0.05]]
	for i in 3:
		var hc: Color = hats[i][0]
		var y: float = hats[i][1]
		var side := -1.0 if i % 2 == 0 else 1.0
		B.cyl(hat_stand, 0.2, 0.2, 0.03, hc, Vector3(0.18 * side, y, 0), Vector3(0, 0, 20 * side))
		B.cyl(hat_stand, 0.12, 0.13, 0.16, hc, Vector3(0.2 * side, y + 0.09, 0), Vector3(0, 0, 20 * side))
	B.add_cyl_shape(hat_stand, 0.15, 1.8, Vector3.ZERO)
	hat_stand.center_of_mass_mode = RigidBody3D.CENTER_OF_MASS_MODE_CUSTOM
	hat_stand.center_of_mass = Vector3(0, 0.2, 0)
	main.markers["hats"] = main._marker(hat_stand, Vector3(0, 1.4, 0))

func _drum_stall(p: Vector3) -> void:
	_stall(p + Vector3(2.2, 0, 0), 2.0, Color(0.95, 0.3, 0.25), Color(1.0, 0.85, 0.3), Color(0.6, 0.4, 0.3))
	var drum := StaticBody3D.new()
	drum.position = p + Vector3(-0.8, 0, 0.6)
	world.add_child(drum)
	B.cyl(drum, 0.7, 0.7, 0.6, Color(0.95, 0.35, 0.3), Vector3(0, 0.3, 0), Vector3.ZERO, 20)
	B.cyl(drum, 0.72, 0.72, 0.06, Color(0.95, 0.9, 0.8), Vector3(0, 0.62, 0), Vector3.ZERO, 20)
	for i in 8:
		var a := i * TAU / 8.0
		B.cyl(drum, 0.015, 0.015, 0.62, Color(1.0, 0.85, 0.3), Vector3(cos(a) * 0.71, 0.3, sin(a) * 0.71), Vector3(0, 0, 25 * (1 if i % 2 == 0 else -1)))
	B.add_cyl_shape(drum, 0.7, 0.62, Vector3(0, 0.31, 0))
	_drum_top = drum
	var area := Area3D.new()
	area.collision_mask = 4
	area.position = Vector3(0, 0.85, 0)
	drum.add_child(area)
	B.add_cyl_shape(area, 0.6, 0.4, Vector3.ZERO)
	area.body_entered.connect(func(b):
		if b == main.cat:
			Sfx.play("bonk", 0.45)
			Sfx.play("boing", 0.7, -4.0)
			Fx.word(world, drum.global_position + Vector3(0, 1.8, 0), "BOOM!", Color(1.0, 0.45, 0.3), 1.2)
			var tw := drum.create_tween()
			tw.tween_property(drum, "scale", Vector3(1.1, 0.85, 1.1), 0.06)
			tw.tween_property(drum, "scale", Vector3.ONE, 0.3).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
			if not main.done.has("drum"):
				main.complete("drum")
				_startle_near(drum.global_position, 9.0))
	# A little step so it's an easy hop.
	B.solid_box(world, Vector3(0.7, 0.3, 0.6), Color(0.7, 0.5, 0.3), drum.position + Vector3(0, 0.15, 1.0))
	main.markers["drum"] = main._marker(drum, Vector3(0, 1.8, 0))

func _box_at(p: Vector3) -> void:
	# An open cardboard box. Cats can't resist.
	var sb := StaticBody3D.new()
	sb.position = p
	sb.rotation_degrees.y = 15
	world.add_child(sb)
	var card := Color(0.82, 0.62, 0.4)
	var h := 0.45
	for side in [[Vector3(1.0, h, 0.05), Vector3(0, h / 2, 0.45)], [Vector3(1.0, h, 0.05), Vector3(0, h / 2, -0.45)], [Vector3(0.05, h, 0.9), Vector3(0.5, h / 2, 0)], [Vector3(0.05, h, 0.9), Vector3(-0.5, h / 2, 0)]]:
		B.box(sb, side[0], card, side[1])
		B.add_box_shape(sb, side[0], side[1])
	B.box(sb, Vector3(1.0, 0.03, 0.9), card.darkened(0.2), Vector3(0, 0.015, 0))
	for f in [[Vector3(0, h + 0.12, 0.62), Vector3(-60, 0, 0)], [Vector3(0, h + 0.12, -0.62), Vector3(60, 0, 0)]]:
		B.box(sb, Vector3(1.0, 0.03, 0.35), card.lightened(0.05), f[0], f[1])
	B.box(sb, Vector3(0.3, 0.12, 0.01), Color(0.3, 0.3, 0.35), Vector3(0, 0.25, 0.48))  # "this way up" mark
	_box_area = Area3D.new()
	_box_area.collision_mask = 4
	_box_area.position = Vector3(0, 0.3, 0)
	sb.add_child(_box_area)
	B.add_box_shape(_box_area, Vector3(0.8, 0.4, 0.7), Vector3.ZERO)
	_box_area.body_entered.connect(func(b):
		if b == main.cat and not main.done.has("box"):
			Sfx.play("purr")
			Fx.word(world, sb.global_position + Vector3(0, 1.3, 0), "IF I FITS...", Color(1.0, 0.85, 0.4), 0.8)
			main.complete("box"))
	main.markers["box"] = main._marker(sb, Vector3(0, 1.4, 0))

func _rugs_and_nap(p: Vector3) -> void:
	var cols := [Color(0.85, 0.3, 0.35), Color(0.95, 0.65, 0.2), Color(0.35, 0.55, 0.85)]
	for i in 3:
		B.box(world, Vector3(1.8, 0.06, 1.2), cols[i], p + Vector3(1.6, 0.03 + i * 0.06, 0.1 * i), Vector3(0, i * 12, 0))
	main._nap_spot(p)

func _crates_and_barrels() -> void:
	for c in [Vector3(-10.5, 0, -10), Vector3(10.5, 0, -10.2), Vector3(10.6, 0, 9.5), Vector3(-10.4, 0, 9.8)]:
		B.solid_box(world, Vector3(1.0, 0.8, 1.0), Color(0.72, 0.52, 0.32), c + Vector3(0, 0.4, 0))
		B.cyl(world, 0.4, 0.4, 0.9, Color(0.6, 0.38, 0.22), c + Vector3(1.1, 0.45, 0.3))

func _npc(p: Vector3, shirt: Color, pants: Color, hat: String, hat_col: Color, hair: Color) -> CharacterBody3D:
	var n := NpcScript.new()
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
