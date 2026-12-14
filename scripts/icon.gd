extends Control
## Draws simple picture icons in code (no image files, no reading needed).

var kind := "fish"
var done := false
var highlight := false
var tint := Color.WHITE  # used by the "cat" swatch icon
var tint2 := Color.WHITE

func _init(k := "fish") -> void:
	kind = k
	custom_minimum_size = Vector2(84, 84)
	pivot_offset = Vector2(42, 42)

func set_done(v: bool) -> void:
	done = v
	queue_redraw()

func _ready() -> void:
	resized.connect(func(): pivot_offset = size / 2.0)

func _draw() -> void:
	var s: float = min(size.x, size.y)
	var c := size / 2.0
	var u := s / 100.0
	var bg := Color(1, 1, 1, 0.9) if not done else Color(0.75, 0.95, 0.7, 0.95)
	if highlight:
		draw_circle(c, 50 * u, Color(1, 0.85, 0.2))
	draw_circle(c, 46 * u, bg)
	draw_arc(c, 46 * u, 0, TAU, 40, Color(0.3, 0.25, 0.4), 3 * u, true)
	match kind:
		"cans": _cans(c, u)
		"fish": _fish(c, u)
		"birds": _birds(c, u)
		"bell": _bell(c, u)
		"pot": _pot(c, u)
		"paint": _paint(c, u)
		"nap": _nap(c, u)
		"play": _play(c, u)
		"restart": _restart(c, u)
		"quit": _quit(c, u)
		"cat": _cat(c, u)
		"speaker": _speaker(c, u)
		"notepad": _notepad(c, u)
		"town": _town(c, u)
		"lock": _lock(c, u)
		"gear": _gear(c, u)
		"music": _music(c, u)
		"pretty": _pretty(c, u)
		"fast": _fast(c, u)
		"tilt": _tilt(c, u)
		"home": _home(c, u)
		"camera": _camera(c, u)
		"frame": _frame(c, u)
		"bed": _bed(c, u)
		"wear_none": _wear(c, u, "")
		"wear_bow": _wear(c, u, "bow")
		"wear_collar": _wear(c, u, "collar")
		"wear_flowers": _wear(c, u, "flowers")
		"wear_party": _wear(c, u, "party")
		"wear_crown": _wear(c, u, "crown")
		"garden": _garden(c, u)
		"sock": _sock(c, u)
		"hose": _hose(c, u)
		"butterflies": _butterflies(c, u)
		"pumpkin": _pumpkin(c, u)
		"leaves": _leaves(c, u)
		"gnome": _gnome(c, u)
		"market": _market(c, u)
		"yarn": _yarn(c, u)
		"balloons": _balloons(c, u)
		"melon": _melon(c, u)
		"hats": _hats(c, u)
		"drum": _drum(c, u)
		"box": _box(c, u)
		"house": _house(c, u)
		"pad": _pad(c, u)
		"friends": _friends(c, u)
		"host": _host(c, u)
		"act_jump": _act_jump(c, u)
		"act_grab": _act_grab(c, u)
		"act_meow": _act_meow(c, u)
		"milk": _milk(c, u)
		"vase": _vase(c, u)
		"sofa": _sofa(c, u)
		"blocks": _blocks(c, u)
		"piano": _piano(c, u)
		"mouse": _mouse(c, u)
		"park": _park(c, u)
		"slide": _slide(c, u)
		"swing": _swing(c, u)
		"chime": _chime(c, u)
		"sandwich": _sandwich(c, u)
		"ducks": _ducks(c, u)
		"ball": _ball(c, u)
		"harbour": _harbour(c, u)
		"next": _arrow(c, u, 1.0)
		"bakery": _bakery(c, u)
		"farm": _farm(c, u)
		"egg": _egg(c, u)
		"tractor": _tractor(c, u)
		"trough": _trough(c, u)
		"pig": _pig(c, u)
		"hay": _hay(c, u)
		"scarecrow": _scarecrow(c, u)
		"beach": _beach(c, u)
		"castle": _castle(c, u)
		"flipflop": _flipflop(c, u)
		"beachball": _beachball(c, u)
		"vanhorn": _vanhorn(c, u)
		"crabs": _crabs(c, u)
		"dig": _dig(c, u)
		"snow": _snowhill(c, u)
		"snowman": _snowman(c, u)
		"sledge": _sledge(c, u)
		"ice": _ice(c, u)
		"mitten": _mitten(c, u)
		"snowballs": _snowballs(c, u)
		"sleighbells": _sleighbells(c, u)
		"station": _station(c, u)
		"whistle": _whistle(c, u)
		"wagon": _wagon(c, u)
		"suitcases": _suitcases(c, u)
		"flag": _flag(c, u)
		"tickets": _tickets(c, u)
		"trolley": _trolley(c, u)
		"toyshop": _toyshop(c, u)
		"robot": _robot(c, u)
		"horse": _horse(c, u)
		"musicbox": _musicbox(c, u)
		"teddy": _teddy(c, u)
		"ballpit": _ballpit(c, u)
		"spintop": _spintop(c, u)
		"fair": _fair(c, u)
		"carousel": _carousel(c, u)
		"coconut": _coconut(c, u)
		"candyfloss": _candyfloss(c, u)
		"bumper": _bumper(c, u)
		"strongman": _strongman(c, u)
		"wheel": _bigwheel(c, u)
		"camp": _camp(c, u)
		"tent": _tent(c, u)
		"marshmallow": _marshmallow(c, u)
		"canoe": _canoe(c, u)
		"lantern": _lantern(c, u)
		"owl": _owl(c, u)
		"firewood": _firewood(c, u)
		"flour": _flour(c, u)
		"bread": _bread(c, u)
		"croissant": _croissant(c, u)
		"umbrella": _umbrella(c, u)
		"cup": _cup(c, u)
		"shopbell": _shopbell(c, u)
		"prev": _arrow(c, u, -1.0)
		"bucket": _bucket(c, u)
		"boatbell": _boatbell(c, u)
		"gulls": _gulls(c, u)
		"cap": _cap(c, u)
		"pots": _pots(c, u)
		"buoy": _buoy(c, u)
	if done:
		var pts := PackedVector2Array([c + Vector2(4, 22) * u, c + Vector2(16, 34) * u, c + Vector2(40, 8) * u])
		draw_polyline(pts, Color(0.1, 0.55, 0.15), 9 * u, true)

func _cans(c: Vector2, u: float) -> void:
	var col := [Color(0.85, 0.2, 0.2), Color(0.2, 0.5, 0.85), Color(0.95, 0.75, 0.15)]
	var rows := [[-24, 8, 3], [-14, -12, 2], [-4, -32, 1]]
	var k := 0
	for r in rows:
		for i in r[2]:
			var p := c + Vector2(r[0] + i * 20 - 6, r[1]) * u
			draw_rect(Rect2(p, Vector2(16, 20) * u), col[k % 3])
			draw_rect(Rect2(p + Vector2(0, 6) * u, Vector2(16, 6) * u), Color(1, 1, 1, 0.8))
			k += 1

func _fish(c: Vector2, u: float) -> void:
	var body := PackedVector2Array()
	for i in 24:
		var a := TAU * i / 24.0
		body.append(c + Vector2(cos(a) * 26 - 6, sin(a) * 14) * u)
	draw_colored_polygon(body, Color(0.45, 0.65, 0.85))
	draw_colored_polygon(PackedVector2Array([c + Vector2(16, 0) * u, c + Vector2(34, -14) * u, c + Vector2(34, 14) * u]), Color(0.35, 0.55, 0.78))
	draw_circle(c + Vector2(-20, -3) * u, 3.5 * u, Color(0.1, 0.1, 0.1))

func _bird(p: Vector2, u: float) -> void:
	draw_polyline(PackedVector2Array([p + Vector2(-14, 0) * u, p + Vector2(-6, -8) * u, p, p + Vector2(6, -8) * u, p + Vector2(14, 0) * u]), Color(0.35, 0.35, 0.45), 4 * u, true)

func _birds(c: Vector2, u: float) -> void:
	_bird(c + Vector2(-14, -10) * u, u)
	_bird(c + Vector2(14, -18) * u, u)
	_bird(c + Vector2(4, 12) * u, u)

func _bell(c: Vector2, u: float) -> void:
	var pts := PackedVector2Array([c + Vector2(-22, 16) * u, c + Vector2(-16, -10) * u, c + Vector2(-8, -20) * u, c + Vector2(8, -20) * u, c + Vector2(16, -10) * u, c + Vector2(22, 16) * u])
	draw_colored_polygon(pts, Color(0.95, 0.78, 0.2))
	draw_circle(c + Vector2(0, 20) * u, 6 * u, Color(0.8, 0.6, 0.1))
	draw_arc(c + Vector2(28, -6) * u, 8 * u, -1.0, 1.0, 8, Color(0.3, 0.3, 0.4), 3 * u)
	draw_arc(c + Vector2(-28, -6) * u, 8 * u, PI - 1.0, PI + 1.0, 8, Color(0.3, 0.3, 0.4), 3 * u)

func _pot(c: Vector2, u: float) -> void:
	draw_colored_polygon(PackedVector2Array([c + Vector2(-18, 0) * u, c + Vector2(18, 0) * u, c + Vector2(12, 30) * u, c + Vector2(-12, 30) * u]), Color(0.8, 0.45, 0.25))
	draw_line(c + Vector2(0, 0) * u, c + Vector2(0, -16) * u, Color(0.2, 0.6, 0.2), 4 * u)
	for a in 5:
		var ang := TAU * a / 5.0
		draw_circle(c + Vector2(0, -24) * u + Vector2(cos(ang), sin(ang)) * 8 * u, 6 * u, Color(0.95, 0.35, 0.55))
	draw_circle(c + Vector2(0, -24) * u, 5 * u, Color(1, 0.85, 0.2))
	# down arrow
	draw_line(c + Vector2(30, -20) * u, c + Vector2(30, 20) * u, Color(0.3, 0.3, 0.4), 4 * u)
	draw_colored_polygon(PackedVector2Array([c + Vector2(22, 14) * u, c + Vector2(38, 14) * u, c + Vector2(30, 26) * u]), Color(0.3, 0.3, 0.4))

func _paint(c: Vector2, u: float) -> void:
	var pal := PackedVector2Array()
	for i in 24:
		var a := TAU * i / 24.0
		pal.append(c + Vector2(cos(a) * 30, sin(a) * 24) * u)
	draw_colored_polygon(pal, Color(0.85, 0.7, 0.5))
	draw_circle(c + Vector2(12, 8) * u, 6 * u, Color(1, 1, 1, 0.9))
	var cols := [Color(0.9, 0.2, 0.2), Color(0.2, 0.5, 0.9), Color(0.95, 0.8, 0.1), Color(0.2, 0.7, 0.3)]
	for i in 4:
		draw_circle(c + Vector2(-16 + i * 10, -10 + (i % 2) * 6) * u, 5.5 * u, cols[i])
	draw_string(ThemeDB.fallback_font, c + Vector2(22, -14) * u, "!", HORIZONTAL_ALIGNMENT_LEFT, -1, int(30 * u), Color(0.9, 0.2, 0.2))

func _nap(c: Vector2, u: float) -> void:
	draw_circle(c + Vector2(-6, 2) * u, 24 * u, Color(0.98, 0.85, 0.3))
	draw_circle(c + Vector2(4, -6) * u, 20 * u, Color(1, 1, 1, 0.9) if not done else Color(0.75, 0.95, 0.7, 0.95))
	var f := ThemeDB.fallback_font
	draw_string(f, c + Vector2(10, -8) * u, "z", HORIZONTAL_ALIGNMENT_LEFT, -1, int(22 * u), Color(0.3, 0.3, 0.6))
	draw_string(f, c + Vector2(20, -20) * u, "z", HORIZONTAL_ALIGNMENT_LEFT, -1, int(28 * u), Color(0.3, 0.3, 0.6))

func _play(c: Vector2, u: float) -> void:
	draw_colored_polygon(PackedVector2Array([c + Vector2(-14, -24) * u, c + Vector2(26, 0) * u, c + Vector2(-14, 24) * u]), Color(0.2, 0.7, 0.3))

func _restart(c: Vector2, u: float) -> void:
	draw_arc(c, 22 * u, 0.6, TAU - 0.3, 24, Color(0.2, 0.5, 0.9), 7 * u, true)
	var tip := c + Vector2(cos(0.6), sin(0.6)) * 22 * u
	draw_colored_polygon(PackedVector2Array([tip + Vector2(-12, -2) * u, tip + Vector2(8, -6) * u, tip + Vector2(2, 14) * u]), Color(0.2, 0.5, 0.9))

func _quit(c: Vector2, u: float) -> void:
	draw_line(c + Vector2(-18, -18) * u, c + Vector2(18, 18) * u, Color(0.85, 0.25, 0.25), 8 * u)
	draw_line(c + Vector2(18, -18) * u, c + Vector2(-18, 18) * u, Color(0.85, 0.25, 0.25), 8 * u)

func _cat(c: Vector2, u: float) -> void:
	draw_colored_polygon(PackedVector2Array([c + Vector2(-28, -6) * u, c + Vector2(-22, -36) * u, c + Vector2(-6, -18) * u]), tint)
	draw_colored_polygon(PackedVector2Array([c + Vector2(28, -6) * u, c + Vector2(22, -36) * u, c + Vector2(6, -18) * u]), tint)
	draw_circle(c + Vector2(0, 4) * u, 28 * u, tint)
	draw_circle(c + Vector2(0, 14) * u, 13 * u, tint2)
	var eye := Color(0.1, 0.1, 0.1) if tint.get_luminance() > 0.25 else Color(0.95, 0.85, 0.2)
	draw_circle(c + Vector2(-11, 0) * u, 4.5 * u, eye)
	draw_circle(c + Vector2(11, 0) * u, 4.5 * u, eye)
	draw_colored_polygon(PackedVector2Array([c + Vector2(-4, 8) * u, c + Vector2(4, 8) * u, c + Vector2(0, 13) * u]), Color(0.95, 0.5, 0.6))

func _speaker(c: Vector2, u: float) -> void:
	var col := Color(0.3, 0.3, 0.45)
	draw_rect(Rect2(c + Vector2(-26, -10) * u, Vector2(12, 20) * u), col)
	draw_colored_polygon(PackedVector2Array([c + Vector2(-14, -10) * u, c + Vector2(2, -24) * u, c + Vector2(2, 24) * u, c + Vector2(-14, 10) * u]), col)
	for i in 3:
		draw_arc(c + Vector2(4, 0) * u, (10 + i * 8) * u, -0.8, 0.8, 10, Color(0.2, 0.55, 0.9), 4 * u, true)

func _notepad(c: Vector2, u: float) -> void:
	var r := Rect2(c + Vector2(-24, -28) * u, Vector2(48, 58) * u)
	draw_rect(r, Color(1.0, 0.97, 0.82))
	draw_rect(r, Color(0.45, 0.35, 0.3), false, 3 * u)
	for i in 4:
		var y := -12 + i * 11
		draw_line(c + Vector2(-16, y) * u, c + Vector2(16, y) * u, Color(0.4, 0.55, 0.85), 3 * u)
	draw_line(c + Vector2(-10, -26) * u, c + Vector2(-10, 28) * u, Color(0.9, 0.4, 0.4), 2 * u)
	for i in 4:
		draw_circle(c + Vector2(-15 + i * 10, -28) * u, 3.5 * u, Color(0.55, 0.55, 0.6))

func _town(c: Vector2, u: float) -> void:
	# Two chunky houses and the fountain: the town square.
	draw_rect(Rect2(c + Vector2(-32, -6) * u, Vector2(28, 30) * u), Color(1.0, 0.7, 0.4))
	draw_colored_polygon(PackedVector2Array([c + Vector2(-36, -6) * u, c + Vector2(-18, -26) * u, c + Vector2(0, -6) * u]), Color(0.95, 0.22, 0.18))
	draw_rect(Rect2(c + Vector2(4, -14) * u, Vector2(28, 38) * u), Color(0.45, 0.72, 1.0))
	draw_colored_polygon(PackedVector2Array([c + Vector2(0, -14) * u, c + Vector2(18, -34) * u, c + Vector2(36, -14) * u]), Color(0.6, 0.28, 0.88))
	draw_rect(Rect2(c + Vector2(-23, 8) * u, Vector2(10, 16) * u), Color(0.45, 0.3, 0.2))
	draw_rect(Rect2(c + Vector2(13, 10) * u, Vector2(10, 14) * u), Color(0.25, 0.3, 0.5))
	draw_rect(Rect2(c + Vector2(10, -6) * u, Vector2(16, 10) * u), Color(0.9, 0.95, 1.0))
	draw_rect(Rect2(c + Vector2(-38, 24) * u, Vector2(76, 4) * u), Color(0.8, 0.6, 0.46))

