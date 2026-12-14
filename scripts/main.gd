extends Node3D
## Builds the town square, spawns everyone, and keeps track of the mischief list.

const CatScript := preload("res://scripts/cat.gd")
const NpcScript := preload("res://scripts/npc.gd")
const CamScript := preload("res://scripts/cam.gd")
const PigeonScript := preload("res://scripts/pigeons.gd")
const HudScript := preload("res://scripts/hud.gd")
const ChickenScript := preload("res://scripts/chickens.gd")
const Save := preload("res://scripts/save.gd")
const PawsScript := preload("res://scripts/paws.gd")
const WindScript := preload("res://scripts/wind.gd")
const GardenScript := preload("res://scripts/garden.gd")
const MarketScript := preload("res://scripts/market.gd")
const HouseScript := preload("res://scripts/house.gd")
const ParkScript := preload("res://scripts/park.gd")
const HarbourScript := preload("res://scripts/harbour.gd")
const BakeryScript := preload("res://scripts/bakery.gd")
const FarmScript := preload("res://scripts/farm.gd")
const BeachScript := preload("res://scripts/beach.gd")
const SnowScript := preload("res://scripts/snow.gd")
const StationScript := preload("res://scripts/station.gd")
const ToyshopScript := preload("res://scripts/toyshop.gd")
const FairScript := preload("res://scripts/fair.gd")
const CampScript := preload("res://scripts/camp.gd")
const DayNightScript := preload("res://scripts/daynight.gd")
const PhotoScript := preload("res://scripts/photo.gd")

## Task ids in display order. "nap" unlocks once the rest are done.
const TOWN_TASKS := ["cans", "fish", "birds", "bell", "pot", "paint", "nap"]

## Set before reloading the scene to jump straight into an area (skips the title page).
## Tasks the host had already done when we followed it to a new place.
static var net_pending_done: Array = []
static var next_area := ""
var area := "town"
var TASKS: Array = TOWN_TASKS
var place: Node3D  # the garden, market, house or park builder when not in the town

const CAT_COLORS := [
	[Color(0.95, 0.6, 0.25), Color(1.0, 0.95, 0.88)],   # orange
	[Color(0.55, 0.57, 0.62), Color(0.92, 0.92, 0.95)], # grey
	[Color(0.13, 0.13, 0.15), Color(0.95, 0.95, 0.95)], # black and white
	[Color(0.93, 0.88, 0.8), Color(0.98, 0.98, 0.98)],  # cream
]

var world: Node3D
var cat: CharacterBody3D
var cam: Node3D
var hud: CanvasLayer
var fish_seller: CharacterBody3D
var painter: CharacterBody3D
var pigeons: Node3D
var chickens: Node3D
var done := {}
var markers := {}
var cans: Array[RigidBody3D] = []
var pot: RigidBody3D
var canvas_node: Node3D
var nap_spot: Node3D
var playing := false
var paws: Node3D
var wind: Node
var sun: DirectionalLight3D
var tilt_layer: CanvasLayer
var env: Environment
var daynight: Node
var photo: Node
var pot_hint_spot := Vector3.ZERO
var basket_spot := Vector3.ZERO
var won := false

func _ready() -> void:
	_setup_input()
	preload("res://scripts/controls.gd").apply_saved()
	process_mode = Node.PROCESS_MODE_ALWAYS
	world = Node3D.new()
	world.name = "World"
	world.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(world)
	wind = WindScript.new()
	wind.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(wind)
	_environment()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--area="):
			next_area = a.substr(7)
		if a == "--autotest" or a.begins_with("--shots="):
			Save.path = "user://dev_save.cfg"  # never touch the real save from dev runs
	var direct := next_area
	next_area = ""
	var places := {"garden": GardenScript, "market": MarketScript, "house": HouseScript, "park": ParkScript, "harbour": HarbourScript, "bakery": BakeryScript, "farm": FarmScript, "beach": BeachScript, "snow": SnowScript, "station": StationScript, "toyshop": ToyshopScript, "fair": FairScript, "camp": CampScript}
	if places.has(direct):
		# Other places are built by their own script.
		area = direct
		var script: GDScript = places[direct]
		TASKS = script.TASKS
		place = script.new()
		place.main = self
		world.add_child(place)
		place.build()
	else:
		_build_town()
	_bake_nav()
	# Same build code on every computer, so these lists line up for LAN play.
	for n in world.find_children("*", "RigidBody3D", true, false):
		n.set_meta("net_idx", net_props.size())
		net_props.append(n)
	for n in world.find_children("*", "CharacterBody3D", true, false):
		if n.has_method("startle"):
			net_npcs.append(n)

	cat = CatScript.new()
	cat.main = self
	world.add_child(cat)
	cat.global_position = place.SPAWN if place else Vector3(2, 0.2, 8)
	cat.meowed.connect(_on_meow)
	cat.dropped.connect(_on_cat_dropped)

	paws = PawsScript.new()
	paws.main = self
	paws.cat = cat
	world.add_child(paws)
	if place:
		place.after_cat(cat)
	else:
		pigeons.cat = cat
		chickens = ChickenScript.new()
		world.add_child(chickens)
		chickens.setup(3, Vector3(10, 0, 2), 2.5)
		chickens.cat = cat
		for n in [fish_seller, painter]:
			n.cat = cat
		_paint_splats(Vector3(-9, 0, 3))
		paws.add_splat(Vector3.ZERO, 2.1, Color(0.35, 0.6, 0.95))  # wet paws from the fountain

	cam = CamScript.new()
	cam.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(cam)
	cam.target = cat
	for w in get_tree().get_nodes_in_group("bounds"):
		cam.arm.add_excluded_object(w.get_rid())
	cat.cam = cam
	cam.global_position = cat.global_position
	cam.yaw = 0.0

	daynight = DayNightScript.new()
	daynight.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(daynight)
	daynight.setup(self, env, sun)

	_tilt_shift()
	apply_settings()

	hud = HudScript.new()
	hud.main = self
	add_child(hud)
	hud.build(TASKS)
	photo = PhotoScript.new()
	add_child(photo)
	photo.setup(self)
	if direct != "" and Net.is_client():
		# Following the host: start fresh here and take the host's task list.
		hud._begin(Save.get_color(), false, area)
		resume(net_pending_done)
		net_pending_done = []
		Net.want_sync()
	elif direct != "":
		hud._begin(Save.get_color(), true, area)
	else:
		hud.show_start(CAT_COLORS)

	var dev := preload("res://scripts/devtest.gd").new()
	dev.main = self
	add_child(dev)

func _build_town() -> void:
	_ground_and_walls()
	_buildings()
	_fountain(Vector3(0, 0, 0))
	_fish_cart(Vector3(-7, 0, -5))
	_grocer(Vector3(7, 0, -6))
	_ledge_and_pot(Vector3(6.5, 0, -13.6))
	_bike(Vector3(-5.5, 0, 9.5))
	_painter_spot(Vector3(-9, 0, 3))
	_basket(Vector3(7, 0, 9))
	_nap_spot(Vector3(-1.5, 0, 11.5))
	_decor()
	_ball(Vector3(3, 0.5, 5))
	pigeons = PigeonScript.new()
	world.add_child(pigeons)
	pigeons.position = Vector3(-3.5, 0, 6)
	pigeons.setup(6, [Vector3(-3.5, 0, 6), Vector3(4, 0, 3.5), Vector3(-4, 0, -6), Vector3(9, 0, 1)] as Array[Vector3])
	pigeons.scattered.connect(func(): complete("birds"))
	markers["birds"] = _marker(pigeons, Vector3(0, 1.4, 0))

