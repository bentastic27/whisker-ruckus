extends CharacterBody3D
## A townsperson. Works at their spot, notices the cat taking things they look after,
## gives chase (slowly), and carries things back home.

enum S { WORK, ALERT, CHASE, CARRY_BACK, FETCH, RETURN, STARTLED, CONFUSED }

const WALK := 2.2
const RUN := 3.5
const GRAVITY := 20.0

var main: Node
var cat: CharacterBody3D
var home_pos: Vector3
var home_yaw := 0.0
var guarded: Array[RigidBody3D] = []
var state := S.WORK
var state_t := 0.0
var held: RigidBody3D = null
var fetch_target: RigidBody3D = null

var shirt := Color(0.3, 0.5, 0.9)
var pants := Color(0.25, 0.25, 0.35)
var skin := Color(0.96, 0.8, 0.66)
var hair := Color(0.35, 0.22, 0.12)
var apron := Color.TRANSPARENT
var hat := "cap"
var hat_color := Color(0.9, 0.9, 0.9)

var model: Node3D
## On a friend's computer the host's copy of this person leads; this one just follows.
var puppet := false
var net_pos := Vector3.ZERO
var net_yaw := 0.0
var net_spd := 0.0
var leg_l: Node3D
var leg_r: Node3D
var arm_l: Node3D
var arm_r: Node3D
var head: Node3D
var hands: Node3D
var bubble: Label3D
var _walk_t := 0.0
var _stuck_t := 0.0
var _last_pos := Vector3.ZERO
var _sidestep := 0.0
var _sidestep_dir := 1.0
var _look_at := Vector3.ZERO
var _cooldown := 0.0
var faces := {}
var face := "normal"
var _face_t := 0.0
var _steam_cd := 0.0
var _path := PackedVector3Array()
var _path_i := 0
var _path_goal := Vector3.INF
var _path_t := 0.0

func setup() -> void:
	collision_layer = 4
	collision_mask = 7
	var cs := CollisionShape3D.new()
	var sh := CapsuleShape3D.new()
	sh.radius = 0.35
	sh.height = 1.8
	cs.shape = sh
	cs.position.y = 0.9
	add_child(cs)
	home_pos = global_position
	home_yaw = rotation.y
	_build()
	bubble = B.label3d(self, "", Vector3(0, 2.25, 0), 160, Color(1, 0.85, 0.2))

func _limb(parent: Node3D, pos: Vector3, r: float, h: float, col: Color, end_col: Color) -> Node3D:
	var pivot := Node3D.new()
	pivot.position = pos
	parent.add_child(pivot)
	B.capsule(pivot, r, h, col, Vector3(0, -h * 0.45, 0))
	B.sphere(pivot, r * 1.15, end_col, Vector3(0, -h * 0.9, 0))
	return pivot