func _lock(c: Vector2, u: float) -> void:
	var col := Color(0.55, 0.5, 0.6)
	draw_arc(c + Vector2(0, -6) * u, 14 * u, PI, TAU, 16, col, 7 * u, true)
	draw_line(c + Vector2(-14, -6) * u, c + Vector2(-14, 4) * u, col, 7 * u)
	draw_line(c + Vector2(14, -6) * u, c + Vector2(14, 4) * u, col, 7 * u)
	draw_rect(Rect2(c + Vector2(-22, 2) * u, Vector2(44, 32) * u), Color(0.95, 0.75, 0.25))
	draw_circle(c + Vector2(0, 14) * u, 5 * u, Color(0.35, 0.25, 0.2))
	draw_rect(Rect2(c + Vector2(-2, 14) * u, Vector2(4, 10) * u), Color(0.35, 0.25, 0.2))

func _gear(c: Vector2, u: float) -> void:
	var col := Color(0.45, 0.45, 0.55)
	for i in 8:
		var a := i * TAU / 8.0
		draw_line(c + Vector2(cos(a), sin(a)) * 18 * u, c + Vector2(cos(a), sin(a)) * 30 * u, col, 10 * u)
	draw_circle(c, 22 * u, col)
	draw_circle(c, 9 * u, Color(1, 1, 1, 0.9))

func _music(c: Vector2, u: float) -> void:
	var col := Color(0.55, 0.3, 0.8)
	draw_circle(c + Vector2(-14, 18) * u, 9 * u, col)
	draw_circle(c + Vector2(14, 12) * u, 9 * u, col)
	draw_line(c + Vector2(-6, 18) * u, c + Vector2(-6, -20) * u, col, 5 * u)
	draw_line(c + Vector2(22, 12) * u, c + Vector2(22, -26) * u, col, 5 * u)
	draw_line(c + Vector2(-6, -20) * u, c + Vector2(22, -26) * u, col, 8 * u)

func _pretty(c: Vector2, u: float) -> void:
	# Sparkles: lots of detail.
	for sp in [[Vector2(-8, 4), 20.0, Color(1.0, 0.75, 0.2)], [Vector2(16, -16), 10.0, Color(1.0, 0.45, 0.7)], [Vector2(18, 18), 8.0, Color(0.4, 0.7, 1.0)]]:
		var p: Vector2 = c + sp[0] * u
		var r: float = sp[1] * u
		draw_colored_polygon(PackedVector2Array([p + Vector2(0, -r), p + Vector2(r * 0.25, -r * 0.25), p + Vector2(r, 0), p + Vector2(r * 0.25, r * 0.25), p + Vector2(0, r), p + Vector2(-r * 0.25, r * 0.25), p + Vector2(-r, 0), p + Vector2(-r * 0.25, -r * 0.25)]), sp[2])

func _fast(c: Vector2, u: float) -> void:
	# A lightning bolt: quick and simple.
	draw_colored_polygon(PackedVector2Array([c + Vector2(6, -32) * u, c + Vector2(-16, 4) * u, c + Vector2(-2, 4) * u, c + Vector2(-8, 32) * u, c + Vector2(16, -6) * u, c + Vector2(2, -6) * u]), Color(1.0, 0.8, 0.1))
	draw_polyline(PackedVector2Array([c + Vector2(6, -32) * u, c + Vector2(-16, 4) * u, c + Vector2(-2, 4) * u, c + Vector2(-8, 32) * u, c + Vector2(16, -6) * u, c + Vector2(2, -6) * u, c + Vector2(6, -32) * u]), Color(0.6, 0.4, 0.1), 2.5 * u, true)

func _tilt(c: Vector2, u: float) -> void:
	# A little house, sharp in the middle with fuzzy stripes above and below.
	for k in 3:
		var a := 0.25 - k * 0.07
		draw_rect(Rect2(c + Vector2(-30, -32 + k * 3) * u, Vector2(60, 6) * u), Color(0.5, 0.7, 1.0, a))
		draw_rect(Rect2(c + Vector2(-30, 24 - k * 3) * u, Vector2(60, 6) * u), Color(0.4, 0.8, 0.4, a))
	draw_rect(Rect2(c + Vector2(-12, -4) * u, Vector2(24, 18) * u), Color(1.0, 0.7, 0.4))
	draw_colored_polygon(PackedVector2Array([c + Vector2(-16, -4) * u, c + Vector2(0, -18) * u, c + Vector2(16, -4) * u]), Color(0.95, 0.25, 0.2))
	draw_rect(Rect2(c + Vector2(-3, 4) * u, Vector2(6, 10) * u), Color(0.45, 0.3, 0.2))

func _camera(c: Vector2, u: float) -> void:
	# A chunky toy camera with a big lens and a flash bulb.
	var body := Color(0.95, 0.4, 0.45)
	draw_rect(Rect2(c + Vector2(-32, -16) * u, Vector2(64, 40) * u), body)
	draw_rect(Rect2(c + Vector2(-14, -26) * u, Vector2(26, 12) * u), body.darkened(0.15))
	draw_rect(Rect2(c + Vector2(18, -24) * u, Vector2(10, 8) * u), Color(1.0, 0.95, 0.5))
	draw_circle(c + Vector2(0, 4) * u, 16 * u, Color(0.25, 0.22, 0.35))
	draw_circle(c + Vector2(0, 4) * u, 10 * u, Color(0.45, 0.7, 0.95))
	draw_circle(c + Vector2(-4, 0) * u, 3.5 * u, Color(1, 1, 1, 0.9))

func _frame(c: Vector2, u: float) -> void:
	# A picture frame with a little star in it.
	draw_rect(Rect2(c + Vector2(-30, -24) * u, Vector2(60, 48) * u), Color(1.0, 0.7, 0.3))
	draw_rect(Rect2(c + Vector2(-20, -14) * u, Vector2(40, 28) * u), Color(0.6, 0.85, 1.0))
	var poly := PackedVector2Array()
	for k in 10:
		var a := -PI * 0.5 + k * PI / 5.0
		var r := 11.0 if k % 2 == 0 else 5.0
		poly.append(c + Vector2(cos(a), sin(a)) * r * u)
	draw_colored_polygon(poly, Color(1.0, 0.9, 0.3))

func _home(c: Vector2, u: float) -> void:
	# An open storybook: back to the title page.
	var col := Color(0.55, 0.25, 0.4)
	draw_colored_polygon(PackedVector2Array([c + Vector2(-30, -16) * u, c + Vector2(0, -10) * u, c + Vector2(0, 24) * u, c + Vector2(-30, 18) * u]), Color(1.0, 0.97, 0.86))
	draw_colored_polygon(PackedVector2Array([c + Vector2(30, -16) * u, c + Vector2(0, -10) * u, c + Vector2(0, 24) * u, c + Vector2(30, 18) * u]), Color(1.0, 0.94, 0.8))
	draw_polyline(PackedVector2Array([c + Vector2(-30, -16) * u, c + Vector2(0, -10) * u, c + Vector2(30, -16) * u, c + Vector2(30, 18) * u, c + Vector2(0, 24) * u, c + Vector2(-30, 18) * u, c + Vector2(-30, -16) * u]), col, 3 * u, true)
	draw_line(c + Vector2(0, -10) * u, c + Vector2(0, 24) * u, col, 3 * u)
	for i in 3:
		draw_line(c + Vector2(-24, -6 + i * 8) * u, c + Vector2(-6, -3 + i * 8) * u, Color(0.4, 0.55, 0.85), 2 * u)

func _garden(c: Vector2, u: float) -> void:
	draw_rect(Rect2(c + Vector2(-38, 8) * u, Vector2(76, 20) * u), Color(0.36, 0.78, 0.45))
	for i in 6:
		var x := -34 + i * 13
		draw_rect(Rect2(c + Vector2(x, -4) * u, Vector2(8, 24) * u), Color(0.35, 0.72, 0.7))
		draw_colored_polygon(PackedVector2Array([c + Vector2(x, -4) * u, c + Vector2(x + 4, -10) * u, c + Vector2(x + 8, -4) * u]), Color(0.35, 0.72, 0.7))
	draw_line(c + Vector2(-8, 10) * u, c + Vector2(-8, -18) * u, Color(0.25, 0.6, 0.3), 4 * u)
	for i in 5:
		var a := i * TAU / 5.0
		draw_circle(c + Vector2(-8, -24) * u + Vector2(cos(a), sin(a)) * 8 * u, 6 * u, Color(0.75, 0.55, 1.0))
	draw_circle(c + Vector2(-8, -24) * u, 5 * u, Color(1, 0.85, 0.3))
	draw_circle(c + Vector2(20, 2) * u, 11 * u, Color(1.0, 0.55, 0.12))
	draw_line(c + Vector2(20, -9) * u, c + Vector2(22, -14) * u, Color(0.35, 0.6, 0.25), 3 * u)

func _sock(c: Vector2, u: float) -> void:
	draw_line(c + Vector2(-36, -24) * u, c + Vector2(36, -24) * u, Color(0.6, 0.6, 0.65), 2 * u)
	var col := Color(0.6, 0.5, 1.0)
	draw_rect(Rect2(c + Vector2(-8, -24) * u, Vector2(16, 34) * u), col)
	draw_circle(c + Vector2(4, 14) * u, 12 * u, col)
	draw_rect(Rect2(c + Vector2(-8, 10) * u, Vector2(26, 12) * u), col)
	draw_rect(Rect2(c + Vector2(-8, -20) * u, Vector2(16, 6) * u), Color.WHITE)
	draw_rect(Rect2(c + Vector2(-3, -30) * u, Vector2(6, 10) * u), Color(0.9, 0.3, 0.3))

func _hose(c: Vector2, u: float) -> void:
	draw_circle(c + Vector2(-14, -8) * u, 11 * u, Color(0.9, 0.25, 0.3))
	draw_circle(c + Vector2(-14, -8) * u, 4 * u, Color(1, 1, 1, 0.9))
	draw_rect(Rect2(c + Vector2(-18, 2) * u, Vector2(8, 10) * u), Color(0.6, 0.6, 0.65))
	for i in 7:
		var a := -0.6 + i * 0.25
		var p := c + Vector2(10, 14) * u + Vector2(sin(a), -cos(a)) * (14 + (i % 3) * 7) * u
		draw_circle(p, 3.5 * u, Color(0.35, 0.65, 1.0))
	draw_rect(Rect2(c + Vector2(4, 14) * u, Vector2(12, 6) * u), Color(0.95, 0.8, 0.2))

func _butterflies(c: Vector2, u: float) -> void:
	for b in [[Vector2(-10, 4), 1.0, Color(1.0, 0.6, 0.15)], [Vector2(16, -14), 0.65, Color(0.5, 0.75, 1.0)]]:
		var p: Vector2 = c + b[0] * u
		var s: float = b[1] * u
		draw_circle(p + Vector2(-10, -6) * s, 10 * s, b[2])
		draw_circle(p + Vector2(10, -6) * s, 10 * s, b[2])
		draw_circle(p + Vector2(-7, 8) * s, 7 * s, b[2].lightened(0.3))
		draw_circle(p + Vector2(7, 8) * s, 7 * s, b[2].lightened(0.3))
		draw_line(p + Vector2(0, -12) * s, p + Vector2(0, 14) * s, Color(0.2, 0.15, 0.2), 4 * s)

func _pumpkin(c: Vector2, u: float) -> void:
	draw_rect(Rect2(c + Vector2(-36, 14) * u, Vector2(72, 14) * u), Color(0.35, 0.65, 1.0))
	for o in [-10, 0, 10]:
		draw_circle(c + Vector2(o, 0) * u, 16 * u, Color(1.0, 0.55, 0.12) if o != 0 else Color(1.0, 0.62, 0.2))
	draw_line(c + Vector2(0, -16) * u, c + Vector2(4, -26) * u, Color(0.35, 0.6, 0.25), 5 * u)

func _leaves(c: Vector2, u: float) -> void:
	var cols := [Color(1.0, 0.55, 0.15), Color(0.95, 0.3, 0.2), Color(1.0, 0.8, 0.2)]
	draw_colored_polygon(PackedVector2Array([c + Vector2(-30, 22) * u, c + Vector2(-14, 0) * u, c + Vector2(0, -8) * u, c + Vector2(14, 0) * u, c + Vector2(30, 22) * u]), Color(0.85, 0.45, 0.15))
	for i in 7:
		var p := c + Vector2(-24 + i * 8, -14 - (i % 3) * 8) * u
		draw_colored_polygon(PackedVector2Array([p + Vector2(-6, 0) * u, p + Vector2(0, -4) * u, p + Vector2(6, 0) * u, p + Vector2(0, 4) * u]), cols[i % 3])

func _gnome(c: Vector2, u: float) -> void:
	draw_colored_polygon(PackedVector2Array([c + Vector2(-14, 28) * u, c + Vector2(14, 28) * u, c + Vector2(10, 0) * u, c + Vector2(-10, 0) * u]), Color(0.3, 0.5, 0.95))
	draw_circle(c + Vector2(0, -4) * u, 10 * u, Color(0.98, 0.82, 0.7))
	draw_colored_polygon(PackedVector2Array([c + Vector2(-10, 0) * u, c + Vector2(10, 0) * u, c + Vector2(0, 18) * u]), Color.WHITE)
	draw_colored_polygon(PackedVector2Array([c + Vector2(-12, -8) * u, c + Vector2(12, -8) * u, c + Vector2(2, -36) * u]), Color(0.95, 0.25, 0.3))
	draw_circle(c + Vector2(0, -2) * u, 3 * u, Color(1.0, 0.6, 0.55))

func _bed(c: Vector2, u: float) -> void:
	# A round cat bed with a cushion and a curled-up tail.
	draw_circle(c + Vector2(0, 10) * u, 32 * u, Color(0.55, 0.45, 0.85))
	draw_circle(c + Vector2(0, 10) * u, 23 * u, Color(0.8, 0.72, 1.0))
	draw_arc(c + Vector2(0, 8) * u, 12 * u, PI * 0.9, PI * 2.2, 16, Color(0.95, 0.6, 0.25), 8 * u, true)
	draw_circle(c + Vector2(-9, 0) * u, 8 * u, Color(0.95, 0.6, 0.25))
	for s in [-1, 1]:
		draw_colored_polygon(PackedVector2Array([c + Vector2(-9 + s * 6, -4) * u, c + Vector2(-9 + s * 8, -14) * u, c + Vector2(-9 + s * 1, -7) * u]), Color(0.95, 0.6, 0.25))
	draw_string(ThemeDB.fallback_font, c + Vector2(12, -18) * u, "z", HORIZONTAL_ALIGNMENT_LEFT, -1, int(20 * u), Color(0.3, 0.3, 0.6))

func _market(c: Vector2, u: float) -> void:
	draw_rect(Rect2(c + Vector2(-38, 16) * u, Vector2(76, 12) * u), Color(0.9, 0.6, 0.38))
	draw_rect(Rect2(c + Vector2(-28, 0) * u, Vector2(56, 16) * u), Color(0.7, 0.45, 0.3))
	for i in 6:
		var x := -32 + i * 11
		draw_colored_polygon(PackedVector2Array([c + Vector2(x, -22) * u, c + Vector2(x + 11, -22) * u, c + Vector2(x + 11, -10) * u, c + Vector2(x, -10) * u]), Color(1.0, 0.55, 0.15) if i % 2 == 0 else Color(1.0, 0.92, 0.7))
		draw_circle(c + Vector2(x + 5.5, -10) * u, 5.5 * u, Color(1.0, 0.55, 0.15) if i % 2 == 0 else Color(1.0, 0.92, 0.7))
	for k in 3:
		draw_circle(c + Vector2(-14 + k * 14, -2) * u, 6 * u, [Color(0.3, 0.7, 0.3), Color(1.0, 0.55, 0.1), Color(0.95, 0.85, 0.2)][k])
	for i in 5:
		draw_circle(c + Vector2(-30 + i * 15, -32 + (i % 2) * 3) * u, 3 * u, [Color(1, 0.85, 0.3), Color(1, 0.45, 0.35), Color(0.5, 0.85, 1.0)][i % 3])