func _setup_input() -> void:
	if InputMap.has_action("meow"):
		return  # already set up (scene was restarted)
	var keys := {
		"move_left": [KEY_A, KEY_LEFT], "move_right": [KEY_D, KEY_RIGHT],
		"move_fwd": [KEY_W, KEY_UP], "move_back": [KEY_S, KEY_DOWN],
		"jump": [KEY_SPACE], "grab": [KEY_E, KEY_SHIFT, KEY_ENTER], "meow": [KEY_Q, KEY_M],
		"cam_left": [KEY_Z], "cam_right": [KEY_C], "cam_up": [], "cam_down": [],
		"pause": [KEY_ESCAPE, KEY_P], "fullscreen": [KEY_F11], "notepad": [KEY_TAB, KEY_N], "photo": [KEY_F],
	}
	var buttons := {
		"jump": [JOY_BUTTON_A], "grab": [JOY_BUTTON_X, JOY_BUTTON_B], "meow": [JOY_BUTTON_Y],
		"pause": [JOY_BUTTON_START], "notepad": [JOY_BUTTON_BACK], "photo": [JOY_BUTTON_RIGHT_STICK],
		"move_left": [JOY_BUTTON_DPAD_LEFT], "move_right": [JOY_BUTTON_DPAD_RIGHT],
		"move_fwd": [JOY_BUTTON_DPAD_UP], "move_back": [JOY_BUTTON_DPAD_DOWN],
	}
	var axes := {
		"move_left": [JOY_AXIS_LEFT_X, -1.0], "move_right": [JOY_AXIS_LEFT_X, 1.0],
		"move_fwd": [JOY_AXIS_LEFT_Y, -1.0], "move_back": [JOY_AXIS_LEFT_Y, 1.0],
		"cam_left": [JOY_AXIS_RIGHT_X, -1.0], "cam_right": [JOY_AXIS_RIGHT_X, 1.0],
		"cam_up": [JOY_AXIS_RIGHT_Y, -1.0], "cam_down": [JOY_AXIS_RIGHT_Y, 1.0],
	}
	for a in keys:
		if not InputMap.has_action(a):
			InputMap.add_action(a, 0.2)
		for k in keys[a]:
			var e := InputEventKey.new()
			e.physical_keycode = k
			InputMap.action_add_event(a, e)
	for a in buttons:
		for bt in buttons[a]:
			var e := InputEventJoypadButton.new()
			e.button_index = bt
			InputMap.action_add_event(a, e)
	for a in axes:
		var e := InputEventJoypadMotion.new()
		e.axis = axes[a][0]
		e.axis_value = axes[a][1]
		InputMap.action_add_event(a, e)

func _unhandled_input(e: InputEvent) -> void:
	if photo and photo.active:
		return
	if e.is_action_pressed("fullscreen"):
		var full := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if full else DisplayServer.WINDOW_MODE_FULLSCREEN)
	elif e.is_action_pressed("pause") and playing and not won:
		if hud.notepad_panel:
			hud.toggle_notepad()
		elif hud.settings_panel:
			hud.close_settings()
		else:
			hud.toggle_pause()
	elif e.is_action_pressed("photo") and playing and not won and hud.pause_panel == null and hud.settings_panel == null and hud.notepad_panel == null:
		photo.enter()
	elif e.is_action_pressed("notepad") and playing and not won and hud.pause_panel == null and hud.settings_panel == null:
		hud.toggle_notepad()

func _tilt_shift() -> void:
	tilt_layer = CanvasLayer.new()
	tilt_layer.layer = 0  # under the HUD (layer 5)
	add_child(tilt_layer)
	var r := ColorRect.new()
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sm := ShaderMaterial.new()
	sm.shader = preload("res://scripts/tiltshift.gdshader")
	r.material = sm
	tilt_layer.add_child(r)

func set_tilt_shift(on: bool) -> void:
	if tilt_layer:
		tilt_layer.visible = on

## Volumes and graphics quality from the save file (Settings page in the pause book).
func apply_settings() -> void:
	Sfx.set_volume("Music", Save.get_setting("music", 1.0))
	Sfx.set_volume("SFX", Save.get_setting("sfx", 1.0))
	set_fast_graphics(Save.get_setting("fast", false))

## "Fast" mode for slower laptops: no ink outlines, no shadows, no MSAA.
func set_fast_graphics(fast: bool) -> void:
	B.set_outlines(not fast)
	if sun:
		sun.shadow_enabled = not fast
	get_viewport().msaa_3d = Viewport.MSAA_DISABLED if fast else Viewport.MSAA_2X
	set_tilt_shift(not fast and Save.get_setting("tilt", false))

func start_game(color_idx: int) -> void:
	var c: Array = CAT_COLORS[color_idx]
	cat.outfit = Save.get_setting("outfit", "")
	cat.set_colors(c[0], c[1])
	cat.controls_enabled = true
	playing = true
	Save.set_color(color_idx)
	Sfx.start_music()
	Sfx.play("meow")
	if Net.is_client():
		Net.want_sync()
	else:
		Net.host_started(area)

## Start this area over (pause and win pages): fresh round, same place, same cat.
func restart() -> void:
	Save.clear_progress(area)
	next_area = area
	get_tree().paused = false
	get_tree().reload_current_scene()

## Back to the title page.
func go_home() -> void:
	next_area = ""
	get_tree().paused = false
	get_tree().reload_current_scene()

## Picked another place on the "Where to?" page: rebuild the world there.
func enter_area(a: String, color_idx: int) -> void:
	Save.set_color(color_idx)
	if a == area:
		return
	next_area = a
	get_tree().paused = false
	get_tree().reload_current_scene()

func chasers() -> Array:
	return place.chasers() if place else [fish_seller]

# ---------------------------------------------------------------- tasks

func complete(id: String, from_net := false) -> void:
	if done.has(id) or not playing:
		return
	if id == "nap" and done.size() < TASKS.size() - 1:
		return
	done[id] = true
	if not from_net:
		Net.task_done(area, id)
	else:
		_net_effect(id)
	if markers.has(id) and is_instance_valid(markers[id]):
		markers[id].queue_free()
	Sfx.play("chime")
	Sfx.play("cheer", 1.0, -4.0)
	Sfx.duck()
	Fx.confetti(world, cat.global_position + Vector3(0, 0.8, 0))
	paws.task_done()
	hud.mark_done(id)
	Save.add_trophy(area + ":" + id)
	if id == "nap":
		Save.add_win(area)
	else:
		Save.set_done(area, done.keys())
	if id == "nap":
		won = true
		get_tree().create_timer(2.5).timeout.connect(func(): hud.show_win())
		Sfx.play("win")
	elif done.size() == TASKS.size() - 1:
		_reveal_nap_spot()

# ---------------------------------------------------------------- friends (LAN play)

var puppets := {}
var _bell_body: StaticBody3D
var net_props: Array[RigidBody3D] = []
var net_npcs: Array = []
var _net_targets := {}  # prop index -> [position, rotation] from the host
var _net_following := false

## This computer is a friend (not the host): let the host's props and people lead.
func net_take_over() -> void:
	if _net_following:
		return
	_net_following = true
	for p in net_props:
		p.set_meta("net_was_frozen", p.freeze)
		p.freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC
		p.freeze = true
	for n in net_npcs:
		n.puppet = true

## Back to playing alone: everything simulates here again.
func net_release() -> void:
	if not _net_following:
		return
	_net_following = false
	_net_targets.clear()
	for p in net_props:
		if is_instance_valid(p) and p.get_parent() == world:
			p.freeze = p.get_meta("net_was_frozen", false)
			p.freeze_mode = RigidBody3D.FREEZE_MODE_STATIC
	for n in net_npcs:
		n.puppet = false

func net_world(idx: PackedInt32Array, pos: PackedVector3Array, rot: PackedVector3Array, npos: PackedVector3Array, nyaw: PackedFloat32Array, nspd: PackedFloat32Array, nstate: PackedInt32Array, nface: PackedStringArray) -> void:
	net_take_over()
	for k in idx.size():
		_net_targets[idx[k]] = [pos[k], rot[k]]
	for k in mini(npos.size(), net_npcs.size()):
		var n = net_npcs[k]
		n.net_pos = npos[k]
		n.net_yaw = nyaw[k]
		n.net_spd = nspd[k]
		n.state = nstate[k]
		if n.face != nface[k]:
			n.set_face(nface[k])

