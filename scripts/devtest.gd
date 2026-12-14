extends Node
## Developer helper, only active with command-line user args:
##   godot --path . -- --shots=/tmp/shots     saves screenshots from a few viewpoints
##   godot --path . -- --autotest              plays through every task by script and prints results

const Save := preload("res://scripts/save.gd")
const Photo := preload("res://scripts/photo.gd")
const Controls := preload("res://scripts/controls.gd")

var main: Node
var shots_dir := ""
var autotest := false
var nettest := ""

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shots="):
			shots_dir = a.substr(8)
		elif a == "--autotest":
			autotest = true
		elif a.begins_with("--nettest="):
			nettest = a.substr(10)
	if shots_dir == "" and not autotest and nettest == "":
		queue_free()
		return
	_run.call_deferred()

func _wait(t: float) -> void:
	await get_tree().create_timer(t).timeout

func _shot(name: String) -> void:
	if shots_dir == "":
		return
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	DirAccess.make_dir_recursive_absolute(shots_dir)
	img.save_png(shots_dir.path_join(name + ".png"))
	print("shot ", name)

func _run() -> void:
	if nettest != "":
		Save.path = "user://dev_save_%s.cfg" % nettest
		if not Net.active():
			Save.wipe()
		await _net_run()
		get_tree().quit()
		return
	# Never touch the kids' real save file from dev runs.
	Save.path = "user://dev_save.cfg"
	Photo.dir_override = ProjectSettings.globalize_path("user://dev_photos")
	if main.area == "camp":
		await _camp_run()
		get_tree().quit()
		return
	if main.area == "fair":
		await _fair_run()
		get_tree().quit()
		return
	if main.area == "toyshop":
		await _toyshop_run()
		get_tree().quit()
		return
	if main.area == "station":
		await _station_run()
		get_tree().quit()
		return
	if main.area == "snow":
		await _snow_run()
		get_tree().quit()
		return
	if main.area == "beach":
		await _beach_run()
		get_tree().quit()
		return
	if main.area == "farm":
		await _farm_run()
		get_tree().quit()
		return
	if main.area == "bakery":
		await _bakery_run()
		get_tree().quit()
		return
	if main.area == "harbour":
		await _harbour_run()
		get_tree().quit()
		return
	if main.area == "park":
		await _park_run()
		get_tree().quit()
		return
	if main.area == "house":
		await _house_run()
		get_tree().quit()
		return
	if main.area == "market":
		await _market_run()
		get_tree().quit()
		return
	if main.area == "garden":
		await _garden_run()
		get_tree().quit()
		return
	Save.wipe()
	await _wait(0.8)
	await _shot("00_start")
	if autotest:
		# Pretend an earlier session already scattered the pigeons, then resume it.
		Save.set_done("town", ["birds"])
	if shots_dir != "":
		Save.add_trophy("town:cans")
		Save.add_trophy("garden:pumpkin")
		main.hud.pick_cat(0)
		await _wait(0.4)
		main.hud._turn_page(main.hud.area_panel, func(): main.hud._show_treasures(0))
		await _wait(0.8)
		await _shot("00c_treasures")
		main.hud._treasure_page = 1
		main.hud._turn_page(main.hud.area_panel, func(): main.hud._show_treasures(0))
		await _wait(0.8)
		await _shot("00c2_treasures_page2")
		main.hud._treasure_page = 2
		main.hud._turn_page(main.hud.area_panel, func(): main.hud._show_treasures(0))
		await _wait(0.8)
		await _shot("00c3_treasures_page3")
		main.hud._treasure_page = 0
		main.hud.area_panel.queue_free()
		main.hud._area_page = 1
		main.hud.pick_cat(0)
		await _wait(0.4)
		await _shot("00b2_areas_page2")
		main.hud.area_panel.queue_free()
		main.hud._area_page = 2
		main.hud.pick_cat(0)
		await _wait(0.4)
		await _shot("00b3_areas_page3")
		main.hud._area_page = 0
		main.hud.area_panel.queue_free()
		main.hud.pick_cat(0)
		await _wait(0.4)
		main.hud._turn_page(main.hud.area_panel, func(): main.hud._show_friends(0))
		await _wait(0.8)
		await _shot("00d_friends")
		Net.stop_listening()
		main.hud.area_panel.queue_free()
	main.hud.pick_cat(0)
	await _wait(0.4)
	await _shot("00b_areas")
	main.hud._begin(0, autotest)
	if autotest:
		var hinted: bool = main.paws.show_hint()
		print("[autotest] hint trail shown=", hinted, " prints=", main.paws.get_child_count())
		print("[autotest] resumed done=", main.done.keys(), " birds_marker_gone=", not is_instance_valid(main.markers.get("birds")) or main.markers["birds"].is_queued_for_deletion())
	await _wait(1.0)
	await _shot("01_play")
	if shots_dir != "":
		# Turn the camera away from the gems so the next-task paw arrow shows.
		var yaw0: float = main.cam.yaw
		main.cam.yaw += PI
		main.cam._manual_t = 10.0
		await _wait(1.2)
		await _shot("01_play_pointer")
		main.cam.yaw = yaw0
	main.hud.toggle_notepad()
	await _wait(0.3)
	await _shot("01b_notepad")
	main.hud.toggle_notepad()
	if shots_dir != "":
		main.hud.toggle_pause()
		await _wait(0.5)
		await _shot("01c_pause")
		main.hud.open_settings()
		await _wait(0.7)
		await _shot("01d_settings")
		main.hud.open_controls()
		await _wait(0.7)
		await _shot("01d2_buttons")
		main.hud.close_settings()
		await _wait(0.7)
		main.hud.close_settings()
		await _wait(0.7)
		main.hud.toggle_pause()
		await _wait(0.2)
		print("[shots] paused after settings closed: ", get_tree().paused)
		# Photo mode: fly up a little, pick the paw frame and snap.
		main.photo.enter()
		Input.action_press("jump")
		Input.action_press("move_back")
		await _wait(0.6)
		Input.action_release("jump")
		Input.action_release("move_back")
		main.photo.next_frame()
		await _wait(0.2)
		await _shot("01e_photo_mode")
		await main.photo.snap()
		await _wait(0.4)
		await _shot("01f_photo_snapped")
		main.photo.frame = 0
		main.photo.leave()
		await _wait(0.3)
		var cam: Node3D = main.cam
		var views := [["02_fish", Vector3(-6, 0, -1.5), PI * 0.1], ["03_cans", Vector3(5, 0, -2), -0.3], ["04_ledge", Vector3(9.5, 0, -10.5), 0.6], ["05_painter", Vector3(-6, 0, 5), -1.4], ["05b_chickens", Vector3(8.5, 0, 5.5), -0.4], ["05c_portrait", Vector3(1, 0, 8), PI], ["06_overview", Vector3(0, 0, 4), 0.0]]
		for v in views:
			main.cat.global_position = v[1]
			cam.global_position = v[1]
			cam.yaw = v[2]
			if v[0] == "05c_portrait":
				main.cat.rotation.y = 0.0
				cam.snap_zoom(2.6)
				cam.pitch = -0.25
			elif v[0] == "06_overview":
				cam.snap_zoom(16.0)
				cam.pitch = -0.7
			await _wait(0.6)
			await _shot(v[0])
		cam.snap_zoom(7.5)
		cam.pitch = -0.68
		# Day and night: golden afternoon and blue evening.
		main.cat.global_position = Vector3(0, 0.1, 9)
		cam.global_position = main.cat.global_position
		cam.yaw = 0.0
		for tt in [0.66, 0.85]:
			main.daynight.t = tt
			main.daynight._apply()
			await _wait(0.3)
			await _shot("05f_time_%d" % int(tt * 100))
		main.daynight.t = 0.2
		main.daynight._apply()
		# Idle poses, seen from the side.
		main.cat.global_position = Vector3(1, 0.1, 8)
		main.cat.rotation.y = PI / 2.0
		cam.global_position = main.cat.global_position
		cam.yaw = 0.0
		cam.snap_zoom(2.8)
		cam.pitch = -0.2
		for o in ["bow", "flowers", "party", "crown"]:
			main.cat.set_outfit(o)
			main.cat.rotation.y = PI
			await _wait(0.3)
			await _shot("05e_wear_" + o)
		main.cat.set_outfit("")
		main.cat.rotation.y = PI / 2.0
		for pose in ["loaf", "stretch", "groom"]:
			main.cat._idle_t = 6.0
			main.cat._idle_pose = pose
			main.cat._pose_t = 0.0
			await _wait(1.1)
			await _shot("05d_idle_" + pose)
		main.cat._idle_pose = ""
		main.cat._idle_t = 0.0
		cam.snap_zoom(7.5)
		cam.pitch = -0.68
		# Juice check: meow, a comic word and a confetti burst.
		main.cat.global_position = Vector3(1, 0.1, 8)
		cam.global_position = main.cat.global_position
		cam.yaw = 0.0
		await _wait(0.5)
		main.cat.meow()
		Fx.word(main.world, Vector3(-1.2, 1.4, 6.5), "CRASH!", Color(1.0, 0.45, 0.25))
		Fx.confetti(main.world, Vector3(2.5, 0.5, 6))
		Fx.dust(main.world, main.cat.global_position, 14)
		await _wait(0.2)
		await _shot("06b_fx")
		# Hint trail and painty paws by the easel.
		main.cat.global_position = Vector3(-4, 0.1, 6)
		cam.global_position = main.cat.global_position
		cam.yaw = -0.9
		await _wait(0.3)
		main.paws.show_hint()
		main.cat.global_position = Vector3(-7.5, 0.1, 3.9)
		await _wait(0.2)
		Input.action_press("move_back")
		await _wait(0.9)
		Input.action_release("move_back")
		main.cat.global_position = Vector3(-4, 0.1, 6)
		await _wait(1.2)
		await _shot("06c_paws")
		# Faces close-up: each face on the fish seller in turn, from a temporary camera.
		var fs: Node3D = main.fish_seller
		var fc := Camera3D.new()
		main.world.add_child(fc)
		var hp: Vector3 = fs.head.global_position
		var fwd: Vector3 = -fs.global_transform.basis.z
		fc.global_position = hp + fwd * 1.7 + Vector3(0, 0.15, 0)
		fc.look_at(hp, Vector3.UP)
		fc.current = true
		for f in ["surprised", "grumpy", "happy"]:
			fs._flash_face(f, 5.0)
			if f == "grumpy":
				Fx.steam(main.world, hp + Vector3(0, 0.35, 0))
			await _wait(0.4)
			await _shot("06d_face_" + f)
		fc.queue_free()
		cam.snap_zoom(7.5)
		cam.pitch = -0.68
	if autotest:
		await _autotest()
	if shots_dir != "":
		await _shot("09_end")
	get_tree().quit()