func _yarn(c: Vector2, u: float) -> void:
	var col := Color(0.95, 0.4, 0.55)
	draw_circle(c + Vector2(-6, -2) * u, 22 * u, col)
	for k in 3:
		draw_arc(c + Vector2(-6, -2) * u, (8 + k * 6) * u, 0.3 + k, 2.6 + k, 10, col.darkened(0.25), 2.5 * u, true)
	draw_polyline(PackedVector2Array([c + Vector2(14, 10) * u, c + Vector2(24, 20) * u, c + Vector2(16, 28) * u, c + Vector2(30, 32) * u]), col, 3 * u, true)

func _balloons(c: Vector2, u: float) -> void:
	var cols := [Color(1.0, 0.3, 0.35), Color(1.0, 0.8, 0.2), Color(0.35, 0.65, 1.0)]
	for i in 3:
		var p := c + Vector2(-16 + i * 16, -14 + (i % 2) * 8) * u
		draw_line(p + Vector2(0, 12) * u, c + Vector2(0, 32) * u, Color(0.5, 0.5, 0.55), 1.5 * u)
		draw_circle(p, 12 * u, cols[i])
		draw_circle(p + Vector2(-4, -4) * u, 3 * u, Color(1, 1, 1, 0.7))

func _melon(c: Vector2, u: float) -> void:
	draw_rect(Rect2(c + Vector2(-36, -6) * u, Vector2(40, 6) * u), Color(0.65, 0.42, 0.28))
	draw_circle(c + Vector2(14, 14) * u, 17 * u, Color(0.3, 0.7, 0.3))
	for k in 3:
		draw_arc(c + Vector2(14, 14) * u, (5 + k * 5) * u, -1.2, 1.2, 8, Color(0.2, 0.5, 0.22), 2.5 * u, true)
	draw_polyline(PackedVector2Array([c + Vector2(-4, -2) * u, c + Vector2(2, 4) * u]), Color(0.4, 0.3, 0.3), 2 * u, true)

func _hats(c: Vector2, u: float) -> void:
	draw_line(c + Vector2(-6, 30) * u, c + Vector2(10, -28) * u, Color(0.55, 0.35, 0.2), 5 * u)
	for h in [[Vector2(-16, 6), Color(0.95, 0.3, 0.3)], [Vector2(14, -12), Color(0.3, 0.55, 0.95)], [Vector2(20, 22), Color(1.0, 0.8, 0.2)]]:
		var p: Vector2 = c + h[0] * u
		draw_rect(Rect2(p + Vector2(-12, 0) * u, Vector2(24, 4) * u), h[1])
		draw_rect(Rect2(p + Vector2(-7, -10) * u, Vector2(14, 10) * u), h[1])

func _drum(c: Vector2, u: float) -> void:
	draw_rect(Rect2(c + Vector2(-24, -8) * u, Vector2(48, 30) * u), Color(0.95, 0.35, 0.3))
	draw_circle(c + Vector2(0, -8) * u, 1, Color.TRANSPARENT)
	draw_colored_polygon(PackedVector2Array([c + Vector2(-24, -8) * u, c + Vector2(24, -8) * u, c + Vector2(24, -2) * u, c + Vector2(-24, -2) * u]), Color(0.98, 0.92, 0.82))
	for i in 4:
		draw_line(c + Vector2(-20 + i * 13, -2) * u, c + Vector2(-14 + i * 13, 22) * u, Color(1.0, 0.85, 0.3), 2 * u)
	draw_line(c + Vector2(10, -30) * u, c + Vector2(2, -12) * u, Color(0.55, 0.35, 0.2), 3 * u)
	draw_circle(c + Vector2(10, -30) * u, 4 * u, Color(0.95, 0.9, 0.8))

func _box(c: Vector2, u: float) -> void:
	var card := Color(0.82, 0.62, 0.4)
	draw_rect(Rect2(c + Vector2(-26, -4) * u, Vector2(52, 30) * u), card)
	draw_colored_polygon(PackedVector2Array([c + Vector2(-26, -4) * u, c + Vector2(-34, -16) * u, c + Vector2(-8, -16) * u, c + Vector2(0, -4) * u]), card.lightened(0.1))
	draw_colored_polygon(PackedVector2Array([c + Vector2(26, -4) * u, c + Vector2(34, -16) * u, c + Vector2(8, -16) * u, c + Vector2(0, -4) * u]), card.lightened(0.1))
	# Two little ears poking out.
	for s in [-1, 1]:
		draw_colored_polygon(PackedVector2Array([c + Vector2(s * 4, -4) * u, c + Vector2(s * 10, -18) * u, c + Vector2(s * 14, -4) * u]), Color(0.95, 0.6, 0.25))

## A little cat head wearing each dress-up item.
func _wear(c: Vector2, u: float, o: String) -> void:
	var fur := Color(0.95, 0.6, 0.25)
	for s in [-1, 1]:
		draw_colored_polygon(PackedVector2Array([c + Vector2(s * 22, 0) * u, c + Vector2(s * 18, -24) * u, c + Vector2(s * 6, -12) * u]), fur)
	draw_circle(c + Vector2(0, 6) * u, 22 * u, fur)
	for s in [-1, 1]:
		draw_circle(c + Vector2(s * 8, 4) * u, 3.5 * u, Color(0.1, 0.1, 0.1))
	draw_colored_polygon(PackedVector2Array([c + Vector2(-3, 10) * u, c + Vector2(3, 10) * u, c + Vector2(0, 14) * u]), Color(0.95, 0.5, 0.6))
	match o:
		"bow":
			draw_colored_polygon(PackedVector2Array([c + Vector2(8, -14) * u, c + Vector2(-4, -22) * u, c + Vector2(-4, -6) * u]), Color(0.95, 0.2, 0.35))
			draw_colored_polygon(PackedVector2Array([c + Vector2(8, -14) * u, c + Vector2(20, -22) * u, c + Vector2(20, -6) * u]), Color(0.95, 0.2, 0.35))
			draw_circle(c + Vector2(8, -14) * u, 4 * u, Color(0.85, 0.15, 0.3))
		"collar":
			draw_rect(Rect2(c + Vector2(-16, 24) * u, Vector2(32, 6) * u), Color(0.2, 0.45, 0.95))
			draw_circle(c + Vector2(0, 33) * u, 5 * u, Color(1.0, 0.82, 0.2))
		"flowers":
			var cols := [Color(1.0, 0.55, 0.75), Color(1.0, 0.95, 0.4), Color(0.7, 0.55, 1.0), Color(1, 1, 1), Color(1.0, 0.55, 0.75)]
			for i in 5:
				var a := PI * (1.15 + i * 0.175)
				draw_circle(c + Vector2(0, 6) * u + Vector2(cos(a), sin(a)) * 20 * u, 5 * u, cols[i])
		"party":
			draw_colored_polygon(PackedVector2Array([c + Vector2(-10, -14) * u, c + Vector2(10, -14) * u, c + Vector2(2, -40) * u]), Color(0.35, 0.65, 1.0))
			draw_circle(c + Vector2(2, -40) * u, 4 * u, Color(1.0, 0.85, 0.2))
		"crown":
			draw_colored_polygon(PackedVector2Array([c + Vector2(-14, -12) * u, c + Vector2(-14, -28) * u, c + Vector2(-7, -20) * u, c + Vector2(0, -32) * u, c + Vector2(7, -20) * u, c + Vector2(14, -28) * u, c + Vector2(14, -12) * u]), Color(1.0, 0.8, 0.2))
			draw_circle(c + Vector2(0, -16) * u, 3 * u, Color(0.95, 0.25, 0.35))

func _house(c: Vector2, u: float) -> void:
	# A cosy room seen through a cut-away doll's house: walls, a window and a sofa.
	draw_colored_polygon(PackedVector2Array([c + Vector2(-36, -6) * u, c + Vector2(0, -36) * u, c + Vector2(36, -6) * u]), Color(0.95, 0.5, 0.45))
	draw_rect(Rect2(c + Vector2(-30, -6) * u, Vector2(60, 36) * u), Color(1.0, 0.88, 0.72))
	draw_rect(Rect2(c + Vector2(-30, 16) * u, Vector2(60, 14) * u), Color(0.55, 0.8, 0.68))
	draw_rect(Rect2(c + Vector2(6, 0) * u, Vector2(16, 12) * u), Color(0.6, 0.85, 1.0))
	draw_rect(Rect2(c + Vector2(-24, 10) * u, Vector2(24, 12) * u), Color(0.4, 0.5, 0.9))
	draw_rect(Rect2(c + Vector2(-24, 4) * u, Vector2(24, 7) * u), Color(0.35, 0.45, 0.82))

func _milk(c: Vector2, u: float) -> void:
	draw_rect(Rect2(c + Vector2(-14, -14) * u, Vector2(28, 44) * u), Color(1, 1, 1))
	draw_rect(Rect2(c + Vector2(-14, 2) * u, Vector2(28, 14) * u), Color(0.35, 0.6, 1.0))
	draw_colored_polygon(PackedVector2Array([c + Vector2(-14, -14) * u, c + Vector2(0, -30) * u, c + Vector2(14, -14) * u]), Color(0.35, 0.6, 1.0))
	draw_rect(Rect2(c + Vector2(-14, -14) * u, Vector2(28, 44) * u), Color(0.3, 0.3, 0.4), false, 2 * u)
	draw_circle(c + Vector2(0, 9) * u, 4 * u, Color(1, 1, 1))

func _vase(c: Vector2, u: float) -> void:
	var cols := [Color(1.0, 0.4, 0.5), Color(1.0, 0.85, 0.3), Color(0.8, 0.5, 1.0)]
	for k in 3:
		var tip := c + Vector2(-12 + k * 12, -28 + (k % 2) * 6) * u
		draw_line(c + Vector2(0, -4) * u, tip, Color(0.3, 0.65, 0.3), 3 * u)
		draw_circle(tip, 7 * u, cols[k])
	draw_colored_polygon(PackedVector2Array([c + Vector2(-10, -6) * u, c + Vector2(10, -6) * u, c + Vector2(16, 30) * u, c + Vector2(-16, 30) * u]), Color(0.35, 0.75, 0.95))
	draw_line(c + Vector2(26, 20) * u, c + Vector2(34, 30) * u, Color(0.3, 0.3, 0.4), 3 * u)
	draw_line(c + Vector2(-26, 20) * u, c + Vector2(-34, 30) * u, Color(0.3, 0.3, 0.4), 3 * u)

func _sofa(c: Vector2, u: float) -> void:
	var col := Color(0.4, 0.5, 0.9)
	draw_rect(Rect2(c + Vector2(-30, -14) * u, Vector2(60, 20) * u), col.darkened(0.1))
	draw_rect(Rect2(c + Vector2(-34, 2) * u, Vector2(68, 18) * u), col)
	draw_rect(Rect2(c + Vector2(-38, -2) * u, Vector2(10, 22) * u), col.darkened(0.05))
	draw_rect(Rect2(c + Vector2(28, -2) * u, Vector2(10, 22) * u), col.darkened(0.05))
	for k in 3:
		draw_line(c + Vector2(-8 + k * 7, -10) * u, c + Vector2(-12 + k * 7, 14) * u, Color(1, 1, 1), 2.5 * u)

func _blocks(c: Vector2, u: float) -> void:
	var cols := [Color(0.95, 0.3, 0.3), Color(0.3, 0.6, 1.0), Color(1.0, 0.85, 0.2), Color(0.4, 0.85, 0.4)]
	for i in 4:
		var p := c + Vector2(-10 + (i % 2) * 4, 18 - i * 15) * u
		draw_rect(Rect2(p, Vector2(16, 14) * u), cols[i])
		draw_rect(Rect2(p, Vector2(16, 14) * u), Color(0.3, 0.3, 0.4), false, 1.5 * u)
	draw_arc(c + Vector2(14, -10) * u, 12 * u, -1.2, 0.6, 8, Color(0.3, 0.3, 0.4), 2.5 * u, true)

func _piano(c: Vector2, u: float) -> void:
	var cols := [Color(1.0, 0.35, 0.35), Color(1.0, 0.6, 0.25), Color(1.0, 0.88, 0.3), Color(0.45, 0.85, 0.4), Color(0.35, 0.55, 1.0), Color(0.65, 0.45, 1.0)]
	for i in 6:
		draw_rect(Rect2(c + Vector2(-33 + i * 11, -6) * u, Vector2(10, 32) * u), cols[i])
	for i in 5:
		if i != 2:
			draw_rect(Rect2(c + Vector2(-26 + i * 11, -6) * u, Vector2(6, 18) * u), Color(0.15, 0.15, 0.2))
	draw_circle(c + Vector2(10, -24) * u, 5 * u, Color(0.3, 0.3, 0.4))
	draw_line(c + Vector2(14, -24) * u, c + Vector2(14, -38) * u, Color(0.3, 0.3, 0.4), 2.5 * u)
	draw_line(c + Vector2(14, -38) * u, c + Vector2(22, -34) * u, Color(0.3, 0.3, 0.4), 2.5 * u)

func _mouse(c: Vector2, u: float) -> void:
	var grey := Color(0.7, 0.72, 0.8)
	var body := PackedVector2Array()
	for i in 24:
		var a := TAU * i / 24.0
		body.append(c + Vector2(cos(a) * 24 + 2, sin(a) * 14 + 6) * u)
	draw_colored_polygon(body, grey)
	draw_circle(c + Vector2(-14, -8) * u, 8 * u, Color(1.0, 0.7, 0.8))
	draw_circle(c + Vector2(-20, 6) * u, 2.5 * u, Color(0.1, 0.1, 0.15))
	draw_circle(c + Vector2(-25, 10) * u, 3 * u, Color(1.0, 0.6, 0.7))
	draw_polyline(PackedVector2Array([c + Vector2(26, 8) * u, c + Vector2(34, 0) * u, c + Vector2(38, 10) * u]), Color(1.0, 0.65, 0.75), 2.5 * u, true)
	draw_line(c + Vector2(4, -8) * u, c + Vector2(4, -18) * u, Color(1.0, 0.8, 0.3), 3 * u)
	draw_rect(Rect2(c + Vector2(-4, -24) * u, Vector2(16, 6) * u), Color(1.0, 0.8, 0.3))

func _pad(c: Vector2, u: float) -> void:
	# A chunky gamepad.
	var col := Color(0.45, 0.5, 0.85)
	draw_circle(c + Vector2(-20, 4) * u, 16 * u, col)
	draw_circle(c + Vector2(20, 4) * u, 16 * u, col)
	draw_rect(Rect2(c + Vector2(-22, -12) * u, Vector2(44, 26) * u), col)
	draw_rect(Rect2(c + Vector2(-27, -1) * u, Vector2(14, 5) * u), Color(1, 1, 1))
	draw_rect(Rect2(c + Vector2(-22.5, -6) * u, Vector2(5, 15) * u), Color(1, 1, 1))
	var bc := [Color(0.4, 0.85, 0.4), Color(1.0, 0.35, 0.35), Color(0.35, 0.6, 1.0), Color(1.0, 0.85, 0.3)]
	var bp := [Vector2(20, 8), Vector2(27, 1), Vector2(13, 1), Vector2(20, -6)]
	for i in 4:
		draw_circle(c + bp[i] * u, 3.8 * u, bc[i])

func _cat_head(p: Vector2, u: float, col := Color(1.0, 0.65, 0.25)) -> void:
	draw_colored_polygon(PackedVector2Array([p + Vector2(-14, -4) * u, p + Vector2(-12, -20) * u, p + Vector2(-3, -10) * u]), col)
	draw_colored_polygon(PackedVector2Array([p + Vector2(14, -4) * u, p + Vector2(12, -20) * u, p + Vector2(3, -10) * u]), col)
	draw_circle(p, 14 * u, col)
	draw_circle(p + Vector2(-5, -2) * u, 2.2 * u, Color(0.1, 0.1, 0.15))
	draw_circle(p + Vector2(5, -2) * u, 2.2 * u, Color(0.1, 0.1, 0.15))

