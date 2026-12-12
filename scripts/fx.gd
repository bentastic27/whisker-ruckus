class_name Fx
extends RefCounted
## Little bursts of joy: comic pop-up words, dust puffs and confetti. All built in code.

const FONT := preload("res://fonts/PatrickHand-Regular.ttf")
const GLOW := preload("res://scripts/grab_glow.gdshader")
static var _glow_mats := {}

## Gives every mesh under node the shared pulsing accent outline (instead of black ink),
## marking it as something the cat can grab or poke. Width scales with the mesh size.
static func accent(node: Node) -> void:
	for c in node.get_children():
		if c is MeshInstance3D and c.material_override is StandardMaterial3D:
			var longest: float = c.mesh.get_aabb().get_longest_axis_size() * c.scale.length() / sqrt(3.0)
			var w := snappedf(clampf(0.035 + longest * 0.03, 0.04, 0.07), 0.005)
			if not _glow_mats.has(w):
				var sm := ShaderMaterial.new()
				sm.shader = GLOW
				sm.set_shader_parameter("width", w)
				_glow_mats[w] = sm
			var m: StandardMaterial3D = c.material_override.duplicate()
			m.next_pass = _glow_mats[w]
			c.material_override = m
		if not c is CollisionShape3D:
			accent(c)

## A bouncy comic word ("CRASH!") that pops up over pos, floats up and fades.
static func word(parent: Node3D, pos: Vector3, text: String, color := Color(1.0, 0.85, 0.2), size := 1.0) -> void:
	if parent == null or not parent.is_inside_tree():
		return
	# Two stacked labels: a fat dark outline behind, the bright fill in front.
	# (One Label3D's own outline pass can sort over its fill in the Compatibility renderer.)
	# Soft style: a warm grey-brown edge and a pale pastel fill, slightly smaller.
	var soft := B.soften(color).lerp(Color(1, 1, 1), 0.25)
	var l := _label(text, Color(0.42, 0.36, 0.34), 22, 9, size * 0.8)
	var fill := _label(text, soft, 0, 10, size * 0.8)
	l.add_child(fill)
	parent.add_child(l)
	l.global_position = pos
	l.rotation_degrees.z = randf_range(-5, 5)
	l.scale = Vector3.ONE * 0.6
	var tw := l.create_tween()
	tw.tween_property(l, "scale", Vector3.ONE, 0.25).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.tween_interval(0.45)
	# Then float up and fade, all at once.
	tw.tween_property(l, "global_position:y", pos.y + 0.9, 0.6)
	tw.parallel().tween_property(l, "outline_modulate:a", 0.0, 0.6)
	tw.parallel().tween_property(fill, "modulate:a", 0.0, 0.6)
	tw.parallel().tween_property(l, "modulate:a", 0.0, 0.6)
	tw.tween_callback(l.queue_free)

static func _label(text: String, col: Color, outline: int, prio: int, size: float) -> Label3D:
	var l := Label3D.new()
	l.text = text
	l.font = FONT
	l.font_size = 110
	l.outline_size = outline
	l.modulate = col
	l.outline_modulate = col
	l.pixel_size = 0.006 * size
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	l.render_priority = prio
	l.outline_render_priority = prio
	return l

static func _burst(parent: Node3D, pos: Vector3, amount: int, life: float) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.one_shot = true
	p.emitting = false
	p.amount = amount
	p.lifetime = life
	p.explosiveness = 0.95
	parent.add_child(p)
	p.global_position = pos
	p.finished.connect(p.queue_free)
	return p