func _report(label: String) -> void:
	print("[autotest] ", label, " done=", main.done.keys())

func _cam_fwd() -> Vector3:
	var f: Vector3 = -main.cam.camera.global_basis.z
	f.y = 0.0
	return f.normalized()

func _autotest() -> void:
	var cat: CharacterBody3D = main.cat
	# Button remapping: bind meow to K, check, then put the defaults back.
	var k := InputEventKey.new()
	k.physical_keycode = KEY_K
	Controls.bind("meow", k)
	var remapped := InputMap.action_has_event("meow", k) and Controls.key_label("meow") == "K"
	var bound: int = Save.get_setting("bind_meow_key", -1)
	Controls.reset()
	print("[autotest] remap ok=", remapped, " saved=", bound == KEY_K, " reset=", Controls.key_label("meow"), " help=", Controls.help_text().contains("Meow: Q / Y"))
	# Photo mode: freezes the game, saves a PNG, then hands the camera back.
	main.photo.enter()
	var frozen := get_tree().paused
	await main.photo.snap()
	var saved := FileAccess.file_exists(main.photo.last_path)
	main.photo.leave()
	await _wait(0.2)
	print("[autotest] photo frozen=", frozen, " saved=", saved, " back=", (not get_tree().paused) and main.cam.camera.current)
	# Next-task pointer: points at a real gem, hides when a gem is in view and
	# shows when the gem is behind the camera (checked with a test gem by the cat).
	var ptr: Control = main.hud.pointer
	await _wait(0.5)
	var real_target: bool = ptr.target != null
	var probe := Node3D.new()
	main.world.add_child(probe)
	var real_markers: Dictionary = main.markers
	main.markers = {"_probe": probe}
	probe.global_position = cat.global_position + _cam_fwd() * 1.5 + Vector3(0, 0.6, 0)
	await _wait(0.4)
	var near_ok: bool = ptr.target == probe and not ptr.shown
	probe.global_position = main.cam.camera.global_position - _cam_fwd() * 4.0
	await _wait(0.4)
	var far_ok: bool = ptr.target == probe and ptr.shown
	main.markers = real_markers
	probe.queue_free()
	print("[autotest] pointer target=", real_target, " hidden_near=", near_ok, " shown_far=", far_ok)
	# 0. Smart camera: run forward-right for a while; the camera should swing round behind.
	cat.global_position = Vector3(-6, 0.1, 12)
	main.cam.yaw = 0.0
	main.cam._manual_t = 10.0
	Input.action_press("move_right")
	Input.action_press("move_fwd")
	await _wait(1.5)
	Input.action_release("move_right")
	Input.action_release("move_fwd")
	print("[autotest] cam yaw after running forward-right=", snappedf(main.cam.yaw, 0.01), " (expect below 0)")
	main.cam.yaw = 0.0
	main.cam._manual_t = 0.0  # stop the smart camera steering the next straight walk
	await _wait(0.5)
	# 1. Cans: walk into the tower.
	cat.global_position = main.cans[0].get_meta("home_pos") + Vector3(0, 0, 2.0)
	main.cam.yaw = 0.0
	await _wait(0.2)
	Input.action_press("move_fwd")
	await _wait(1.0)
	Input.action_release("move_fwd")
	await _shot("07_cans_hit")
	await _wait(1.5)
	if not main.done.has("cans"):
		# Jolt sometimes lets the tower shrug off a glancing run (only two cans fall), so
		# do what a kid would: run at it again, aimed at a can that is still standing.
		var standing: Array = main.cans.filter(func(c): return c.global_position.distance_to(c.get_meta("home_pos")) <= 0.3)
		if not standing.is_empty():
			print("[autotest] cans: second run (", standing.size(), " still standing)")
			cat.global_position = standing[0].global_position * Vector3(1, 0, 1) + Vector3(0, 0.1, 2.0)
			main.cam.yaw = 0.0
			await _wait(0.2)
			Input.action_press("move_fwd")
			await _wait(1.0)
			Input.action_release("move_fwd")
			await _wait(1.5)
	_report("cans")
	# 2. Bell: poke the bike.
	cat.global_position = Vector3(-5.5, 0.1, 10.6)
	await _wait(0.3)
	cat.try_grab()
	await _wait(0.5)
	_report("bell")
	print("[autotest] saved so far=", Save.get_done("town"))
	# 3. Painter: meow beside them.
	await _wait(2.0)
	cat.global_position = main.painter.global_position + Vector3(-1.5, 0.1, 0)
	await _wait(0.3)
	cat.meow()
	await _wait(0.5)
	_report("paint")
	# 4. Birds: walk into the flock.
	cat.global_position = main.pigeons.global_position + Vector3(0.5, 0.1, 0)
	await _wait(0.5)
	_report("birds")
	# 5a. Get caught: grab a fish in plain view and dawdle.
	var fish: RigidBody3D = main.fish_seller.guarded[0]
	cat.global_position = fish.global_position + Vector3(0, -0.9, 0.7)
	cat.rotation.y = 0.0
	await _wait(0.3)
	cat.try_grab()
	cat.global_position += Vector3(0, 0, 1.5)
	await _wait(2.5)
	await _shot("07b_caught")
	print("[autotest] after dawdle: carrying=", cat.carrying, " seller_state=", main.fish_seller.state)
	await _wait(4.0)
	print("[autotest] fish back home? ", fish.global_position.distance_to(fish.get_meta("home_pos")) < 0.3, " seller_state=", main.fish_seller.state)
	# 5b. Grab one and run straight to the basket.
	cat.global_position = fish.global_position + Vector3(0, -0.9, 0.7)
	cat.rotation.y = 0.0
	await _wait(0.3)
	cat.try_grab()
	print("[autotest] carrying=", cat.carrying)
	await _wait(0.2)
	cat.global_position = Vector3(7, 0.6, 9.9)
	cat.rotation.y = 0.0
	await _wait(0.4)
	cat.drop()
	await _wait(1.0)
	_report("fish")
	# 6. Pot: push it off the ledge.
	main.pot.apply_central_impulse(Vector3(0, 0.5, 3.0))
	await _wait(2.0)
	_report("pot")
	main.hud.toggle_notepad()
	await _wait(0.3)
	await _shot("07c_notepad_progress")
	main.hud.read_unfinished()
	main.hud.toggle_notepad()
	# 7. Nap.
	await _wait(1.0)
	cat.global_position = main.nap_spot.global_position + Vector3(0, 0.3, 0)
	await _wait(3.5)
	_report("nap")
	await _shot("08_win")
	print("[autotest] save after win: wins=", Save.get_wins("town"), " done=", Save.get_done("town"), " color=", Save.get_color())
	Save.wipe()
	var save_ok := _save_safety()
	print("[autotest] save safety ok=", save_ok)
	print("[autotest] won=", main.won and save_ok)

## The save file must survive a save that was cut off: a damaged file falls back to the
## backup, a missing one (stopped between renames) too, and a damaged file never
## replaces the good backup.
func _save_safety() -> bool:
	var keep := Save.path
	Save.path = "user://dev_save_safety.cfg"
	Save.wipe()
	Save.set_color(3)
	Save.set_color(4)  # save.cfg says 4, save.cfg.bak says 3
	var ok := Save.get_color() == 4
	var f := FileAccess.open(Save.path, FileAccess.WRITE)
	f.store_string("[cat]\ncolor=\"half writ")  # power went out mid-save
	f.close()
	Save._cache = null  # as if the game started again
	ok = ok and Save.get_color() == 3
	Save.set_color(5)  # the damaged file is dropped, not kept as the backup
	Save._cache = null
	ok = ok and Save.get_color() == 5
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Save.path))  # stopped between renames
	Save._cache = null
	var from_bak := Save.get_color()
	ok = ok and from_bak == 3
	Save.add_trophy("town:test")
	var got: Array = Save.get_trophies()
	got.append("not saved")  # callers' arrays must not change the cache
	ok = ok and Save.get_trophies() == ["town:test"]
	Save.wipe()
	ok = ok and not FileAccess.file_exists(Save.path + ".bak") and Save.get_color() == 0
	Save.path = keep
	return ok