func _act_jump(c: Vector2, u: float) -> void:
	_cat_head(c + Vector2(-8, 10) * u, u)
	draw_line(c + Vector2(20, 26) * u, c + Vector2(20, -22) * u, Color(0.35, 0.7, 0.35), 6 * u)
	draw_colored_polygon(PackedVector2Array([c + Vector2(10, -16) * u, c + Vector2(20, -32) * u, c + Vector2(30, -16) * u]), Color(0.35, 0.7, 0.35))

func _act_grab(c: Vector2, u: float) -> void:
	_cat_head(c + Vector2(-10, -2) * u, u)
	# A fish held in the mouth.
	var body := PackedVector2Array()
	for i in 16:
		var a := TAU * i / 16.0
		body.append(c + Vector2(cos(a) * 14 + 14, sin(a) * 7 + 12) * u)
	draw_colored_polygon(body, Color(0.45, 0.65, 0.85))
	draw_colored_polygon(PackedVector2Array([c + Vector2(26, 12) * u, c + Vector2(36, 4) * u, c + Vector2(36, 20) * u]), Color(0.35, 0.55, 0.78))

func _act_meow(c: Vector2, u: float) -> void:
	_cat_head(c + Vector2(-12, 10) * u, u)
	for k in 3:
		draw_arc(c + Vector2(4, 8) * u, (10 + k * 8) * u, -0.9, 0.3, 8, Color(0.55, 0.4, 0.85), 3 * u, true)

func _friends(c: Vector2, u: float) -> void:
	# Two cats side by side.
	_cat_head(c + Vector2(-14, 6) * u, u, Color(1.0, 0.65, 0.25))
	_cat_head(c + Vector2(15, 8) * u, u, Color(0.6, 0.62, 0.68))
	draw_circle(c + Vector2(0, -22) * u, 5 * u, Color(1.0, 0.5, 0.6))
	draw_circle(c + Vector2(6, -22) * u, 5 * u, Color(1.0, 0.5, 0.6))
	draw_colored_polygon(PackedVector2Array([c + Vector2(-4.5, -20) * u, c + Vector2(10.5, -20) * u, c + Vector2(3, -12) * u]), Color(1.0, 0.5, 0.6))

func _host(c: Vector2, u: float) -> void:
	# A cat calling out: come and play.
	_cat_head(c + Vector2(-12, 10) * u, u)
	for k in 3:
		draw_arc(c + Vector2(-12, 0) * u, (22 + k * 8) * u, -1.2, -0.2, 8, Color(0.4, 0.7, 0.5), 3 * u, true)

func _park(c: Vector2, u: float) -> void:
	# A round tree, a little pond with a duck and a bench on green grass.
	draw_rect(Rect2(c + Vector2(-34, 6) * u, Vector2(68, 24) * u), Color(0.5, 0.78, 0.45))
	draw_rect(Rect2(c + Vector2(-20, -10) * u, Vector2(6, 22) * u), Color(0.6, 0.42, 0.3))
	draw_circle(c + Vector2(-17, -18) * u, 15 * u, Color(0.35, 0.65, 0.38))
	var pond := PackedVector2Array()
	for i in 20:
		var a := TAU * i / 20.0
		pond.append(c + Vector2(14 + cos(a) * 18, 18 + sin(a) * 7) * u)
	draw_colored_polygon(pond, Color(0.45, 0.72, 0.95))
	draw_circle(c + Vector2(12, 12) * u, 5 * u, Color(1, 1, 1))
	draw_circle(c + Vector2(8, 7) * u, 3.5 * u, Color(0.45, 0.65, 0.5))
	draw_colored_polygon(PackedVector2Array([c + Vector2(4, 6) * u, c + Vector2(0, 8) * u, c + Vector2(4, 9) * u]), Color(0.95, 0.65, 0.3))
	draw_rect(Rect2(c + Vector2(4, -8) * u, Vector2(28, 4) * u), Color(0.72, 0.52, 0.36))
	draw_rect(Rect2(c + Vector2(4, -16) * u, Vector2(28, 4) * u), Color(0.72, 0.52, 0.36))
	draw_line(c + Vector2(7, -4) * u, c + Vector2(7, 4) * u, Color(0.4, 0.4, 0.45), 2.5 * u)
	draw_line(c + Vector2(29, -4) * u, c + Vector2(29, 4) * u, Color(0.4, 0.4, 0.45), 2.5 * u)

func _slide(c: Vector2, u: float) -> void:
	# Ladder on the left, a long chute down to the right, and a whoosh line.
	var metal := Color(0.5, 0.55, 0.65)
	draw_line(c + Vector2(-28, 30) * u, c + Vector2(-28, -22) * u, metal, 3 * u)
	draw_line(c + Vector2(-16, 30) * u, c + Vector2(-16, -22) * u, metal, 3 * u)
	for k in 4:
		draw_line(c + Vector2(-28, 20 - k * 12) * u, c + Vector2(-16, 20 - k * 12) * u, metal, 2.5 * u)
	draw_rect(Rect2(c + Vector2(-30, -26) * u, Vector2(18, 5) * u), Color(0.72, 0.52, 0.36))
	draw_line(c + Vector2(-12, -22) * u, c + Vector2(30, 26) * u, Color(0.95, 0.8, 0.35), 9 * u)
	draw_line(c + Vector2(-12, -28) * u, c + Vector2(30, 20) * u, Color(0.95, 0.55, 0.5), 3 * u)
	draw_arc(c + Vector2(20, -10) * u, 10 * u, 0.2, 1.6, 8, Color(0.3, 0.3, 0.4), 2.5 * u)

func _swing(c: Vector2, u: float) -> void:
	var metal := Color(0.5, 0.55, 0.65)
	draw_line(c + Vector2(-30, 30) * u, c + Vector2(-20, -26) * u, metal, 4 * u)
	draw_line(c + Vector2(30, 30) * u, c + Vector2(20, -26) * u, metal, 4 * u)
	draw_line(c + Vector2(-22, -26) * u, c + Vector2(22, -26) * u, metal, 4 * u)
	# The seat, swung out to one side.
	var a := 0.45
	var piv := c + Vector2(0, -26) * u
	var seat := piv + Vector2(sin(a), cos(a)) * 44 * u
	draw_line(piv + Vector2(-6, 0) * u, seat + Vector2(-8, 0) * u, Color(0.6, 0.6, 0.65), 2 * u)
	draw_line(piv + Vector2(6, 0) * u, seat + Vector2(8, 0) * u, Color(0.6, 0.6, 0.65), 2 * u)
	draw_rect(Rect2(seat + Vector2(-11, -2) * u, Vector2(22, 6) * u), Color(0.95, 0.55, 0.5))
	draw_arc(piv, 34 * u, 0.9, 1.9, 10, Color(0.3, 0.3, 0.4, 0.6), 2.5 * u)

func _chime(c: Vector2, u: float) -> void:
	var cols := [Color(1.0, 0.6, 0.6), Color(1.0, 0.8, 0.5), Color(0.75, 0.9, 0.6), Color(0.6, 0.8, 1.0), Color(0.8, 0.65, 1.0)]
	draw_line(c + Vector2(-28, -30) * u, c + Vector2(28, -30) * u, Color(0.6, 0.5, 0.45), 4 * u)
	for i in 5:
		var x := -20 + i * 10
		var tip := 24 - i * 5
		draw_line(c + Vector2(x, -30) * u, c + Vector2(x, -24) * u, Color(0.5, 0.5, 0.55), 1.5 * u)
		draw_line(c + Vector2(x, -24) * u, c + Vector2(x, tip) * u, cols[i], 6 * u)
	draw_arc(c + Vector2(30, 6) * u, 8 * u, -1.0, 1.0, 8, Color(0.3, 0.3, 0.4), 2.5 * u)
	draw_arc(c + Vector2(-30, 6) * u, 8 * u, PI - 1.0, PI + 1.0, 8, Color(0.3, 0.3, 0.4), 2.5 * u)

func _sandwich(c: Vector2, u: float) -> void:
	# A triangle sandwich seen from the side: bread, lettuce, filling, bread.
	var bread := Color(0.98, 0.88, 0.65)
	var crust := Color(0.8, 0.6, 0.38)
	var t := PackedVector2Array([c + Vector2(-30, 20) * u, c + Vector2(30, 20) * u, c + Vector2(-30, -24) * u])
	draw_colored_polygon(t, crust)
	draw_colored_polygon(PackedVector2Array([c + Vector2(-27, 17) * u, c + Vector2(22, 17) * u, c + Vector2(-27, -18) * u]), bread)
	draw_line(c + Vector2(-27, 4) * u, c + Vector2(4, 4) * u, Color(0.55, 0.78, 0.4), 6 * u)
	draw_line(c + Vector2(-27, 10) * u, c + Vector2(12, 10) * u, Color(1.0, 0.7, 0.65), 5 * u)

func _ducks(c: Vector2, u: float) -> void:
	# Water with a mother duck and a duckling, and a splash.
	draw_rect(Rect2(c + Vector2(-36, 12) * u, Vector2(72, 18) * u), Color(0.45, 0.72, 0.95))
	for d in [[Vector2(-8, 4), 1.0, Color(0.95, 0.93, 0.88), Color(0.4, 0.62, 0.48)], [Vector2(18, 10), 0.6, Color(1.0, 0.88, 0.5), Color(1.0, 0.88, 0.5)]]:
		var p: Vector2 = c + d[0] * u
		var s: float = d[1]
		var body := PackedVector2Array()
		for i in 18:
			var a := PI + PI * i / 17.0
			body.append(p + Vector2(cos(a) * 18 * s, -sin(a) * 9 * s + 0) * u)
		draw_colored_polygon(body, d[2])
		draw_circle(p + Vector2(-12, -14) * s * u, 7 * s * u, d[3])
		draw_colored_polygon(PackedVector2Array([p + Vector2(-18, -15) * s * u, p + Vector2(-26, -12) * s * u, p + Vector2(-18, -10) * s * u]), Color(0.95, 0.65, 0.3))
		draw_circle(p + Vector2(-13, -16) * s * u, 1.6 * u, Color(0.1, 0.1, 0.12))
	for k in 3:
		draw_circle(c + Vector2(-28 + k * 6, 6 - (k % 2) * 6) * u, 3 * u, Color(0.55, 0.8, 1.0))

func _ball(c: Vector2, u: float) -> void:
	# A striped ball rolling down a green slope.
	draw_colored_polygon(PackedVector2Array([c + Vector2(-36, -6) * u, c + Vector2(36, 30) * u, c + Vector2(-36, 30) * u]), Color(0.5, 0.78, 0.45))
	var b := c + Vector2(6, -8) * u
	draw_circle(b, 15 * u, Color(1.0, 0.96, 0.9))
	draw_arc(b, 15 * u, 0, TAU, 24, Color(0.3, 0.25, 0.4), 2 * u, true)
	draw_line(b + Vector2(-10, -11) * u, b + Vector2(10, 11) * u, Color(1.0, 0.55, 0.5), 5 * u)
	draw_line(b + Vector2(-13, 4) * u, b + Vector2(4, -13) * u, Color(0.5, 0.7, 1.0), 4 * u)
	for k in 2:
		draw_arc(b, (20 + k * 6) * u, -2.6, -1.6, 6, Color(0.3, 0.3, 0.4, 0.6), 2 * u)

func _boat_shape(p: Vector2, u: float, s: float) -> void:
	draw_colored_polygon(PackedVector2Array([p + Vector2(-26, 0) * s * u, p + Vector2(26, 0) * s * u, p + Vector2(18, 14) * s * u, p + Vector2(-20, 14) * s * u]), Color(0.4, 0.55, 0.8))
	draw_rect(Rect2(p + Vector2(-26, -3) * s * u, Vector2(52, 4) * s * u), Color(1, 1, 1))
	draw_rect(Rect2(p + Vector2(2, -16) * s * u, Vector2(14, 13) * s * u), Color(1.0, 0.95, 0.88))
	draw_rect(Rect2(p + Vector2(0, -19) * s * u, Vector2(18, 4) * s * u), Color(0.95, 0.5, 0.45))

func _harbour(c: Vector2, u: float) -> void:
	# Sky, sea, a little boat, a lighthouse and a wave.
	draw_rect(Rect2(c + Vector2(-33, -30) * u, Vector2(66, 40) * u), Color(0.85, 0.93, 1.0))
	draw_rect(Rect2(c + Vector2(-36, 10) * u, Vector2(72, 20) * u), Color(0.45, 0.7, 0.88))
	_boat_shape(c + Vector2(-8, 8) * u, u, 0.8)
	draw_colored_polygon(PackedVector2Array([c + Vector2(20, 10) * u, c + Vector2(32, 10) * u, c + Vector2(29, -24) * u, c + Vector2(23, -24) * u]), Color(0.97, 0.97, 0.95))
	draw_rect(Rect2(c + Vector2(21, 0) * u, Vector2(10, 6) * u), Color(0.95, 0.5, 0.45))
	draw_rect(Rect2(c + Vector2(21.5, -12) * u, Vector2(9, 6) * u), Color(0.95, 0.5, 0.45))
	draw_rect(Rect2(c + Vector2(22, -30) * u, Vector2(8, 6) * u), Color(1.0, 0.92, 0.6))
	draw_colored_polygon(PackedVector2Array([c + Vector2(21, -30) * u, c + Vector2(31, -30) * u, c + Vector2(26, -36) * u]), Color(0.95, 0.5, 0.45))
	draw_arc(c + Vector2(-20, 22) * u, 6 * u, PI, TAU, 8, Color(1, 1, 1), 2.5 * u)

func _bucket(c: Vector2, u: float) -> void:
	# A tipped bucket with fish sliding out.
	draw_colored_polygon(PackedVector2Array([c + Vector2(-30, -4) * u, c + Vector2(4, -16) * u, c + Vector2(10, 6) * u, c + Vector2(-24, 14) * u]), Color(0.55, 0.7, 0.9))
	draw_line(c + Vector2(4, -16) * u, c + Vector2(10, 6) * u, Color(0.35, 0.45, 0.6), 3 * u)
	for k in 2:
		var f := c + Vector2(18 + k * 12, 6 + k * 8) * u
		var body := PackedVector2Array()
		for i in 14:
			var a := TAU * i / 14.0
			body.append(f + Vector2(cos(a) * 9, sin(a) * 4) * u)
		draw_colored_polygon(body, Color(0.7, 0.78, 0.85))
		draw_colored_polygon(PackedVector2Array([f + Vector2(8, 0) * u, f + Vector2(14, -4) * u, f + Vector2(14, 4) * u]), Color(0.6, 0.68, 0.78))
	draw_rect(Rect2(c + Vector2(-36, 22) * u, Vector2(72, 4) * u), Color(0.72, 0.56, 0.42))

func _boatbell(c: Vector2, u: float) -> void:
	_boat_shape(c + Vector2(0, 14) * u, u, 1.1)
	draw_line(c + Vector2(-14, 10) * u, c + Vector2(-14, -24) * u, Color(0.65, 0.5, 0.38), 3 * u)
	draw_line(c + Vector2(-14, -24) * u, c + Vector2(-4, -24) * u, Color(0.65, 0.5, 0.38), 3 * u)
	draw_colored_polygon(PackedVector2Array([c + Vector2(-9, -22) * u, c + Vector2(1, -22) * u, c + Vector2(4, -10) * u, c + Vector2(-12, -10) * u]), Color(1.0, 0.8, 0.35))
	draw_arc(c + Vector2(10, -18) * u, 7 * u, -1.0, 1.0, 8, Color(0.3, 0.3, 0.4), 2.5 * u)

func _gulls(c: Vector2, u: float) -> void:
	for g in [Vector2(-14, -8), Vector2(14, -18), Vector2(6, 12)]:
		var p: Vector2 = c + g * u
		draw_polyline(PackedVector2Array([p + Vector2(-15, 2) * u, p + Vector2(-7, -6) * u, p, p + Vector2(7, -6) * u, p + Vector2(15, 2) * u]), Color(0.55, 0.6, 0.68), 4 * u, true)
		draw_circle(p + Vector2(0, 1) * u, 3 * u, Color(1, 1, 1))
	draw_rect(Rect2(c + Vector2(-36, 26) * u, Vector2(72, 4) * u), Color(0.45, 0.7, 0.88))

