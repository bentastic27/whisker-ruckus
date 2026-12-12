class_name B
extends RefCounted
## Helpers to assemble low-poly models from primitive meshes in code.

static var _mats := {}
static var _outlines := {}
static var outlines_on := false
const OUTLINE := preload("res://scripts/outline.gdshader")

## Soft, flat material: gentle wrap-around shading, no shine, no outlines. Every colour
## is calmed into a muted pastel here, so the whole game shares one quiet palette.
## (width is kept for old callers and ignored.)
static func mat(color: Color, width: float = 0.0) -> StandardMaterial3D:
	var key := color.to_html()
	if _mats.has(key):
		return _mats[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = soften(color)
	m.roughness = 1.0
	m.diffuse_mode = BaseMaterial3D.DIFFUSE_LAMBERT_WRAP
	m.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	m.metallic_specular = 0.0
	_mats[key] = m
	return m

## Muted pastel version of a colour: less saturated, a little lighter, nudged toward a
## warm paper white. Very dark colours (eyes, tyres) stay dark.
static func soften(c: Color) -> Color:
	var s := c.s * 0.6
	var v := c.v * 0.92
	var out := Color.from_hsv(c.h, s, v, c.a)
	return out.lerp(Color(0.86, 0.84, 0.8, c.a), 0.12 if v > 0.25 else 0.0)

## Outlines were part of the old cartoon look; kept as a no-op for callers.
static func set_outlines(on: bool) -> void:
	outlines_on = false

static func _outline(w: float) -> ShaderMaterial:
	if _outlines.has(w):
		return _outlines[w]
	var sm := ShaderMaterial.new()
	sm.shader = OUTLINE
	sm.set_shader_parameter("width", w)
	_outlines[w] = sm
	return sm

static func _mi(parent: Node3D, mesh: Mesh, color: Color, pos: Vector3, rot_deg := Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat(color)
	mi.position = pos
	mi.rotation_degrees = rot_deg
	parent.add_child(mi)
	return mi

static func box(parent: Node3D, size: Vector3, color: Color, pos: Vector3, rot_deg := Vector3.ZERO) -> MeshInstance3D:
	var m := BoxMesh.new()
	m.size = size
	return _mi(parent, m, color, pos, rot_deg)

static func sphere(parent: Node3D, radius: float, color: Color, pos: Vector3, scale := Vector3.ONE) -> MeshInstance3D:
	var m := SphereMesh.new()
	m.radius = radius
	m.height = radius * 2.0
	m.radial_segments = 16
	m.rings = 8
	var mi := _mi(parent, m, color, pos)
	mi.scale = scale
	return mi

static func cyl(parent: Node3D, r_top: float, r_bot: float, h: float, color: Color, pos: Vector3, rot_deg := Vector3.ZERO, segs := 16) -> MeshInstance3D:
	var m := CylinderMesh.new()
	m.top_radius = r_top
	m.bottom_radius = r_bot
	m.height = h
	m.radial_segments = segs
	m.rings = 1
	return _mi(parent, m, color, pos, rot_deg)

static func capsule(parent: Node3D, r: float, h: float, color: Color, pos: Vector3, rot_deg := Vector3.ZERO) -> MeshInstance3D:
	var m := CapsuleMesh.new()
	m.radius = r
	m.height = h
	m.radial_segments = 16
	m.rings = 4
	return _mi(parent, m, color, pos, rot_deg)

static func prism(parent: Node3D, size: Vector3, color: Color, pos: Vector3, rot_deg := Vector3.ZERO) -> MeshInstance3D:
	var m := PrismMesh.new()
	m.size = size
	return _mi(parent, m, color, pos, rot_deg)

## A static, solid box (visual + collision) placed in the world.
static func solid_box(parent: Node3D, size: Vector3, color: Color, pos: Vector3, rot_y := 0.0) -> StaticBody3D:
	var sb := StaticBody3D.new()
	sb.position = pos
	sb.rotation_degrees.y = rot_y
	parent.add_child(sb)
	box(sb, size, color, Vector3.ZERO)
	add_box_shape(sb, size, Vector3.ZERO)
	return sb

static func add_box_shape(body: CollisionObject3D, size: Vector3, pos: Vector3) -> CollisionShape3D:
	var cs := CollisionShape3D.new()
	var s := BoxShape3D.new()
	s.size = size
	cs.shape = s
	cs.position = pos
	body.add_child(cs)
	return cs

static func add_cyl_shape(body: CollisionObject3D, r: float, h: float, pos: Vector3) -> CollisionShape3D:
	var cs := CollisionShape3D.new()
	var s := CylinderShape3D.new()
	s.radius = r
	s.height = h
	cs.shape = s
	cs.position = pos
	body.add_child(cs)
	return cs

static func label3d(parent: Node3D, text: String, pos: Vector3, size := 96, color := Color.WHITE) -> Label3D:
	var l := Label3D.new()
	l.text = text
	l.font_size = size
	l.modulate = color
	l.outline_size = 24
	l.outline_modulate = Color(0.15, 0.1, 0.2)
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	l.position = pos
	parent.add_child(l)
	return l
