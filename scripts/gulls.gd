extends "res://scripts/pigeons.gd"
## Seagulls for the harbour: the same flutter-off flock as the town pigeons, but white
## with grey wings, yellow beaks and longer wings.

func _make_bird() -> Node3D:
	var b := Node3D.new()
	var white := Color(0.97, 0.97, 0.95)
	var grey := Color(0.68, 0.72, 0.78)
	B.sphere(b, 0.15, white, Vector3(0, 0.17, 0), Vector3(0.95, 0.9, 1.55))
	var head := B.sphere(b, 0.085, white, Vector3(0, 0.33, -0.16))
	head.name = "Head"
	B.box(head, Vector3(0.035, 0.035, 0.11), Color(1.0, 0.82, 0.35), Vector3(0, -0.01, -0.1))
	for s in [-1, 1]:
		B.sphere(head, 0.014, Color(0.1, 0.1, 0.12), Vector3(0.05 * s, 0.02, -0.04))
		var wing := Node3D.new()
		wing.name = "WingL" if s < 0 else "WingR"
		wing.position = Vector3(0.1 * s, 0.22, 0.02)
		b.add_child(wing)
		B.box(wing, Vector3(0.32, 0.025, 0.2), grey, Vector3(0.15 * s, 0, 0.03))
		B.box(wing, Vector3(0.1, 0.026, 0.12), Color(0.3, 0.3, 0.35), Vector3(0.3 * s, 0, 0.06))
		B.cyl(b, 0.012, 0.012, 0.1, Color(1.0, 0.7, 0.45), Vector3(0.05 * s, 0.04, 0))
	B.box(b, Vector3(0.12, 0.025, 0.16), grey, Vector3(0, 0.2, 0.22), Vector3(-12, 0, 0))
	return b