func _cap(c: Vector2, u: float) -> void:
	var col := Color(0.3, 0.4, 0.65)
	var dome := PackedVector2Array()
	for i in 17:
		var a := PI + PI * i / 16.0
		dome.append(c + Vector2(cos(a) * 24, sin(a) * 20 + 8) * u)
	draw_colored_polygon(dome, col)
	draw_colored_polygon(PackedVector2Array([c + Vector2(-24, 8) * u, c + Vector2(34, 8) * u, c + Vector2(30, 16) * u, c + Vector2(-24, 14) * u]), col.darkened(0.2))
	draw_circle(c + Vector2(0, -12) * u, 3.5 * u, Color(1, 1, 1))
	draw_rect(Rect2(c + Vector2(-20, 18) * u, Vector2(40, 12) * u), Color(0.72, 0.52, 0.36))

func _pots(c: Vector2, u: float) -> void:
	# Three lobster pots, the top one sliding off.
	var wood := Color(0.75, 0.6, 0.45)
	for r in [[Vector2(-26, 10), 0.0], [Vector2(-26, -8), 0.0], [Vector2(-8, -26), 0.35]]:
		var o: Vector2 = c + r[0] * u
		draw_set_transform(o + Vector2(16, 8) * u, r[1], Vector2.ONE)
		draw_rect(Rect2(Vector2(-16, -8) * u, Vector2(32, 16) * u), Color(0.95, 0.92, 0.85))
		for k in 4:
			draw_line(Vector2(-14 + k * 9.3, -8) * u, Vector2(-14 + k * 9.3, 8) * u, wood, 3 * u)
		draw_line(Vector2(-16, 8) * u, Vector2(16, 8) * u, wood, 3 * u)
		draw_line(Vector2(-16, -8) * u, Vector2(16, -8) * u, Color(0.4, 0.55, 0.7), 2.5 * u)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	draw_arc(c + Vector2(26, -14) * u, 9 * u, -0.5, 1.2, 8, Color(0.3, 0.3, 0.4), 2.5 * u)

func _buoy(c: Vector2, u: float) -> void:
	draw_rect(Rect2(c + Vector2(-36, 12) * u, Vector2(72, 18) * u), Color(0.45, 0.7, 0.88))
	draw_circle(c + Vector2(0, 4) * u, 18 * u, Color(1, 1, 1))
	draw_rect(Rect2(c + Vector2(-18, -2) * u, Vector2(36, 10) * u), Color(0.95, 0.45, 0.4))
	draw_line(c + Vector2(0, -14) * u, c + Vector2(0, -26) * u, Color(0.95, 0.45, 0.4), 4 * u)
	draw_arc(c + Vector2(-26, 14) * u, 6 * u, PI, TAU, 8, Color(1, 1, 1), 2.5 * u)
	draw_arc(c + Vector2(26, 14) * u, 6 * u, PI, TAU, 8, Color(1, 1, 1), 2.5 * u)

func _arrow(c: Vector2, u: float, dir: float) -> void:
	# A soft fat arrow for turning the book's pages.
	var col := Color(0.55, 0.45, 0.75)
	var pts := PackedVector2Array()
	for p in [Vector2(-24, -8), Vector2(2, -8), Vector2(2, -22), Vector2(26, 0), Vector2(2, 22), Vector2(2, 8), Vector2(-24, 8)]:
		pts.append(c + Vector2(p.x * dir, p.y) * u)
	draw_colored_polygon(pts, col)

func _croissant_shape(p: Vector2, u: float, s: float) -> void:
	var gold := Color(0.95, 0.72, 0.4)
	for k in 5:
		var a := -1.0 + k * 0.5
		var r := (7.0 if k in [0, 4] else 10.0) * s
		draw_circle(p + Vector2(sin(a) * 16, cos(a) * 7 - 4) * s * u, r * u, gold.darkened(0.08 * (k % 2)))

func _bakery(c: Vector2, u: float) -> void:
	# A shop front with a striped awning, a window with a loaf and a door.
	draw_rect(Rect2(c + Vector2(-30, -16) * u, Vector2(60, 46) * u), Color(1.0, 0.92, 0.84))
	for k in 6:
		draw_rect(Rect2(c + Vector2(-32 + k * 10.7, -24) * u, Vector2(10.7, 12) * u), Color(0.95, 0.6, 0.6) if k % 2 == 0 else Color(1, 1, 1))
	draw_rect(Rect2(c + Vector2(-24, -4) * u, Vector2(24, 18) * u), Color(0.75, 0.88, 1.0))
	draw_circle(c + Vector2(-12, 8) * u, 6 * u, Color(0.92, 0.68, 0.42))
	draw_rect(Rect2(c + Vector2(8, -2) * u, Vector2(14, 32) * u), Color(0.85, 0.55, 0.5))
	draw_circle(c + Vector2(19, 14) * u, 1.8 * u, Color(1.0, 0.85, 0.4))

func _flour(c: Vector2, u: float) -> void:
	# A flour sack and white paw prints.
	var sack := PackedVector2Array()
	for i in 20:
		var a := TAU * i / 20.0
		sack.append(c + Vector2(-12 + cos(a) * 16, 2 + sin(a) * 18) * u)
	draw_colored_polygon(sack, Color(0.95, 0.92, 0.85))
	draw_rect(Rect2(c + Vector2(-17, -22) * u, Vector2(10, 8) * u), Color(0.95, 0.92, 0.85))
	draw_rect(Rect2(c + Vector2(-18, -16) * u, Vector2(12, 3) * u), Color(0.85, 0.55, 0.5))
	draw_rect(Rect2(c + Vector2(-20, -2) * u, Vector2(16, 10) * u), Color(0.75, 0.82, 0.95))
	for k in 3:
		var p := c + Vector2(14 + (k % 2) * 8, 22 - k * 14) * u
		draw_circle(p, 4 * u, Color(0.75, 0.72, 0.68))
		for t in [Vector2(-4, -5), Vector2(0, -7), Vector2(4, -5)]:
			draw_circle(p + t * u, 1.8 * u, Color(0.75, 0.72, 0.68))

func _bread(c: Vector2, u: float) -> void:
	var cols := [Color(0.85, 0.6, 0.38), Color(0.95, 0.75, 0.48), Color(0.8, 0.55, 0.35)]
	for k in 3:
		var p := c + Vector2(-6 + k * 4, 18 - k * 15) * u
		var loaf := PackedVector2Array()
		for i in 16:
			var a := PI + PI * i / 15.0
			loaf.append(p + Vector2(cos(a) * 20, sin(a) * 9) * u)
		loaf.append(p + Vector2(20, 3) * u)
		loaf.append(p + Vector2(-20, 3) * u)
		draw_colored_polygon(loaf, cols[k])
		for s in 3:
			draw_line(p + Vector2(-8 + s * 8, -6) * u, p + Vector2(-5 + s * 8, -2) * u, cols[k].lightened(0.3), 2 * u)
	draw_arc(c + Vector2(26, -20) * u, 8 * u, -0.5, 1.2, 8, Color(0.3, 0.3, 0.4), 2.5 * u)

func _croissant(c: Vector2, u: float) -> void:
	_croissant_shape(c + Vector2(0, 4) * u, u, 1.3)
	draw_arc(c + Vector2(0, 14) * u, 24 * u, 0.3, PI - 0.3, 12, Color(1, 1, 1), 3 * u)

func _umbrella(c: Vector2, u: float) -> void:
	draw_line(c + Vector2(0, -20) * u, c + Vector2(0, 30) * u, Color(0.6, 0.6, 0.65), 3 * u)
	var cols := [Color(0.95, 0.6, 0.6), Color(1, 0.98, 0.94)]
	for k in 4:
		var x0 := -30 + k * 15
		draw_colored_polygon(PackedVector2Array([c + Vector2(0, -26) * u, c + Vector2(x0, -4) * u, c + Vector2(x0 + 15, -4) * u]), cols[k % 2])
	draw_polyline(PackedVector2Array([c + Vector2(0, -26) * u, c + Vector2(-30, -4) * u, c + Vector2(30, -4) * u, c + Vector2(0, -26) * u]), Color(0.75, 0.45, 0.45), 2 * u)
	draw_arc(c + Vector2(0, -12) * u, 34 * u, 3.6, 5.8, 12, Color(0.3, 0.3, 0.4, 0.6), 2.5 * u)
	draw_rect(Rect2(c + Vector2(-18, 22) * u, Vector2(36, 4) * u), Color(0.9, 0.88, 0.85))

func _cup(c: Vector2, u: float) -> void:
	draw_colored_polygon(PackedVector2Array([c + Vector2(-14, -10) * u, c + Vector2(14, -10) * u, c + Vector2(10, 14) * u, c + Vector2(-10, 14) * u]), Color(0.6, 0.78, 0.95))
	draw_arc(c + Vector2(15, 0) * u, 6 * u, -1.6, 1.6, 8, Color(0.6, 0.78, 0.95), 3 * u)
	draw_rect(Rect2(c + Vector2(-20, 14) * u, Vector2(40, 4) * u), Color(1, 1, 1))
	draw_rect(Rect2(c + Vector2(-20, 14) * u, Vector2(40, 4) * u), Color(0.5, 0.5, 0.55), false, 1.5 * u)
	draw_line(c + Vector2(-26, 26) * u, c + Vector2(-34, 34) * u, Color(0.3, 0.3, 0.4), 3 * u)
	draw_line(c + Vector2(26, 26) * u, c + Vector2(34, 34) * u, Color(0.3, 0.3, 0.4), 3 * u)
	for k in 3:
		draw_arc(c + Vector2(-6 + k * 6, -18) * u, 4 * u, PI * 0.6, PI * 1.4, 6, Color(0.7, 0.7, 0.75), 2 * u)

func _shopbell(c: Vector2, u: float) -> void:
	draw_line(c + Vector2(-26, -28) * u, c + Vector2(4, -28) * u, Color(0.5, 0.4, 0.35), 4 * u)
	draw_line(c + Vector2(0, -28) * u, c + Vector2(0, -18) * u, Color(0.5, 0.4, 0.35), 2 * u)
	draw_colored_polygon(PackedVector2Array([c + Vector2(-6, -18) * u, c + Vector2(6, -18) * u, c + Vector2(12, 4) * u, c + Vector2(-12, 4) * u]), Color(1.0, 0.8, 0.35))
	draw_circle(c + Vector2(0, 8) * u, 4 * u, Color(0.8, 0.6, 0.25))
	draw_rect(Rect2(c + Vector2(-16, 18) * u, Vector2(26, 14) * u), Color(0.8, 0.62, 0.42))
	draw_arc(c + Vector2(20, -8) * u, 7 * u, -1.0, 1.0, 8, Color(0.3, 0.3, 0.4), 2.5 * u)
	draw_arc(c + Vector2(-20, -8) * u, 7 * u, PI - 1.0, PI + 1.0, 8, Color(0.3, 0.3, 0.4), 2.5 * u)

func _farm(c: Vector2, u: float) -> void:
	# A red barn on a green hill under a pale sky.
	draw_rect(Rect2(c + Vector2(-33, -30) * u, Vector2(66, 40) * u), Color(0.85, 0.93, 1.0))
	draw_rect(Rect2(c + Vector2(-36, 8) * u, Vector2(72, 22) * u), Color(0.55, 0.78, 0.45))
	draw_rect(Rect2(c + Vector2(-18, -10) * u, Vector2(36, 26) * u), Color(0.85, 0.45, 0.4))
	draw_colored_polygon(PackedVector2Array([c + Vector2(-22, -10) * u, c + Vector2(0, -28) * u, c + Vector2(22, -10) * u]), Color(0.6, 0.55, 0.55))
	draw_rect(Rect2(c + Vector2(-7, 2) * u, Vector2(14, 14) * u), Color(0.7, 0.35, 0.32))
	draw_line(c + Vector2(-7, 2) * u, c + Vector2(7, 16) * u, Color(1, 1, 1), 2 * u)
	draw_line(c + Vector2(7, 2) * u, c + Vector2(-7, 16) * u, Color(1, 1, 1), 2 * u)

func _egg(c: Vector2, u: float) -> void:
	draw_colored_polygon(PackedVector2Array([c + Vector2(-26, 6) * u, c + Vector2(26, 6) * u, c + Vector2(20, 28) * u, c + Vector2(-20, 28) * u]), Color(0.82, 0.65, 0.42))
	draw_arc(c + Vector2(0, 6) * u, 26 * u, PI, TAU, 16, Color(0.75, 0.58, 0.38), 3 * u)
	var e := PackedVector2Array()
	for i in 24:
		var a := TAU * i / 24.0
		var r := 13.0 if sin(a) > 0 else 16.0
		e.append(c + Vector2(cos(a) * 11, sin(a) * r - 6) * u)
	draw_colored_polygon(e, Color(1.0, 0.95, 0.85))
	draw_arc(c + Vector2(28, -16) * u, 8 * u, -1.0, 1.0, 8, Color(0.3, 0.3, 0.4), 2.5 * u)

func _tractor(c: Vector2, u: float) -> void:
	var green := Color(0.55, 0.78, 0.55)
	draw_rect(Rect2(c + Vector2(-30, -6) * u, Vector2(36, 18) * u), green)
	draw_rect(Rect2(c + Vector2(2, -24) * u, Vector2(18, 20) * u), green.darkened(0.1))
	draw_rect(Rect2(c + Vector2(5, -20) * u, Vector2(12, 10) * u), Color(0.75, 0.88, 1.0))
	draw_line(c + Vector2(-22, -6) * u, c + Vector2(-22, -18) * u, Color(0.4, 0.4, 0.45), 3 * u)
	draw_circle(c + Vector2(14, 14) * u, 15 * u, Color(0.3, 0.3, 0.35))
	draw_circle(c + Vector2(14, 14) * u, 7 * u, Color(0.95, 0.85, 0.5))
	draw_circle(c + Vector2(-20, 20) * u, 9 * u, Color(0.3, 0.3, 0.35))
	draw_circle(c + Vector2(-20, 20) * u, 4 * u, Color(0.95, 0.85, 0.5))

func _trough(c: Vector2, u: float) -> void:
	draw_colored_polygon(PackedVector2Array([c + Vector2(-32, -4) * u, c + Vector2(32, -4) * u, c + Vector2(26, 20) * u, c + Vector2(-26, 20) * u]), Color(0.68, 0.7, 0.72))
	draw_rect(Rect2(c + Vector2(-28, -4) * u, Vector2(56, 6) * u), Color(0.45, 0.66, 0.82))
	for k in 4:
		draw_circle(c + Vector2(-12 + k * 8, -12 - (k % 2) * 8) * u, 3.5 * u, Color(0.55, 0.8, 1.0))
	draw_rect(Rect2(c + Vector2(-24, 20) * u, Vector2(6, 8) * u), Color(0.55, 0.55, 0.58))
	draw_rect(Rect2(c + Vector2(18, 20) * u, Vector2(6, 8) * u), Color(0.55, 0.55, 0.58))

func _pig(c: Vector2, u: float) -> void:
	var pink := Color(0.98, 0.75, 0.75)
	var body := PackedVector2Array()
	for i in 24:
		var a := TAU * i / 24.0
		body.append(c + Vector2(cos(a) * 26 + 4, sin(a) * 16 + 6) * u)
	draw_colored_polygon(body, pink)
	draw_circle(c + Vector2(-18, -4) * u, 13 * u, pink)
	draw_circle(c + Vector2(-28, -2) * u, 6 * u, pink.darkened(0.12))
	draw_circle(c + Vector2(-30, -3) * u, 1.3 * u, Color(0.5, 0.3, 0.3))
	draw_circle(c + Vector2(-26, -3) * u, 1.3 * u, Color(0.5, 0.3, 0.3))
	draw_colored_polygon(PackedVector2Array([c + Vector2(-20, -14) * u, c + Vector2(-10, -24) * u, c + Vector2(-8, -12) * u]), pink.darkened(0.08))
	draw_circle(c + Vector2(-18, -7) * u, 2 * u, Color(0.2, 0.2, 0.25))
	for x in [-6, 18]:
		draw_rect(Rect2(c + Vector2(x, 18) * u, Vector2(6, 10) * u), pink.darkened(0.06))
	# a little "!" for waking up
	draw_line(c + Vector2(22, -30) * u, c + Vector2(22, -18) * u, Color(0.3, 0.3, 0.4), 3.5 * u)
	draw_circle(c + Vector2(22, -13) * u, 2 * u, Color(0.3, 0.3, 0.4))