func _physics_process(delta: float) -> void:
	if not _net_following:
		return
	var k := minf(1.0, 15.0 * delta)
	for i in _net_targets:
		var p: RigidBody3D = net_props[i]
		if not is_instance_valid(p) or p.get_parent() != world or p == cat.carrying:
			continue
		var t: Array = _net_targets[i]
		p.global_position = p.global_position.lerp(t[0], k)
		p.global_rotation = Vector3(lerp_angle(p.global_rotation.x, t[1].x, k), lerp_angle(p.global_rotation.y, t[1].y, k), lerp_angle(p.global_rotation.z, t[1].z, k))

## Host side: a friend's cat picked something up, so carry it in that cat's mouth here.
func net_friend_grab(id: int, i: int) -> void:
	if i >= net_props.size():
		return
	var p: RigidBody3D = net_props[i]
	var pup: CharacterBody3D = puppets.get(id)
	if not is_instance_valid(p) or p == cat.carrying or pup == null or not is_instance_valid(pup):
		return
	p.freeze = true
	p.collision_layer = 0
	p.collision_mask = 0
	p.reparent(pup.mouth, false)
	p.position = p.get_meta("hold_offset", Vector3.ZERO)
	p.rotation = p.get_meta("hold_rot", Vector3.ZERO)
	p.set_meta("held_by", id)

func net_friend_drop(i: int, pos: Vector3, vel: Vector3) -> void:
	if i >= net_props.size():
		return
	var p: RigidBody3D = net_props[i]
	if not is_instance_valid(p) or not p.has_meta("held_by"):
		return
	p.remove_meta("held_by")
	p.reparent(world, true)
	p.global_position = pos
	p.collision_layer = 2
	p.collision_mask = 7
	p.freeze = false
	p.linear_velocity = vel

func puppet_state(id: int, pos: Vector3, yaw: float, spd: float, nap: bool) -> void:
	if not playing:
		return
	var p: CharacterBody3D = puppets.get(id)
	if p == null or not is_instance_valid(p):
		p = CatScript.new()
		p.puppet = true
		p.main = self
		world.add_child(p)
		p.global_position = pos
		p.set_meta("peer", id)
		puppets[id] = p
		dress_puppet(id)
	p.net_pos = pos
	p.net_yaw = yaw
	p.net_spd = spd
	p.napping = nap

## A friend did a task over there: play its one-off effect here too (balloons flying off,
## pigeons scattering...). Each effect's own complete() call is a harmless repeat.
func _net_effect(id: String) -> void:
	if place:
		if place.has_method("net_effect"):
			place.net_effect(id)
		return
	match id:
		"birds":
			pigeons.scatter()
		"bell":
			if _bell_body:
				_bell_body.poked.emit()
		"paint":
			_startle_painter(painter.global_position - painter.global_transform.basis.z)

## Every cat in this place: ours plus friends' (LAN play).
func all_cats() -> Array:
	var out: Array = [cat]
	for p in puppets.values():
		if is_instance_valid(p):
			out.append(p)
	return out

## Host side: a grown-up caught a friend's cat. Take the item out of the puppet's mouth
## (the grown-up picks it up next) and tell that friend's game to do the shoo hop.
func net_shoo(pup: CharacterBody3D, item: RigidBody3D, from: Vector3) -> void:
	if item and is_instance_valid(item):
		item.remove_meta("held_by")
		item.reparent(world, true)
	Net.shoo(pup.get_meta("peer"), from)

func dress_puppet(id: int) -> void:
	var p: CharacterBody3D = puppets.get(id)
	if p == null or not is_instance_valid(p) or not Net.players.has(id):
		return
	var info: Dictionary = Net.players[id]
	var c: Array = CAT_COLORS[clampi(info.color, 0, CAT_COLORS.size() - 1)]
	p.outfit = info.outfit
	p.set_colors(c[0], c[1])
	_friend_tag(p, id)

## A little coloured drop floating over a friend's cat, so two cats of the same colour
## can still be told apart. Each friend keeps the same tag colour.
const TAG_COLORS := [Color(1.0, 0.55, 0.65), Color(0.5, 0.75, 1.0), Color(0.55, 0.85, 0.55), Color(0.8, 0.6, 1.0), Color(1.0, 0.8, 0.35)]
func _friend_tag(p: CharacterBody3D, id: int) -> void:
	if p.has_node("FriendTag"):
		return
	var tag := Node3D.new()
	tag.name = "FriendTag"
	tag.position = Vector3(0, 1.15, 0)
	p.add_child(tag)
	var m := StandardMaterial3D.new()
	m.albedo_color = TAG_COLORS[absi(id) % TAG_COLORS.size()]
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var drop := B.cyl(tag, 0.13, 0.0, 0.22, Color.WHITE, Vector3.ZERO, Vector3.ZERO, 12)
	drop.material_override = m
	drop.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var top := B.sphere(tag, 0.13, Color.WHITE, Vector3(0, 0.11, 0), Vector3(1, 0.6, 1))
	top.material_override = m
	top.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func remove_puppet(id: int) -> void:
	if puppets.has(id) and is_instance_valid(puppets[id]):
		# Put down anything that friend was carrying before their cat goes.
		for p in net_props:
			if is_instance_valid(p) and p.get_meta("held_by", -1) == id:
				net_friend_drop(p.get_meta("net_idx"), p.global_position, Vector3.ZERO)
		puppets[id].queue_free()
	puppets.erase(id)

func clear_puppets() -> void:
	for id in puppets.keys():
		remove_puppet(id)

func remote_meow(id: int, pos: Vector3) -> void:
	var p: CharacterBody3D = puppets.get(id)
	if p and is_instance_valid(p):
		p.meow()
	_hear(pos)

## The host is playing somewhere: go there too (or just catch up on its tasks).
func follow_host(a: String, host_done: Array) -> void:
	if a == area:
		if not playing:
			hud._begin(Save.get_color(), false, area)
		resume(host_done)
		net_take_over()
		return
	net_pending_done = host_done
	next_area = a
	get_tree().paused = false
	get_tree().reload_current_scene()

## Picks up a saved round: ticks off finished tasks quietly (no chimes or pop-ups).
func resume(ids: Array) -> void:
	for id in ids:
		if id == "nap" or not TASKS.has(id) or done.has(id):
			continue
		done[id] = true
		if markers.has(id) and is_instance_valid(markers[id]):
			markers[id].queue_free()
		hud.done_ids[id] = true
		hud.icons[id].set_done(true)
		Save.add_trophy(area + ":" + id)
	if done.size() == TASKS.size() - 1:
		_reveal_nap_spot()

func _process(_delta: float) -> void:
	if not playing:
		return
	# Tiptoe music while carrying something or while a townsperson is after the cat.
	var sneaky: bool = not won and cat.carrying != null
	for n in chasers():
		if n.state in [NpcScript.S.ALERT, NpcScript.S.CHASE]:
			sneaky = true
	Sfx.set_sneaky(sneaky)
	if area != "town":
		return
	if not done.has("cans"):
		var moved := 0
		for c in cans:
			if c.global_position.distance_to(c.get_meta("home_pos")) > 0.3:
				moved += 1
		if moved >= 3:  # a glancing run still counts
			Sfx.play("clatter")
			Fx.word(world, cans[0].get_meta("home_pos") + Vector3(0, 1.6, 0), "CRASH!", Color(1.0, 0.45, 0.25))
			complete("cans")
			_startle_near(cans[0].global_position, 9.0)
	if not done.has("pot") and pot and pot.global_position.y < 0.6:
		Sfx.play("bonk", 0.7)
		Fx.word(world, pot.global_position + Vector3(0, 1.0, 0), "BONK!", Color(1.0, 0.8, 0.2))
		complete("pot")
		_startle_near(pot.global_position, 9.0)