func _build() -> void:
	# True-to-life proportions (about 1.75 m): long legs, slim torso, small head.
	model = Node3D.new()
	add_child(model)
	var shoe := Color(0.3, 0.24, 0.2)
	leg_l = _limb(model, Vector3(-0.1, 0.9, 0), 0.075, 0.88, pants, shoe)
	leg_r = _limb(model, Vector3(0.1, 0.9, 0), 0.075, 0.88, pants, shoe)
	B.capsule(model, 0.13, 0.36, pants, Vector3(0, 0.92, 0), Vector3(0, 0, 90))  # hips
	var torso := B.capsule(model, 0.2, 0.66, shirt, Vector3(0, 1.2, 0))
	torso.scale = Vector3(1.1, 1.0, 0.7)
	if apron.a > 0.0:
		B.box(model, Vector3(0.36, 0.55, 0.03), apron, Vector3(0, 1.05, -0.15))
	arm_l = _limb(model, Vector3(-0.27, 1.44, 0), 0.052, 0.66, shirt, skin)
	arm_r = _limb(model, Vector3(0.27, 1.44, 0), 0.052, 0.66, shirt, skin)
	hands = Node3D.new()
	hands.position = Vector3(0, 1.0, -0.4)
	model.add_child(hands)
	B.cyl(model, 0.05, 0.055, 0.12, skin, Vector3(0, 1.55, 0))  # neck
	head = Node3D.new()
	head.position = Vector3(0, 1.67, 0)
	head.scale = Vector3.ONE * 0.5
	model.add_child(head)
	B.sphere(head, 0.25, skin, Vector3.ZERO)
	B.sphere(head, 0.255, hair, Vector3(0, 0.06, 0.04), Vector3(1.0, 0.8, 1.0))
	B.sphere(head, 0.055, skin.darkened(0.12), Vector3(0, -0.03, -0.25))  # nose
	_build_faces()
	match hat:
		"cap":
			B.cyl(head, 0.24, 0.26, 0.14, hat_color, Vector3(0, 0.2, 0))
			B.box(head, Vector3(0.3, 0.03, 0.2), hat_color, Vector3(0, 0.15, -0.28))
		"beret":
			B.sphere(head, 0.27, hat_color, Vector3(0.04, 0.2, 0), Vector3(1.0, 0.35, 1.0))
			B.sphere(head, 0.035, hat_color, Vector3(0.04, 0.3, 0))
		"chef":
			B.cyl(head, 0.22, 0.2, 0.22, hat_color, Vector3(0, 0.25, 0))
			B.sphere(head, 0.3, hat_color, Vector3(0, 0.45, 0), Vector3(1.0, 0.65, 1.0))
		"straw":
			B.cyl(head, 0.42, 0.42, 0.03, hat_color, Vector3(0, 0.17, 0), Vector3.ZERO, 16)
			B.cyl(head, 0.2, 0.24, 0.16, hat_color, Vector3(0, 0.25, 0))
			B.cyl(head, 0.245, 0.245, 0.04, Color(0.4, 0.7, 0.45), Vector3(0, 0.2, 0))
		"beanie":
			B.sphere(head, 0.265, hat_color, Vector3(0, 0.16, 0.01), Vector3(1.0, 0.72, 1.0))
			B.cyl(head, 0.255, 0.255, 0.07, hat_color.lightened(0.35), Vector3(0, 0.12, 0.01))
			B.sphere(head, 0.08, hat_color.lightened(0.35), Vector3(0, 0.36, 0.01))

## Swappable faces: normal, surprised (big eyes, open "O" mouth), grumpy (cross brows,
## frown) and happy (squinty ^ ^ eyes and a smile). Only one is visible at a time.
func _build_faces() -> void:
	var ink := Color(0.1, 0.1, 0.12)
	var lip := Color(0.6, 0.2, 0.25)
	var f := Node3D.new()
	head.add_child(f)
	faces["normal"] = f
	for s in [-1, 1]:
		B.sphere(f, 0.05, skin, Vector3(0.09 * s, 0.04, -0.21), Vector3(1, 1.2, 0.6))
		B.sphere(f, 0.028, ink, Vector3(0.09 * s, 0.035, -0.245))
	B.box(f, Vector3(0.12, 0.025, 0.02), lip, Vector3(0, -0.12, -0.225))
	f = Node3D.new()
	head.add_child(f)
	faces["surprised"] = f
	for s in [-1, 1]:
		B.sphere(f, 0.068, skin, Vector3(0.095 * s, 0.05, -0.2), Vector3(1, 1.3, 0.6))
		B.sphere(f, 0.02, ink, Vector3(0.095 * s, 0.05, -0.245))
		B.box(f, Vector3(0.08, 0.018, 0.02), hair.darkened(0.3), Vector3(0.095 * s, 0.17, -0.2), Vector3(0, 0, 12 * s))
	B.sphere(f, 0.045, Color(0.35, 0.08, 0.12), Vector3(0, -0.12, -0.215), Vector3(0.8, 1.1, 0.4))
	f = Node3D.new()
	head.add_child(f)
	faces["grumpy"] = f
	for s in [-1, 1]:
		B.sphere(f, 0.045, skin, Vector3(0.09 * s, 0.03, -0.21), Vector3(1, 0.8, 0.6))
		B.sphere(f, 0.026, ink, Vector3(0.085 * s, 0.025, -0.245))
		B.box(f, Vector3(0.1, 0.025, 0.025), hair.darkened(0.3), Vector3(0.085 * s, 0.1, -0.22), Vector3(0, 0, 25 * s))
		B.box(f, Vector3(0.07, 0.022, 0.02), lip, Vector3(0.03 * s, -0.125, -0.225), Vector3(0, 0, -22 * s))
	f = Node3D.new()
	head.add_child(f)
	faces["happy"] = f
	for s in [-1, 1]:
		for k in [-1, 1]:
			B.box(f, Vector3(0.055, 0.018, 0.02), ink, Vector3(0.09 * s + 0.02 * k, 0.04, -0.235), Vector3(0, 0, -30 * k))
		B.box(f, Vector3(0.07, 0.022, 0.02), lip, Vector3(0.03 * s, -0.12, -0.225), Vector3(0, 0, 22 * s))
	set_face("normal")

