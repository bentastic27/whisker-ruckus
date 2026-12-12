extends CanvasLayer
## On-screen picture list of mischief, plus the start, pause and win screens.

const Icon := preload("res://scripts/icon.gd")

var main: Node
var icons := {}
var bar: HBoxContainer
var start_panel: Control
var pause_panel: Control
var win_panel: Control
var help: Label

func build(tasks: Array) -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var top := MarginContainer.new()
	top.set_anchors_preset(Control.PRESET_TOP_WIDE)
	for side in ["left", "top", "right"]:
		top.add_theme_constant_override("margin_" + side, 16)
	add_child(top)
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.2, 0.15, 0.3, 0.55)
	sb.set_corner_radius_all(20)
	sb.set_content_margin_all(8)
	panel.add_theme_stylebox_override("panel", sb)
	top.add_child(panel)
	bar = HBoxContainer.new()
	bar.add_theme_constant_override("separation", 8)
	panel.add_child(bar)
	for t in tasks:
		var ic := Icon.new(t)
		ic.custom_minimum_size = Vector2(72, 72)
		if t == "nap":
			ic.modulate = Color(1, 1, 1, 0.3)
		bar.add_child(ic)
		icons[t] = ic
	top.visible = false
	top.name = "Top"
	help = Label.new()
	help.text = "Move: WASD / arrows / stick    Jump: Space / A    Grab: E / X    Meow: Q / Y    Camera: Z C / right stick / right-drag    Pause: Esc"
	help.add_theme_font_size_override("font_size", 16)
	help.add_theme_color_override("font_outline_color", Color(0.1, 0.05, 0.15))
	help.add_theme_constant_override("outline_size", 6)
	help.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	help.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	help.grow_horizontal = Control.GROW_DIRECTION_BOTH
	help.grow_vertical = Control.GROW_DIRECTION_BEGIN
	help.position.y -= 12
	help.visible = false
	add_child(help)

func _overlay() -> Control:
	var c := ColorRect.new()
	c.color = Color(0.15, 0.1, 0.25, 0.6)
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(c)
	return c

func _title(parent: Control, text: String, size := 72) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", Color(1.0, 0.85, 0.35))
	l.add_theme_color_override("font_outline_color", Color(0.3, 0.15, 0.35))
	l.add_theme_constant_override("outline_size", 18)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	parent.add_child(l)
	return l

func _icon_button(kind: String, size := 130.0) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(size, size)
	b.flat = true
	var focus := StyleBoxFlat.new()
	focus.bg_color = Color(1, 0.85, 0.2, 0.0)
	focus.border_color = Color(1, 0.85, 0.2)
	focus.set_border_width_all(6)
	focus.set_corner_radius_all(int(size / 2))
	b.add_theme_stylebox_override("focus", focus)
	var ic := Icon.new(kind)
	ic.set_anchors_preset(Control.PRESET_FULL_RECT)
	ic.offset_left = 8
	ic.offset_top = 8
	ic.offset_right = -8
	ic.offset_bottom = -8
	ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(ic)
	b.mouse_entered.connect(b.grab_focus)
	b.focus_entered.connect(func(): Sfx.play("pop", 1.4, -8.0))
	return b

func _center_box(parent: Control) -> VBoxContainer:
	var cc := CenterContainer.new()
	cc.set_anchors_preset(Control.PRESET_FULL_RECT)
	parent.add_child(cc)
	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 28)
	cc.add_child(v)
	return v

# ------------------------------------------------------------ start

func show_start(colors: Array) -> void:
	start_panel = _overlay()
	var v := _center_box(start_panel)
	_title(v, "Whisker Ruckus", 84)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 24)
	v.add_child(row)
	var first: Button = null
	for i in colors.size():
		var b := _icon_button("cat", 150)
		var ic: Control = b.get_child(0)
		ic.tint = colors[i][0]
		ic.tint2 = colors[i][1]
		var idx := i
		b.pressed.connect(func(): _begin(idx))
		row.add_child(b)
		if first == null:
			first = b
	var hint := Label.new()
	hint.text = "Pick your cat!"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size", 28)
	v.add_child(hint)
	first.call_deferred("grab_focus")

func _begin(idx: int) -> void:
	start_panel.queue_free()
	get_node("Top").visible = true
	help.visible = true
	get_tree().create_timer(25.0).timeout.connect(func():
		var tw := help.create_tween()
		tw.tween_property(help, "modulate:a", 0.0, 2.0))
	main.start_game(idx)