func _on_meow(pos: Vector3) -> void:
	Net.meowed(pos)
	_hear(pos)

func _hear(pos: Vector3) -> void:
	if place:
		place.hear_meow(pos)
		return
	pigeons.hear_meow(pos)
	chickens.hear_meow(pos)
	for n in [fish_seller, painter]:
		var d: float = n.global_position.distance_to(pos)
		if n == painter and d < 2.6:
			_startle_painter(pos)
		elif d < 4.0:
			n.charmed()

func _startle_near(pos: Vector3, radius: float) -> void:
	for n in [fish_seller, painter]:
		if n.global_position.distance_to(pos) < radius:
			if n == painter:
				_startle_painter(pos)
			else:
				n.startle(pos)

func _startle_painter(from: Vector3) -> void:
	painter.startle(from)
	Fx.word(world, painter.global_position + Vector3(0, 2.6, 0), "EEK!", Color(0.85, 0.55, 1.0))
	# The brush slips: a fresh blob of paint lands on the canvas.
	var cols := [Color(0.9, 0.2, 0.25), Color(0.2, 0.45, 0.95), Color(0.98, 0.8, 0.1), Color(0.2, 0.75, 0.35), Color(0.7, 0.3, 0.85)]
	var blob := B.sphere(canvas_node, randf_range(0.06, 0.12), cols[randi() % cols.size()], Vector3(randf_range(-0.35, 0.35), randf_range(-0.25, 0.3), -0.03), Vector3(1, 1, 0.15))
	blob.scale = Vector3.ZERO
	blob.create_tween().tween_property(blob, "scale", Vector3(1.4, 1.0, 0.15), 0.15)
	complete("paint")

func _on_cat_dropped(_item: Node3D) -> void:
	pass

# ---------------------------------------------------------------- world helpers

func _marker(parent: Node3D, offset: Vector3) -> Node3D:
	var m := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.12
	sm.height = 0.32
	sm.radial_segments = 4
	sm.rings = 2
	m.mesh = sm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(1.0, 0.9, 0.6)
	mat.emission_enabled = true
	mat.emission = Color(1.0, 0.85, 0.5)
	mat.emission_energy_multiplier = 0.45
	m.material_override = mat
	m.position = offset
	# Script first, then into the tree, so the gem's bob-and-spin actually runs.
	m.set_script(preload("res://scripts/spin.gd"))
	parent.add_child(m)
	return m

func _prop(pos: Vector3, mass: float) -> RigidBody3D:
	var rb := RigidBody3D.new()
	rb.mass = mass
	rb.collision_layer = 2
	rb.collision_mask = 7
	rb.continuous_cd = true
	var pm := PhysicsMaterial.new()
	pm.friction = 0.8
	pm.bounce = 0.1
	rb.physics_material_override = pm
	world.add_child(rb)
	rb.global_position = pos
	rb.set_meta("home_pos", pos)
	return rb

func _environment() -> void:
	env = Environment.new()
	var sky := Sky.new()
	var sm := ProceduralSkyMaterial.new()
	sm.sky_top_color = Color(0.62, 0.78, 0.88)
	sm.sky_horizon_color = Color(0.9, 0.93, 0.9)
	sm.ground_horizon_color = Color(0.9, 0.93, 0.9)
	sm.ground_bottom_color = Color(0.75, 0.8, 0.72)
	sm.sun_angle_max = 0.0
	sky.sky_material = sm
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.75, 0.8, 0.95)
	env.ambient_light_energy = 0.42
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 0.82

	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-55, -35, 0)
	sun.light_energy = 0.7
	sun.light_color = Color(1.0, 0.96, 0.88)
	sun.shadow_enabled = true
	sun.shadow_blur = 2.5
	sun.shadow_opacity = 0.55
	sun.directional_shadow_max_distance = 45.0
	add_child(sun)

func _ground_and_walls() -> void:
	B.solid_box(world, Vector3(60, 1, 60), Color(0.78, 0.74, 0.66), Vector3(0, -0.5, 0))
	# Cobble pattern: a few slightly different tiles for texture.
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i in 140:
		var p := Vector3(rng.randf_range(-13, 13), 0.005, rng.randf_range(-12.5, 14))
		if p.length() < 2.6:
			continue
		var shade := rng.randf_range(-0.06, 0.04)
		B.box(world, Vector3(rng.randf_range(0.5, 1.0), 0.01, rng.randf_range(0.5, 1.0)), Color(0.78 + shade, 0.74 + shade, 0.66 + shade), p, Vector3(0, rng.randf_range(0, 90), 0))
	# Grass outside the square.
	B.box(world, Vector3(60, 0.02, 12), Color(0.3, 0.8, 0.22), Vector3(0, 0.01, 21))
	# Invisible boundary walls.
	for w in [[Vector3(30, 6, 1), Vector3(0, 3, 15.5)], [Vector3(30, 6, 1), Vector3(0, 3, -15)], [Vector3(1, 6, 32), Vector3(-14.5, 3, 0)], [Vector3(1, 6, 32), Vector3(14.5, 3, 0)]]:
		var sb := StaticBody3D.new()
		sb.collision_layer = 1
		world.add_child(sb)
		B.add_box_shape(sb, w[0], w[1])
	# Grass tufts that sway in the breeze.
	var grng := RandomNumberGenerator.new()
	grng.seed = 11
	var tree_spots := [Vector3(-11.5, 0, -11), Vector3(11.5, 0, -11.5), Vector3(-11.5, 0, 12.5), Vector3(11.5, 0, 12.5), Vector3(-11.8, 0, 0.5)]
	for i in 50:
		# Along the inside of the hedge, and in little clumps around tree trunks.
		var gp := Vector3(grng.randf_range(-13.5, 13.5), 0.02, grng.randf_range(13.7, 14.4))
		if i >= 30:
			var a := grng.randf() * TAU
			gp = tree_spots[i % tree_spots.size()] + Vector3(cos(a), 0.02, sin(a)) * grng.randf_range(0.6, 1.1)
		var tuft := Node3D.new()
		tuft.position = gp
		tuft.rotation.y = grng.randf() * TAU
		world.add_child(tuft)
		var gc := Color(0.35, 0.85, 0.25).lightened(grng.randf_range(0.0, 0.2))
		for k in 3:
			B.prism(tuft, Vector3(0.12, 0.42 + k * 0.08, 0.03), gc, Vector3(-0.08 + k * 0.08, 0.2, 0), Vector3(0, k * 50.0, (k - 1) * 18.0))
		wind.add(tuft, Vector3(0.18, 0.0, 0.25), 2.0)
	# Low hedge along the open south side.
	for x in range(-13, 14, 2):
		B.sphere(world, 0.8, Color(0.2, 0.7, 0.25), Vector3(x, 0.5, 15.0), Vector3(1.3, 0.9, 1.0))