func _hay(c: Vector2, u: float) -> void:
	var hay := Color(0.95, 0.82, 0.45)
	draw_rect(Rect2(c + Vector2(-34, 8) * u, Vector2(68, 6) * u), Color(0.72, 0.55, 0.4))
	draw_rect(Rect2(c + Vector2(-30, -10) * u, Vector2(26, 18) * u), hay)
	draw_line(c + Vector2(-22, -10) * u, c + Vector2(-22, 8) * u, Color(0.75, 0.55, 0.4), 2 * u)
	draw_line(c + Vector2(-12, -10) * u, c + Vector2(-12, 8) * u, Color(0.75, 0.55, 0.4), 2 * u)
	draw_set_transform(c + Vector2(20, 16) * u, 0.5, Vector2.ONE)
	draw_rect(Rect2(Vector2(-13, -9) * u, Vector2(26, 18) * u), hay)
	draw_line(Vector2(-4, -9) * u, Vector2(-4, 9) * u, Color(0.75, 0.55, 0.4), 2 * u)
	draw_line(Vector2(5, -9) * u, Vector2(5, 9) * u, Color(0.75, 0.55, 0.4), 2 * u)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	draw_arc(c + Vector2(14, -6) * u, 9 * u, -0.6, 1.0, 8, Color(0.3, 0.3, 0.4), 2.5 * u)

func _scarecrow(c: Vector2, u: float) -> void:
	var wood := Color(0.72, 0.55, 0.4)
	draw_line(c + Vector2(0, -8) * u, c + Vector2(0, 32) * u, wood, 4 * u)
	draw_line(c + Vector2(-26, 2) * u, c + Vector2(26, 2) * u, wood, 4 * u)
	draw_rect(Rect2(c + Vector2(-10, -4) * u, Vector2(20, 20) * u), Color(0.6, 0.72, 0.9))
	draw_circle(c + Vector2(0, -12) * u, 8 * u, Color(0.95, 0.88, 0.72))
	# The hat flying off to the side.
	draw_set_transform(c + Vector2(18, -26) * u, -0.6, Vector2.ONE)
	draw_rect(Rect2(Vector2(-12, 2) * u, Vector2(24, 3) * u), Color(0.95, 0.82, 0.45))
	draw_rect(Rect2(Vector2(-6, -6) * u, Vector2(12, 9) * u), Color(0.95, 0.82, 0.45))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	draw_arc(c + Vector2(6, -26) * u, 10 * u, 3.4, 4.6, 8, Color(0.3, 0.3, 0.4), 2.5 * u)

# ---------------------------------------------------------------- beach

const _SAND := Color(0.95, 0.86, 0.66)
const _CORAL := Color(1.0, 0.58, 0.52)

func _beach(c: Vector2, u: float) -> void:
	# Sky, sea and sand with a striped parasol and the sun.
	draw_rect(Rect2(c + Vector2(-33, -30) * u, Vector2(66, 36) * u), Color(0.85, 0.93, 1.0))
	draw_circle(c + Vector2(20, -18) * u, 7 * u, Color(1.0, 0.88, 0.5))
	draw_rect(Rect2(c + Vector2(-36, 2) * u, Vector2(72, 10) * u), Color(0.45, 0.7, 0.88))
	draw_rect(Rect2(c + Vector2(-36, 12) * u, Vector2(72, 18) * u), _SAND)
	draw_line(c + Vector2(-10, -14) * u, c + Vector2(-10, 22) * u, Color(0.95, 0.95, 0.95), 2.5 * u)
	draw_colored_polygon(PackedVector2Array([c + Vector2(-28, -10) * u, c + Vector2(-10, -22) * u, c + Vector2(8, -10) * u]), _CORAL)
	draw_colored_polygon(PackedVector2Array([c + Vector2(-16, -10) * u, c + Vector2(-10, -22) * u, c + Vector2(-4, -10) * u]), Color(1, 1, 1))

func _castle(c: Vector2, u: float) -> void:
	var s := _SAND.darkened(0.12)
	# A squashed castle: towers leaning and a flag falling.
	draw_rect(Rect2(c + Vector2(-30, 12) * u, Vector2(60, 14) * u), s)
	draw_set_transform(c + Vector2(-16, 6) * u, -0.35, Vector2.ONE)
	draw_rect(Rect2(Vector2(-7, -12) * u, Vector2(14, 18) * u), s)
	draw_set_transform(c + Vector2(14, 8) * u, 0.4, Vector2.ONE)
	draw_rect(Rect2(Vector2(-7, -10) * u, Vector2(14, 16) * u), s)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	draw_line(c + Vector2(0, 4) * u, c + Vector2(8, -22) * u, Color(0.6, 0.5, 0.4), 2 * u)
	draw_colored_polygon(PackedVector2Array([c + Vector2(8, -22) * u, c + Vector2(20, -18) * u, c + Vector2(7, -14) * u]), _CORAL)
	for x in [-24, 24]:
		draw_circle(c + Vector2(x, 0) * u, 2.5 * u, s)

func _flipflop(c: Vector2, u: float) -> void:
	draw_set_transform(c, 0.5, Vector2.ONE)
	var sole := PackedVector2Array()
	for i in 24:
		var a := TAU * i / 24.0
		var w := 10.0 if sin(a) < 0 else 12.0
		sole.append(Vector2(cos(a) * w, sin(a) * 28) * u)
	draw_colored_polygon(sole, _CORAL)
	draw_line(Vector2(0, -14) * u, Vector2(-10, 0) * u, Color(1, 1, 1), 3 * u)
	draw_line(Vector2(0, -14) * u, Vector2(10, 0) * u, Color(1, 1, 1), 3 * u)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _beachball(c: Vector2, u: float) -> void:
	var p := c + Vector2(4, -4) * u
	draw_circle(p, 22 * u, Color(1, 1, 1))
	var cols := [_CORAL, Color(0.5, 0.75, 1.0), Color(1.0, 0.85, 0.4)]
	for k in 3:
		var pts := PackedVector2Array([p])
		for i in 7:
			var a := k * TAU / 3.0 + i * (TAU / 6.0) / 6.0
			pts.append(p + Vector2(cos(a), sin(a)) * 22 * u)
		draw_colored_polygon(pts, cols[k])
	draw_rect(Rect2(c + Vector2(-34, 22) * u, Vector2(40, 5) * u), Color(0.55, 0.75, 0.95))
	draw_arc(c + Vector2(-20, 0) * u, 10 * u, 2.0, 3.6, 8, Color(0.3, 0.3, 0.4), 2.5 * u)

func _vanhorn(c: Vector2, u: float) -> void:
	# The van from the side with a big cone on top, and sound lines from the front.
	draw_rect(Rect2(c + Vector2(-24, -8) * u, Vector2(46, 26) * u), Color(1.0, 0.94, 0.88))
	draw_rect(Rect2(c + Vector2(-24, 10) * u, Vector2(46, 8) * u), Color(0.95, 0.65, 0.72))
	draw_rect(Rect2(c + Vector2(10, -4) * u, Vector2(10, 9) * u), Color(0.6, 0.82, 0.95))
	for x in [-14, 12]:
		draw_circle(c + Vector2(x, 20) * u, 5 * u, Color(0.3, 0.3, 0.35))
	draw_colored_polygon(PackedVector2Array([c + Vector2(-10, -8) * u, c + Vector2(-2, -8) * u, c + Vector2(-6, -18) * u]), Color(0.9, 0.7, 0.45))
	draw_circle(c + Vector2(-6, -20) * u, 5 * u, Color(1.0, 0.8, 0.85))
	for k in 2:
		draw_arc(c + Vector2(24, 6) * u, (7 + k * 6) * u, -0.7, 0.7, 8, Color(0.3, 0.3, 0.4), 2.5 * u)

func _crabs(c: Vector2, u: float) -> void:
	# A rock pool with two crabs scuttling towards it.
	var pool := PackedVector2Array()
	for i in 20:
		var a := TAU * i / 20.0
		pool.append(c + Vector2(-12 + cos(a) * 20, 16 + sin(a) * 9) * u)
	draw_colored_polygon(pool, Color(0.45, 0.66, 0.8))
	for k in 2:
		var p := c + Vector2(14 + k * 4, -14 + k * 18) * u
		var red := Color(0.95, 0.5, 0.42)
		for s in [-1.0, 1.0]:
			draw_line(p + Vector2(6 * s, 2) * u, p + Vector2(12 * s, 7) * u, red, 2 * u)
			draw_circle(p + Vector2(10 * s, -6) * u, 3 * u, red)
		var body := PackedVector2Array()
		for i in 16:
			var a := TAU * i / 16.0
			body.append(p + Vector2(cos(a) * 9, sin(a) * 5) * u)
		draw_colored_polygon(body, red)
		draw_circle(p + Vector2(-2, -6) * u, 1.5 * u, Color(0.15, 0.15, 0.2))
		draw_circle(p + Vector2(2, -6) * u, 1.5 * u, Color(0.15, 0.15, 0.2))
	draw_line(c + Vector2(30, -14) * u, c + Vector2(34, -14) * u, Color(0.3, 0.3, 0.4), 2 * u)

func _dig(c: Vector2, u: float) -> void:
	# A sand hole with a pink shell popping out and three paw marks.
	var hole := PackedVector2Array()
	for i in 20:
		var a := TAU * i / 20.0
		hole.append(c + Vector2(cos(a) * 24, 14 + sin(a) * 9) * u)
	draw_colored_polygon(hole, _SAND.darkened(0.25))
	draw_circle(c + Vector2(28, 18) * u, 7 * u, _SAND.darkened(0.08))
	draw_circle(c + Vector2(-28, 20) * u, 6 * u, _SAND.darkened(0.08))
	var shell := PackedVector2Array([c + Vector2(0, -2) * u])
	for i in 9:
		var a := PI + i * PI / 8.0
		shell.append(c + Vector2(cos(a) * 14, -2 + sin(a) * 14) * u)
	draw_colored_polygon(shell, Color(1.0, 0.78, 0.82))
	for k in 3:
		var a := PI + (k + 1) * PI / 4.0
		draw_line(c + Vector2(0, -2) * u, c + Vector2(cos(a) * 13, -2 + sin(a) * 13) * u, Color(0.9, 0.6, 0.65), 1.5 * u)
	for k in 3:
		draw_circle(c + Vector2(-26 + k * 8, -24 + k * 4) * u, 2.5 * u, Color(0.3, 0.3, 0.4))

# ---------------------------------------------------------------- snowy hill

const _SNOWC := Color(0.9, 0.93, 0.98)
const _PINEC := Color(0.32, 0.5, 0.45)

func _pine_icon(p: Vector2, u: float, s: float) -> void:
	draw_rect(Rect2(p + Vector2(-2, 0) * u * s, Vector2(4, 6) * u * s), Color(0.6, 0.44, 0.34))
	for k in 3:
		var w := (14 - k * 4) * s
		var y := -k * 8.0 * s
		draw_colored_polygon(PackedVector2Array([p + Vector2(-w, y) * u, p + Vector2(w, y) * u, p + Vector2(0, y - 12 * s) * u]), _PINEC)

func _snowhill(c: Vector2, u: float) -> void:
	# A snowy hill under a pale sky, with pines and a little cabin.
	draw_rect(Rect2(c + Vector2(-33, -30) * u, Vector2(66, 40) * u), Color(0.8, 0.88, 0.96))
	var hill := PackedVector2Array()
	for i in 13:
		var x := -36.0 + i * 6.0
		hill.append(c + Vector2(x, 4 - cos((x + 36) / 72.0 * PI * 2.0) * 6) * u)
	hill.append(c + Vector2(36, 30) * u)
	hill.append(c + Vector2(-36, 30) * u)
	draw_colored_polygon(hill, _SNOWC)
	_pine_icon(c + Vector2(-22, 8) * u, u, 1.0)
	_pine_icon(c + Vector2(24, 10) * u, u, 0.8)
	draw_rect(Rect2(c + Vector2(-6, 4) * u, Vector2(16, 12) * u), Color(0.6, 0.44, 0.34))
	draw_colored_polygon(PackedVector2Array([c + Vector2(-9, 5) * u, c + Vector2(2, -6) * u, c + Vector2(13, 5) * u]), _SNOWC.darkened(0.06))
	for k in 5:
		draw_circle(c + Vector2(-26 + k * 13, -22 + (k % 2) * 8) * u, 1.6 * u, Color(1, 1, 1))

func _snowman(c: Vector2, u: float) -> void:
	draw_circle(c + Vector2(-6, 16) * u, 15 * u, _SNOWC)
	draw_circle(c + Vector2(-6, -6) * u, 10 * u, _SNOWC)
	draw_rect(Rect2(c + Vector2(-16, 1) * u, Vector2(20, 5) * u), Color(0.85, 0.4, 0.42))
	# The head rolling away to the right, carrot and all.
	var h := c + Vector2(20, 20) * u
	draw_circle(h, 9 * u, _SNOWC)
	draw_colored_polygon(PackedVector2Array([h + Vector2(-2, -1) * u, h + Vector2(-2, 3) * u, h + Vector2(-12, 3) * u]), Color(1.0, 0.6, 0.3))
	draw_circle(h + Vector2(2, -3) * u, 1.5 * u, Color(0.2, 0.2, 0.25))
	draw_rect(Rect2(h + Vector2(-5, -18) * u, Vector2(10, 9) * u), Color(0.3, 0.3, 0.38))
	draw_arc(c + Vector2(8, -6) * u, 10 * u, -0.4, 1.0, 8, Color(0.3, 0.3, 0.4), 2.5 * u)

func _sledge(c: Vector2, u: float) -> void:
	# A slope with the sledge whooshing down it.
	draw_colored_polygon(PackedVector2Array([c + Vector2(-36, -10) * u, c + Vector2(36, 26) * u, c + Vector2(-36, 26) * u]), _SNOWC)
	draw_set_transform(c + Vector2(0, 4) * u, 0.46, Vector2.ONE)
	draw_rect(Rect2(Vector2(-16, -8) * u, Vector2(32, 5) * u), Color(0.85, 0.45, 0.4))
	draw_line(Vector2(-16, 2) * u, Vector2(18, 2) * u, Color(0.6, 0.6, 0.68), 2.5 * u)
	draw_arc(Vector2(18, -1) * u, 3 * u, -PI / 2, PI / 2, 6, Color(0.6, 0.6, 0.68), 2.5 * u)
	draw_line(Vector2(-10, -3) * u, Vector2(-10, 2) * u, Color(0.6, 0.6, 0.68), 2 * u)
	draw_line(Vector2(10, -3) * u, Vector2(10, 2) * u, Color(0.6, 0.6, 0.68), 2 * u)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	for k in 3:
		draw_line(c + Vector2(-30 + k * 4, -16 + k * 6) * u, c + Vector2(-20 + k * 4, -11 + k * 6) * u, Color(0.3, 0.3, 0.4), 2 * u)

func _ice(c: Vector2, u: float) -> void:
	var pond := PackedVector2Array()
	for i in 24:
		var a := TAU * i / 24.0
		pond.append(c + Vector2(cos(a) * 32, 10 + sin(a) * 14) * u)
	draw_colored_polygon(pond, Color(0.62, 0.78, 0.88))
	draw_arc(c + Vector2(-4, 10) * u, 16 * u, 3.6, 5.8, 12, Color(0.95, 0.98, 1.0), 2.5 * u)
	draw_arc(c + Vector2(6, 12) * u, 10 * u, 0.4, 2.6, 10, Color(0.95, 0.98, 1.0), 2.5 * u)
	# A swirl over the ice.
	draw_arc(c + Vector2(0, -14) * u, 9 * u, 0.0, 5.0, 14, Color(0.3, 0.3, 0.4), 2.5 * u)
	draw_arc(c + Vector2(0, -14) * u, 4 * u, 0.0, 4.5, 10, Color(0.3, 0.3, 0.4), 2.5 * u)

