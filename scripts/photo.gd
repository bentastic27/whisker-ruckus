extends Node
## Photo mode: the world freezes, a free camera floats around the cat, and the camera
## button snaps a picture (with an optional fun frame) into Pictures/Whisker Ruckus.
## Opened from the pause book or with F / right-stick click.

const Icon := preload("res://scripts/icon.gd")
const FRAMES := ["", "paws", "stars", "hearts"]
const MAX_DIST := 14.0

## Dev runs save here instead of the real Pictures folder.
static var dir_override := ""

var main: Node
var active := false
var cam: Camera3D
var yaw := 0.0
var pitch := 0.0
var frame := 0
var last_path := ""
var _layer: CanvasLayer
var _ui: Control
var _frame_art: Control
var _flash: ColorRect
var _busy := false
var _help: Label

func setup(m: Node) -> void:
	main = m
	process_mode = Node.PROCESS_MODE_ALWAYS
	_layer = CanvasLayer.new()
	_layer.layer = 6
	_layer.visible = false
	add_child(_layer)
	_frame_art = Control.new()
	_frame_art.set_anchors_preset(Control.PRESET_FULL_RECT)
	_frame_art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frame_art.draw.connect(_draw_frame)
	_layer.add_child(_frame_art)
	_ui = Control.new()
	_ui.set_anchors_preset(Control.PRESET_FULL_RECT)
	_ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_layer.add_child(_ui)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 30)
	row.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	row.grow_horizontal = Control.GROW_DIRECTION_BOTH
	row.grow_vertical = Control.GROW_DIRECTION_BEGIN
	row.offset_bottom = -44
	_ui.add_child(row)
	var back: Button = main.hud._icon_button("play", 100.0)
	back.tooltip_text = "Back to playing"
	back.pressed.connect(leave)
	row.add_child(back)
	var snap_b: Button = main.hud._icon_button("camera", 140.0)
	snap_b.tooltip_text = "Snap a picture"
	snap_b.pressed.connect(snap)
	row.add_child(snap_b)
	var frame_b: Button = main.hud._icon_button("frame", 100.0)
	frame_b.tooltip_text = "Change the frame"
	frame_b.pressed.connect(next_frame)
	row.add_child(frame_b)
	var help := Label.new()
	_help = help
	help.add_theme_font_size_override("font_size", 18)
	help.add_theme_color_override("font_outline_color", Color(0.2, 0.1, 0.3))
	help.add_theme_constant_override("outline_size", 6)
	help.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	help.grow_horizontal = Control.GROW_DIRECTION_BOTH
	help.offset_bottom = -12
	help.offset_top = -38
	_ui.add_child(help)
	_flash = ColorRect.new()
	_flash.color = Color(1, 1, 1, 0)
	_flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_layer.add_child(_flash)

func enter() -> void:
	if active:
		return
	active = true
	get_tree().paused = true
	var src: Camera3D = main.cam.camera
	cam = Camera3D.new()
	cam.fov = src.fov
	main.add_child(cam)
	cam.global_transform = src.global_transform
	var e := cam.global_basis.get_euler()
	pitch = e.x
	yaw = e.y
	cam.current = true
	main.hud.visible = false
	var C := preload("res://scripts/controls.gd")
	var first := func(a: String) -> String: return C.key_label(a).split(" / ")[0]
	_help.text = "Fly: WASD / stick    Look: right stick / right-drag    Up/Down: %s / %s    Snap: %s / %s    Frame: %s    Back: Esc" % [first.call("jump"), first.call("meow"), first.call("grab"), C.pad_label("grab").split(" / ")[0], first.call("notepad")]
	_layer.visible = true
	_ui.visible = true
	Sfx.play("page", 1.2, -6.0)

func leave() -> void:
	if not active or _busy:
		return
	active = false
	_layer.visible = false
	main.cam.camera.current = true
	if is_instance_valid(cam):
		cam.queue_free()
	cam = null
	main.hud.visible = true
	get_tree().paused = false

func next_frame() -> void:
	frame = (frame + 1) % FRAMES.size()
	_frame_art.queue_redraw()
	Sfx.play("pop", 1.2)

func _unhandled_input(e: InputEvent) -> void:
	if not active:
		return
	if e is InputEventMouseMotion and (e.button_mask & MOUSE_BUTTON_MASK_RIGHT):
		yaw -= e.relative.x * 0.005
		pitch = clamp(pitch - e.relative.y * 0.004, -1.4, 1.2)
	elif e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		cam.fov = clamp(cam.fov + (-3.0 if e.button_index == MOUSE_BUTTON_WHEEL_UP else 3.0), 30.0, 85.0)
	elif e.is_action_pressed("grab"):
		snap()
	elif e.is_action_pressed("notepad"):
		next_frame()
	elif e.is_action_pressed("pause") or e.is_action_pressed("photo"):
		leave()
	else:
		return
	get_viewport().set_input_as_handled()

func _process(delta: float) -> void:
	if not active or not is_instance_valid(cam):
		return
	yaw -= Input.get_axis("cam_left", "cam_right") * 2.0 * delta
	pitch = clamp(pitch - Input.get_axis("cam_up", "cam_down") * 1.4 * delta, -1.4, 1.2)
	var mv := Input.get_vector("move_left", "move_right", "move_fwd", "move_back")
	var dir := Basis(Vector3.UP, yaw) * Vector3(mv.x, 0, mv.y)
	var up := 0.0
	if Input.is_action_pressed("jump"):
		up += 1.0
	if Input.is_action_pressed("meow"):
		up -= 1.0
	var p := cam.global_position + (dir + Vector3(0, up, 0)) * 4.0 * delta
	# Stay near the cat and above the ground, so nobody gets lost.
	var c: Vector3 = main.cat.global_position
	var off := p - c
	if off.length() > MAX_DIST:
		p = c + off.normalized() * MAX_DIST
	p.y = clamp(p.y, 0.3, 12.0)
	cam.global_position = p
	cam.global_rotation = Vector3(pitch, yaw, 0)

