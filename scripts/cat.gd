extends CharacterBody3D
## The player cat.

signal meowed(pos: Vector3)
signal grabbed(item: Node3D)
signal dropped(item: Node3D)

const SPEED := 5.2
const ACCEL := 30.0
const JUMP := 7.2
const GRAVITY := 20.0
const GRAB_RANGE := 1.4

var main: Node
var cam: Node3D
var carrying: RigidBody3D = null
var controls_enabled := false
## A friend's cat on another computer: moved by the network, not by this keyboard.
var puppet := false
var net_pos := Vector3.ZERO
var net_yaw := 0.0
var net_spd := 0.0
var napping := false

var fur := Color(0.95, 0.6, 0.25)
var fur2 := Color(1.0, 0.95, 0.88)
## Dress-up: "", "bow", "collar", "flowers", "party", "crown" (unlocked by trophies).
var outfit := ""
const OUTFITS := ["", "bow", "collar", "flowers", "party", "crown"]
const OUTFIT_COST := {"": 0, "bow": 2, "collar": 4, "flowers": 7, "party": 10, "crown": 14}
var model: Node3D
var legs: Array[Node3D] = []
var tail: Node3D
var head: Node3D
var mouth: Node3D
var _walk_t := 0.0
var _meow_cd := 0.0
var _was_on_floor := true
var _knock := 0.0
var _fall_speed := 0.0
var ears: Array[Node3D] = []
var _idle_t := 0.0
var _idle_pose := ""   # "", "loaf", "stretch", "groom"
var _pose_t := 0.0
var _ear_cd := 2.0
var _squash: Tween

func _ready() -> void:
	if puppet:
		collision_layer = 0
		collision_mask = 0
		build_model()
		return
	add_to_group("cat")
	collision_layer = 4
	collision_mask = 7
	var cs := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.3
	shape.height = 0.8
	cs.shape = shape
	cs.position.y = 0.4
	add_child(cs)
	floor_snap_length = 0.3
	build_model()

func set_outfit(o: String) -> void:
	outfit = o
	set_colors(fur, fur2)

func set_colors(a: Color, b: Color) -> void:
	fur = a
	fur2 = b
	if model:
		# Take the old model out of the tree right away so the new one never shares a
		# frame with it; queue_free still waits for anything mid-tween to let go.
		if _squash and _squash.is_valid():
			_squash.kill()
		remove_child(model)
		model.queue_free()
	legs.clear()
	build_model()