func _mitten(c: Vector2, u: float) -> void:
	var red := Color(0.85, 0.42, 0.45)
	var p := c + Vector2(0, -2) * u
	var hand := PackedVector2Array()
	for i in 20:
		var a := TAU * i / 20.0
		hand.append(p + Vector2(cos(a) * 14, sin(a) * 18) * u)
	draw_colored_polygon(hand, red)
	draw_circle(p + Vector2(-14, 2) * u, 6 * u, red)
	draw_rect(Rect2(p + Vector2(-13, 14) * u, Vector2(26, 10) * u), Color(0.95, 0.95, 0.95))
	draw_line(p + Vector2(-8, -6) * u, p + Vector2(8, -6) * u, Color(0.95, 0.95, 0.95), 2.5 * u)
	draw_line(p + Vector2(-8, 2) * u, p + Vector2(8, 2) * u, Color(0.95, 0.95, 0.95), 2.5 * u)

func _snowballs(c: Vector2, u: float) -> void:
	# A toppled pile: balls rolling apart.
	var cols := [_SNOWC, _SNOWC.darkened(0.04)]
	var spots := [Vector2(-22, 18), Vector2(-4, 20), Vector2(14, 16), Vector2(28, 22), Vector2(-12, 2), Vector2(8, -2)]
	for i in spots.size():
		draw_circle(c + spots[i] * u, 9 * u, cols[i % 2])
		draw_arc(c + spots[i] * u, 9 * u, 0.0, TAU, 16, Color(0.7, 0.76, 0.86), 1.5 * u)
	draw_line(c + Vector2(20, -12) * u, c + Vector2(30, -18) * u, Color(0.3, 0.3, 0.4), 2.5 * u)
	draw_line(c + Vector2(22, -4) * u, c + Vector2(32, -6) * u, Color(0.3, 0.3, 0.4), 2.5 * u)

func _sleighbells(c: Vector2, u: float) -> void:
	draw_rect(Rect2(c + Vector2(-26, -30) * u, Vector2(8, 60) * u), Color(0.6, 0.44, 0.34))
	draw_line(c + Vector2(-14, -22) * u, c + Vector2(-14, 22) * u, Color(0.55, 0.35, 0.3), 4 * u)
	for k in 3:
		var b := c + Vector2(-6 + (k % 2) * 3, -14 + k * 14) * u
		draw_circle(b, 7 * u, Color(1.0, 0.8, 0.35))
		draw_line(b + Vector2(-4, 2) * u, b + Vector2(4, 2) * u, Color(0.6, 0.45, 0.2), 1.5 * u)
	for k in 2:
		draw_arc(c + Vector2(6, -2) * u, (8 + k * 7) * u, -0.8, 0.8, 8, Color(0.3, 0.3, 0.4), 2.5 * u)

# ---------------------------------------------------------------- train station

const _ENGINEC := Color(0.42, 0.6, 0.52)
const _DARKC := Color(0.3, 0.3, 0.34)
const _MAROONC := Color(0.68, 0.38, 0.4)
const _WOODC := Color(0.68, 0.52, 0.4)

func _engine_shape(p: Vector2, u: float, s: float) -> void:
	draw_rect(Rect2(p + Vector2(-16, -6) * u * s, Vector2(26, 14) * u * s), _ENGINEC)
	draw_rect(Rect2(p + Vector2(-26, -18) * u * s, Vector2(12, 26) * u * s), _ENGINEC.darkened(0.08))
	draw_rect(Rect2(p + Vector2(-28, -20) * u * s, Vector2(16, 3) * u * s), _DARKC)
	draw_rect(Rect2(p + Vector2(4, -16) * u * s, Vector2(5, 10) * u * s), _DARKC)
	draw_rect(Rect2(p + Vector2(-23, -14) * u * s, Vector2(6, 6) * u * s), Color(0.75, 0.88, 0.95))
	for x in [-18, -4, 6]:
		draw_circle(p + Vector2(x, 10) * u * s, 5 * u * s, _DARKC)

func _station(c: Vector2, u: float) -> void:
	# Sky, a green engine on the line and a platform lamp.
	draw_rect(Rect2(c + Vector2(-33, -30) * u, Vector2(66, 40) * u), Color(0.85, 0.93, 1.0))
	draw_rect(Rect2(c + Vector2(-36, 10) * u, Vector2(72, 20) * u), Color(0.76, 0.72, 0.66))
	draw_rect(Rect2(c + Vector2(-36, 8) * u, Vector2(72, 3) * u), Color(0.55, 0.55, 0.6))
	_engine_shape(c + Vector2(4, -2) * u, u, 0.9)
	draw_line(c + Vector2(-26, 24) * u, c + Vector2(-26, -20) * u, _DARKC, 2.5 * u)
	draw_circle(c + Vector2(-22, -20) * u, 4 * u, Color(1.0, 0.9, 0.6))

func _whistle(c: Vector2, u: float) -> void:
	_engine_shape(c + Vector2(6, 10) * u, u, 1.0)
	# Puffs of steam and sound.
	draw_circle(c + Vector2(13, -14) * u, 6 * u, Color(0.92, 0.94, 0.98))
	draw_circle(c + Vector2(20, -22) * u, 8 * u, Color(0.92, 0.94, 0.98))
	draw_circle(c + Vector2(28, -28) * u, 5 * u, Color(0.92, 0.94, 0.98))
	for k in 2:
		draw_arc(c + Vector2(-20, -16) * u, (5 + k * 6) * u, PI + 0.6, TAU - 0.6, 8, Color(0.3, 0.3, 0.4), 2.5 * u)

func _wagon(c: Vector2, u: float) -> void:
	draw_rect(Rect2(c + Vector2(-30, -2) * u, Vector2(60, 16) * u), _MAROONC)
	draw_rect(Rect2(c + Vector2(-30, 12) * u, Vector2(60, 4) * u), _WOODC)
	for x in [-18, 18]:
		draw_circle(c + Vector2(x, 20) * u, 6 * u, _DARKC)
	# A cat's ears peeking over the side.
	var cat := Color(0.95, 0.6, 0.25)
	draw_circle(c + Vector2(0, -6) * u, 9 * u, cat)
	draw_colored_polygon(PackedVector2Array([c + Vector2(-9, -10) * u, c + Vector2(-6, -22) * u, c + Vector2(-1, -14) * u]), cat)
	draw_colored_polygon(PackedVector2Array([c + Vector2(9, -10) * u, c + Vector2(6, -22) * u, c + Vector2(1, -14) * u]), cat)
	draw_circle(c + Vector2(-3, -8) * u, 1.6 * u, Color(0.2, 0.2, 0.25))
	draw_circle(c + Vector2(3, -8) * u, 1.6 * u, Color(0.2, 0.2, 0.25))
	draw_rect(Rect2(c + Vector2(-30, -2) * u, Vector2(60, 5) * u), _MAROONC)

func _suitcases(c: Vector2, u: float) -> void:
	# A tumbling tower of suitcases.
	draw_rect(Rect2(c + Vector2(-28, 12) * u, Vector2(34, 14) * u), Color(0.6, 0.45, 0.35))
	draw_set_transform(c + Vector2(-6, 0) * u, 0.25, Vector2.ONE)
	draw_rect(Rect2(Vector2(-14, -6) * u, Vector2(28, 12) * u), Color(0.45, 0.6, 0.75))
	draw_set_transform(c + Vector2(14, -12) * u, 0.6, Vector2.ONE)
	draw_rect(Rect2(Vector2(-11, -5) * u, Vector2(22, 10) * u), Color(0.85, 0.55, 0.5))
	draw_rect(Rect2(Vector2(-3, -8) * u, Vector2(6, 3) * u), _DARKC)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	draw_arc(c + Vector2(22, 4) * u, 10 * u, -1.0, 0.6, 8, Color(0.3, 0.3, 0.4), 2.5 * u)

func _flag(c: Vector2, u: float) -> void:
	draw_line(c + Vector2(-16, 30) * u, c + Vector2(-16, -28) * u, _WOODC.darkened(0.2), 4 * u)
	draw_colored_polygon(PackedVector2Array([c + Vector2(-14, -28) * u, c + Vector2(26, -22) * u, c + Vector2(22, -4) * u, c + Vector2(-14, -6) * u]), Color(0.45, 0.75, 0.5))

func _tickets(c: Vector2, u: float) -> void:
	var cols := [Color(1.0, 0.85, 0.5), Color(0.6, 0.8, 1.0), Color(1.0, 0.65, 0.7)]
	var spots := [[Vector2(-18, 10), -0.4], [Vector2(4, 16), 0.3], [Vector2(18, -6), 0.9], [Vector2(-8, -14), 0.2]]
	for i in spots.size():
		draw_set_transform(c + spots[i][0] * u, spots[i][1], Vector2.ONE)
		draw_rect(Rect2(Vector2(-11, -7) * u, Vector2(22, 14) * u), cols[i % 3])
		draw_line(Vector2(4, -7) * u, Vector2(4, 7) * u, Color(0.4, 0.35, 0.4), 1.2 * u)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _trolley(c: Vector2, u: float) -> void:
	draw_rect(Rect2(c + Vector2(-24, 6) * u, Vector2(46, 5) * u), _WOODC)
	draw_line(c + Vector2(-24, 8) * u, c + Vector2(-28, -18) * u, _DARKC, 3 * u)
	draw_rect(Rect2(c + Vector2(-4, -10) * u, Vector2(20, 16) * u), Color(0.85, 0.75, 0.55))
	draw_line(c + Vector2(-4, -2) * u, c + Vector2(16, -2) * u, Color(0.85, 0.4, 0.38), 2 * u)
	for x in [-16, 14]:
		draw_circle(c + Vector2(x, 16) * u, 5 * u, _DARKC)
	for k in 3:
		draw_line(c + Vector2(26, -8 + k * 8) * u, c + Vector2(34, -8 + k * 8) * u, Color(0.3, 0.3, 0.4), 2 * u)

# ---------------------------------------------------------------- toy shop

const _TOYC := [Color(0.95, 0.55, 0.55), Color(0.55, 0.75, 0.95), Color(1.0, 0.82, 0.4), Color(0.6, 0.82, 0.55), Color(0.8, 0.62, 0.92)]

func _toyshop(c: Vector2, u: float) -> void:
	# A shop front with a striped awning and toys in the window.
	draw_rect(Rect2(c + Vector2(-30, -16) * u, Vector2(60, 44) * u), Color(0.86, 0.88, 0.96))
	for k in 6:
		draw_rect(Rect2(c + Vector2(-32 + k * 10.7, -26) * u, Vector2(10.7, 10) * u), _TOYC[0] if k % 2 == 0 else Color(1, 1, 1))
	draw_rect(Rect2(c + Vector2(-24, -6) * u, Vector2(30, 22) * u), Color(0.75, 0.88, 0.95))
	draw_rect(Rect2(c + Vector2(12, -6) * u, Vector2(12, 34) * u), Color(0.6, 0.72, 0.9))
	draw_circle(c + Vector2(-16, 10) * u, 5 * u, _TOYC[2])
	draw_rect(Rect2(c + Vector2(-8, 6) * u, Vector2(9, 9) * u), _TOYC[3])
	draw_circle(c + Vector2(-3, 2) * u, 3.5 * u, _TOYC[4])

func _robot(c: Vector2, u: float) -> void:
	var tin := Color(0.72, 0.78, 0.85)
	draw_rect(Rect2(c + Vector2(-12, -6) * u, Vector2(24, 24) * u), tin)
	draw_rect(Rect2(c + Vector2(-9, -24) * u, Vector2(18, 16) * u), tin.lightened(0.1))
	draw_circle(c + Vector2(-4, -17) * u, 2.5 * u, Color(1.0, 0.85, 0.4))
	draw_circle(c + Vector2(4, -17) * u, 2.5 * u, Color(1.0, 0.85, 0.4))
	draw_line(c + Vector2(0, -24) * u, c + Vector2(0, -30) * u, Color(0.3, 0.3, 0.34), 2 * u)
	draw_circle(c + Vector2(0, -31) * u, 2.5 * u, _TOYC[0])
	draw_rect(Rect2(c + Vector2(-6, 2) * u, Vector2(12, 6) * u), _TOYC[0])
	draw_line(c + Vector2(-12, -2) * u, c + Vector2(-20, -12) * u, tin.darkened(0.15), 4 * u)
	draw_line(c + Vector2(12, -2) * u, c + Vector2(20, 8) * u, tin.darkened(0.15), 4 * u)
	draw_rect(Rect2(c + Vector2(-10, 18) * u, Vector2(7, 9) * u), tin.darkened(0.1))
	draw_rect(Rect2(c + Vector2(3, 18) * u, Vector2(7, 9) * u), tin.darkened(0.1))
	# The key, turning.
	draw_line(c + Vector2(12, 6) * u, c + Vector2(22, 6) * u, Color(0.95, 0.8, 0.45), 2.5 * u)
	draw_circle(c + Vector2(25, 2) * u, 4 * u, Color(0.95, 0.8, 0.45))
	draw_circle(c + Vector2(25, 10) * u, 4 * u, Color(0.95, 0.8, 0.45))

func _horse(c: Vector2, u: float) -> void:
	var white := Color(0.97, 0.94, 0.9)
	draw_arc(c + Vector2(0, -20) * u, 46 * u, PI * 0.33, PI * 0.67, 16, _TOYC[0], 4 * u)
	draw_line(c + Vector2(-12, 22) * u, c + Vector2(-10, 6) * u, Color(0.74, 0.58, 0.44), 3 * u)
	draw_line(c + Vector2(12, 22) * u, c + Vector2(10, 6) * u, Color(0.74, 0.58, 0.44), 3 * u)
	draw_rect(Rect2(c + Vector2(-18, -4) * u, Vector2(32, 12) * u), white)
	draw_rect(Rect2(c + Vector2(-6, -7) * u, Vector2(12, 4) * u), _TOYC[0])
	draw_colored_polygon(PackedVector2Array([c + Vector2(8, -4) * u, c + Vector2(16, -4) * u, c + Vector2(24, -18) * u, c + Vector2(16, -22) * u]), white)
	draw_rect(Rect2(c + Vector2(16, -24) * u, Vector2(14, 8) * u), white)
	draw_line(c + Vector2(10, -6) * u, c + Vector2(16, -24) * u, Color(0.95, 0.8, 0.45), 3 * u)
	draw_circle(c + Vector2(24, -21) * u, 1.5 * u, Color(0.15, 0.15, 0.2))
	draw_line(c + Vector2(-18, -2) * u, c + Vector2(-26, 6) * u, Color(0.95, 0.8, 0.45), 3 * u)

func _musicbox(c: Vector2, u: float) -> void:
	draw_rect(Rect2(c + Vector2(-22, 2) * u, Vector2(44, 20) * u), Color(0.9, 0.6, 0.68))
	draw_rect(Rect2(c + Vector2(-22, 18) * u, Vector2(44, 4) * u), Color(0.95, 0.8, 0.45))
	draw_colored_polygon(PackedVector2Array([c + Vector2(-22, 2) * u, c + Vector2(22, 2) * u, c + Vector2(26, -20) * u, c + Vector2(-18, -20) * u]), Color(0.95, 0.68, 0.75))
	# The little dancer and a couple of notes.
	draw_colored_polygon(PackedVector2Array([c + Vector2(-6, 2) * u, c + Vector2(6, 2) * u, c + Vector2(0, -8) * u]), Color(1.0, 0.75, 0.8))
	draw_circle(c + Vector2(0, -11) * u, 3 * u, Color(0.98, 0.88, 0.8))
	for n in [Vector2(-26, -14), Vector2(28, -26)]:
		draw_circle(c + n * u, 3 * u, Color(0.3, 0.3, 0.4))
		draw_line(c + (n + Vector2(3, 0)) * u, c + (n + Vector2(3, -10)) * u, Color(0.3, 0.3, 0.4), 2 * u)

func _teddy(c: Vector2, u: float) -> void:
	var fur := Color(0.78, 0.58, 0.42)
	draw_circle(c + Vector2(0, 12) * u, 16 * u, fur)
	draw_circle(c + Vector2(0, -12) * u, 12 * u, fur)
	draw_circle(c + Vector2(-10, -22) * u, 5 * u, fur)
	draw_circle(c + Vector2(10, -22) * u, 5 * u, fur)
	draw_circle(c + Vector2(0, -8) * u, 5 * u, fur.lightened(0.25))
	draw_circle(c + Vector2(-4, -14) * u, 1.6 * u, Color(0.15, 0.12, 0.12))
	draw_circle(c + Vector2(4, -14) * u, 1.6 * u, Color(0.15, 0.12, 0.12))
	draw_circle(c + Vector2(-16, 8) * u, 6 * u, fur)
	draw_circle(c + Vector2(16, 8) * u, 6 * u, fur)
	draw_colored_polygon(PackedVector2Array([c + Vector2(-8, -2) * u, c + Vector2(0, 1) * u, c + Vector2(-8, 4) * u]), Color(0.85, 0.45, 0.5))
	draw_colored_polygon(PackedVector2Array([c + Vector2(8, -2) * u, c + Vector2(0, 1) * u, c + Vector2(8, 4) * u]), Color(0.85, 0.45, 0.5))