func set_face(kind: String) -> void:
	face = kind
	for k in faces:
		faces[k].visible = k == kind

func _say(t: String, col := Color(1, 0.85, 0.2)) -> void:
	bubble.text = t
	bubble.modulate = col
	bubble.scale = Vector3.ONE * 0.3
	var tw := create_tween()
	tw.tween_property(bubble, "scale", Vector3.ONE, 0.15).set_trans(Tween.TRANS_BACK)

func _set_state(s: S) -> void:
	if s == S.WORK:
		cat = main.cat  # stop watching a friend's cat once things are back to normal
	state = s
	state_t = 0.0

func _physics_process(delta: float) -> void:
	if cat == null or not is_instance_valid(cat):
		cat = main.cat
	if puppet:
		if net_pos != Vector3.ZERO:
			global_position = global_position.lerp(net_pos, min(1.0, 12.0 * delta))
			rotation.y = lerp_angle(rotation.y, net_yaw, min(1.0, 12.0 * delta))
		_animate(delta, net_spd)
		return
	state_t += delta
	_cooldown = max(0.0, _cooldown - delta)
	_update_face(delta)
	var goal := Vector3.INF
	var spd := WALK
	match state:
		S.WORK:
			bubble.text = ""
			_face(home_yaw, delta)
			_check_guarded()
		S.ALERT:
			_face_point(cat.global_position, delta)
			if state_t > 0.5:
				_set_state(S.CHASE)
		S.CHASE:
			goal = cat.global_position
			spd = RUN
			if not _cat_has_guarded() or state_t > 6.0 or global_position.distance_to(cat.global_position) > 13.0:
				_say("?", Color(0.8, 0.9, 1.0))
				_set_state(S.CONFUSED)
			elif _flat_dist(cat.global_position) < 1.1:
				var item: RigidBody3D = _carried_guarded(cat)
				if cat.has_meta("peer"):
					main.net_shoo(cat, item, global_position)
				else:
					cat.get_shooed(global_position)
				Sfx.play("hey", 1.1)
				if item:
					_pick_up(item)
				_set_state(S.CARRY_BACK)
		S.CONFUSED:
			if state_t > 1.2:
				_set_state(S.RETURN)
		S.FETCH:
			if fetch_target == null or not is_instance_valid(fetch_target) or fetch_target.get_parent() != main.get_node("World") or fetch_target.has_meta("delivered"):
				_set_state(S.RETURN)
			else:
				goal = fetch_target.global_position
				if _flat_dist(goal) < 1.0:
					_pick_up(fetch_target)
					fetch_target = null
					_set_state(S.CARRY_BACK)
			_check_guarded()
		S.CARRY_BACK:
			if state_t > 1.0:
				bubble.text = ""
			if held == null:
				_set_state(S.RETURN)
			else:
				var hp: Vector3 = held.get_meta("home_pos")
				goal = hp
				if _flat_dist(hp) < 0.9:
					_put_back()
					_set_state(S.RETURN)
		S.RETURN:
			if state_t > 1.0:
				bubble.text = ""
			goal = home_pos
			if _flat_dist(home_pos) < 0.3:
				_set_state(S.WORK)
			_check_guarded()
		S.STARTLED:
			_face_point(_look_at, delta)
			if state_t > 1.6:
				bubble.text = ""
				_set_state(S.WORK if _flat_dist(home_pos) < 0.5 else S.RETURN)
	var dir := Vector3.ZERO
	if goal != Vector3.INF:
		dir = _nav_step(goal, delta) - global_position
		dir.y = 0
		if dir.length() > 0.05:
			dir = dir.normalized()
			_face(atan2(-dir.x, -dir.z), delta)
		else:
			dir = Vector3.ZERO
		# Simple unsticking: if we barely moved, step sideways for a moment.
		if _sidestep > 0.0:
			_sidestep -= delta
			dir = (dir + dir.cross(Vector3.UP) * _sidestep_dir * 1.5).normalized()
		else:
			_stuck_t += delta
			if _stuck_t > 0.7:
				if global_position.distance_to(_last_pos) < 0.3 and dir != Vector3.ZERO:
					_sidestep = 0.8
					_sidestep_dir = -_sidestep_dir
				_stuck_t = 0.0
				_last_pos = global_position
	velocity.x = dir.x * spd
	velocity.z = dir.z * spd
	if not is_on_floor():
		velocity.y -= GRAVITY * delta
	else:
		velocity.y = 0.0
	move_and_slide()
	_animate(delta, Vector2(velocity.x, velocity.z).length())