func _house(pos: Vector3, size: Vector3, wall: Color, roof: Color, yaw: float) -> Node3D:
	var sb := StaticBody3D.new()
	sb.position = pos
	sb.rotation_degrees.y = yaw
	world.add_child(sb)
	B.box(sb, size, wall, Vector3(0, size.y / 2, 0))
	B.add_box_shape(sb, size, Vector3(0, size.y / 2, 0))
	B.prism(sb, Vector3(size.x + 0.4, 1.8, size.z + 0.4), roof, Vector3(0, size.y + 0.9, 0))
	var front := size.z / 2 + 0.02
	B.box(sb, Vector3(1.0, 2.0, 0.08), wall.darkened(0.45), Vector3(0, 1.0, front))
	B.sphere(sb, 0.05, Color(0.95, 0.8, 0.3), Vector3(0.35, 1.0, front + 0.05))
	for wx in [-size.x / 2 + 1.1, size.x / 2 - 1.1]:
		B.box(sb, Vector3(1.0, 1.0, 0.06), Color(1, 1, 1), Vector3(wx, 1.6, front))
		B.box(sb, Vector3(0.85, 0.85, 0.08), Color(0.55, 0.75, 0.95), Vector3(wx, 1.6, front))
		B.box(sb, Vector3(1.0, 1.0, 0.06), Color(1, 1, 1), Vector3(wx, size.y - 1.0, front))
		B.box(sb, Vector3(0.85, 0.85, 0.08), Color(0.55, 0.75, 0.95), Vector3(wx, size.y - 1.0, front))
	B.box(sb, Vector3(1.0, 1.0, 0.06), Color(1, 1, 1), Vector3(0, size.y - 1.0, front))
	B.box(sb, Vector3(0.85, 0.85, 0.08), Color(0.55, 0.75, 0.95), Vector3(0, size.y - 1.0, front))
	return sb

func _buildings() -> void:
	var walls := [Color(1.0, 0.7, 0.4), Color(0.45, 0.72, 1.0), Color(1.0, 0.55, 0.65), Color(0.55, 0.88, 0.4), Color(1.0, 0.88, 0.3)]
	var roofs := [Color(0.95, 0.22, 0.18), Color(0.18, 0.38, 0.95), Color(0.6, 0.28, 0.88), Color(0.12, 0.68, 0.42)]
	var i := 0
	# North row (faces the square, i.e. +Z).
	for x in [-10.5, -5.5, 3.5, 9.5]:
		_house(Vector3(x, 0, -16), Vector3(4.6, 4.2 + (i % 2) * 1.0, 4.0), walls[i % walls.size()], roofs[i % roofs.size()], 0)
		i += 1
	# West row faces +X, east row faces -X.
	for z in [-8.5, -2.5, 4.5, 10.5]:
		_house(Vector3(-17, 0, z), Vector3(4.6, 4.0 + (i % 2) * 1.2, 4.0), walls[i % walls.size()], roofs[i % roofs.size()], 90)
		i += 1
		_house(Vector3(17, 0, z), Vector3(4.6, 4.2 + ((i + 1) % 2) * 1.0, 4.0), walls[i % walls.size()], roofs[i % roofs.size()], -90)
		i += 1
	# A little archway between north houses.
	B.solid_box(world, Vector3(0.6, 3.5, 0.6), Color(0.85, 0.8, 0.75), Vector3(-2.2, 1.75, -14.2))
	B.solid_box(world, Vector3(0.6, 3.5, 0.6), Color(0.85, 0.8, 0.75), Vector3(0.6, 1.75, -14.2))
	B.box(world, Vector3(3.4, 0.5, 0.7), Color(0.85, 0.8, 0.75), Vector3(-0.8, 3.6, -14.2))

func _fountain(c: Vector3) -> void:
	var stone := Color(0.72, 0.78, 0.9)
	var sb := StaticBody3D.new()
	sb.position = c
	world.add_child(sb)
	var n := 16
	for i in n:
		var a := TAU * i / n
		var p := Vector3(cos(a) * 2.3, 0.3, sin(a) * 2.3)
		B.box(sb, Vector3(0.4, 0.6, 0.95), stone, p, Vector3(0, -rad_to_deg(a), 0))
		var cs := B.add_box_shape(sb, Vector3(0.4, 0.6, 0.95), p)
		cs.rotation.y = -a
	B.cyl(sb, 2.15, 2.15, 0.1, stone.darkened(0.1), Vector3(0, 0.05, 0), Vector3.ZERO, 24)
	B.add_cyl_shape(sb, 2.15, 0.1, Vector3(0, 0.05, 0))
	var water := B.cyl(sb, 2.12, 2.12, 0.04, Color(0.35, 0.65, 0.95), Vector3(0, 0.42, 0), Vector3.ZERO, 24)
	var wm := StandardMaterial3D.new()
	wm.albedo_color = Color(0.4, 0.7, 1.0, 0.7)
	wm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	wm.roughness = 0.1
	water.material_override = wm
	B.cyl(sb, 0.3, 0.4, 1.6, stone, Vector3(0, 0.8, 0))
	B.add_cyl_shape(sb, 0.38, 1.6, Vector3(0, 0.8, 0))
	B.cyl(sb, 0.9, 0.5, 0.3, stone, Vector3(0, 1.65, 0))
	B.sphere(sb, 0.2, stone, Vector3(0, 1.95, 0))
	var drops := CPUParticles3D.new()
	drops.position = Vector3(0, 2.0, 0)
	drops.amount = 40
	drops.lifetime = 0.9
	drops.direction = Vector3.UP
	drops.spread = 40.0
	drops.initial_velocity_min = 1.5
	drops.initial_velocity_max = 2.5
	drops.gravity = Vector3(0, -9.8, 0)
	var dm := SphereMesh.new()
	dm.radius = 0.04
	dm.height = 0.08
	dm.radial_segments = 6
	dm.rings = 3
	drops.mesh = dm
	drops.material_override = wm
	sb.add_child(drops)
	# Splash detection.
	var area := Area3D.new()
	area.collision_mask = 6
	area.position = c + Vector3(0, 0.3, 0)
	world.add_child(area)
	B.add_cyl_shape(area, 2.1, 0.4, Vector3.ZERO)
	area.body_entered.connect(func(b):
		Sfx.play("splash", 1.0 if b is CharacterBody3D else 1.3)
		Fx.word(world, b.global_position + Vector3(0, 1.2, 0), "SPLASH!", Color(0.4, 0.8, 1.0), 1.0 if b is CharacterBody3D else 0.7))

func _awning(parent: Node3D, width: float, depth: float, h: float, c1: Color, c2: Color) -> void:
	var stripes := 6
	for i in stripes:
		var w := width / stripes
		B.box(parent, Vector3(w, 0.06, depth), c1 if i % 2 == 0 else c2, Vector3(-width / 2 + w * (i + 0.5), h, 0), Vector3(12, 0, 0))
	for x in [-width / 2 + 0.08, width / 2 - 0.08]:
		B.cyl(parent, 0.04, 0.04, h, Color(0.5, 0.35, 0.25), Vector3(x, h / 2, -depth / 2 + 0.1))
	# Flappy scalloped edge along the front that flutters in the breeze.
	var flap := Node3D.new()
	flap.position = Vector3(0, h - sin(deg_to_rad(12.0)) * depth / 2.0 - 0.02, depth / 2.0 * cos(deg_to_rad(12.0)))
	parent.add_child(flap)
	for i in stripes:
		var w := width / stripes
		B.prism(flap, Vector3(w * 0.95, 0.2, 0.03), c1 if i % 2 == 0 else c2, Vector3(-width / 2 + w * (i + 0.5), -0.1, 0), Vector3(180, 0, 0))
	wind.add(flap, Vector3(0.3, 0.0, 0.02), 2.6)