# ---------------------------------------------------------------- garden

func _garden_run() -> void:
	var g: Node = main.place
	var cam: Node3D = main.cam
	var cat: CharacterBody3D = main.cat
	await _wait(1.0)
	await _shot("g00_start")
	if shots_dir != "":
		var views := [["g01_washing", Vector3(-4, 0, -4.5), 0.0], ["g02_pond", Vector3(2, 0, 6.5), -0.7], ["g03_leaves", Vector3(-5, 0, 8.5), 0.4], ["g04_gnome", Vector3(6.5, 0, -3.5), -0.5], ["g05_bed", Vector3(-6, 0, 2), 0.0]]
		for v in views:
			cat.global_position = v[1]
			cam.global_position = v[1]
			cam.yaw = v[2]
			await _wait(0.7)
			await _shot(v[0])
		cat.global_position = Vector3(0, 0.1, 8)
		cam.global_position = cat.global_position
		cam.yaw = 0.0
		cam.snap_zoom(18.0)
		cam.pitch = -0.75
		await _wait(0.8)
		await _shot("g06_overview")
		cam.snap_zoom(7.5)
		cam.pitch = -0.68
	if not autotest:
		return
	Save.wipe()
	# 1. Sock: stand under the line and grab.
	var sock: RigidBody3D = g.socks[1]
	cat.global_position = Vector3(sock.global_position.x, 0.1, sock.global_position.z + 0.5)
	cat.rotation.y = 0.0
	await _wait(0.3)
	cat.try_grab()
	await _wait(0.2)
	print("[autotest] garden sock carrying=", cat.carrying == sock, " done=", main.done.keys())
	# Gardener should come for it; drop it and step away.
	cat.drop()
	cat.global_position = Vector3(3, 0.1, 6)
	await _wait(10.0)
	print("[autotest] garden sock back on line? ", sock.freeze and sock.global_position.distance_to(sock.get_meta("home_pos")) < 0.3)
	# 2. Tap.
	cat.global_position = Vector3(3.2, 0.1, -10.0)
	await _wait(0.3)
	cat.try_grab()
	await _wait(0.5)
	print("[autotest] garden hose done=", main.done.has("hose"))
	# 3. Butterflies.
	cat.global_position = g._bf_home + Vector3(0, 0.1, 1.5)
	await _wait(0.5)
	print("[autotest] garden butterflies done=", main.done.has("butterflies"))
	# 4. Pumpkin: roll it toward the pond.
	var pk: RigidBody3D = g.pumpkin
	var to: Vector3 = (Vector3(6.5, 0.5, 4.5) - pk.global_position)
	to.y = 0
	pk.sleeping = false
	pk.apply_central_impulse(to.normalized() * 4.0)
	await _wait(3.0)
	print("[autotest] garden pumpkin done=", main.done.has("pumpkin"), " at=", pk.global_position)
	# 5. Leaves.
	cat.global_position = Vector3(-7, 0.1, 7.5)
	Input.action_press("move_fwd")
	cam.yaw = 0.0
	await _wait(0.8)
	Input.action_release("move_fwd")
	await _wait(0.3)
	print("[autotest] garden leaves done=", main.done.has("leaves"))
	# 6. Gnome: run into it.
	cat.global_position = g.gnome.global_position + Vector3(0, -0.35, 2.0)
	cam.yaw = 0.0
	await _wait(0.2)
	Input.action_press("move_fwd")
	await _wait(0.8)
	Input.action_release("move_fwd")
	await _wait(2.0)
	print("[autotest] garden gnome done=", main.done.has("gnome"))
	# A passing shower: start one now and check it falls, then stops on its own.
	g.rain.start()
	await _wait(1.5)
	print("[autotest] garden rain=", g.rain.drops.emitting)
	await _shot("g07b_rain")
	g.rain._left = 0.1
	await _wait(0.4)
	print("[autotest] garden rain_stopped=", not g.rain.raining)
	await _shot("g07_after_tasks")
	# 7. Nap.
	await _wait(0.5)
	cat.global_position = main.nap_spot.global_position + Vector3(0, 0.3, 0)
	await _wait(3.5)
	print("[autotest] garden done=", main.done.keys())
	print("[autotest] save garden wins=", Save.get_wins("garden"))
	Save.wipe()
	print("[autotest] garden won=", main.won)

# ---------------------------------------------------------------- market

func _market_run() -> void:
	var m: Node = main.place
	var cam: Node3D = main.cam
	var cat: CharacterBody3D = main.cat
	await _wait(1.0)
	await _shot("m00_start")
	if shots_dir != "":
		var views := [["m01_knit", Vector3(-6, 0, -1.5), 0.2], ["m02_balloons", Vector3(4.5, 0, -2.5), -0.4], ["m03_fruit", Vector3(5, 0, 6.5), -0.5], ["m04_drum", Vector3(0, 0, -4.5), 0.0], ["m05_box", Vector3(-2, 0, 9.5), 0.3]]
		for v in views:
			cat.global_position = v[1]
			cam.global_position = v[1]
			cam.yaw = v[2]
			await _wait(0.7)
			await _shot(v[0])
		cat.global_position = Vector3(0, 0.1, 8)
		cam.global_position = cat.global_position
		cam.yaw = 0.0
		cam.snap_zoom(18.0)
		cam.pitch = -0.75
		await _wait(0.8)
		await _shot("m06_overview")
		cam.snap_zoom(7.5)
		cam.pitch = -0.68
	if not autotest:
		return
	Save.wipe()
	# 1. Yarn: grab one and run.
	var y: RigidBody3D = m.yarns[0]
	cat.global_position = y.global_position + Vector3(0, -0.95, 0.75)
	cat.rotation.y = 0.0
	await _wait(0.3)
	cat.try_grab()
	print("[autotest] market yarn carrying=", cat.carrying == y)
	cat.global_position += Vector3(0, 0, 4.0)
	await _wait(0.3)
	print("[autotest] market yarn done=", main.done.has("yarn"))
	cat.drop()
	# 2. Balloons: poke the cart.
	cat.global_position = Vector3(6.5, 0.1, -4.9)
	await _wait(0.3)
	cat.try_grab()
	await _wait(0.5)
	print("[autotest] market balloons done=", main.done.has("balloons"))
	# 3. Melon: knock one off.
	var mel: RigidBody3D = m.melons[1]
	mel.sleeping = false
	mel.apply_central_impulse(Vector3(0, 0.3, 2.0) * mel.mass)
	await _wait(2.0)
	print("[autotest] market melon done=", main.done.has("melon"))
	# 4. Hats: run into the stand.
	cat.global_position = m.hat_stand.global_position + Vector3(0, -0.8, 2.0)
	cam.yaw = 0.0
	await _wait(0.2)
	Input.action_press("move_fwd")
	await _wait(0.8)
	Input.action_release("move_fwd")
	await _wait(2.0)
	print("[autotest] market hats done=", main.done.has("hats"))
	# 5. Drum: drop onto it.
	cat.global_position = m._drum_top.global_position + Vector3(0, 1.6, 0)
	await _wait(1.2)
	print("[autotest] market drum done=", main.done.has("drum"))
	# 6. Box.
	cat.global_position = m._box_area.global_position + Vector3(0, 0.5, 0)
	await _wait(1.0)
	print("[autotest] market box done=", main.done.has("box"))
	await _shot("m07_after_tasks")
	# 7. Nap.
	await _wait(0.5)
	cat.global_position = main.nap_spot.global_position + Vector3(0, 0.3, 0)
	await _wait(3.5)
	print("[autotest] market done=", main.done.keys())
	Save.wipe()
	print("[autotest] market won=", main.won)

# ---------------------------------------------------------------- house