func _ballpit(c: Vector2, u: float) -> void:
	draw_rect(Rect2(c + Vector2(-32, 6) * u, Vector2(64, 20) * u), Color(0.6, 0.72, 0.9))
	var spots := [Vector2(-22, 4), Vector2(-10, 2), Vector2(2, 4), Vector2(14, 2), Vector2(25, 4), Vector2(-16, -10), Vector2(8, -14), Vector2(20, -20), Vector2(-4, -22)]
	for i in spots.size():
		draw_circle(c + spots[i] * u, 6 * u, _TOYC[i % _TOYC.size()])
	draw_rect(Rect2(c + Vector2(-34, 4) * u, Vector2(68, 4) * u), Color(1.0, 0.98, 0.94))

func _spintop(c: Vector2, u: float) -> void:
	draw_colored_polygon(PackedVector2Array([c + Vector2(-20, -2) * u, c + Vector2(20, -2) * u, c + Vector2(0, 26) * u]), _TOYC[1])
	draw_rect(Rect2(c + Vector2(-22, -8) * u, Vector2(44, 6) * u), _TOYC[2])
	draw_colored_polygon(PackedVector2Array([c + Vector2(-20, -8) * u, c + Vector2(20, -8) * u, c + Vector2(12, -18) * u, c + Vector2(-12, -18) * u]), _TOYC[0])
	draw_line(c + Vector2(0, -18) * u, c + Vector2(0, -30) * u, Color(0.74, 0.58, 0.44), 3 * u)
	draw_arc(c + Vector2(0, -4) * u, 30 * u, -0.5, 0.6, 10, Color(0.3, 0.3, 0.4), 2.5 * u)
	draw_arc(c + Vector2(0, -4) * u, 30 * u, PI - 0.6, PI + 0.5, 10, Color(0.3, 0.3, 0.4), 2.5 * u)

# ---------------------------------------------------------------- fairground

func _carousel_shape(p: Vector2, u: float, s: float) -> void:
	draw_colored_polygon(PackedVector2Array([p + Vector2(-26, -10) * u * s, p + Vector2(0, -28) * u * s, p + Vector2(26, -10) * u * s]), _TOYC[0])
	for k in 5:
		draw_rect(Rect2(p + Vector2(-26 + k * 10.4, -10) * u * s, Vector2(10.4, 5) * u * s), _TOYC[0] if k % 2 == 0 else Color(1, 0.96, 0.9))
	draw_line(p + Vector2(0, -5) * u * s, p + Vector2(0, 18) * u * s, Color(0.95, 0.8, 0.45), 3 * u * s)
	draw_line(p + Vector2(-16, -5) * u * s, p + Vector2(-16, 18) * u * s, Color(0.95, 0.8, 0.45), 2 * u * s)
	draw_line(p + Vector2(16, -5) * u * s, p + Vector2(16, 18) * u * s, Color(0.95, 0.8, 0.45), 2 * u * s)
	draw_rect(Rect2(p + Vector2(-22, 4) * u * s, Vector2(12, 6) * u * s), Color(0.98, 0.96, 0.92))
	draw_rect(Rect2(p + Vector2(10, 8) * u * s, Vector2(12, 6) * u * s), Color(0.98, 0.96, 0.92))
	draw_rect(Rect2(p + Vector2(-28, 18) * u * s, Vector2(56, 6) * u * s), Color(0.95, 0.88, 0.75))

func _fair(c: Vector2, u: float) -> void:
	draw_rect(Rect2(c + Vector2(-33, -30) * u, Vector2(66, 44) * u), Color(0.85, 0.93, 1.0))
	draw_rect(Rect2(c + Vector2(-36, 14) * u, Vector2(72, 16) * u), Color(0.55, 0.74, 0.45))
	draw_arc(c + Vector2(16, -8) * u, 16 * u, 0, TAU, 24, Color(0.62, 0.72, 0.88), 2.5 * u)
	draw_line(c + Vector2(16, -8) * u, c + Vector2(8, 16) * u, Color(0.62, 0.72, 0.88), 2 * u)
	draw_line(c + Vector2(16, -8) * u, c + Vector2(24, 16) * u, Color(0.62, 0.72, 0.88), 2 * u)
	_carousel_shape(c + Vector2(-12, 2) * u, u, 0.6)

func _carousel(c: Vector2, u: float) -> void:
	_carousel_shape(c + Vector2(0, 4) * u, u, 1.0)
	draw_arc(c + Vector2(0, 30) * u, 32 * u, PI + 0.5, TAU - 0.5, 12, Color(0.3, 0.3, 0.4), 2.5 * u)

func _coconut(c: Vector2, u: float) -> void:
	for k in 3:
		draw_rect(Rect2(c + Vector2(-26 + k * 22, 4) * u, Vector2(5, 24) * u), Color(0.72, 0.56, 0.42))
	draw_circle(c + Vector2(-23.5, -2) * u, 7 * u, Color(0.55, 0.4, 0.3))
	draw_circle(c + Vector2(20.5, -2) * u, 7 * u, Color(0.55, 0.4, 0.3))
	# The middle one flying off.
	draw_circle(c + Vector2(8, -22) * u, 7 * u, Color(0.55, 0.4, 0.3))
	draw_arc(c + Vector2(-2, -12) * u, 10 * u, -1.2, 0.2, 8, Color(0.3, 0.3, 0.4), 2.5 * u)

func _candyfloss(c: Vector2, u: float) -> void:
	draw_line(c + Vector2(0, 0) * u, c + Vector2(0, 30) * u, Color(0.9, 0.88, 0.82), 3 * u)
	draw_circle(c + Vector2(0, -10) * u, 16 * u, Color(1.0, 0.75, 0.85))
	draw_circle(c + Vector2(-10, -4) * u, 10 * u, Color(1.0, 0.75, 0.85))
	draw_circle(c + Vector2(10, -4) * u, 10 * u, Color(1.0, 0.75, 0.85))
	draw_circle(c + Vector2(4, -16) * u, 6 * u, Color(1.0, 0.85, 0.9))

func _bumper(c: Vector2, u: float) -> void:
	draw_rect(Rect2(c + Vector2(-22, 0) * u, Vector2(40, 14) * u), _TOYC[1])
	draw_rect(Rect2(c + Vector2(-26, 12) * u, Vector2(48, 6) * u), Color(0.3, 0.3, 0.34))
	draw_rect(Rect2(c + Vector2(2, -8) * u, Vector2(10, 10) * u), _TOYC[1].darkened(0.1))
	draw_line(c + Vector2(8, -8) * u, c + Vector2(8, -28) * u, Color(0.6, 0.6, 0.65), 2 * u)
	for k in 3:
		draw_line(c + Vector2(-34, -2 + k * 7) * u, c + Vector2(-28, -2 + k * 7) * u, Color(0.3, 0.3, 0.4), 2 * u)
	draw_arc(c + Vector2(28, 8) * u, 6 * u, -1.2, 1.2, 6, Color(0.3, 0.3, 0.4), 2.5 * u)

func _strongman(c: Vector2, u: float) -> void:
	draw_rect(Rect2(c + Vector2(-5, -22) * u, Vector2(10, 48) * u), Color(0.98, 0.96, 0.92))
	for k in 5:
		draw_rect(Rect2(c + Vector2(-5, -18 + k * 9) * u, Vector2(10, 4) * u), _TOYC[k])
	draw_circle(c + Vector2(0, -27) * u, 7 * u, Color(1.0, 0.82, 0.4))
	draw_rect(Rect2(c + Vector2(-12, 24) * u, Vector2(24, 5) * u), _TOYC[0])
	draw_circle(c + Vector2(0, -14) * u, 4 * u, Color(0.95, 0.45, 0.45))
	for k in 2:
		draw_arc(c + Vector2(0, -27) * u, (12 + k * 6) * u, -2.6, -0.5, 8, Color(0.3, 0.3, 0.4), 2.5 * u)

func _bigwheel(c: Vector2, u: float) -> void:
	draw_line(c + Vector2(0, -4) * u, c + Vector2(-14, 28) * u, Color(0.75, 0.8, 0.9), 3 * u)
	draw_line(c + Vector2(0, -4) * u, c + Vector2(14, 28) * u, Color(0.75, 0.8, 0.9), 3 * u)
	draw_arc(c + Vector2(0, -4) * u, 24 * u, 0, TAU, 32, Color(0.62, 0.72, 0.88), 3 * u)
	for k in 8:
		var a := k * TAU / 8.0
		var q := c + (Vector2(0, -4) + Vector2(cos(a), sin(a)) * 24) * u
		draw_line(c + Vector2(0, -4) * u, q, Color(0.85, 0.88, 0.95), 1.5 * u)
		draw_circle(q, 4 * u, Color(1.0, 0.85, 0.35))

# ---------------------------------------------------------------- campsite

const _TENTC := Color(0.95, 0.68, 0.45)
const _BARKC := Color(0.52, 0.4, 0.32)

func _tent_shape(p: Vector2, u: float, s: float) -> void:
	draw_colored_polygon(PackedVector2Array([p + Vector2(-22, 14) * u * s, p + Vector2(0, -18) * u * s, p + Vector2(22, 14) * u * s]), _TENTC)
	draw_colored_polygon(PackedVector2Array([p + Vector2(-8, 14) * u * s, p + Vector2(0, -2) * u * s, p + Vector2(8, 14) * u * s]), _TENTC.darkened(0.45))

func _camp(c: Vector2, u: float) -> void:
	draw_rect(Rect2(c + Vector2(-33, -30) * u, Vector2(66, 30) * u), Color(0.85, 0.93, 1.0))
	draw_rect(Rect2(c + Vector2(-36, -6) * u, Vector2(72, 10) * u), Color(0.42, 0.6, 0.72))
	draw_rect(Rect2(c + Vector2(-36, 4) * u, Vector2(72, 26) * u), Color(0.5, 0.68, 0.44))
	_tent_shape(c + Vector2(-8, 10) * u, u, 0.8)
	draw_rect(Rect2(c + Vector2(20, -8) * u, Vector2(4, 22) * u), _BARKC)
	draw_circle(c + Vector2(22, -14) * u, 10 * u, Color(0.38, 0.58, 0.42))
	draw_colored_polygon(PackedVector2Array([c + Vector2(10, 20) * u, c + Vector2(14, 10) * u, c + Vector2(18, 20) * u]), Color(1.0, 0.7, 0.35))

func _tent(c: Vector2, u: float) -> void:
	_tent_shape(c + Vector2(0, 6) * u, u, 1.3)
	# Two little ears peeking out of the doorway.
	var cat := Color(0.95, 0.6, 0.25)
	draw_colored_polygon(PackedVector2Array([c + Vector2(-6, 24) * u, c + Vector2(-4, 16) * u, c + Vector2(-1, 24) * u]), cat)
	draw_colored_polygon(PackedVector2Array([c + Vector2(1, 24) * u, c + Vector2(4, 16) * u, c + Vector2(6, 24) * u]), cat)

func _marshmallow(c: Vector2, u: float) -> void:
	draw_line(c + Vector2(-28, 24) * u, c + Vector2(18, -18) * u, _BARKC, 3 * u)
	draw_set_transform(c + Vector2(14, -14) * u, -0.74, Vector2.ONE)
	draw_rect(Rect2(Vector2(-8, -7) * u, Vector2(12, 14) * u), Color(1.0, 0.97, 0.92))
	draw_rect(Rect2(Vector2(5, -7) * u, Vector2(12, 14) * u), Color(0.98, 0.85, 0.65))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _canoe(c: Vector2, u: float) -> void:
	draw_rect(Rect2(c + Vector2(-36, 14) * u, Vector2(72, 14) * u), Color(0.42, 0.6, 0.72))
	draw_colored_polygon(PackedVector2Array([c + Vector2(-32, 4) * u, c + Vector2(32, 4) * u, c + Vector2(22, 16) * u, c + Vector2(-22, 16) * u]), Color(0.85, 0.48, 0.42))
	draw_line(c + Vector2(4, -20) * u, c + Vector2(16, 22) * u, Color(0.75, 0.6, 0.45), 3 * u)
	var cat := Color(0.95, 0.6, 0.25)
	draw_circle(c + Vector2(-6, -2) * u, 8 * u, cat)
	draw_colored_polygon(PackedVector2Array([c + Vector2(-13, -6) * u, c + Vector2(-11, -16) * u, c + Vector2(-6, -9) * u]), cat)
	draw_colored_polygon(PackedVector2Array([c + Vector2(1, -6) * u, c + Vector2(-1, -16) * u, c + Vector2(-6, -9) * u]), cat)

func _lantern(c: Vector2, u: float) -> void:
	draw_circle(c + Vector2(0, 6) * u, 22 * u, Color(1.0, 0.92, 0.6, 0.35))
	draw_line(c + Vector2(0, -30) * u, c + Vector2(0, -12) * u, Color(0.3, 0.3, 0.34), 2 * u)
	draw_rect(Rect2(c + Vector2(-10, -12) * u, Vector2(20, 4) * u), Color(0.3, 0.3, 0.34))
	draw_rect(Rect2(c + Vector2(-8, -8) * u, Vector2(16, 22) * u), Color(1.0, 0.92, 0.7))
	draw_rect(Rect2(c + Vector2(-10, 14) * u, Vector2(20, 4) * u), Color(0.3, 0.3, 0.34))
	draw_arc(c + Vector2(0, -30) * u, 26 * u, 1.9, 2.4, 6, Color(0.3, 0.3, 0.4), 2.5 * u)
	draw_arc(c + Vector2(0, -30) * u, 26 * u, 0.75, 1.25, 6, Color(0.3, 0.3, 0.4), 2.5 * u)

func _owl(c: Vector2, u: float) -> void:
	var brown := Color(0.62, 0.5, 0.4)
	draw_line(c + Vector2(-30, 22) * u, c + Vector2(30, 18) * u, _BARKC, 5 * u)
	draw_circle(c + Vector2(0, 4) * u, 16 * u, brown)
	draw_circle(c + Vector2(0, -12) * u, 13 * u, brown)
	draw_colored_polygon(PackedVector2Array([c + Vector2(-12, -18) * u, c + Vector2(-10, -30) * u, c + Vector2(-4, -22) * u]), brown)
	draw_colored_polygon(PackedVector2Array([c + Vector2(12, -18) * u, c + Vector2(10, -30) * u, c + Vector2(4, -22) * u]), brown)
	for s in [-1.0, 1.0]:
		draw_circle(c + Vector2(5 * s, -12) * u, 5 * u, Color(1.0, 0.95, 0.85))
		draw_circle(c + Vector2(5 * s, -12) * u, 2 * u, Color(0.12, 0.1, 0.1))
	draw_colored_polygon(PackedVector2Array([c + Vector2(-2, -7) * u, c + Vector2(2, -7) * u, c + Vector2(0, -3) * u]), Color(0.95, 0.75, 0.35))
	draw_circle(c + Vector2(0, 8) * u, 9 * u, brown.lightened(0.25))

func _firewood(c: Vector2, u: float) -> void:
	var spots := [Vector2(-18, 18), Vector2(-2, 22), Vector2(16, 16), Vector2(28, 24), Vector2(-8, 4), Vector2(14, -8)]
	for i in spots.size():
		draw_circle(c + spots[i] * u, 8 * u, _BARKC.lightened(0.08))
		draw_circle(c + spots[i] * u, 5.5 * u, Color(0.85, 0.72, 0.55))
	draw_line(c + Vector2(22, -18) * u, c + Vector2(30, -24) * u, Color(0.3, 0.3, 0.4), 2.5 * u)
	draw_line(c + Vector2(26, -8) * u, c + Vector2(34, -10) * u, Color(0.3, 0.3, 0.4), 2.5 * u)