func _fish_cart(p: Vector3) -> void:
	var sb := B.solid_box(world, Vector3(2.6, 0.85, 1.1), Color(0.4, 0.6, 0.85), p + Vector3(0, 0.425, 0))
	B.box(sb, Vector3(2.5, 0.08, 1.0), Color(0.95, 0.97, 1.0), Vector3(0, 0.46, 0))
	for wx in [-1.0, 1.0]:
		B.cyl(sb, 0.3, 0.3, 0.1, Color(0.3, 0.25, 0.2), Vector3(wx, -0.2, 0.58), Vector3(90, 0, 0))
	var aw := Node3D.new()
	aw.position = p
	world.add_child(aw)
	_awning(aw, 2.8, 1.6, 2.3, Color(0.25, 0.5, 0.85), Color.WHITE)
	fish_seller = NpcScript.new()
	fish_seller.main = self
	fish_seller.shirt = Color(0.3, 0.55, 0.8)
	fish_seller.apron = Color(0.95, 0.95, 0.95)
	fish_seller.hat = "cap"
	fish_seller.hat_color = Color(0.2, 0.35, 0.65)
	fish_seller.hair = Color(0.2, 0.15, 0.1)
	fish_seller.skin = Color(0.78, 0.58, 0.42)
	world.add_child(fish_seller)
	fish_seller.global_position = p + Vector3(1.9, 0, -0.3)
	fish_seller.rotation.y = PI - 0.5
	fish_seller.setup()
	var fish_cols := [Color(0.3, 0.65, 1.0), Color(1.0, 0.5, 0.3), Color(0.95, 0.8, 0.25)]
	for i in 3:
		var f := _prop(p + Vector3(-0.8 + i * 0.8, 0.98, 0.1), 0.3)
		f.add_to_group("grabbable")
		f.add_to_group("fish")
		var fc: Color = fish_cols[i]
		B.capsule(f, 0.12, 0.45, fc, Vector3.ZERO, Vector3(0, 0, 90))
		B.prism(f, Vector3(0.18, 0.14, 0.05), fc.darkened(0.15), Vector3(0.28, 0, 0), Vector3(0, 0, 90))
		B.sphere(f, 0.02, Color.BLACK, Vector3(-0.15, 0.03, 0.07))
		B.sphere(f, 0.02, Color.BLACK, Vector3(-0.15, 0.03, -0.07))
		B.add_box_shape(f, Vector3(0.55, 0.16, 0.16), Vector3.ZERO)
		f.set_meta("hold_offset", Vector3(0, 0, -0.05))
		f.set_meta("hold_rot", Vector3(0, 0, 0))
		Fx.accent(f)
		fish_seller.guarded.append(f)
	markers["fish"] = _marker(sb, Vector3(0, 1.4, 0))

func _grocer(p: Vector3) -> void:
	var sb := B.solid_box(world, Vector3(2.6, 0.8, 1.0), Color(0.75, 0.55, 0.35), p + Vector3(0, 0.4, 0))
	var fruit := [Color(0.9, 0.2, 0.2), Color(1.0, 0.6, 0.1), Color(0.95, 0.9, 0.2), Color(0.4, 0.75, 0.25)]
	for i in 4:
		var bx := Vector3(-0.95 + i * 0.63, 0.45, 0)
		B.box(sb, Vector3(0.58, 0.12, 0.85), Color(0.6, 0.42, 0.28), bx)
		for k in 6:
			B.sphere(sb, 0.09, fruit[i], bx + Vector3(-0.15 + (k % 2) * 0.3, 0.1, -0.28 + (k / 2) * 0.28))
	var aw := Node3D.new()
	aw.position = p
	world.add_child(aw)
	_awning(aw, 2.8, 1.6, 2.3, Color(0.9, 0.35, 0.3), Color.WHITE)
	# The tin can tower, stacked on the ground in front of the stall.
	var base := p + Vector3(0, 0, 1.8)
	var cols := [Color(0.85, 0.2, 0.2), Color(0.2, 0.5, 0.85), Color(0.95, 0.75, 0.15), Color(0.3, 0.7, 0.4)]
	var r := 0.16
	var h := 0.3
	var k := 0
	for row in 4:
		var count := 4 - row
		for i in count:
			var pos := base + Vector3((i - (count - 1) / 2.0) * (r * 2.0 + 0.01), h / 2.0 + row * (h + 0.002), 0)
			var c := _prop(pos, 0.15)
			B.cyl(c, r, r, h, cols[k % cols.size()], Vector3.ZERO, Vector3.ZERO, 12)
			B.cyl(c, r + 0.005, r + 0.005, h * 0.4, Color(1, 1, 1), Vector3.ZERO, Vector3.ZERO, 12)
			B.add_cyl_shape(c, r, h, Vector3.ZERO)
			c.sleeping = true
			c.can_sleep = true
			cans.append(c)
			k += 1
	markers["cans"] = _marker(world, base + Vector3(0, 1.7, 0))

func _ledge_and_pot(wall: Vector3) -> void:
	# Window box ledge sticking out of the north house, reached by hopping up crates.
	var ledge_y := 1.55
	var ledge := B.solid_box(world, Vector3(2.6, 0.2, 0.9), Color(0.6, 0.4, 0.3), Vector3(wall.x, ledge_y - 0.1, wall.z + 0.45))
	B.box(ledge, Vector3(2.6, 0.06, 0.06), Color(0.95, 0.95, 0.95), Vector3(0, 0.12, 0.42))
	for lx in [-1.2, 1.2]:
		for lz in [-0.38, 0.38]:
			B.box(ledge, Vector3(0.1, ledge_y, 0.1), Color(0.5, 0.33, 0.25), Vector3(lx, -ledge_y / 2.0, lz))
	var crate_col := Color(0.72, 0.55, 0.32)
	pot_hint_spot = Vector3(wall.x + 2.3, 0, wall.z + 2.2)
	var c1 := B.solid_box(world, Vector3(0.9, 0.55, 0.9), crate_col, Vector3(wall.x + 2.3, 0.275, wall.z + 1.4))
	var c2 := B.solid_box(world, Vector3(0.9, 1.05, 0.9), crate_col, Vector3(wall.x + 1.9, 0.525, wall.z + 0.5))
	for c in [c1, c2]:
		B.box(c, Vector3(0.92, 0.08, 0.92), crate_col.darkened(0.25), Vector3(0, 0.1, 0))
	pot = _prop(Vector3(wall.x - 0.3, ledge_y + 0.22, wall.z + 0.5), 1.0)
	pot.add_to_group("grabbable")
	pot.set_meta("hold_offset", Vector3(0, -0.15, -0.1))
	B.cyl(pot, 0.2, 0.15, 0.36, Color(0.82, 0.45, 0.28), Vector3.ZERO)
	B.cyl(pot, 0.22, 0.22, 0.06, Color(0.75, 0.4, 0.25), Vector3(0, 0.17, 0))
	B.cyl(pot, 0.02, 0.02, 0.3, Color(0.25, 0.6, 0.25), Vector3(0, 0.3, 0))
	for a in 5:
		var ang := TAU * a / 5.0
		B.sphere(pot, 0.06, Color(0.95, 0.35, 0.55), Vector3(cos(ang) * 0.08, 0.46, sin(ang) * 0.08))
	B.sphere(pot, 0.05, Color(1, 0.85, 0.2), Vector3(0, 0.47, 0))
	B.add_cyl_shape(pot, 0.2, 0.36, Vector3.ZERO)
	Fx.accent(pot)
	markers["pot"] = _marker(pot, Vector3(0, 0.95, 0))
	# Some stay-put flower boxes for decoration.
	for x in [0.5, 1.0]:
		B.box(ledge, Vector3(0.4, 0.25, 0.3), Color(0.5, 0.35, 0.25), Vector3(x, 0.22, -0.1))
		B.sphere(ledge, 0.15, Color(0.95, 0.85, 0.3), Vector3(x, 0.42, -0.1))