func _house_run() -> void:
	var h: Node = main.place
	var cam: Node3D = main.cam
	var cat: CharacterBody3D = main.cat
	await _wait(1.0)
	await _shot("h00_start")
	if shots_dir != "":
		var views := [["h01_kitchen", Vector3(2, 0, -6), 0.0], ["h02_sofa", Vector3(-5, 0, 2.5), 1.2], ["h03_blocks", Vector3(1.5, 0, 3.5), 0.0], ["h04_piano", Vector3(6.5, 0, 5.0), 0.0], ["h05_mouse", Vector3(-1, 0, 7.5), 0.0]]
		for v in views:
			cat.global_position = v[1]
			cam.global_position = v[1]
			cam.yaw = v[2]
			await _wait(0.7)
			await _shot(v[0])
		cat.global_position = Vector3(0, 0.1, 8)
		cam.global_position = cat.global_position
		cam.yaw = 0.0
		cam.snap_zoom(18.0)
		cam.pitch = -0.8
		await _wait(0.8)
		await _shot("h06_overview")
		cam.snap_zoom(7.5)
		cam.pitch = -0.68
	if not autotest:
		return
	Save.wipe()
	# 0. Walkable map: a path past the kitchen table should bend round it.
	var map: RID = main.world.get_world_3d().navigation_map
	var from := Vector3(-1.0, 0, -6.5)
	var to := Vector3(-10.0, 0, -6.5)
	var path := NavigationServer3D.map_get_path(map, from, to, true)
	var plen := 0.0
	for i in range(1, path.size()):
		plen += path[i - 1].distance_to(path[i])
	print("[autotest] house nav points=", path.size(), " bends_round_table=", path.size() > 2 and plen > from.distance_to(to) + 0.3)
	# 1. Milk: grab it off the counter and run.
	cat.global_position = h.milk.global_position + Vector3(0, -0.9, 0.8)
	cat.rotation.y = 0.0
	await _wait(0.3)
	cat.try_grab()
	print("[autotest] house milk carrying=", cat.carrying == h.milk)
	cat.global_position = Vector3(0, 0.1, 0)
	await _wait(0.3)
	print("[autotest] house milk done=", main.done.has("milk"))
	cat.drop()
	# 2. Vase: nudge it off the table.
	h.vase.sleeping = false
	h.vase.apply_central_impulse(Vector3(1.5, 0.5, 0) * h.vase.mass)
	await _wait(2.0)
	print("[autotest] house vase done=", main.done.has("vase"), " y=", snappedf(h.vase.global_position.y, 0.01))
	# 3. Sofa: bat at it three times.
	cat.global_position = h.sofa.global_position + Vector3(1.4, 0.1, -0.3)
	cat.rotation.y = PI / 2.0
	await _wait(0.3)
	for i in 3:
		cat.try_grab()
		await _wait(0.6)
	print("[autotest] house sofa done=", main.done.has("sofa"))
	# 4. Blocks: run into the tower.
	cat.global_position = h.blocks[0].global_position + Vector3(0, -0.1, 2.0)
	cam.yaw = 0.0
	await _wait(0.2)
	Input.action_press("move_fwd")
	await _wait(0.8)
	Input.action_release("move_fwd")
	await _wait(2.0)
	print("[autotest] house blocks done=", main.done.has("blocks"))
	# 5. Piano: hop along the keys.
	for k in 6:
		cat.global_position = h.keys[k].global_position + Vector3(0, 0.15, 0)
		await _wait(0.25)
	print("[autotest] house piano done=", main.done.has("piano"))
	# 6. Mouse: pounce.
	cat.global_position = h.mouse.global_position + Vector3(0, -0.1, 0.6)
	cat.rotation.y = 0.0
	cat.try_grab()
	await _wait(0.3)
	print("[autotest] house mouse done=", main.done.has("mouse"))
	cat.drop()
	await _shot("h07_after_tasks")
	# 7. Nap.
	await _wait(0.5)
	cat.global_position = main.nap_spot.global_position + Vector3(0, 0.3, 0)
	await _wait(3.5)
	print("[autotest] house done=", main.done.keys())
	Save.wipe()
	print("[autotest] house won=", main.won)

# ---------------------------------------------------------------- park

func _park_run() -> void:
	var k: Node = main.place
	var cam: Node3D = main.cam
	var cat: CharacterBody3D = main.cat
	await _wait(1.0)
	await _shot("k00_start")
	if shots_dir != "":
		var views := [["k01_pond", Vector3(-7, 0, -1.5), 0.0], ["k02_playground", Vector3(5, 0, -3), 0.0], ["k03_hill", Vector3(6, 0, 5), -1.2], ["k04_bandstand", Vector3(3, 0, 12.5), 0.0], ["k05_picnic", Vector3(-6, 0, 8.5), 0.3]]
		for v in views:
			cat.global_position = v[1]
			cam.global_position = v[1]
			cam.yaw = v[2]
			await _wait(0.7)
			await _shot(v[0])
		cat.global_position = Vector3(0, 0.1, 6)
		cam.global_position = cat.global_position
		cam.yaw = 0.0
		cam.snap_zoom(22.0)
		cam.pitch = -0.85
		await _wait(0.8)
		await _shot("k06_overview")
		cam.snap_zoom(7.5)
		cam.pitch = -0.68
	if not autotest:
		return
	Save.wipe()
	# 1. Slide: stand on the platform, then walk off down the chute.
	cat.global_position = k.slide_top.get_child(0).global_position + Vector3(0, -0.4, 0)
	cat.velocity = Vector3.ZERO
	cam.yaw = 0.0
	cam._manual_t = 10.0
	await _wait(0.4)
	Input.action_press("move_back")
	await _wait(1.8)
	Input.action_release("move_back")
	await _wait(0.3)
	print("[autotest] park slide done=", main.done.has("slide"), " at=", cat.global_position.snapped(Vector3.ONE * 0.1))
	# 2. Swing: bat the seat twice.
	cat.global_position = k.swing_seat.get_child(0).global_position + Vector3(0, -0.4, 0.9)
	cat.rotation.y = 0.0
	cat.velocity = Vector3.ZERO
	await _wait(0.3)
	for i in 2:
		cat.try_grab()
		await _wait(0.7)
	print("[autotest] park swing done=", main.done.has("swing"))
	# 3. Chimes: hop on the bandstand and bat them.
	cat.global_position = k.chimes.global_position + Vector3(0, 0.1, 0.9)
	cat.rotation.y = 0.0
	cat.velocity = Vector3.ZERO
	await _wait(0.4)
	cat.try_grab()
	await _wait(0.3)
	print("[autotest] park chime done=", main.done.has("chime"))
	# 4. Sandwich: grab it and run.
	cat.global_position = k.sandwich.global_position + Vector3(0, -0.05, 0.7)
	cat.rotation.y = 0.0
	await _wait(0.3)
	cat.try_grab()
	print("[autotest] park sandwich carrying=", cat.carrying == k.sandwich)
	cat.global_position = Vector3(-3, 0.1, 6)
	await _wait(0.3)
	print("[autotest] park sandwich done=", main.done.has("sandwich"))
	cat.drop()
	await _wait(0.3)
	# 5. Ducks: splash into the pond.
	cat.global_position = k.POND + Vector3(0, 0.1, 1.0)
	await _wait(0.5)
	print("[autotest] park ducks done=", main.done.has("ducks"))
	# 6. Ball: give it a shove off the hill.
	k.ball.sleeping = false
	k.ball.apply_central_impulse(Vector3(-2.0, 0.3, 0) * k.ball.mass)
	await _wait(3.0)
	print("[autotest] park ball done=", main.done.has("ball"), " at=", k.ball.global_position.snapped(Vector3.ONE * 0.1))
	await _shot("k07_after_tasks")
	# 7. Nap.
	await _wait(0.5)
	cat.global_position = main.nap_spot.global_position + Vector3(0, 0.3, 0)
	await _wait(3.5)
	print("[autotest] park done=", main.done.keys())
	Save.wipe()
	print("[autotest] park won=", main.won)

# ---------------------------------------------------------------- harbour

func _harbour_run() -> void:
	var h: Node = main.place
	var cam: Node3D = main.cam
	var cat: CharacterBody3D = main.cat
	await _wait(1.0)
	await _shot("b00_start")
	if shots_dir != "":
		var views := [["b01_jetty", Vector3(0, 0, -6), 0.0], ["b02_boat", Vector3(0.5, 0, -7.5), -0.9], ["b03_quay", Vector3(-5, 0, 6.5), 0.0], ["b04_fisher", Vector3(4.5, 0, 6.0), 0.3], ["b05_jetty_end", Vector3(0, 0, -9.5), 0.0]]
		for v in views:
			cat.global_position = v[1]
			cam.global_position = v[1]
			cam.yaw = v[2]
			await _wait(0.7)
			await _shot(v[0])
		cat.global_position = Vector3(0, 0.1, 4)
		cam.global_position = cat.global_position
		cam.yaw = 0.0
		cam.snap_zoom(22.0)
		cam.pitch = -0.85
		await _wait(0.8)
		await _shot("b06_overview")
		cam.snap_zoom(7.5)
		cam.pitch = -0.68
	if not autotest:
		return
	Save.wipe()
	# 0. The cat can't wander off the quay into the sea.
	cat.global_position = Vector3(-6, 0.1, 0.0)
	cam.yaw = 0.0
	cam._manual_t = 10.0
	await _wait(0.3)
	Input.action_press("move_fwd")
	await _wait(1.5)
	Input.action_release("move_fwd")
	print("[autotest] harbour kept on quay=", cat.global_position.z > -2.3 and cat.global_position.y > -0.2)
	# 1. Bucket: run into it.
	cat.global_position = h.bucket.global_position + Vector3(0, -0.15, 1.6)
	cat.velocity = Vector3.ZERO
	await _wait(0.2)
	Input.action_press("move_fwd")
	await _wait(0.7)
	Input.action_release("move_fwd")
	await _wait(1.5)
	print("[autotest] harbour bucket done=", main.done.has("bucket"))
	# 2. Boat bell: hop aboard and bat it.
	cat.global_position = h.bell_post.global_position + Vector3(0, 0.1, 0.9)
	cat.rotation.y = 0.0
	cat.velocity = Vector3.ZERO
	await _wait(0.4)
	cat.try_grab()
	await _wait(0.3)
	print("[autotest] harbour boatbell done=", main.done.has("boatbell"), " on_deck_y=", snappedf(cat.global_position.y, 0.01))
	# 3. Gulls: walk up to them.
	cat.global_position = h.gulls.global_position + Vector3(0, 0.1, 1.5)
	await _wait(0.5)
	print("[autotest] harbour gulls done=", main.done.has("gulls"))
	# 4. Cap: grab it off the barrel and run.
	cat.global_position = h.cap.global_position + Vector3(0, -0.5, 0.7)
	cat.rotation.y = 0.0
	await _wait(0.3)
	cat.try_grab()
	print("[autotest] harbour cap carrying=", cat.carrying == h.cap)
	cat.global_position = Vector3(0, 0.1, 6)
	await _wait(0.3)
	print("[autotest] harbour cap done=", main.done.has("cap"))
	cat.drop()
	await _wait(0.3)
	# 5. Lobster pots: run into the stack.
	cat.global_position = h.pots[0].global_position + Vector3(0, -0.15, 2.0)
	cat.velocity = Vector3.ZERO
	await _wait(0.2)
	Input.action_press("move_fwd")
	await _wait(0.8)
	Input.action_release("move_fwd")
	await _wait(2.0)
	print("[autotest] harbour pots done=", main.done.has("pots"))
	# 6. Float: nudge it off the end of the jetty.
	h.buoy.sleeping = false
	h.buoy.apply_central_impulse(Vector3(0.4, 0.4, -2.0) * h.buoy.mass)
	await _wait(2.5)
	print("[autotest] harbour buoy done=", main.done.has("buoy"), " y=", snappedf(h.buoy.global_position.y, 0.01))
	await _shot("b07_after_tasks")
	# 7. Nap.
	await _wait(0.5)
	cat.global_position = main.nap_spot.global_position + Vector3(0, 0.3, 0)
	await _wait(3.5)
	print("[autotest] harbour done=", main.done.keys())
	Save.wipe()
	print("[autotest] harbour won=", main.won)