## The next point to walk toward on the way to goal: a corner of a path round the
## furniture when the place has a walkable map, otherwise the goal itself.
func _nav_step(goal: Vector3, delta: float) -> Vector3:
	var map := get_world_3d().navigation_map
	if NavigationServer3D.map_get_iteration_id(map) == 0:
		return goal
	_path_t -= delta
	if _path_t <= 0.0 or _path_goal.distance_to(goal) > 0.6:
		_path = NavigationServer3D.map_get_path(map, global_position, goal, true)
		_path_i = 0
		_path_goal = goal
		_path_t = 0.5
	while _path_i < _path.size() and _flat_dist(_path[_path_i]) < 0.35:
		_path_i += 1
	if _path_i >= _path.size():
		return goal  # at the end of the map's path: the last bit is a straight line
	return _path[_path_i]

## Picks the face from what we're doing; a timed face (happy, surprised) wins for a moment.
func _update_face(delta: float) -> void:
	if _face_t > 0.0:
		_face_t -= delta
		return
	var want := "normal"
	match state:
		S.ALERT, S.STARTLED:
			want = "surprised"
		S.CHASE:
			want = "grumpy"
		S.CARRY_BACK:
			want = "grumpy" if state_t < 1.6 else "normal"
	if want != face:
		set_face(want)
	if face == "grumpy":
		_steam_cd -= delta
		if _steam_cd <= 0.0:
			_steam_cd = 0.7
			Fx.steam(main.get_node("World"), head.global_position + Vector3(0, 0.2, 0))

func _flash_face(kind: String, t: float) -> void:
	set_face(kind)
	_face_t = t

func _flat_dist(p: Vector3) -> float:
	return Vector2(p.x - global_position.x, p.z - global_position.z).length()

func _face(yaw: float, delta: float) -> void:
	rotation.y = lerp_angle(rotation.y, yaw, min(1.0, 8.0 * delta))

func _face_point(p: Vector3, delta: float) -> void:
	var d := p - global_position
	_face(atan2(-d.x, -d.z), delta)

func _cat_has_guarded() -> bool:
	return _carried_guarded(cat) != null

## The guarded thing this cat has in its mouth, if any. A friend's cat (LAN play) is a
## puppet here, so we look for props the host marked as held by that friend.
func _carried_guarded(c: CharacterBody3D) -> RigidBody3D:
	if c == null or not is_instance_valid(c):
		return null
	if c.has_meta("peer"):
		for g in guarded:
			if is_instance_valid(g) and g.get_meta("held_by", -1) == c.get_meta("peer"):
				return g
		return null
	return c.carrying if c.carrying != null and guarded.has(c.carrying) else null

func _check_guarded() -> void:
	if held != null or _cooldown > 0.0:
		return
	# Any cat will do: ours, or a friend's cat in LAN play.
	for c in main.all_cats():
		if _carried_guarded(c) == null:
			continue
		var to: Vector3 = c.global_position - global_position
		to.y = 0
		var fwd := -global_transform.basis.z
		var dist := to.length()
		if dist < 2.2 or (dist < 7.5 and fwd.dot(to.normalized()) > 0.3):
			cat = c
			_say("!")
			Sfx.play("hey")
			_set_state(S.ALERT)
			return
	if state == S.WORK:
		for g in guarded:
			if is_instance_valid(g) and not g.has_meta("delivered") and g.get_parent() == main.get_node("World") and not g.freeze:
				var hp: Vector3 = g.get_meta("home_pos")
				# Things that hang (socks on the line) go back even if dropped close by.
				var far := 0.3 if g.get_meta("keep_frozen", false) else 1.2
				if g.global_position.distance_to(hp) > far and g.linear_velocity.length() < 0.2:
					fetch_target = g
					_set_state(S.FETCH)
					return

