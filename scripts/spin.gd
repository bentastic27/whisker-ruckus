extends MeshInstance3D
## Bobbing, spinning hint gem above things that still need doing.

var _base_y := 0.0
var _t := 0.0

func _ready() -> void:
	_base_y = position.y
	_t = randf() * TAU

func _process(delta: float) -> void:
	_t += delta
	rotation.y += delta * 2.0
	position.y = _base_y + sin(_t * 3.0) * 0.12