## Soft puff of dust at the cat's feet (landings, skids).
static func dust(parent: Node3D, pos: Vector3, amount := 10) -> void:
	if parent == null or not parent.is_inside_tree():
		return
	var p := _burst(parent, pos + Vector3(0, 0.08, 0), amount, 0.55)
	var m := SphereMesh.new()
	m.radius = 0.09
	m.height = 0.18
	m.radial_segments = 6
	m.rings = 3
	p.mesh = m
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.98, 0.93, 0.85, 0.85)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.vertex_color_use_as_albedo = true
	p.material_override = mat
	p.direction = Vector3.UP
	p.spread = 85.0
	p.initial_velocity_min = 0.8
	p.initial_velocity_max = 1.8
	p.gravity = Vector3(0, 0.6, 0)
	p.damping_min = 2.0
	p.damping_max = 3.0
	p.scale_amount_min = 0.6
	p.scale_amount_max = 1.3
	var curve := Curve.new()
	curve.add_point(Vector2(0, 0.6))
	curve.add_point(Vector2(0.3, 1.0))
	curve.add_point(Vector2(1, 0.0))
	p.scale_amount_curve = curve
	p.emitting = true

## Party confetti fountain (a task is done!).
static func confetti(parent: Node3D, pos: Vector3) -> void:
	if parent == null or not parent.is_inside_tree():
		return
	var p := _burst(parent, pos, 60, 1.6)
	var q := QuadMesh.new()
	q.size = Vector2(0.09, 0.06)
	p.mesh = q
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.vertex_color_use_as_albedo = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	p.material_override = mat
	p.direction = Vector3.UP
	p.spread = 35.0
	p.initial_velocity_min = 4.0
	p.initial_velocity_max = 6.5
	p.gravity = Vector3(0, -6.0, 0)
	p.damping_min = 1.0
	p.damping_max = 2.0
	p.angular_velocity_min = -400
	p.angular_velocity_max = 400
	p.particle_flag_rotate_y = true
	var g := Gradient.new()
	g.set_color(0, Color(1, 0.35, 0.5))
	g.set_color(1, Color(0.3, 0.6, 1.0))
	g.add_point(0.25, Color(1, 0.85, 0.2))
	g.add_point(0.5, Color(0.35, 0.85, 0.4))
	g.add_point(0.75, Color(0.75, 0.4, 1.0))
	p.color_initial_ramp = g
	p.emitting = true

## Little puffs of steam out of a grumpy head (comic, cartoon-style).
static func steam(parent: Node3D, pos: Vector3) -> void:
	if parent == null or not parent.is_inside_tree():
		return
	for side in [-1.0, 1.0]:
		var p := _burst(parent, pos + Vector3(side * 0.3, 0, 0), 4, 0.8)
		var m := SphereMesh.new()
		m.radius = 0.08
		m.height = 0.16
		m.radial_segments = 6
		m.rings = 3
		p.mesh = m
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(1, 1, 1, 0.85)
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		p.material_override = mat
		p.direction = Vector3(side, 1.5, 0)
		p.spread = 20.0
		p.initial_velocity_min = 1.0
		p.initial_velocity_max = 1.6
		p.gravity = Vector3(0, 0.5, 0)
		var curve := Curve.new()
		curve.add_point(Vector2(0, 0.4))
		curve.add_point(Vector2(0.5, 1.0))
		curve.add_point(Vector2(1, 0.0))
		p.scale_amount_curve = curve
		p.emitting = true

## Jelly wobble on a bumped prop: squash its visuals (not its collision) and spring back.
static func jiggle(body: Node3D, strength := 1.0) -> void:
	if body.has_meta("jiggling"):
		return
	body.set_meta("jiggling", true)
	var a := 0.18 * strength
	for c in body.get_children():
		if c is MeshInstance3D:
			if not c.has_meta("base_scale"):
				c.set_meta("base_scale", c.scale)
			var base: Vector3 = c.get_meta("base_scale")
			c.scale = base * Vector3(1.0 + a, 1.0 - a, 1.0 + a)
			var tw := c.create_tween()
			tw.tween_property(c, "scale", base, 0.45).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	body.get_tree().create_timer(0.35).timeout.connect(func():
		if is_instance_valid(body):
			body.remove_meta("jiggling"))