func build_model() -> void:
	# A true-to-life cat shape kept simple: long slim body, small head, thin legs.
	model = Node3D.new()
	add_child(model)
	var body := B.capsule(model, 0.15, 0.78, fur, Vector3(0, 0.4, 0.02), Vector3(90, 0, 0))
	body.scale = Vector3(1.0, 1.0, 1.08)
	B.sphere(model, 0.13, fur2, Vector3(0, 0.33, -0.12), Vector3(0.9, 0.7, 1.6))  # chest and tummy
	B.sphere(model, 0.12, fur, Vector3(0, 0.48, -0.33), Vector3(0.9, 1.0, 1.0))  # neck and shoulders
	head = Node3D.new()
	head.position = Vector3(0, 0.58, -0.43)
	head.scale = Vector3.ONE * 0.62
	model.add_child(head)
	B.sphere(head, 0.2, fur, Vector3.ZERO, Vector3(1.1, 0.92, 1.05))
	B.sphere(head, 0.1, fur2, Vector3(0, -0.07, -0.15), Vector3(1.1, 0.75, 0.8))  # muzzle
	B.sphere(head, 0.025, Color(0.85, 0.55, 0.55), Vector3(0, -0.02, -0.22))  # nose
	ears.clear()
	for s in [-1, 1]:
		# Ears sit on a pivot at their base so they can twitch.
		var ear := Node3D.new()
		ear.position = Vector3(0.12 * s, 0.13, 0.02)
		ear.rotation_degrees = Vector3(0, 0, -12 * s)
		head.add_child(ear)
		B.prism(ear, Vector3(0.15, 0.2, 0.05), fur, Vector3(0, 0.08, 0))
		B.prism(ear, Vector3(0.08, 0.12, 0.02), Color(0.9, 0.7, 0.7), Vector3(0, 0.07, -0.026))
		ear.set_meta("base", ear.rotation)
		ears.append(ear)
		# Amber eyes with tall dark pupils.
		B.sphere(head, 0.042, Color(0.85, 0.7, 0.3), Vector3(0.08 * s, 0.04, -0.17), Vector3(1.0, 0.85, 0.6))
		B.sphere(head, 0.03, Color(0.1, 0.1, 0.12), Vector3(0.08 * s, 0.04, -0.19), Vector3(0.35, 1.0, 0.5))
		for w in 2:
			B.box(head, Vector3(0.16, 0.005, 0.005), Color(0.9, 0.9, 0.88), Vector3(0.15 * s, -0.06 - w * 0.025, -0.15), Vector3(0, 15 * s, (6 - w * 12) * s))
	mouth = Node3D.new()
	mouth.position = Vector3(0, -0.12, -0.26)
	head.add_child(mouth)
	for p in [Vector3(-0.08, 0, -0.27), Vector3(0.08, 0, -0.27), Vector3(-0.08, 0, 0.3), Vector3(0.08, 0, 0.3)]:
		var leg := Node3D.new()
		leg.position = p + Vector3(0, 0.33, 0)
		model.add_child(leg)
		B.capsule(leg, 0.045, 0.34, fur, Vector3(0, -0.15, 0))
		B.sphere(leg, 0.05, fur2, Vector3(0, -0.3, -0.015), Vector3(1, 0.6, 1.3))
		legs.append(leg)
	_dress_up()
	tail = Node3D.new()
	tail.position = Vector3(0, 0.46, 0.4)
	model.add_child(tail)
	var seg := tail
	for i in 6:
		var piece := Node3D.new()
		piece.position = Vector3.ZERO if i == 0 else Vector3(0, 0.12, 0)
		piece.rotation_degrees.x = 55.0 if i == 0 else 10.0
		seg.add_child(piece)
		B.capsule(piece, 0.038 - i * 0.003, 0.15, fur if i < 5 else fur2, Vector3(0, 0.06, 0))
		seg = piece

func _dress_up() -> void:
	match outfit:
		"bow":
			for s in [-1, 1]:
				B.prism(head, Vector3(0.1, 0.09, 0.04), Color(0.95, 0.2, 0.35), Vector3(0.11 + 0.05 * s, 0.17, -0.05), Vector3(0, 0, 90 * s))
			B.sphere(head, 0.03, Color(0.85, 0.15, 0.3), Vector3(0.11, 0.17, -0.05))
		"collar":
			B.cyl(model, 0.2, 0.2, 0.05, Color(0.2, 0.45, 0.95), Vector3(0, 0.5, -0.3), Vector3(-25, 0, 0), 16)
			B.sphere(model, 0.045, Color(1.0, 0.82, 0.2), Vector3(0, 0.42, -0.46))
		"flowers":
			var cols := [Color(1.0, 0.55, 0.75), Color(1.0, 0.95, 0.4), Color(0.7, 0.55, 1.0), Color(1, 1, 1), Color(1.0, 0.55, 0.75)]
			for i in 5:
				var a := PI * (0.15 + i * 0.175)
				var p := Vector3(cos(a) * 0.17, 0.12 + sin(a) * 0.06, -0.02)
				B.sphere(head, 0.035, cols[i], p)
				B.sphere(head, 0.012, Color(1.0, 0.8, 0.2), p + Vector3(0, 0, -0.03))
		"party":
			B.cyl(head, 0.0, 0.08, 0.2, Color(0.35, 0.65, 1.0), Vector3(-0.02, 0.27, 0), Vector3(0, 0, 12))
			B.sphere(head, 0.03, Color(1.0, 0.85, 0.2), Vector3(-0.04, 0.38, 0))
			B.cyl(head, 0.082, 0.082, 0.015, Color(1.0, 0.4, 0.5), Vector3(-0.005, 0.2, 0), Vector3(0, 0, 12))
		"crown":
			var gold := Color(1.0, 0.8, 0.2)
			B.cyl(head, 0.1, 0.1, 0.07, gold, Vector3(0, 0.2, 0), Vector3.ZERO, 10)
			for i in 5:
				var a := i * TAU / 5.0
				B.prism(head, Vector3(0.05, 0.07, 0.02), gold, Vector3(cos(a) * 0.09, 0.26, sin(a) * 0.09), Vector3(0, -rad_to_deg(a) + 90, 0))
			B.sphere(head, 0.02, Color(0.95, 0.25, 0.35), Vector3(0, 0.2, -0.1))