func _bike(p: Vector3) -> void:
	var sb := StaticBody3D.new()
	sb.position = p
	sb.rotation_degrees.y = 20
	world.add_child(sb)
	var frame := Color(0.2, 0.7, 0.65)
	for z in [-0.55, 0.55]:
		var wheel := B.cyl(sb, 0.38, 0.38, 0.06, Color(0.15, 0.15, 0.15), Vector3(0, 0.38, z), Vector3(0, 0, 90))
		B.cyl(wheel, 0.3, 0.3, 0.07, Color(0.85, 0.85, 0.85), Vector3.ZERO)
	B.box(sb, Vector3(0.06, 0.06, 1.0), frame, Vector3(0, 0.6, 0), Vector3(20, 0, 0))
	B.box(sb, Vector3(0.06, 0.6, 0.06), frame, Vector3(0, 0.6, 0.3), Vector3(-15, 0, 0))
	B.box(sb, Vector3(0.06, 0.6, 0.06), frame, Vector3(0, 0.65, -0.5), Vector3(15, 0, 0))
	B.box(sb, Vector3(0.2, 0.06, 0.3), Color(0.3, 0.2, 0.15), Vector3(0, 0.95, 0.35))
	B.box(sb, Vector3(0.6, 0.05, 0.05), Color(0.3, 0.3, 0.3), Vector3(0, 1.0, -0.62))
	var bell := Node3D.new()
	bell.position = Vector3(0.2, 1.08, -0.62)
	sb.add_child(bell)
	B.sphere(bell, 0.07, Color(0.95, 0.8, 0.2), Vector3.ZERO, Vector3(1, 0.7, 1))
	Fx.accent(bell)  # the bell is the bit you poke
	B.add_box_shape(sb, Vector3(0.3, 1.0, 1.5), Vector3(0, 0.5, 0))
	sb.add_to_group("pokeable")
	sb.set_script(preload("res://scripts/pokeable.gd"))
	_bell_body = sb
	sb.poked.connect(func():
		Sfx.play("ding")
		Fx.word(world, bell.global_position + Vector3(0, 0.7, 0), "DING!", Color(1.0, 0.9, 0.3))
		var tw := bell.create_tween()
		tw.tween_property(bell, "rotation:z", 0.6, 0.06)
		tw.tween_property(bell, "rotation:z", -0.6, 0.08)
		tw.tween_property(bell, "rotation:z", 0.0, 0.06)
		complete("bell")
		_startle_near(p, 8.0))
	markers["bell"] = _marker(sb, Vector3(0, 1.7, -0.5))

func _painter_spot(p: Vector3) -> void:
	painter = NpcScript.new()
	painter.main = self
	painter.shirt = Color(0.95, 0.9, 0.75)
	painter.pants = Color(0.35, 0.3, 0.45)
	painter.hat = "beret"
	painter.hat_color = Color(0.75, 0.2, 0.3)
	painter.hair = Color(0.8, 0.55, 0.25)
	world.add_child(painter)
	painter.global_position = p
	painter.rotation.y = -PI / 2  # facing +X, toward the fountain
	painter.setup()
	# Easel in front of the painter.
	var easel := StaticBody3D.new()
	easel.position = p + Vector3(1.0, 0, 0)
	easel.rotation.y = PI / 2  # canvas faces the painter
	world.add_child(easel)
	var wood := Color(0.6, 0.42, 0.25)
	B.box(easel, Vector3(0.05, 1.7, 0.05), wood, Vector3(-0.35, 0.85, 0), Vector3(0, 0, 8))
	B.box(easel, Vector3(0.05, 1.7, 0.05), wood, Vector3(0.35, 0.85, 0), Vector3(0, 0, -8))
	B.box(easel, Vector3(0.05, 1.6, 0.05), wood, Vector3(0, 0.8, 0.35), Vector3(-15, 0, 0))
	canvas_node = Node3D.new()
	canvas_node.position = Vector3(0, 1.35, -0.05)
	canvas_node.rotation_degrees.x = -8
	easel.add_child(canvas_node)
	B.box(canvas_node, Vector3(0.9, 0.7, 0.04), Color(0.98, 0.98, 0.96), Vector3(0, 0, 0.02))
	B.box(canvas_node, Vector3(0.9, 0.25, 0.01), Color(0.6, 0.8, 0.98), Vector3(0, 0.22, -0.005))
	B.sphere(canvas_node, 0.1, Color(0.6, 0.7, 0.8), Vector3(0.1, -0.05, -0.01), Vector3(2.5, 0.8, 0.1))
	B.add_box_shape(easel, Vector3(0.9, 1.7, 0.5), Vector3(0, 0.85, 0.1))
	markers["paint"] = _marker(painter, Vector3(0, 2.9, 0))

## Bright paint drips beside the easel. Walking through them gives the cat painty paws.
func _paint_splats(p: Vector3) -> void:
	var cols := [Color(0.95, 0.25, 0.35), Color(0.25, 0.5, 1.0), Color(1.0, 0.8, 0.15)]
	var spots := [Vector3(1.5, 0, 0.9), Vector3(0.4, 0, 1.4), Vector3(1.9, 0, -0.6)]
	for i in 3:
		var c: Vector3 = p + spots[i]
		var col: Color = cols[i]
		var splat := MeshInstance3D.new()
		var m := CylinderMesh.new()
		m.top_radius = 0.42
		m.bottom_radius = 0.42
		m.height = 0.012
		m.radial_segments = 14
		m.rings = 1
		splat.mesh = m
		splat.material_override = B.mat(col, 0.0)
		splat.scale = Vector3(1.0, 1.0, 0.7)
		world.add_child(splat)
		splat.position = c + Vector3(0, 0.012, 0)
		splat.rotation.y = i * 1.1
		for k in 3:
			var a := i * 2.0 + k * 2.1
			B.sphere(world, 0.08, col, c + Vector3(cos(a) * 0.5, 0.0, sin(a) * 0.45), Vector3(1, 0.12, 1))
		paws.add_splat(c, 0.45, col)

func _basket(p: Vector3) -> void:
	basket_spot = p
	var sb := StaticBody3D.new()
	sb.position = p
	world.add_child(sb)
	var weave := Color(0.78, 0.6, 0.35)
	var n := 12
	for i in n:
		var a := TAU * i / n
		var pos := Vector3(cos(a) * 0.75, 0.2, sin(a) * 0.75)
		B.box(sb, Vector3(0.12, 0.4, 0.42), weave if i % 2 == 0 else weave.darkened(0.15), pos, Vector3(0, -rad_to_deg(a), 0))
		var cs := B.add_box_shape(sb, Vector3(0.12, 0.4, 0.42), pos)
		cs.rotation.y = -a
	B.cyl(sb, 0.72, 0.72, 0.12, Color(0.9, 0.45, 0.5), Vector3(0, 0.06, 0), Vector3.ZERO, 20)
	B.add_cyl_shape(sb, 0.72, 0.12, Vector3(0, 0.06, 0))
	# Paw print on a little flag so kids know it's the cat's spot.
	B.cyl(sb, 0.03, 0.03, 1.4, Color(0.5, 0.35, 0.25), Vector3(0.9, 0.7, 0))
	var flag := B.box(sb, Vector3(0.04, 0.4, 0.55), Color(0.95, 0.4, 0.55), Vector3(0.9, 1.2, 0.28))
	B.sphere(flag, 0.08, Color.WHITE, Vector3(0.03, -0.04, 0), Vector3(0.3, 1, 1))
	for t in 3:
		B.sphere(flag, 0.035, Color.WHITE, Vector3(0.03, 0.08, -0.08 + t * 0.08), Vector3(0.3, 1, 1))
	var area := Area3D.new()
	area.collision_mask = 2
	area.position = p + Vector3(0, 0.4, 0)
	world.add_child(area)
	B.add_cyl_shape(area, 0.8, 0.8, Vector3.ZERO)
	area.body_entered.connect(func(b):
		if b.is_in_group("fish"):
			b.set_meta("delivered", true)
			complete("fish"))

## Bakes a walkable map from every solid thing (walls, stalls, tables, sofas), so the
## grown-ups can walk round furniture instead of bumping into it.
func _bake_nav() -> void:
	var nm := NavigationMesh.new()
	nm.geometry_parsed_geometry_type = NavigationMesh.PARSED_GEOMETRY_STATIC_COLLIDERS
	nm.geometry_collision_mask = 1
	nm.agent_radius = 0.5
	nm.agent_height = 1.75
	nm.agent_max_climb = 0.25
	nm.cell_size = 0.25
	nm.cell_height = 0.25
	nm.filter_baking_aabb = AABB(Vector3(-24, -1, -24), Vector3(48, 6, 48))
	var src := NavigationMeshSourceGeometryData3D.new()
	NavigationServer3D.parse_source_geometry_data(nm, src, world)
	NavigationServer3D.bake_from_source_geometry_data(nm, src)
	var region := NavigationRegion3D.new()
	region.name = "Nav"
	region.navigation_mesh = nm
	world.add_child(region)