# ---------------------------------------------------------------- bakery

func _bakery_run() -> void:
	var k: Node = main.place
	var cam: Node3D = main.cam
	var cat: CharacterBody3D = main.cat
	await _wait(1.0)
	await _shot("c00_start")
	if shots_dir != "":
		var views := [["c01_counter", Vector3(0, 0, -3), 0.0], ["c02_flour", Vector3(6.5, 0, -5), 0.4], ["c03_bread", Vector3(-6, 0, -2.5), 0.4], ["c04_terrace", Vector3(0, 0, 6.5), 0.0], ["c05_door", Vector3(0, 0, 2.0), 0.0]]
		for v in views:
			cat.global_position = v[1]
			cam.global_position = v[1]
			cam.yaw = v[2]
			await _wait(0.7)
			await _shot(v[0])
		cat.global_position = Vector3(0, 0.1, 3)
		cam.global_position = cat.global_position
		cam.yaw = 0.0
		cam.snap_zoom(22.0)
		cam.pitch = -0.85
		await _wait(0.8)
		await _shot("c06_overview")
		cam.snap_zoom(7.5)
		cam.pitch = -0.68
	if not autotest:
		return
	Save.wipe()
	# 1. Flour: bat the sack, then walk through the spill.
	cat.global_position = k.sack.global_position + Vector3(-0.3, -0.35, 1.0)
	cat.rotation.y = 0.0
	cat.velocity = Vector3.ZERO
	await _wait(0.3)
	cat.try_grab()
	await _wait(0.6)
	var spilled: bool = k.flour_patch.visible
	cat.global_position = k.flour_patch.global_position + Vector3(0, 0.1, 0)
	await _wait(0.5)
	print("[autotest] bakery flour spilled=", spilled, " done=", main.done.has("flour"))
	# 2. Bread: run into the tower.
	cat.global_position = k.loaves[0].global_position + Vector3(0, -0.1, 2.0)
	cat.velocity = Vector3.ZERO
	cam.yaw = 0.0
	cam._manual_t = 10.0
	await _wait(0.2)
	Input.action_press("move_fwd")
	await _wait(0.8)
	Input.action_release("move_fwd")
	await _wait(2.0)
	print("[autotest] bakery bread done=", main.done.has("bread"))
	# 3. Shop bell (before the croissant, so the baker is still at the counter): hop on the crate and bat it; first check it's out of reach from the floor.
	cat.global_position = Vector3(0, 0.1, 0.5)
	cat.velocity = Vector3.ZERO
	await _wait(0.4)
	cat.try_grab()
	await _wait(0.6)
	var from_floor: bool = main.done.has("shopbell")
	cat.global_position = Vector3(-1.1, 0.75, k.FRONT_Z + 0.65)
	cat.velocity = Vector3.ZERO
	await _wait(0.4)
	cat.try_grab()
	await _wait(0.3)
	print("[autotest] bakery shopbell from_floor=", from_floor, " done=", main.done.has("shopbell"))
	# 3. Croissant: grab it and run.
	cat.global_position = k.croissant.global_position + Vector3(0, -0.15, 0.6)
	cat.rotation.y = 0.0
	await _wait(0.3)
	cat.try_grab()
	print("[autotest] bakery croissant carrying=", cat.carrying == k.croissant)
	cat.global_position = Vector3(0, 0.1, 3)
	await _wait(0.3)
	print("[autotest] bakery croissant done=", main.done.has("croissant"))
	cat.drop()
	await _wait(0.3)
	# 4. Umbrella: bat the pole from beside the table.
	cat.global_position = k.umbrella.global_position + Vector3(0.95, -0.8, 0)
	cat.rotation.y = PI / 2.0
	cat.velocity = Vector3.ZERO
	await _wait(0.3)
	cat.try_grab()
	await _wait(0.3)
	print("[autotest] bakery umbrella done=", main.done.has("umbrella"))
	# 5. Cup: nudge it off the table.
	k.cup.sleeping = false
	k.cup.apply_central_impulse(Vector3(2.5, 0.4, 0) * k.cup.mass)
	await _wait(2.0)
	print("[autotest] bakery cup done=", main.done.has("cup"), " y=", snappedf(k.cup.global_position.y, 0.01))
	await _shot("c07_after_tasks")
	# 7. Nap in the window.
	await _wait(0.5)
	cat.global_position = main.nap_spot.global_position + Vector3(0, 0.3, 0)
	await _wait(3.5)
	print("[autotest] bakery done=", main.done.keys())
	Save.wipe()
	print("[autotest] bakery won=", main.won)

# ---------------------------------------------------------------- farm

func _farm_run() -> void:
	var k: Node = main.place
	var cam: Node3D = main.cam
	var cat: CharacterBody3D = main.cat
	await _wait(1.0)
	await _shot("f00_start")
	if shots_dir != "":
		var views := [["f01_coop", Vector3(1.5, 0, 1.5), 0.0], ["f02_tractor", Vector3(6.5, 0, 1.0), 0.0], ["f03_trailer", Vector3(-5.5, 0, -0.5), 0.0], ["f04_pig", Vector3(5.5, 0, 9.5), 0.3], ["f05_veg", Vector3(-5.0, 0, 12.0), 0.0]]
		for v in views:
			cat.global_position = v[1]
			cam.global_position = v[1]
			cam.yaw = v[2]
			await _wait(0.7)
			await _shot(v[0])
		cat.global_position = Vector3(0, 0.1, 4)
		cam.global_position = cat.global_position
		cam.yaw = 0.0
		cam.snap_zoom(22.0)
		cam.pitch = -0.85
		await _wait(0.8)
		await _shot("f06_overview")
		cam.snap_zoom(7.5)
		cam.pitch = -0.68
	if not autotest:
		return
	Save.wipe()
	# 1. Pig: walk up to the pen and meow.
	cat.global_position = k.PIG_POS + Vector3(-3.6, 0.1, 0)
	await _wait(0.3)
	cat.meow()
	await _wait(0.6)
	print("[autotest] farm pig done=", main.done.has("pig"))
	# 2. Scarecrow: bat the pole.
	cat.global_position = k.scarecrow.global_position + Vector3(0, -0.6, 0.8)
	cat.rotation.y = 0.0
	cat.velocity = Vector3.ZERO
	await _wait(0.3)
	cat.try_grab()
	await _wait(1.0)
	print("[autotest] farm scarecrow done=", main.done.has("scarecrow"))
	# 3. Trough: hop in.
	cat.global_position = k.trough_area.global_position + Vector3(0, 0.2, 0)
	await _wait(0.5)
	print("[autotest] farm trough done=", main.done.has("trough"))
	# 4. Tractor: up onto the seat.
	cat.global_position = k.tractor_seat.get_child(0).global_position + Vector3(0, 0.1, 0)
	cat.velocity = Vector3.ZERO
	await _wait(0.5)
	print("[autotest] farm tractor done=", main.done.has("tractor"))
	# 5. Hay: shove the end bale off the trailer.
	k.bale.sleeping = false
	k.bale.apply_central_impulse(Vector3(2.5, 0.5, 0) * k.bale.mass)
	await _wait(2.0)
	print("[autotest] farm hay done=", main.done.has("hay"), " y=", snappedf(k.bale.global_position.y, 0.01))
	# 6. Egg: grab it and run.
	cat.global_position = k.egg.global_position + Vector3(0, -0.4, 0.6)
	cat.rotation.y = 0.0
	await _wait(0.3)
	cat.try_grab()
	print("[autotest] farm egg carrying=", cat.carrying == k.egg)
	cat.global_position = Vector3(0, 0.1, 6)
	await _wait(0.3)
	print("[autotest] farm egg done=", main.done.has("egg"))
	cat.drop()
	await _shot("f07_after_tasks")
	# 7. Nap in the hay.
	await _wait(0.5)
	cat.global_position = main.nap_spot.global_position + Vector3(0, 0.3, 0)
	await _wait(3.5)
	print("[autotest] farm done=", main.done.keys())
	Save.wipe()
	print("[autotest] farm won=", main.won)

# ---------------------------------------------------------------- beach