func _physics_process(delta: float) -> void:
	if puppet:
		# Glide toward the last position the network told us about.
		global_position = global_position.lerp(net_pos, min(1.0, 12.0 * delta))
		rotation.y = lerp_angle(rotation.y, net_yaw, min(1.0, 12.0 * delta))
		_animate(delta, net_spd)
		return
	_meow_cd = max(0.0, _meow_cd - delta)
	var input := Vector2.ZERO
	if controls_enabled and not napping:
		input = Input.get_vector("move_left", "move_right", "move_fwd", "move_back")
	var dir := Vector3.ZERO
	if input.length() > 0.05 and cam:
		var yaw: float = cam.global_rotation.y
		dir = Vector3(input.x, 0, input.y).rotated(Vector3.UP, yaw)
		if dir.length() > 1.0:
			dir = dir.normalized()
	var target := dir * SPEED
	if _knock > 0.0:
		_knock -= delta
	else:
		velocity.x = move_toward(velocity.x, target.x, ACCEL * delta)
		velocity.z = move_toward(velocity.z, target.z, ACCEL * delta)
	if not is_on_floor():
		velocity.y -= GRAVITY * delta
	elif controls_enabled and not napping and Input.is_action_just_pressed("jump"):
		velocity.y = JUMP
		Sfx.play("jump")
		_squish(Vector3(0.8, 1.28, 0.8), 0.25)
	move_and_slide()
	# Gently shove physics props we bump into.
	for i in get_slide_collision_count():
		var c := get_slide_collision(i)
		var o := c.get_collider()
		if o is RigidBody3D and o != carrying:
			var push := -c.get_normal()
			push.y = max(push.y, 0.0) + 0.1
			o.sleeping = false
			# Nudge it up to a walking-pace speed along the push (heavier things move less).
			var want_speed := 3.2 / sqrt(max(o.mass, 0.2))
			if Net.is_client() and o.has_meta("net_idx"):
				# A friend's game owns this prop: ask the host to push it (sideways bumps
				# only; standing on top of something shouldn't shove it).
				if absf(c.get_normal().y) < 0.6:
					var side := Vector3(push.x, 0.1, push.z).normalized()
					Net.push_prop(o.get_meta("net_idx"), side * o.mass * want_speed * 0.5)
				continue
			var have: float = o.linear_velocity.dot(push.normalized())
			if have < want_speed:
				o.apply_central_impulse(push.normalized() * o.mass * (want_speed - have) * 0.5)
				if want_speed - have > 1.0:
					Fx.jiggle(o)
	if global_position.y < -5.0:
		global_position = Vector3(0, 1, 6)
		velocity = Vector3.ZERO
	if not is_on_floor():
		_fall_speed = max(_fall_speed, -velocity.y)
	if is_on_floor() and not _was_on_floor:
		Sfx.play("pop", 0.6, -12.0)
		if _fall_speed > 4.0:
			# Squash on landing, with a puff of dust; bigger drops give a boing.
			_squish(Vector3(1.3, 0.7, 1.3), 0.3)
			Fx.dust(main.get_node("World"), global_position, 8 if _fall_speed < 9.0 else 14)
			if _fall_speed > 9.0:
				Sfx.play("boing", 1.0, -6.0)
		_fall_speed = 0.0
	_was_on_floor = is_on_floor()
	# Face movement direction.
	var flat := Vector3(velocity.x, 0, velocity.z)
	if flat.length() > 0.3:
		var want := atan2(-flat.x, -flat.z)
		rotation.y = lerp_angle(rotation.y, want, min(1.0, 14.0 * delta))
	_animate(delta, flat.length())
	if controls_enabled and not napping:
		if Input.is_action_just_pressed("grab"):
			if carrying:
				drop()
			else:
				try_grab()
		if Input.is_action_just_pressed("meow") and _meow_cd <= 0.0:
			meow()