# ------------------------------------------------------------ tasks

func mark_done(id: String) -> void:
	var ic: Control = icons.get(id)
	if ic == null:
		return
	ic.set_done(true)
	var tw := ic.create_tween()
	tw.tween_property(ic, "scale", Vector2(1.5, 1.5), 0.15).set_trans(Tween.TRANS_BACK)
	tw.tween_property(ic, "scale", Vector2.ONE, 0.25)
	# A big copy of the icon pops up in the middle of the screen.
	var big := Icon.new(id)
	big.done = true
	big.custom_minimum_size = Vector2(200, 200)
	big.size = Vector2(200, 200)
	big.pivot_offset = Vector2(100, 100)
	big.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(big)
	var vp := get_viewport().get_visible_rect().size
	big.position = vp / 2.0 - Vector2(100, 160)
	big.scale = Vector2(0.2, 0.2)
	var t2 := big.create_tween()
	t2.tween_property(big, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK)
	t2.tween_interval(0.7)
	t2.tween_property(big, "modulate:a", 0.0, 0.4)
	t2.tween_callback(big.queue_free)

func unlock_nap() -> void:
	var ic: Control = icons["nap"]
	ic.modulate = Color.WHITE
	ic.highlight = true
	ic.queue_redraw()
	var tw := ic.create_tween().set_loops(4)
	tw.tween_property(ic, "scale", Vector2(1.25, 1.25), 0.3)
	tw.tween_property(ic, "scale", Vector2.ONE, 0.3)

# ------------------------------------------------------------ pause / win

func toggle_pause() -> void:
	if pause_panel:
		pause_panel.queue_free()
		pause_panel = null
		get_tree().paused = false
		return
	get_tree().paused = true
	pause_panel = _overlay()
	var v := _center_box(pause_panel)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 40)
	v.add_child(row)
	var play := _icon_button("play")
	play.pressed.connect(toggle_pause)
	row.add_child(play)
	var again := _icon_button("restart")
	again.pressed.connect(main.restart)
	row.add_child(again)
	var quit := _icon_button("quit")
	quit.pressed.connect(func(): get_tree().quit())
	row.add_child(quit)
	play.call_deferred("grab_focus")

func show_win() -> void:
	win_panel = _overlay()
	win_panel.color = Color(0.15, 0.1, 0.25, 0.35)
	var v := _center_box(win_panel)
	var star := Control.new()
	star.custom_minimum_size = Vector2(220, 220)
	star.draw.connect(func():
		var c := star.size / 2.0
		var pts := PackedVector2Array()
		for i in 10:
			var a := -PI / 2 + i * PI / 5
			var r := 105.0 if i % 2 == 0 else 45.0
			pts.append(c + Vector2(cos(a), sin(a)) * r)
		star.draw_colored_polygon(pts, Color(1.0, 0.82, 0.2))
		pts.append(pts[0])
		star.draw_polyline(pts, Color(0.75, 0.45, 0.1), 6, true))
	star.pivot_offset = Vector2(110, 110)
	v.add_child(star)
	_title(v, "Purr-fect!", 80)
	var again := _icon_button("restart")
	again.pressed.connect(main.restart)
	var cc := CenterContainer.new()
	cc.add_child(again)
	v.add_child(cc)
	again.call_deferred("grab_focus")
	star.scale = Vector2.ZERO
	var tw := star.create_tween()
	tw.tween_property(star, "scale", Vector2.ONE, 0.5).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(star, "rotation", TAU, 1.2)
	_confetti(win_panel)

func _confetti(parent: Control) -> void:
	var p := CPUParticles2D.new()
	var vp := get_viewport().get_visible_rect().size
	p.position = Vector2(vp.x / 2.0, -20)
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(vp.x / 2.0, 10)
	p.amount = 160
	p.lifetime = 4.0
	p.direction = Vector2.DOWN
	p.initial_velocity_min = 80
	p.initial_velocity_max = 200
	p.gravity = Vector2(0, 120)
	p.angular_velocity_min = -300
	p.angular_velocity_max = 300
	p.scale_amount_min = 6
	p.scale_amount_max = 12
	var g := Gradient.new()
	g.set_color(0, Color(1, 0.4, 0.5))
	g.set_color(1, Color(0.3, 0.6, 1.0))
	g.add_point(0.33, Color(1, 0.85, 0.2))
	g.add_point(0.66, Color(0.4, 0.85, 0.4))
	p.color_initial_ramp = g
	parent.add_child(p)