func _beach_run() -> void:
	var k: Node = main.place
	var cam: Node3D = main.cam
	var cat: CharacterBody3D = main.cat
	await _wait(1.0)
	await _shot("b00_start")
	if shots_dir != "":
		var views := [["b01_towels", Vector3(-3.5, 0, 4.5), 0.0], ["b02_castle", Vector3(2.0, 0, -0.5), 0.0], ["b03_van", Vector3(7.0, 0, 0.5), 0.3], ["b04_pool", Vector3(-6.0, 0, -1.0), 0.0], ["b05_parasol", Vector3(-5.5, 0, 11.0), 0.0]]
		for v in views:
			cat.global_position = v[1]
			cam.global_position = v[1]
			cam.yaw = v[2]
			await _wait(0.7)
			await _shot(v[0])
		cat.global_position = Vector3(0, 0.1, 4)
		cam.global_position = cat.global_position
		cam.yaw = 0.0
		cam.snap_zoom(22.0)
		cam.pitch = -0.85
		await _wait(0.8)
		await _shot("b06_overview")
		cam.snap_zoom(7.5)
		cam.pitch = -0.68
	if not autotest:
		return
	Save.wipe()
	# 1. Crabs: wander up to the rock pool.
	cat.global_position = k.POOL + Vector3(2.8, 0.1, 1.2)
	await _wait(0.5)
	print("[autotest] beach crabs done=", main.done.has("crabs"))
	# 2. Dig: three paws at the soft mound.
	cat.global_position = k.mound.global_position + Vector3(0, 0.1, 0.9)
	cat.rotation.y = 0.0
	cat.velocity = Vector3.ZERO
	for i in 3:
		await _wait(0.7)
		cat.try_grab()
	await _wait(0.5)
	print("[autotest] beach dig done=", main.done.has("dig"))
	# 3. Van horn: bat the front bumper.
	cat.global_position = k.horn.global_position + Vector3(0, -0.35, -0.9)
	cat.rotation.y = PI
	cat.velocity = Vector3.ZERO
	await _wait(0.3)
	cat.try_grab()
	await _wait(0.8)
	print("[autotest] beach vanhorn done=", main.done.has("vanhorn"))
	# 4. Sandcastle: walk right into it.
	cat.global_position = k.castle.global_position + Vector3(0, 0.3, 0)
	await _wait(0.6)
	print("[autotest] beach castle done=", main.done.has("castle"))
	# 5. Beach ball: give it a shove.
	k.beachball.sleeping = false
	k.beachball.apply_central_impulse(Vector3(-3.0, 1.0, 1.5) * k.beachball.mass * 2.0)
	await _wait(3.0)
	print("[autotest] beach beachball done=", main.done.has("beachball"))
	# 6. Flip-flop: grab it and run off.
	await _wait(1.5)
	cat.global_position = k.flipflop.global_position + Vector3(0, 0.05, 0.6)
	cat.rotation.y = 0.0
	cat.velocity = Vector3.ZERO
	await _wait(0.3)
	cat.try_grab()
	print("[autotest] beach flipflop carrying=", cat.carrying == k.flipflop)
	cat.global_position = Vector3(3, 0.1, 6)
	await _wait(0.3)
	print("[autotest] beach flipflop done=", main.done.has("flipflop"))
	cat.drop()
	await _shot("b07_after_tasks")
	# 7. Nap under the parasol.
	await _wait(0.5)
	cat.global_position = main.nap_spot.global_position + Vector3(0, 0.3, 0)
	await _wait(3.5)
	print("[autotest] beach done=", main.done.keys())
	Save.wipe()
	print("[autotest] beach won=", main.won)

# ---------------------------------------------------------------- snowy hill

func _snow_run() -> void:
	var k: Node = main.place
	var cam: Node3D = main.cam
	var cat: CharacterBody3D = main.cat
	await _wait(1.0)
	await _shot("s00_start")
	if shots_dir != "":
		var views := [["s01_snowman", Vector3(2.5, 0, -1.0), 0.0], ["s02_hill", Vector3(8.0, 0, 4.0), 0.3], ["s03_pond", Vector3(-5.0, 0, 0.5), 0.0], ["s04_cabin", Vector3(0.0, 0, -6.5), 0.0], ["s05_fire", Vector3(4.5, 0, 8.0), 0.0], ["s05b_gate", Vector3(-6.0, 0, 5.0), PI]]
		for v in views:
			cat.global_position = v[1]
			cam.global_position = v[1]
			cam.yaw = v[2]
			await _wait(0.7)
			await _shot(v[0])
		cat.global_position = Vector3(0, 0.1, 4)
		cam.global_position = cat.global_position
		cam.yaw = 0.0
		cam.snap_zoom(22.0)
		cam.pitch = -0.85
		await _wait(0.8)
		await _shot("s06_overview")
		cam.snap_zoom(7.5)
		cam.pitch = -0.68
	if not autotest:
		return
	Save.wipe()
	# 0. Paw prints: a short walk across the snow leaves a few.
	var before: int = main.paws.get_child_count()
	cat.global_position = Vector3(-1.0, 0.1, 9.0)
	cam.yaw = 0.0
	await _wait(0.3)
	Input.action_press("move_fwd")
	await _wait(0.8)
	Input.action_release("move_fwd")
	print("[autotest] snow paw_prints=", main.paws.get_child_count() - before > 3)
	await _shot("s00b_prints")
	# 1. Snowman: bat him so his head rolls off.
	cat.global_position = k.snowman.global_position + Vector3(0, -0.4, 1.0)
	cat.rotation.y = 0.0
	cat.velocity = Vector3.ZERO
	await _wait(0.3)
	cat.try_grab()
	await _wait(2.0)
	print("[autotest] snow snowman done=", main.done.has("snowman"), " head_y=", snappedf(k.head.global_position.y, 0.01))
	# 2. Ice: wander onto the frozen pond.
	cat.global_position = k.POND + Vector3(1.0, 0.1, 1.0)
	await _wait(0.8)
	print("[autotest] snow ice done=", main.done.has("ice"))
	# 3. Sleigh bells: bat the strap on the gate post.
	cat.global_position = k.bells.global_position + Vector3(0, -0.75, -0.8)
	cat.rotation.y = PI
	cat.velocity = Vector3.ZERO
	await _wait(0.3)
	cat.try_grab()
	await _wait(0.8)
	print("[autotest] snow sleighbells done=", main.done.has("sleighbells"))
	# 4. Snowballs: barge into the pile.
	cat.global_position = k.snowballs[0].global_position + Vector3(-0.2, 0.0, 1.2)
	cat.velocity = Vector3.ZERO
	await _wait(0.2)
	for b in k.snowballs:
		b.sleeping = false
		b.apply_central_impulse(Vector3(randf_range(-0.6, 0.6), 0.4, -2.0) * b.mass)
	await _wait(2.0)
	print("[autotest] snow snowballs done=", main.done.has("snowballs"))
	# 5. Sledge: climb the hill and hop in.
	cat.global_position = k.sledge.global_position + Vector3(0, 0.3, 0.6)
	cat.velocity = Vector3.ZERO
	await _wait(0.5)
	print("[autotest] snow sledge done=", main.done.has("sledge"), " riding=", k._riding >= 0.0)
	await _wait(3.0)
	print("[autotest] snow sledge cat_z=", snappedf(cat.global_position.z, 0.1), " controls=", cat.controls_enabled)
	# 6. Mitten: grab it and run.
	cat.global_position = k.mitten.global_position + Vector3(0, -0.3, 0.6)
	cat.rotation.y = 0.0
	cat.velocity = Vector3.ZERO
	await _wait(0.3)
	cat.try_grab()
	print("[autotest] snow mitten carrying=", cat.carrying == k.mitten)
	cat.global_position = Vector3(1, 0.1, 2)
	await _wait(0.3)
	print("[autotest] snow mitten done=", main.done.has("mitten"))
	cat.drop()
	await _shot("s07_after_tasks")
	# 7. Nap by the fire.
	await _wait(0.5)
	cat.global_position = main.nap_spot.global_position + Vector3(0, 0.3, 0)
	await _wait(3.5)
	print("[autotest] snow done=", main.done.keys())
	Save.wipe()
	print("[autotest] snow won=", main.won)

# ---------------------------------------------------------------- train station