func _animate(delta: float, spd: float) -> void:
	if napping:
		model.position.y = lerp(model.position.y, -0.18, 4.0 * delta)
		for l in legs:
			l.rotation.x = lerp(l.rotation.x, 1.4 if l.position.z < 0 else -1.4, 4.0 * delta)
		head.rotation.x = lerp(head.rotation.x, 0.4, 3.0 * delta)
		tail.rotation.y = sin(Time.get_ticks_msec() * 0.001) * 0.3
		return
	_ear_twitch(delta)
	# Idle poses after standing still for a while: loaf, big stretch or a quick groom.
	if spd < 0.2 and is_on_floor() and carrying == null:
		_idle_t += delta
	else:
		_idle_t = 0.0
		_idle_pose = ""
	if _idle_t > 5.0 and _idle_pose == "":
		_idle_pose = ["loaf", "stretch", "groom"][randi() % 3]
		_pose_t = 0.0
	if _idle_pose != "":
		_pose_t += delta
		_animate_idle(delta)
		return
	model.rotation.x = lerp(model.rotation.x, 0.0, 10.0 * delta)
	_walk_t += delta * (2.0 + spd * 2.4)
	var amt: float = clamp(spd / SPEED, 0.0, 1.0)
	for i in legs.size():
		var phase := 0.0 if i == 0 or i == 3 else PI
		legs[i].rotation.x = sin(_walk_t + phase) * 0.7 * amt
	if not is_on_floor():
		for i in legs.size():
			legs[i].rotation.x = -0.6 if i < 2 else 0.6
	model.position.y = abs(sin(_walk_t)) * 0.04 * amt
	tail.rotation.z = sin(Time.get_ticks_msec() * 0.004) * 0.35
	tail.rotation.x = -0.2 + 0.3 * amt
	tail.rotation.y = lerp(tail.rotation.y, 0.0, 6.0 * delta)
	head.rotation.x = lerp(head.rotation.x, 0.0, 5.0 * delta)
	head.rotation.y = lerp(head.rotation.y, 0.0, 6.0 * delta)

## Squash-and-stretch the whole model, then spring back.
func _squish(to: Vector3, dur: float) -> void:
	if model == null or napping:
		return
	if _squash and _squash.is_valid():
		_squash.kill()
	model.scale = to
	_squash = model.create_tween()
	_squash.tween_property(model, "scale", Vector3.ONE, dur).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)

func _ear_twitch(delta: float) -> void:
	_ear_cd -= delta
	for e in ears:
		e.rotation = e.rotation.lerp(e.get_meta("base"), 12.0 * delta)
	if _ear_cd <= 0.0 and ears.size() == 2:
		_ear_cd = randf_range(1.5, 4.5)
		var e: Node3D = ears[randi() % 2]
		e.rotation += Vector3(randf_range(-0.5, 0.2), randf_range(-0.6, 0.6), 0)

func _animate_idle(delta: float) -> void:
	var t := Time.get_ticks_msec() * 0.001
	match _idle_pose:
		"loaf":
			# Tuck the paws in and settle down like a loaf of bread, tail curled round.
			model.position.y = lerp(model.position.y, -0.12, 4.0 * delta)
			for l in legs:
				l.rotation.x = lerp(l.rotation.x, 1.3 if l.position.z < 0 else -1.3, 5.0 * delta)
			head.rotation.x = lerp(head.rotation.x, 0.08 + sin(t * 0.8) * 0.03, 3.0 * delta)
			tail.rotation.y = lerp(tail.rotation.y, 1.1, 2.0 * delta)
			tail.rotation.x = lerp(tail.rotation.x, 0.9, 2.0 * delta)
		"stretch":
			# Front paws forward, bottom up, then back to standing.
			var k: float = clamp(sin(clamp(_pose_t / 2.4, 0.0, 1.0) * PI) * 1.4, 0.0, 1.0)
			model.rotation.x = lerp(model.rotation.x, -0.35 * k, 8.0 * delta)
			model.position.y = lerp(model.position.y, -0.06 * k, 8.0 * delta)
			for i in legs.size():
				legs[i].rotation.x = lerp(legs[i].rotation.x, (-1.0 if i < 2 else 0.2) * k, 8.0 * delta)
			head.rotation.x = lerp(head.rotation.x, -0.3 * k, 6.0 * delta)
			tail.rotation.x = lerp(tail.rotation.x, -0.6 * k, 6.0 * delta)
			if _pose_t > 2.6:
				_idle_pose = ""
				_idle_t = 1.0
		"groom":
			# Lick a front paw: lift it to the mouth and bob the head.
			var lift := legs[0]
			lift.rotation.x = lerp(lift.rotation.x, -1.6, 8.0 * delta)
			head.rotation.x = lerp(head.rotation.x, 0.35 + sin(t * 10.0) * 0.12, 8.0 * delta)
			head.rotation.y = lerp(head.rotation.y, 0.35, 6.0 * delta)
			if _pose_t > 2.2:
				head.rotation.y = 0.0
				_idle_pose = ""
				_idle_t = 2.0
	tail.rotation.z = sin(t * 2.0) * 0.25

