extends StaticBody3D
## Something the cat can bat at with the grab button.

signal poked

var _next_ms := 0

func poke() -> void:
	# Time-based cooldown: works even when this script is attached after the node is in
	# the tree (where _process would never be switched on).
	var now := Time.get_ticks_msec()
	if now < _next_ms:
		return
	_next_ms = now + 500
	poked.emit()