func _station_run() -> void:
	var k: Node = main.place
	var cam: Node3D = main.cam
	var cat: CharacterBody3D = main.cat
	await _wait(1.0)
	await _shot("t00_start")
	if shots_dir != "":
		var views := [["t01_engine", Vector3(7.0, 0, -1.0), 0.0], ["t02_wagon", Vector3(-3.0, 0, -1.0), 0.0], ["t03_kiosk", Vector3(-7.0, 0, 4.0), -0.4], ["t04_suitcases", Vector3(2.0, 0, 4.0), 0.0], ["t05_basket", Vector3(6.0, 0, 10.0), 0.0]]
		for v in views:
			cat.global_position = v[1]
			cam.global_position = v[1]
			cam.yaw = v[2]
			await _wait(0.7)
			await _shot(v[0])
		cat.global_position = Vector3(0, 0.1, 4)
		cam.global_position = cat.global_position
		cam.yaw = 0.0
		cam.snap_zoom(22.0)
		cam.pitch = -0.85
		await _wait(0.8)
		await _shot("t06_overview")
		cam.snap_zoom(7.5)
		cam.pitch = -0.68
	if not autotest:
		return
	Save.wipe()
	# 1. Whistle: bat the cord by the engine's step.
	cat.global_position = Vector3(k.cord.global_position.x, 0.1, k.cord.global_position.z + 0.9)
	cat.rotation.y = 0.0
	cat.velocity = Vector3.ZERO
	await _wait(0.3)
	cat.try_grab()
	await _wait(0.8)
	print("[autotest] station whistle done=", main.done.has("whistle"))
	# 2. Tickets: bat the rack.
	cat.global_position = Vector3(k.rack.global_position.x, 0.1, k.rack.global_position.z + 0.8)
	cat.rotation.y = 0.0
	cat.velocity = Vector3.ZERO
	await _wait(0.3)
	cat.try_grab()
	await _wait(0.8)
	print("[autotest] station tickets done=", main.done.has("tickets"))
	# 3. Wagon: up the step and aboard.
	cat.global_position = k.wagon_area.global_position + Vector3(0.5, 0.0, 0)
	cat.velocity = Vector3.ZERO
	await _wait(0.6)
	print("[autotest] station wagon done=", main.done.has("wagon"))
	cat.global_position = Vector3(0, 0.1, 3.5)
	await _wait(0.3)
	# 4. Suitcases: shove the top one.
	var top: RigidBody3D = k.suitcases[k.suitcases.size() - 1]
	top.sleeping = false
	top.apply_central_impulse(Vector3(1.6, 0.6, 0.4) * top.mass)
	await _wait(2.0)
	print("[autotest] station suitcases done=", main.done.has("suitcases"))
	# 5. Trolley: push it along.
	k.trolley.sleeping = false
	k.trolley.apply_central_impulse(Vector3(-4.0, 0, 0) * k.trolley.mass)
	await _wait(2.5)
	print("[autotest] station trolley done=", main.done.has("trolley"), " moved=", snappedf(k.trolley.global_position.distance_to(k.trolley.get_meta("home_pos")), 0.1))
	# 6. Flag: grab it off the crate and run.
	cat.global_position = Vector3(k.flag.global_position.x, 0.1, k.flag.global_position.z + 0.75)
	cat.rotation.y = 0.0
	cat.velocity = Vector3.ZERO
	await _wait(0.3)
	cat.try_grab()
	print("[autotest] station flag carrying=", cat.carrying == k.flag)
	cat.global_position = Vector3(1, 0.1, 5)
	await _wait(0.3)
	print("[autotest] station flag done=", main.done.has("flag"))
	cat.drop()
	await _shot("t07_after_tasks")
	# 7. Nap in the station cat's basket.
	await _wait(0.5)
	cat.global_position = main.nap_spot.global_position + Vector3(0, 0.3, 0)
	await _wait(3.5)
	print("[autotest] station done=", main.done.keys())
	Save.wipe()
	print("[autotest] station won=", main.won)

# ---------------------------------------------------------------- toy shop

func _toyshop_run() -> void:
	var k: Node = main.place
	var cam: Node3D = main.cam
	var cat: CharacterBody3D = main.cat
	await _wait(1.0)
	await _shot("y00_start")
	if shots_dir != "":
		var views := [["y01_counter", Vector3(-1.5, 0, -3.5), 0.0], ["y02_pit", Vector3(-5.5, 0, -1.0), 0.0], ["y03_horse", Vector3(5.5, 0, -0.5), 0.0], ["y04_musicbox", Vector3(-5.5, 0, 4.5), 0.0], ["y05_corner", Vector3(6.0, 0, 10.0), 0.0]]
		for v in views:
			cat.global_position = v[1]
			cam.global_position = v[1]
			cam.yaw = v[2]
			await _wait(0.7)
			await _shot(v[0])
		cat.global_position = Vector3(0, 0.1, 4)
		cam.global_position = cat.global_position
		cam.yaw = 0.0
		cam.snap_zoom(22.0)
		cam.pitch = -0.85
		await _wait(0.8)
		await _shot("y06_overview")
		cam.snap_zoom(7.5)
		cam.pitch = -0.68
	if not autotest:
		return
	Save.wipe()
	# 1. Robot: bat its key.
	cat.global_position = Vector3(k.robot.global_position.x, 0.1, k.robot.global_position.z - 0.9)
	cat.rotation.y = PI
	cat.velocity = Vector3.ZERO
	await _wait(0.3)
	cat.try_grab()
	await _wait(1.0)
	print("[autotest] toyshop robot done=", main.done.has("robot"))
	# 2. Music box.
	cat.global_position = Vector3(k.music_box.global_position.x, 0.1, k.music_box.global_position.z + 0.9)
	cat.rotation.y = 0.0
	cat.velocity = Vector3.ZERO
	await _wait(0.3)
	cat.try_grab()
	await _wait(1.0)
	print("[autotest] toyshop musicbox done=", main.done.has("musicbox"))
	# 3. Spinning top.
	cat.global_position = Vector3(k.top.global_position.x, 0.1, k.top.global_position.z + 1.0)
	cat.rotation.y = 0.0
	cat.velocity = Vector3.ZERO
	await _wait(0.3)
	cat.try_grab()
	await _wait(1.0)
	print("[autotest] toyshop spintop done=", main.done.has("spintop"))
	# 4. Rocking horse: hop on the saddle.
	cat.global_position = k.horse.global_position + Vector3(0, 1.1, 0)
	cat.velocity = Vector3.ZERO
	await _wait(0.6)
	print("[autotest] toyshop horse done=", main.done.has("horse"))
	# 5. Ball pit: in we go.
	cat.global_position = k.PIT + Vector3(0.3, 0.6, 0.3)
	cat.velocity = Vector3.ZERO
	await _wait(0.8)
	print("[autotest] toyshop ballpit done=", main.done.has("ballpit"))
	# 6. Teddy: grab it off the table and run.
	cat.global_position = Vector3(k.teddy.global_position.x, 0.1, k.teddy.global_position.z + 0.75)
	cat.rotation.y = 0.0
	cat.velocity = Vector3.ZERO
	await _wait(0.3)
	cat.try_grab()
	print("[autotest] toyshop teddy carrying=", cat.carrying == k.teddy)
	cat.global_position = Vector3(0, 0.1, 3)
	await _wait(0.3)
	print("[autotest] toyshop teddy done=", main.done.has("teddy"))
	cat.drop()
	await _shot("y07_after_tasks")
	# 7. Nap on the big cushion.
	await _wait(0.5)
	cat.global_position = main.nap_spot.global_position + Vector3(0, 0.3, 0)
	await _wait(3.5)
	print("[autotest] toyshop done=", main.done.keys())
	Save.wipe()
	print("[autotest] toyshop won=", main.won)

# ---------------------------------------------------------------- fairground

func _fair_run() -> void:
	var k: Node = main.place
	var cam: Node3D = main.cam
	var cat: CharacterBody3D = main.cat
	await _wait(1.0)
	await _shot("r00_start")
	if shots_dir != "":
		var views := [["r01_carousel", Vector3(-4.0, 0, 2.0), 0.0], ["r02_wheel", Vector3(4.5, 0, -3.0), 0.0], ["r03_shy", Vector3(5.5, 0, 2.0), 0.0], ["r04_rink", Vector3(4.5, 0, 9.5), 0.0], ["r05_cart", Vector3(-5.0, 0, 9.5), 0.0]]
		for v in views:
			cat.global_position = v[1]
			cam.global_position = v[1]
			cam.yaw = v[2]
			await _wait(0.7)
			await _shot(v[0])
		cat.global_position = Vector3(0, 0.1, 4)
		cam.global_position = cat.global_position
		cam.yaw = 0.0
		cam.snap_zoom(22.0)
		cam.pitch = -0.85
		await _wait(0.8)
		await _shot("r06_overview")
		cam.snap_zoom(7.5)
		cam.pitch = -0.68
	if not autotest:
		return
	Save.wipe()
	# 1. Strongman: bat the pad.
	cat.global_position = Vector3(k.pad.global_position.x, 0.1, k.pad.global_position.z + 0.8)
	cat.rotation.y = 0.0
	cat.velocity = Vector3.ZERO
	await _wait(0.3)
	cat.try_grab()
	await _wait(1.2)
	print("[autotest] fair strongman done=", main.done.has("strongman"))
	# 2. Big wheel: meow at it.
	cat.global_position = k.WHEEL + Vector3(0, 0.1, 3.0)
	await _wait(0.3)
	cat.meow()
	await _wait(0.5)
	print("[autotest] fair wheel done=", main.done.has("wheel"), " lit=", k._lit)
	# 3. Carousel: jump on (and ride round a little).
	cat.global_position = k.CAROUSEL + Vector3(1.5, 0.6, 1.5)
	cat.velocity = Vector3.ZERO
	await _wait(1.5)
	print("[autotest] fair carousel done=", main.done.has("carousel"), " still_on=", Vector2(cat.global_position.x - k.CAROUSEL.x, cat.global_position.z - k.CAROUSEL.z).length() < 3.0)
	cat.global_position = Vector3(0, 0.1, 3)
	await _wait(0.3)
	# 4. Coconut: knock one off.
	var cn: RigidBody3D = k.coconuts[1]
	cn.sleeping = false
	cn.apply_central_impulse(Vector3(0.3, 0.4, -1.5) * cn.mass)
	await _wait(1.5)
	print("[autotest] fair coconut done=", main.done.has("coconut"))
	# 5. Bumper car: give it a shove.
	k.bumper.sleeping = false
	k.bumper.apply_central_impulse(Vector3(3.5, 0, 2.0) * k.bumper.mass)
	await _wait(2.5)
	print("[autotest] fair bumper done=", main.done.has("bumper"))
	# 6. Candyfloss: grab it off the stand and run.
	cat.global_position = Vector3(k.candyfloss.global_position.x, 0.1, k.candyfloss.global_position.z + 0.75)
	cat.rotation.y = 0.0
	cat.velocity = Vector3.ZERO
	await _wait(0.3)
	cat.try_grab()
	print("[autotest] fair candyfloss carrying=", cat.carrying == k.candyfloss)
	cat.global_position = Vector3(0, 0.1, 3)
	await _wait(0.3)
	print("[autotest] fair candyfloss done=", main.done.has("candyfloss"))
	cat.drop()
	await _shot("r07_after_tasks")
	# 7. Nap by the deckchair.
	await _wait(0.5)
	cat.global_position = main.nap_spot.global_position + Vector3(0, 0.3, 0)
	await _wait(3.5)
	print("[autotest] fair done=", main.done.keys())
	Save.wipe()
	print("[autotest] fair won=", main.won)