static func photo_dir() -> String:
	if dir_override != "":
		return dir_override
	var pics := OS.get_system_dir(OS.SYSTEM_DIR_PICTURES)
	if pics == "":
		return ProjectSettings.globalize_path("user://photos")
	return pics.path_join("Whisker Ruckus")

## Hides the buttons, grabs the frame (with the fun border if one is picked), saves it as
## a PNG, then flashes and shows a little instant-photo of it.
func snap() -> void:
	if not active or _busy:
		return
	_busy = true
	_ui.visible = false
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	_ui.visible = true
	var dir := photo_dir()
	DirAccess.make_dir_recursive_absolute(dir)
	var stamp := Time.get_datetime_string_from_system().replace(":", "-").replace("T", "_")
	last_path = dir.path_join("ruckus_%s_%03d.png" % [stamp, randi() % 1000])
	var err := img.save_png(last_path)
	if err != OK:
		# Fall back to the game's own folder if Pictures isn't writable.
		var fb := ProjectSettings.globalize_path("user://photos")
		DirAccess.make_dir_recursive_absolute(fb)
		last_path = fb.path_join(last_path.get_file())
		img.save_png(last_path)
	print("photo saved ", last_path)
	Sfx.play("shutter")
	_flash.color.a = 0.9
	var tw := create_tween()
	tw.tween_property(_flash, "color:a", 0.0, 0.35)
	_polaroid(img)
	_busy = false

func _polaroid(img: Image) -> void:
	var small := img.duplicate() as Image
	small.resize(240, 135, Image.INTERPOLATE_BILINEAR)
	var card := Panel.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(1, 0.99, 0.95)
	sb.set_corner_radius_all(6)
	sb.shadow_color = Color(0, 0, 0, 0.35)
	sb.shadow_size = 8
	card.add_theme_stylebox_override("panel", sb)
	card.size = Vector2(264, 190)
	card.pivot_offset = card.size / 2.0
	var tr := TextureRect.new()
	tr.texture = ImageTexture.create_from_image(small)
	tr.position = Vector2(12, 12)
	tr.size = Vector2(240, 135)
	card.add_child(tr)
	_ui.add_child(card)
	var vs := get_viewport().get_visible_rect().size
	card.position = Vector2(vs.x + 20, vs.y - 330)
	card.rotation = 0.3
	var tw := create_tween()
	tw.tween_property(card, "position:x", vs.x - 300, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(card, "rotation", -0.08, 0.35)
	tw.tween_interval(2.2)
	tw.tween_property(card, "modulate:a", 0.0, 0.5)
	tw.tween_callback(card.queue_free)

# ------------------------------------------------------------ frames

func _draw_frame() -> void:
	var kind: String = FRAMES[frame]
	if kind == "":
		return
	var c := _frame_art
	var s := c.size
	var band := 46.0
	var col := {"paws": Color(1.0, 0.75, 0.35), "stars": Color(0.35, 0.45, 0.95), "hearts": Color(1.0, 0.55, 0.7)}[kind] as Color
	c.draw_rect(Rect2(0, 0, s.x, band), col)
	c.draw_rect(Rect2(0, s.y - band, s.x, band), col)
	c.draw_rect(Rect2(0, 0, band, s.y), col)
	c.draw_rect(Rect2(s.x - band, 0, band, s.y), col)
	c.draw_rect(Rect2(band, band, s.x - band * 2, s.y - band * 2), Color(1, 1, 1, 0.9), false, 5.0)
	var light := col.lightened(0.55)
	var pts: Array[Vector2] = []
	var step := 70.0
	var x := band * 0.5
	while x < s.x:
		pts.append(Vector2(x, band * 0.5))
		pts.append(Vector2(x, s.y - band * 0.5))
		x += step
	var y := band * 0.5 + step
	while y < s.y - band:
		pts.append(Vector2(band * 0.5, y))
		pts.append(Vector2(s.x - band * 0.5, y))
		y += step
	var i := 0
	for p in pts:
		var r := 13.0 if i % 2 == 0 else 10.0
		match kind:
			"paws": _paw(c, p, r, light)
			"stars": _star(c, p, r, Color(1.0, 0.9, 0.35))
			"hearts": _heart(c, p, r, light)
		i += 1

func _paw(c: Control, p: Vector2, r: float, col: Color) -> void:
	c.draw_circle(p + Vector2(0, r * 0.35), r * 0.6, col)
	for k in 4:
		var a := -PI * 0.5 + (k - 1.5) * 0.55
		c.draw_circle(p + Vector2(cos(a), sin(a)) * r * 0.75, r * 0.26, col)

func _star(c: Control, p: Vector2, r: float, col: Color) -> void:
	var poly := PackedVector2Array()
	for k in 10:
		var a := -PI * 0.5 + k * PI / 5.0
		var rr := r if k % 2 == 0 else r * 0.45
		poly.append(p + Vector2(cos(a), sin(a)) * rr)
	c.draw_colored_polygon(poly, col)

func _heart(c: Control, p: Vector2, r: float, col: Color) -> void:
	c.draw_circle(p + Vector2(-r * 0.38, -r * 0.2), r * 0.45, col)
	c.draw_circle(p + Vector2(r * 0.38, -r * 0.2), r * 0.45, col)
	c.draw_colored_polygon(PackedVector2Array([p + Vector2(-r * 0.82, -r * 0.05), p + Vector2(r * 0.82, -r * 0.05), p + Vector2(0, r * 0.8)]), col)
