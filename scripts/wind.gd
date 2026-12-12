extends Node
## A gentle breeze: sways registered pivots (tree tops, flowers, awnings, grass tufts)
## with one cheap loop instead of a script per object. Gusts roll across the square
## from west to east so neighbouring things move together.

var _items: Array = []  # [node, axis_amp: Vector3, speed, phase, base_rot: Vector3]
var _t := 0.0

func add(node: Node3D, amp: Vector3, speed := 1.0) -> void:
	var phase := node.global_position.x * 0.25 + randf() * 0.6
	_items.append([node, amp, speed, phase, node.rotation])

func _process(delta: float) -> void:
	_t += delta
	# Slow swell so the breeze comes and goes.
	var gust := 0.65 + 0.35 * sin(_t * 0.35)
	for it in _items:
		var n: Node3D = it[0]
		if not is_instance_valid(n):
			continue
		var ph: float = _t * it[2] - it[3]
		var s := sin(ph) * gust
		var s2 := sin(ph * 1.7 + 1.3) * 0.3 * gust
		var amp: Vector3 = it[1]
		n.rotation = it[4] + Vector3(amp.x * (s + s2), amp.y * s2, amp.z * s)