# ---------------------------------------------------------------- campsite

func _camp_run() -> void:
	var k: Node = main.place
	var cam: Node3D = main.cam
	var cat: CharacterBody3D = main.cat
	await _wait(1.0)
	await _shot("k00_start")
	if shots_dir != "":
		var views := [["k01_fire", Vector3(0.0, 0, 3.0), 0.0], ["k02_tent", Vector3(-5.0, 0, 2.5), 0.0], ["k03_canoe", Vector3(3.5, 0, -1.5), 0.0], ["k04_owl", Vector3(7.0, 0, 2.0), 0.0], ["k05_hammock", Vector3(7.0, 0, 11.0), 0.0]]
		for v in views:
			cat.global_position = v[1]
			cam.global_position = v[1]
			cam.yaw = v[2]
			await _wait(0.7)
			await _shot(v[0])
		cat.global_position = Vector3(0, 0.1, 4)
		cam.global_position = cat.global_position
		cam.yaw = 0.0
		cam.snap_zoom(22.0)
		cam.pitch = -0.85
		await _wait(0.8)
		await _shot("k06_overview")
		cam.snap_zoom(7.5)
		cam.pitch = -0.68
	if not autotest:
		return
	Save.wipe()
	# 1. Owl: meow under the tree.
	cat.global_position = k.OWL_TREE + Vector3(-1.5, 0.1, 2.0)
	await _wait(0.3)
	cat.meow()
	await _wait(0.5)
	print("[autotest] camp owl done=", main.done.has("owl"))
	# 2. Lantern: bat it.
	cat.global_position = Vector3(k.lantern.global_position.x, 0.1, k.lantern.global_position.z + 0.9)
	cat.rotation.y = 0.0
	cat.velocity = Vector3.ZERO
	await _wait(0.3)
	cat.try_grab()
	await _wait(0.8)
	print("[autotest] camp lantern done=", main.done.has("lantern"))
	# 3. Tent: walk inside.
	cat.global_position = k.tent_area.global_position + Vector3(0, 0.1, -0.2)
	cat.velocity = Vector3.ZERO
	await _wait(0.6)
	print("[autotest] camp tent done=", main.done.has("tent"))
	# 4. Canoe: hop in.
	cat.global_position = k.canoe_area.global_position + Vector3(0, 0.4, 0)
	cat.velocity = Vector3.ZERO
	await _wait(0.6)
	print("[autotest] camp canoe done=", main.done.has("canoe"))
	cat.global_position = Vector3(0, 0.1, 5)
	await _wait(0.3)
	# 5. Firewood: knock the pile over.
	for l in k.logs:
		l.sleeping = false
		l.apply_central_impulse(Vector3(randf_range(-0.8, 0.8), 0.6, 3.5) * l.mass)
	await _wait(2.0)
	print("[autotest] camp firewood done=", main.done.has("firewood"))
	# 6. Marshmallow: grab it off the bench and run.
	cat.global_position = Vector3(k.marshmallow.global_position.x, 0.1, k.marshmallow.global_position.z + 0.75)
	cat.rotation.y = 0.0
	cat.velocity = Vector3.ZERO
	await _wait(0.3)
	cat.try_grab()
	print("[autotest] camp marshmallow carrying=", cat.carrying == k.marshmallow)
	cat.global_position = Vector3(0, 0.1, 5)
	await _wait(0.3)
	print("[autotest] camp marshmallow done=", main.done.has("marshmallow"))
	cat.drop()
	await _shot("k07_after_tasks")
	# 7. Nap in the hammock.
	await _wait(0.5)
	cat.global_position = main.nap_spot.global_position + Vector3(0, 0.3, 0)
	await _wait(3.5)
	print("[autotest] camp done=", main.done.keys())
	Save.wipe()
	print("[autotest] camp won=", main.won)

# ---------------------------------------------------------------- LAN play (two instances)

func _net_run() -> void:
	var cat: CharacterBody3D = main.cat
	if nettest == "host":
		print("[nettest] host started=", Net.host())
		await _wait(0.5)
		main.hud._begin(0, false, main.area)
		var t := 0.0
		while Net.players.is_empty() and t < 25.0:
			await _wait(0.25)
			t += 0.25
		print("[nettest] host sees players=", Net.players.size())
		await _wait(2.0)
		var p: Node3D = main.puppets.values()[0] if not main.puppets.is_empty() else null
		var p0 := p.global_position if p else Vector3.ZERO
		main.complete(main.TASKS[0])
		var p0n: RigidBody3D = main.net_props[0]
		p0n.freeze = true
		p0n.global_position = Vector3(0, 0.3, 6)
		var pi := _nearest_prop(Vector3(3, 0.35, 5))
		var home1: Vector3 = main.net_props[pi].global_position
		var grabbed_ok := false
		for k in 16:
			await _wait(0.25)
			if main.net_props[2].has_meta("held_by"):
				grabbed_ok = true
		await _wait(3.0)
		print("[nettest] host friend_push_moved=", main.net_props[pi].global_position.distance_to(home1) > 0.2, " still_low=", main.net_props[pi].global_position.y < 2.0, " friend_grab_seen=", grabbed_ok, " dropped_back=", main.net_props[2].get_parent() == main.world)
		print("[nettest] host puppets=", main.puppets.size(), " puppet_moved=", p != null and p.global_position.distance_to(p0) > 1.0, " tagged=", p != null and p.has_node("FriendTag"))
		print("[nettest] host done=", main.done.keys())
		if main.area != "town":
			await _wait(8.0)
			return
		# Chase: the friend grabs the fish seller's fish; the seller should take it back.
		var fish: RigidBody3D = main.fish_seller.guarded[0]
		var chased := false
		for k in 40:
			await _wait(0.25)
			if main.fish_seller.cat != main.cat:
				chased = true
		await _wait(2.0)
		print("[nettest] host pigeons_flew_from_friend=", main.pigeons.flying)
		print("[nettest] host seller_chased_friend=", chased, " fish_back_with_seller=", fish.get_parent() == main.fish_seller.hands or fish.global_position.distance_to(fish.get_meta("home_pos")) < 0.5)
		await _wait(1.0)
	else:
		if not Net.active():
			Net.listen()
			await _wait(3.0)
			print("[nettest] client heard hosts=", Net.hosts.size())
			Net.stop_listening()
			print("[nettest] client join=", Net.join("127.0.0.1"))
		var t := 0.0
		while not main.playing and t < 20.0:
			await _wait(0.25)
			t += 0.25
		if not main.playing:
			# Moving to the host's place: this test carries on in the rebuilt world.
			await get_tree().create_timer(60.0).timeout
		print("[nettest] client playing=", main.playing, " area=", main.area)
		await _wait(1.0)
		cat = main.cat
		cat.global_position = Vector3(-3, 0.1, 9)
		await _wait(0.5)
		cat.global_position = Vector3(-6, 0.1, 10)
		await _wait(1.0)
		main.complete(main.TASKS[1])
		await _wait(1.5)
		print("[nettest] client following=", main._net_following, " prop_mirrored=", main.net_props[0].global_position.distance_to(Vector3(0, 0.3, 6)) < 0.15, " npcs_puppets=", main.net_npcs.all(func(n): return n.puppet))
		var pi := _nearest_prop(Vector3(3, 0.35, 5))
		Net.push_prop(pi, Vector3(0, 0.1, 3.0) * main.net_props[pi].mass)
		Net.grab_prop(2)
		cat.global_position = Vector3(0, 0.1, 12)
		await _wait(1.5)
		Net.drop_prop(2, Vector3(1, 0.8, 7), Vector3.ZERO)
		await _wait(3.0)
		print("[nettest] client puppets=", main.puppets.size(), " done=", main.done.keys())
		await _wait(2.0)
		if main.area != "town":
			await _wait(3.0)
			return
		var seller: Node3D = main.fish_seller
		var fish: RigidBody3D = seller.guarded[0]
		cat.global_position = seller.global_position - seller.global_transform.basis.z * 1.8 + Vector3(0, 0.1, 0)
		Net.grab_prop(fish.get_meta("net_idx"))
		var hopped := false
		for k in 30:
			await _wait(0.2)
			if cat.velocity.y > 3.0:
				hopped = true
		print("[nettest] client got_shooed=", hopped)
		if main.area == "town":
			main.pigeons.scatter()  # the host's pigeons should take off too
		await _wait(2.0)

func _nearest_prop(at: Vector3) -> int:
	var best := 0
	for i in main.net_props.size():
		if main.net_props[i].global_position.distance_to(at) < main.net_props[best].global_position.distance_to(at):
			best = i
	return best
