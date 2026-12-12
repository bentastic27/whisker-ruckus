extends StaticBody3D
## Something the cat can bat at with the grab button.

signal poked

var _cd := 0.0

func _process(delta: float) -> void:
	_cd = max(0.0, _cd - delta)

func poke() -> void:
	if _cd > 0.0:
		return
	_cd = 0.5
	poked.emit()
