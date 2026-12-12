extends Node
## Developer helper, only active with command-line user args:
##   godot --path . -- --shots=/tmp/shots     saves screenshots from a few viewpoints
##   godot --path . -- --autotest              plays through every task by script and prints results

var main: Node
var shots_dir := ""
var autotest := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shots="):
			shots_dir = a.substr(8)
		elif a == "--autotest":
			autotest = true
	if shots_dir == "" and not autotest:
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
	await _wait(0.8)
	await _shot("00_start")
	main.hud._begin(0)
	await _wait(1.0)
	await _shot("01_play")
	main.hud.toggle_notepad()
	await _wait(0.3)
	await _shot("01b_notepad")
	main.hud.toggle_notepad()
	if shots_dir != "":
		var cam: Node3D = main.cam
		var views := [["02_fish", Vector3(-6, 0, -1.5), PI * 0.1], ["03_cans", Vector3(5, 0, -2), -0.3], ["04_ledge", Vector3(9.5, 0, -10.5), 0.6], ["05_painter", Vector3(-6, 0, 5), -1.4], ["05b_chickens", Vector3(8.5, 0, 5.5), -0.4], ["05c_portrait", Vector3(1, 0, 8), PI], ["06_overview", Vector3(0, 0, 4), 0.0]]
		for v in views:
			main.cat.global_position = v[1]
			cam.global_position = v[1]
			cam.yaw = v[2]
			if v[0] == "05c_portrait":
				main.cat.rotation.y = 0.0
				cam.arm.spring_length = 2.6
				cam.pitch = -0.25
			elif v[0] == "06_overview":
				cam.arm.spring_length = 16.0
				cam.pitch = -0.7
			await _wait(0.6)
			await _shot(v[0])
		cam.arm.spring_length = 5.0
		cam.pitch = -0.42
	if autotest:
		await _autotest()
	if shots_dir != "":
		await _shot("09_end")
	get_tree().quit()

func _report(label: String) -> void:
	print("[autotest] ", label, " done=", main.done.keys())

func _autotest() -> void:
	var cat: CharacterBody3D = main.cat
	# 1. Cans: walk into the tower.
	cat.global_position = main.cans[0].get_meta("home_pos") + Vector3(0, 0, 2.0)
	main.cam.yaw = 0.0
	await _wait(0.2)
	Input.action_press("move_fwd")
	await _wait(1.0)
	Input.action_release("move_fwd")
	await _shot("07_cans_hit")
	await _wait(1.5)
	_report("cans")
	# 2. Bell: poke the bike.
	cat.global_position = Vector3(-5.5, 0.1, 10.6)
	await _wait(0.3)
	cat.try_grab()
	await _wait(0.5)
	_report("bell")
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
	print("[autotest] won=", main.won)