func try_grab() -> void:
	var best: RigidBody3D = null
	var best_d := GRAB_RANGE
	var fwd := -global_transform.basis.z
	for n in get_tree().get_nodes_in_group("grabbable"):
		var rb := n as RigidBody3D
		if rb == null or not rb.is_inside_tree():
			continue
		var to := rb.global_position - global_position
		var d := to.length()
		var facing := fwd.dot(to.normalized()) > -0.2
		if d < best_d and facing:
			best = rb
			best_d = d
	# A poke target (bell, swing, sofa...) wins when it's nearer than anything grabbable.
	var poke_t: Node = null
	var poke_d := 1.6
	for n in get_tree().get_nodes_in_group("pokeable"):
		var pd := (n as Node3D).global_position.distance_to(global_position)
		if pd < poke_d:
			poke_t = n
			poke_d = pd
	if poke_t and (best == null or poke_d < best_d):
		poke_t.poke()
		head.rotation.x = -0.3
		return
	if best == null:
		return
	carrying = best
	best.freeze = true
	best.collision_layer = 0
	best.collision_mask = 0
	best.reparent(mouth, false)
	best.position = best.get_meta("hold_offset", Vector3.ZERO)
	best.rotation = best.get_meta("hold_rot", Vector3.ZERO)
	Sfx.play("pop")
	if Net.is_client() and best.has_meta("net_idx"):
		Net.grab_prop(best.get_meta("net_idx"))
	grabbed.emit(best)

func drop(toss := true) -> void:
	if carrying == null:
		return
	var item := carrying
	carrying = null
	var world := main.get_node("World")
	item.reparent(world, true)
	item.global_position = global_position + (-global_transform.basis.z * 0.55) + Vector3(0, 0.45, 0)
	item.collision_layer = 2
	item.collision_mask = 7
	item.freeze = false
	if toss:
		item.linear_velocity = -global_transform.basis.z * 1.5 + Vector3(0, 1.0, 0)
	if Net.is_client() and item.has_meta("net_idx") and main._net_following:
		Net.drop_prop(item.get_meta("net_idx"), item.global_position, item.linear_velocity)
		item.freeze = true  # the host's copy falls; ours follows it
	Sfx.play("pop", 0.8)
	dropped.emit(item)

func meow() -> void:
	_meow_cd = 0.6
	Sfx.play("meow", randf_range(0.9, 1.15))
	head.rotation.x = -0.35
	_squish(Vector3(1.12, 0.9, 1.12), 0.3)
	Fx.word(main.get_node("World"), head.global_position + Vector3(0, 0.55, 0), "MEOW!", Color(1.0, 0.6, 0.85), 0.8)
	# Expanding sound ring.
	var ring := MeshInstance3D.new()
	var t := TorusMesh.new()
	t.inner_radius = 0.42
	t.outer_radius = 0.5
	ring.mesh = t
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(1, 1, 1, 0.8)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ring.material_override = m
	main.get_node("World").add_child(ring)
	ring.global_position = head.global_position
	var tw := ring.create_tween().set_parallel()
	tw.tween_property(ring, "scale", Vector3.ONE * 4.0, 0.6)
	tw.tween_property(m, "albedo_color:a", 0.0, 0.6)
	tw.chain().tween_callback(ring.queue_free)
	meowed.emit(global_position)

## Picked up by a human and gently set down somewhere else.
func get_shooed(away_from: Vector3) -> void:
	if carrying:
		drop(false)
	var dir := global_position - away_from
	dir.y = 0
	dir = dir.normalized() if dir.length() > 0.01 else Vector3.BACK
	velocity = dir * 6.0 + Vector3(0, 6.0, 0)
	_knock = 0.6
	Sfx.play("meow", 1.5)

func start_nap() -> void:
	napping = true
	velocity = Vector3.ZERO
	Sfx.play("purr")