func _pick_up(item: RigidBody3D) -> void:
	held = item
	item.freeze = true
	item.collision_layer = 0
	item.collision_mask = 0
	item.reparent(hands, false)
	item.position = Vector3.ZERO
	item.rotation = Vector3.ZERO

func _put_back() -> void:
	if held == null:
		return
	var item := held
	held = null
	item.reparent(main.get_node("World"), false)
	item.global_position = item.get_meta("home_pos")
	item.rotation = item.get_meta("home_rot", Vector3.ZERO)
	item.linear_velocity = Vector3.ZERO
	item.angular_velocity = Vector3.ZERO
	item.collision_layer = 2
	item.collision_mask = 7
	item.freeze = true
	if not item.get_meta("keep_frozen", false):
		item.set_deferred("freeze", false)
	_cooldown = 1.0

## Something surprising happened nearby.
func startle(at: Vector3) -> void:
	if state == S.CHASE or state == S.CARRY_BACK:
		return
	_look_at = at
	_say("!")
	_flash_face("surprised", 1.4)
	Sfx.play("hey", 1.3)
	var tw := create_tween()
	tw.tween_property(model, "position:y", 0.45, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(model, "position:y", 0.0, 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_set_state(S.STARTLED)

## The cat said hello: a little heart, unless we're busy chasing.
func charmed() -> void:
	if state == S.CHASE or state == S.ALERT or state == S.STARTLED:
		return
	_say("<3", Color(1.0, 0.45, 0.6))
	_flash_face("happy", 1.4)
	var t := get_tree().create_timer(1.2)
	t.timeout.connect(func(): if bubble.text == "<3": bubble.text = "")

func _animate(delta: float, spd: float) -> void:
	_walk_t += delta * (3.0 + spd * 2.5)
	var amt: float = clamp(spd / WALK, 0.0, 1.3)
	leg_l.rotation.x = sin(_walk_t) * 0.6 * amt
	leg_r.rotation.x = -sin(_walk_t) * 0.6 * amt
	if held and state == S.CARRY_BACK and state_t < 1.6:
		# Carry with one arm and shake a (comic, harmless) fist with the other.
		arm_l.rotation.x = lerp(arm_l.rotation.x, 1.3, 10 * delta)
		arm_r.rotation.x = lerp(arm_r.rotation.x, 2.7, 10 * delta)
		arm_r.rotation.z = 0.35 + sin(Time.get_ticks_msec() * 0.03) * 0.3
	elif held:
		arm_l.rotation.x = lerp(arm_l.rotation.x, 1.3, 10 * delta)
		arm_r.rotation.x = lerp(arm_r.rotation.x, 1.3, 10 * delta)
		arm_r.rotation.z = lerp(arm_r.rotation.z, 0.0, 8 * delta)
	elif state == S.STARTLED or state == S.ALERT:
		arm_l.rotation.z = lerp(arm_l.rotation.z, -2.6, 12 * delta)
		arm_r.rotation.z = lerp(arm_r.rotation.z, 2.6, 12 * delta)
	elif state == S.CHASE:
		arm_l.rotation.x = 1.4 + sin(_walk_t * 2.0) * 0.4
		arm_r.rotation.x = 1.4 - sin(_walk_t * 2.0) * 0.4
		arm_l.rotation.z = 0.0
		arm_r.rotation.z = 0.0
	elif state == S.WORK:
		# Busy hands at the stall / easel.
		arm_l.rotation.x = lerp(arm_l.rotation.x, 0.7, 5 * delta)
		arm_r.rotation.x = 0.9 + sin(Time.get_ticks_msec() * 0.003) * 0.25
		arm_l.rotation.z = lerp(arm_l.rotation.z, 0.0, 8 * delta)
		arm_r.rotation.z = lerp(arm_r.rotation.z, 0.0, 8 * delta)
	else:
		arm_l.rotation.x = -sin(_walk_t) * 0.5 * amt
		arm_r.rotation.x = sin(_walk_t) * 0.5 * amt
		arm_l.rotation.z = lerp(arm_l.rotation.z, 0.0, 8 * delta)
		arm_r.rotation.z = lerp(arm_r.rotation.z, 0.0, 8 * delta)
	head.rotation.y = 0.0