func _nap_spot(p: Vector3) -> void:
	nap_spot = Node3D.new()
	nap_spot.position = p
	nap_spot.visible = false
	world.add_child(nap_spot)
	B.cyl(nap_spot, 0.8, 0.85, 0.15, Color(0.55, 0.45, 0.85), Vector3(0, 0.08, 0), Vector3.ZERO, 20)
	B.cyl(nap_spot, 0.6, 0.6, 0.06, Color(0.75, 0.65, 0.95), Vector3(0, 0.17, 0), Vector3.ZERO, 20)
	var beam := B.cyl(nap_spot, 1.0, 1.0, 10.0, Color.WHITE, Vector3(0, 5, 0), Vector3.ZERO, 20)
	var bm := StandardMaterial3D.new()
	bm.albedo_color = Color(1.0, 0.95, 0.6, 0.25)
	bm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	bm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	bm.cull_mode = BaseMaterial3D.CULL_DISABLED
	beam.material_override = bm

func _reveal_nap_spot() -> void:
	if nap_spot.visible:
		return
	nap_spot.visible = true
	nap_spot.scale = Vector3(0.01, 0.01, 0.01)
	nap_spot.create_tween().tween_property(nap_spot, "scale", Vector3.ONE, 0.6).set_trans(Tween.TRANS_BACK)
	markers["nap"] = _marker(nap_spot, Vector3(0, 1.4, 0))
	hud.unlock_nap()
	var area := Area3D.new()
	area.collision_mask = 4
	nap_spot.add_child(area)
	B.add_cyl_shape(area, 0.8, 1.0, Vector3(0, 0.5, 0))
	area.body_entered.connect(func(b):
		if b == cat and not won:
			if cat.carrying:
				cat.drop(false)
			cat.global_position = nap_spot.global_position + Vector3(0, 0.25, 0)
			cat.start_nap()
			complete("nap"))

func _tree(p: Vector3, s := 1.0) -> void:
	var sb := StaticBody3D.new()
	sb.position = p
	world.add_child(sb)
	B.cyl(sb, 0.28 * s, 0.4 * s, 1.6 * s, Color(0.6, 0.38, 0.2), Vector3(0, 0.8 * s, 0))
	B.add_cyl_shape(sb, 0.4 * s, 1.6 * s, Vector3(0, 0.8 * s, 0))
	var g := Color(0.25, 0.78, 0.22)
	var top := Node3D.new()  # canopy sways from the top of the trunk
	top.position = Vector3(0, 1.6 * s, 0)
	sb.add_child(top)
	B.sphere(top, 1.3 * s, g, Vector3(0, 1.0 * s, 0))
	B.sphere(top, 0.85 * s, g.lightened(0.15), Vector3(0.7 * s, 0.6 * s, 0.3 * s))
	B.sphere(top, 0.8 * s, g.darkened(0.1), Vector3(-0.65 * s, 0.7 * s, -0.25 * s))
	wind.add(top, Vector3(0.025, 0.0, 0.045), 1.1)

func _bench(p: Vector3, yaw: float) -> void:
	var sb := StaticBody3D.new()
	sb.position = p
	sb.rotation_degrees.y = yaw
	world.add_child(sb)
	var wood := Color(0.65, 0.42, 0.25)
	B.box(sb, Vector3(1.8, 0.08, 0.5), wood, Vector3(0, 0.45, 0))
	B.box(sb, Vector3(1.8, 0.4, 0.06), wood, Vector3(0, 0.75, 0.24))
	for x in [-0.8, 0.8]:
		B.box(sb, Vector3(0.08, 0.45, 0.45), Color(0.25, 0.25, 0.28), Vector3(x, 0.22, 0))
	B.add_box_shape(sb, Vector3(1.8, 0.5, 0.5), Vector3(0, 0.25, 0))

func _lamp(p: Vector3) -> void:
	var sb := StaticBody3D.new()
	sb.position = p
	world.add_child(sb)
	B.cyl(sb, 0.1, 0.16, 2.6, Color(0.15, 0.3, 0.55), Vector3(0, 1.3, 0))
	B.cyl(sb, 0.28, 0.3, 0.2, Color(0.15, 0.3, 0.55), Vector3(0, 0.1, 0))
	var bulb := B.sphere(sb, 0.36, Color(1.0, 0.92, 0.5), Vector3(0, 2.85, 0))
	var bm: StandardMaterial3D = bulb.material_override.duplicate()
	bm.emission_enabled = true
	bm.emission = Color(1.0, 0.85, 0.45)
	bm.emission_energy_multiplier = 0.0
	bulb.material_override = bm
	bulb.add_to_group("lamp_bulb")
	B.add_cyl_shape(sb, 0.1, 3.0, Vector3(0, 1.5, 0))

func _flowerbed(p: Vector3, w: float) -> void:
	var sb := B.solid_box(world, Vector3(w, 0.3, 0.8), Color(0.55, 0.4, 0.3), p + Vector3(0, 0.15, 0))
	B.box(sb, Vector3(w - 0.1, 0.05, 0.7), Color(0.35, 0.25, 0.18), Vector3(0, 0.16, 0))
	var cols := [Color(0.95, 0.35, 0.5), Color(1, 0.85, 0.25), Color(0.6, 0.45, 0.95), Color(1, 1, 1)]
	var n := int(w * 3)
	for i in n:
		var x := -w / 2 + 0.2 + i * (w - 0.4) / maxi(1, n - 1)
		var stem := Node3D.new()
		stem.position = Vector3(x, 0.18, (i % 2) * 0.3 - 0.15)
		sb.add_child(stem)
		B.cyl(stem, 0.015, 0.015, 0.25, Color(0.25, 0.6, 0.25), Vector3(0, 0.12, 0))
		B.sphere(stem, 0.08, cols[i % cols.size()], Vector3(0, 0.27, 0))
		wind.add(stem, Vector3(0.12, 0.0, 0.22), 2.2)

func _decor() -> void:
	for t in [Vector3(-11.5, 0, -11), Vector3(11.5, 0, -11.5), Vector3(-11.5, 0, 12.5), Vector3(11.5, 0, 12.5), Vector3(-11.8, 0, 0.5)]:
		_tree(t, randf_range(0.9, 1.2))
	_bench(Vector3(3.5, 0, 3.6), 180)
	_bench(Vector3(-3.5, 0, -3.6), 0)
	_bench(Vector3(1.5, 0, 12.8), 180)
	for l in [Vector3(-4, 0, -9), Vector3(4, 0, -9), Vector3(-9, 0, 9), Vector3(10, 0, 6)]:
		_lamp(l)
	_flowerbed(Vector3(-6, 0, -12.6), 3.0)
	_flowerbed(Vector3(11.8, 0, -12.6), 2.0)
	_flowerbed(Vector3(12.8, 0, 0), 2.0)

func _ball(p: Vector3) -> void:
	var b := _prop(p, 0.25)
	b.physics_material_override.bounce = 0.6
	b.physics_material_override.friction = 0.4
	var r := 0.35
	B.sphere(b, r, Color(1, 1, 1), Vector3.ZERO)
	var bands := [Color(0.95, 0.3, 0.3), Color(0.25, 0.55, 0.95), Color(1.0, 0.8, 0.2)]
	for i in 3:
		B.sphere(b, r * 1.01, bands[i], Vector3.ZERO, Vector3(1, 1, 0.35)).rotation.y = i * PI / 3.0
	var sh := SphereShape3D.new()
	sh.radius = r
	var cs := CollisionShape3D.new()
	cs.shape = sh
	b.add_child(cs)
	b.angular_damp = 0.5
