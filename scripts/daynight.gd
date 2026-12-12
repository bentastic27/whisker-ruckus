extends Node
## A gentle day: sunny morning, bright noon, golden afternoon, then a soft blue evening
## with glowing lamps and crickets, and back to dawn. Never properly dark, so little ones
## can always see. One full day takes CYCLE seconds. Birds chirp by day.

const CYCLE := 420.0

var main: Node
var env: Environment
var sky: ProceduralSkyMaterial
var sun: DirectionalLight3D
var t := 0.08   # start in the morning
var _chirp_cd := 3.0
var _bulbs: Array[MeshInstance3D] = []

# Keyframes over the day: [time, sun pitch, sun energy, sun colour, sky top, horizon, ambient colour, ambient energy, lamp glow]
var _keys := [
	[0.00, -12.0, 0.35, Color(1.0, 0.85, 0.75), Color(0.72, 0.74, 0.86), Color(0.98, 0.86, 0.8), Color(0.82, 0.8, 0.88), 0.48, 0.6],
	[0.10, -35.0, 0.55, Color(1.0, 0.96, 0.9), Color(0.62, 0.78, 0.88), Color(0.9, 0.93, 0.9), Color(0.85, 0.87, 0.9), 0.48, 0.0],
	[0.35, -60.0, 0.6, Color(1.0, 0.98, 0.94), Color(0.6, 0.77, 0.88), Color(0.9, 0.93, 0.9), Color(0.85, 0.87, 0.9), 0.48, 0.0],
	[0.60, -30.0, 0.55, Color(1.0, 0.95, 0.86), Color(0.65, 0.76, 0.86), Color(0.96, 0.9, 0.82), Color(0.88, 0.85, 0.84), 0.48, 0.0],
	[0.72, -14.0, 0.4, Color(1.0, 0.85, 0.72), Color(0.66, 0.68, 0.84), Color(0.98, 0.84, 0.76), Color(0.86, 0.82, 0.88), 0.48, 0.5],
	[0.82, -25.0, 0.22, Color(0.75, 0.8, 1.0), Color(0.35, 0.4, 0.6), Color(0.6, 0.62, 0.76), Color(0.66, 0.7, 0.9), 0.52, 1.0],
	[0.92, -25.0, 0.22, Color(0.75, 0.8, 1.0), Color(0.35, 0.4, 0.6), Color(0.6, 0.62, 0.76), Color(0.66, 0.7, 0.9), 0.52, 1.0],
	[1.00, -12.0, 0.35, Color(1.0, 0.85, 0.75), Color(0.72, 0.74, 0.86), Color(0.98, 0.86, 0.8), Color(0.82, 0.8, 0.88), 0.48, 0.6],
]

func setup(m: Node, e: Environment, s: DirectionalLight3D) -> void:
	main = m
	env = e
	sky = e.sky.sky_material
	sun = s
	for n in get_tree().get_nodes_in_group("lamp_bulb"):
		_bulbs.append(n)
	_apply()

func _process(delta: float) -> void:
	t = fmod(t + delta / CYCLE, 1.0)
	_apply()
	_ambience(delta)

func is_evening() -> bool:
	return t > 0.74 and t < 0.95

func _apply() -> void:
	var a: Array = _keys[0]
	var b: Array = _keys[1]
	for i in _keys.size() - 1:
		if t >= _keys[i][0] and t <= _keys[i + 1][0]:
			a = _keys[i]
			b = _keys[i + 1]
			break
	var k: float = 0.0 if b[0] == a[0] else (t - float(a[0])) / (float(b[0]) - float(a[0]))
	k = smoothstep(0.0, 1.0, k)
	sun.rotation_degrees = Vector3(lerpf(a[1], b[1], k), -35.0 + t * 120.0, 0)
	sun.light_energy = lerpf(a[2], b[2], k)
	sun.light_color = a[3].lerp(b[3], k)
	sky.sky_top_color = a[4].lerp(b[4], k)
	sky.sky_horizon_color = a[5].lerp(b[5], k)
	sky.ground_horizon_color = a[5].lerp(b[5], k)
	env.ambient_light_color = a[6].lerp(b[6], k)
	env.ambient_light_energy = lerpf(a[7], b[7], k)
	var glow := lerpf(a[8], b[8], k)
	for bulb in _bulbs:
		if is_instance_valid(bulb):
			var m: StandardMaterial3D = bulb.material_override
			m.emission_energy_multiplier = glow * 2.5

func _ambience(delta: float) -> void:
	if not main.playing:
		return
	_chirp_cd -= delta
	if _chirp_cd > 0.0:
		return
	if is_evening():
		Sfx.play("cricket", randf_range(0.95, 1.1), -14.0)
		_chirp_cd = randf_range(0.8, 2.0)
	else:
		Sfx.play("chirp", randf_range(0.9, 1.25), -16.0)
		_chirp_cd = randf_range(3.0, 8.0)
