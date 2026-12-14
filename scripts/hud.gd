extends CanvasLayer
## On-screen picture list of mischief, plus the start, pause and win screens.

const Icon := preload("res://scripts/icon.gd")
const Save := preload("res://scripts/save.gd")
const Controls := preload("res://scripts/controls.gd")
const PointerScript := preload("res://scripts/pointer.gd")

var main: Node
var icons := {}
var bar: HBoxContainer
var start_panel: Control
var area_panel: Control
var pause_panel: Control
var settings_panel: Control
var _controls_open := false
var _listen_action := ""
var _listen_pad := false
var _listen_chip: Button
var win_panel: Control
var help: Label
var notepad_panel: Control
var pointer: Control
var done_ids := {}
var nap_unlocked := false
var _voice := ""

const LINES := {
	"cans": "Knock over the tower of cans",
	"fish": "Sneak a fish into your basket. Don't get seen!",
	"birds": "Make the pigeons fly away",
	"bell": "Ring the bicycle bell",
	"pot": "Push the flower pot off the shelf",
	"paint": "Give the painter a big surprise",
	"nap": "Last of all, take a nap in the sunny spot",
	"sock": "Steal a sock from the washing line",
	"hose": "Turn the garden tap to start the sprinkler",
	"butterflies": "Chase the butterflies",
	"pumpkin": "Roll the big pumpkin into the pond",
	"leaves": "Jump into the pile of leaves",
	"gnome": "Knock over the garden gnome",
	"yarn": "Run off with a ball of yarn",
	"balloons": "Let the balloons fly away",
	"melon": "Roll a melon off the fruit table",
	"hats": "Knock over the hat stand",
	"drum": "Jump on the big drum",
	"box": "Hop into the cardboard box",
	"milk": "Sneak the milk off the kitchen counter",
	"vase": "Knock the flower vase off the little table",
	"sofa": "Scratch the sofa three times",
	"blocks": "Push over the tower of toy blocks",
	"piano": "Play five notes on the piano mat",
	"mouse": "Catch the wind-up mouse",
	"slide": "Climb up and whizz down the slide",
	"swing": "Push the swing two times",
	"chime": "Hop on the bandstand and ring the chimes",
	"sandwich": "Sneak the sandwich off the picnic blanket",
	"ducks": "Splash into the pond by the ducks",
	"ball": "Roll the big ball off the hill",
	"bucket": "Tip over the bucket of fish on the jetty",
	"boatbell": "Hop on the boat and ring its bell",
	"gulls": "Make the seagulls fly away",
	"cap": "Sneak the fisher's spare cap off the barrel",
	"pots": "Knock over the stack of lobster pots",
	"buoy": "Push the red float into the sea",
	"flour": "Bat the flour sack, then make floury paw prints",
	"bread": "Knock over the tower of bread",
	"croissant": "Sneak the croissant off the counter",
	"umbrella": "Spin the umbrella at the café table",
	"cup": "Push a cup off a café table",
	"shopbell": "Hop on the crate and ring the shop bell",
	"egg": "Sneak an egg from the basket by the hen house",
	"tractor": "Climb up onto the tractor seat",
	"trough": "Splash in the water trough",
	"pig": "Meow to wake up the sleepy pig",
	"hay": "Push a hay bale off the trailer",
	"scarecrow": "Knock the scarecrow's hat off",
	"castle": "Squash the sandcastle",
	"flipflop": "Sneak a flip-flop off the towel",
	"beachball": "Bump the beach ball off the towel",
	"vanhorn": "Honk the ice-cream van's horn",
	"crabs": "Send the crabs into their rock pool",
	"dig": "Dig in the soft sand three times",
	"snowman": "Bump the snowman's head off",
	"sledge": "Ride the sledge down the hill",
	"ice": "Skate across the frozen pond",
	"mitten": "Sneak a mitten off the bench",
	"snowballs": "Knock over the pile of snowballs",
	"sleighbells": "Jingle the bells on the gate",
	"whistle": "Toot the train's whistle",
	"wagon": "Climb aboard the open wagon",
	"suitcases": "Topple the stack of suitcases",
	"flag": "Sneak the guard's green flag",
	"tickets": "Scatter the tickets from the rack",
	"trolley": "Push the luggage trolley along",
	"robot": "Wind up the robot",
	"horse": "Ride the rocking horse",
	"musicbox": "Open the music box",
	"teddy": "Sneak the teddy bear",
	"ballpit": "Dive into the ball pit",
	"spintop": "Set the big top spinning",
	"carousel": "Hop onto the carousel",
	"coconut": "Knock a coconut off the shy",
	"candyfloss": "Sneak the candyfloss",
	"bumper": "Bump the bumper car",
	"strongman": "Ring the strongman bell",
	"wheel": "Meow at the big wheel",
	"tent": "Sneak into the tent",
	"marshmallow": "Sneak the marshmallow stick",
	"canoe": "Hop into the canoe",
	"lantern": "Bat the lantern so it glows",
	"owl": "Meow at the owl in the tree",
	"firewood": "Topple the pile of firewood",
}
const AREA_TASKS := {
	"town": ["cans", "fish", "birds", "bell", "pot", "paint", "nap"],
	"garden": ["sock", "hose", "butterflies", "pumpkin", "leaves", "gnome", "nap"],
	"market": ["yarn", "balloons", "melon", "hats", "drum", "box", "nap"],
	"house": ["milk", "vase", "sofa", "blocks", "piano", "mouse", "nap"],
	"park": ["slide", "swing", "chime", "sandwich", "ducks", "ball", "nap"],
	"harbour": ["bucket", "boatbell", "gulls", "cap", "pots", "buoy", "nap"],
	"bakery": ["flour", "bread", "croissant", "umbrella", "cup", "shopbell", "nap"],
	"farm": ["egg", "tractor", "trough", "pig", "hay", "scarecrow", "nap"],
	"beach": ["castle", "flipflop", "beachball", "vanhorn", "crabs", "dig", "nap"],
	"snow": ["snowman", "sledge", "ice", "mitten", "snowballs", "sleighbells", "nap"],
	"station": ["whistle", "wagon", "suitcases", "flag", "tickets", "trolley", "nap"],
	"toyshop": ["robot", "horse", "musicbox", "teddy", "ballpit", "spintop", "nap"],
	"fair": ["carousel", "coconut", "candyfloss", "bumper", "strongman", "wheel", "nap"],
	"camp": ["tent", "marshmallow", "canoe", "lantern", "owl", "firewood", "nap"],
}
var task_order: Array = []
const PER_PAGE := 4  # places per page of the "Where to?" book (and treasure shelves)
var _area_page := -1
var _treasure_page := 0

func build(tasks: Array) -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 5  # above the tilt-shift blur layer
	pointer = PointerScript.new()
	pointer.main = main
	pointer.name = "Pointer"
	add_child(pointer)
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
	task_order = tasks
	var pad_btn := Icon.new("notepad")
	pad_btn.custom_minimum_size = Vector2(72, 72)
	pad_btn.tooltip_text = "Notepad (Tab / N / Back)"
	pad_btn.gui_input.connect(func(e):
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			toggle_notepad())
	bar.add_child(pad_btn)
	var sep := VSeparator.new()
	bar.add_child(sep)
	for t in tasks:
		var ic := Icon.new(t)
		ic.custom_minimum_size = Vector2(72, 72)
		if t == "nap":
			ic.modulate = Color(1, 1, 1, 0.3)
		var tid: String = t
		ic.gui_input.connect(func(e):
			if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
				speak(LINES[tid]))
		bar.add_child(ic)
		icons[t] = ic
	top.visible = false
	top.name = "Top"
	help = Label.new()
	help.text = Controls.help_text()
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

## Menus are pages of a little storybook: a cream double page with a stitched spine,
## a cover border and doodles in the margins. The book flips open when shown.
func _center_box(parent: Control) -> VBoxContainer:
	var cc := CenterContainer.new()
	cc.set_anchors_preset(Control.PRESET_FULL_RECT)
	parent.add_child(cc)
	var book := PanelContainer.new()
	var ps := StyleBoxFlat.new()
	ps.bg_color = Color(1.0, 0.97, 0.86)
	ps.border_color = Color(0.55, 0.25, 0.4)  # the book's cover peeking out
	ps.set_border_width_all(10)
	ps.set_corner_radius_all(18)
	ps.shadow_color = Color(0, 0, 0, 0.35)
	ps.shadow_size = 14
	ps.shadow_offset = Vector2(6, 10)
	ps.content_margin_left = 70
	ps.content_margin_right = 70
	ps.content_margin_top = 34
	ps.content_margin_bottom = 34
	book.add_theme_stylebox_override("panel", ps)
	book.name = "Book"
	cc.add_child(book)
	var deco := Control.new()
	deco.mouse_filter = Control.MOUSE_FILTER_IGNORE
	book.add_child(deco)
	deco.draw.connect(func(): _draw_book_deco(deco, book.size, ps))
	book.resized.connect(deco.queue_redraw)
	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 24)
	book.add_child(v)
	# Flip open from the spine.
	book.resized.connect(func(): book.pivot_offset = book.size / 2.0)
	book.scale = Vector2(0.02, 0.96)
	book.modulate.a = 0.0
	var tw := book.create_tween().set_parallel()
	tw.tween_property(book, "scale", Vector2.ONE, 0.32).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(book, "modulate:a", 1.0, 0.12)
	Sfx.play("page", randf_range(0.95, 1.1), -4.0)
	return v

func _draw_book_deco(c: Control, size: Vector2, ps: StyleBoxFlat) -> void:
	var o := Vector2(-ps.content_margin_left, -ps.content_margin_top)
	var mid := o.x + size.x / 2.0
	# Spine: soft fold shadow and stitches.
	for i in 6:
		c.draw_line(Vector2(mid - 3 + i, o.y + 10), Vector2(mid - 3 + i, o.y + size.y - 10), Color(0.6, 0.5, 0.4, 0.06 * (3 - abs(i - 2.5))), 1.0)
	var y := o.y + 26
	while y < o.y + size.y - 20:
		c.draw_line(Vector2(mid, y), Vector2(mid, y + 9), Color(0.55, 0.25, 0.4, 0.5), 2.0)
		y += 20
	# Doodles in the corners: paw prints, little stars and a ball of yarn.
	var ink := Color(0.55, 0.45, 0.6, 0.45)
	_doodle_paw(c, o + Vector2(30, size.y - 40), 0.9, ink)
	_doodle_paw(c, o + Vector2(58, size.y - 62), 0.9, ink)
	_doodle_paw(c, o + Vector2(size.x - 40, 34), 0.8, ink)
	for p in [o + Vector2(size.x - 34, size.y - 34), o + Vector2(30, 30)]:
		var pts := PackedVector2Array()
		for i in 11:
			var a := -PI / 2 + i * PI / 5
			pts.append(p + Vector2(cos(a), sin(a)) * (11.0 if i % 2 == 0 else 5.0))
		c.draw_polyline(pts, Color(0.95, 0.7, 0.2, 0.7), 2.0, true)
	var yarn := o + Vector2(size.x - 70, size.y - 30)
	c.draw_arc(yarn, 12, 0, TAU, 20, Color(0.9, 0.4, 0.55, 0.6), 2.0, true)
	c.draw_arc(yarn + Vector2(-3, 2), 7, 0.4, 3.6, 12, Color(0.9, 0.4, 0.55, 0.6), 2.0, true)
	c.draw_polyline(PackedVector2Array([yarn + Vector2(-12, 4), yarn + Vector2(-30, 10), yarn + Vector2(-44, 2)]), Color(0.9, 0.4, 0.55, 0.6), 2.0, true)

func _doodle_paw(c: Control, p: Vector2, s: float, col: Color) -> void:
	c.draw_circle(p, 7 * s, col)
	for i in 4:
		var a := -2.4 + i * 0.6
		c.draw_circle(p + Vector2(cos(a), sin(a)) * 11 * s, 3.2 * s, col)

## Turn the current page: the old book folds shut, then next() builds the new one.
func _turn_page(panel: Control, next: Callable) -> void:
	var book := panel.find_child("Book", true, false) as Control
	if book == null:
		panel.queue_free()
		next.call()
		return
	for b in panel.find_children("*", "Button", true, false):
		(b as Button).disabled = true
	var tw := book.create_tween().set_parallel()
	tw.tween_property(book, "scale:x", 0.02, 0.18).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tw.tween_property(book, "modulate:a", 0.0, 0.18)
	tw.chain().tween_callback(func():
		panel.queue_free()
		next.call())

# ------------------------------------------------------------ start

func show_start(colors: Array) -> void:
	start_panel = _overlay()
	var v := _center_box(start_panel)
	_title(v, "Whisker Ruckus", 84)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 24)
	v.add_child(row)
	var focus_btn: Button = null
	var saved := Save.get_color()
	for i in colors.size():
		var b := _icon_button("cat", 150)
		var ic: Control = b.get_child(0)
		ic.tint = colors[i][0]
		ic.tint2 = colors[i][1]
		var idx := i
		b.pressed.connect(func(): _turn_page(start_panel, func(): pick_cat(idx)))
		row.add_child(b)
		if i == saved or focus_btn == null:
			focus_btn = b
	# Dress-up row: things to wear, unlocked by trophies from finished tasks.
	var have: int = Save.get_trophies().size()
	var orow := HBoxContainer.new()
	orow.alignment = BoxContainer.ALIGNMENT_CENTER
	orow.add_theme_constant_override("separation", 14)
	v.add_child(orow)
	var CatScript := preload("res://scripts/cat.gd")
	var outfit_btns := {}
	var mark := func():
		var cur: String = Save.get_setting("outfit", "")
		for o in outfit_btns:
			outfit_btns[o].get_child(0).highlight = o == cur
			outfit_btns[o].get_child(0).queue_redraw()
	for o in CatScript.OUTFITS:
		var cost: int = CatScript.OUTFIT_COST[o]
		var open := have >= cost
		var b := _icon_button("wear_" + (o if o != "" else "none") if open else "lock", 76)
		if not open:
			b.modulate = Color(1, 1, 1, 0.5)
			b.tooltip_text = "Finish more tasks to unlock"
			b.pressed.connect(func():
				Sfx.play("pop", 0.6)
				speak("Finish more tasks to unlock this!"))
		else:
			var oid: String = o
			b.pressed.connect(func():
				Save.set_setting("outfit", oid)
				Sfx.play("pop", 1.2)
				mark.call())
			outfit_btns[o] = b
		orow.add_child(b)
	mark.call()
	var hint := Label.new()
	hint.text = "Pick your cat!"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size", 34)
	hint.add_theme_color_override("font_color", Color(0.15, 0.2, 0.55))
	v.add_child(hint)
	focus_btn.call_deferred("grab_focus")

## Second start screen: where to play. Each area card shows a dot per task
## (green when done in the saved round) and a gold star for every finished round.
func pick_cat(idx: int, quiet := false) -> void:
	if not quiet:
		Sfx.play("meow")
	if start_panel and is_instance_valid(start_panel):
		start_panel.queue_free()
	start_panel = null
	area_panel = _overlay()
	var v := _center_box(area_panel)
	_title(v, "Where to?", 64)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 30)
	v.add_child(row)
	var first_btn: Button = null
	var pages := ceili(Save.AREAS.size() / float(PER_PAGE))
	if _area_page < 0:
		_area_page = maxi(0, Save.AREAS.find(main.area)) / PER_PAGE
	_area_page = clampi(_area_page, 0, pages - 1)
	if pages > 1:
		row.add_child(_page_arrow("prev", _area_page > 0, func():
			_area_page -= 1
			_turn_page(area_panel, func(): pick_cat(idx, true))))
	for area in Save.AREAS.slice(_area_page * PER_PAGE, (_area_page + 1) * PER_PAGE):
		var col := VBoxContainer.new()
		col.add_theme_constant_override("separation", 10)
		col.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_child(col)
		var open: bool = Save.PLAYABLE.has(area)
		var b := _icon_button(area if open else "lock", 170 if open else 120)
		b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		col.add_child(b)
		if not open:
			b.modulate = Color(1, 1, 1, 0.55)
			b.tooltip_text = "Coming soon"
			b.pressed.connect(func():
				Sfx.play("pop", 0.6)
				speak("Coming soon!"))
			continue
		if first_btn == null or area == main.area:
			first_btn = b
		var a: String = area
		b.pressed.connect(func(): _go_area(idx, a, true))
		col.add_child(_progress_strip(area))
		if not Save.get_done(area).is_empty():
			# Small "start over" button, for a brand new round in this area.
			var fresh := _icon_button("restart", 72)
			fresh.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			fresh.tooltip_text = "Start this place over"
			fresh.pressed.connect(func():
				Save.clear_progress(a)
				_go_area(idx, a, false))
			col.add_child(fresh)
	if pages > 1:
		v.add_child(_page_dots(pages, _area_page))
	# The cat's cosy corner, where trophies from finished pranks collect.
	var bed := _icon_button("bed", 96)
	bed.tooltip_text = "My treasures"
	bed.pressed.connect(func(): _turn_page(area_panel, func(): _show_treasures(idx)))
	# Play together with another computer at home.
	var friends := _icon_button("friends", 96)
	friends.tooltip_text = "Play together"
	friends.pressed.connect(func(): _turn_page(area_panel, func(): _show_friends(idx)))
	if Net.active():
		friends.get_child(0).highlight = true
	var brow := HBoxContainer.new()
	brow.add_theme_constant_override("separation", 40)
	brow.alignment = BoxContainer.ALIGNMENT_CENTER
	brow.add_child(bed)
	brow.add_child(friends)
	v.add_child(brow)
	if pages > 1:
		row.add_child(_page_arrow("next", _area_page < pages - 1, func():
			_area_page += 1
			_turn_page(area_panel, func(): pick_cat(idx, true))))
	if first_btn:
		first_btn.call_deferred("grab_focus")

## A row of little dots under the cards: which page of the book we're on.
func _page_dots(pages: int, current: int) -> Control:
	var d := Control.new()
	d.custom_minimum_size = Vector2(pages * 30, 22)
	d.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	d.draw.connect(func():
		for i in pages:
			var c := Vector2(15 + i * 30, 11)
			if i == current:
				d.draw_circle(c, 9, Color(0.55, 0.45, 0.8))
			else:
				d.draw_circle(c, 6, Color(0.55, 0.45, 0.8, 0.3)))
	return d

## A page-turn arrow for books with more than one page. Faint (and silent) when there
## is no page that way.
func _page_arrow(kind: String, enabled: bool, go: Callable) -> Control:
	var b := _icon_button(kind, 84)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.tooltip_text = "More places" if kind == "next" else "Back a page"
	if enabled:
		b.pressed.connect(go)
	else:
		b.modulate = Color(1, 1, 1, 0.2)
		b.focus_mode = Control.FOCUS_NONE
		b.disabled = true
	return b

## Play-together page: be the host (others join you), or pick a friend's computer from
## the list of hosts found on the home network. Connected friends follow the host.
func _show_friends(idx: int) -> void:
	area_panel = _overlay()
	var page := area_panel
	var v := _center_box(area_panel)
	_title(v, "Play together", 56)
	var status := Label.new()
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status.add_theme_font_size_override("font_size", 28)
	status.add_theme_color_override("font_color", Color(0.35, 0.3, 0.45))
	v.add_child(status)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 30)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(row)
	# (Held in an array so the buttons inside can call it again.)
	var r: Array = [null]
	var refresh := func():
		r[0].call()
	r[0] = func():
		if not is_instance_valid(page):
			return
		for c in row.get_children():
			c.queue_free()
		if Net.mode == "host":
			status.text = "You are the host. Friends: %d" % Net.players.size()
		elif Net.mode == "client":
			status.text = "Joined! Waiting for the host to pick a place..."
		else:
			status.text = "Host a game, or pick a friend's computer"
		if Net.mode == "":
			var hb := _icon_button("host", 140)
			hb.tooltip_text = "Host: friends join me"
			hb.pressed.connect(func():
				if Net.host():
					Sfx.play("ding")
				r[0].call())
			row.add_child(hb)
			for ip in Net.hosts:
				var col := VBoxContainer.new()
				var jb := _icon_button("friends", 140)
				jb.tooltip_text = "Join " + Net.hosts[ip].name
				var hip: String = ip
				jb.pressed.connect(func():
					if Net.join(hip):
						Sfx.play("pop")
					r[0].call())
				col.add_child(jb)
				var nl := Label.new()
				nl.text = Net.hosts[ip].name
				nl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				nl.add_theme_font_size_override("font_size", 22)
				nl.add_theme_color_override("font_color", Color(0.35, 0.3, 0.45))
				col.add_child(nl)
				row.add_child(col)
		else:
			var lb := _icon_button("quit", 110)
			lb.tooltip_text = "Stop playing together"
			lb.pressed.connect(func():
				Net.leave()
				r[0].call())
			row.add_child(lb)
	Net.listen()
	Net.hosts_changed.connect(refresh)
	Net.joined.connect(refresh)
	Net.left.connect(refresh)
	multiplayer.peer_connected.connect(func(_id): refresh.call())
	page.tree_exiting.connect(func():
		Net.hosts_changed.disconnect(refresh)
		Net.joined.disconnect(refresh)
		Net.left.disconnect(refresh))
	refresh.call()
	var back := _icon_button("play", 90)
	back.tooltip_text = "Back"
	back.pressed.connect(func():
		Net.stop_listening()
		_turn_page(area_panel, func(): pick_cat(idx, true)))
	var cc := CenterContainer.new()
	cc.add_child(back)
	v.add_child(cc)
	back.call_deferred("grab_focus")

## Treasures page: a cat bed surrounded by a little trophy for every task ever done,
## one shelf per place. Not-yet-won trophies show as faint outlines to look forward to.
func _show_treasures(idx: int) -> void:
	area_panel = _overlay()
	var v := _center_box(area_panel)
	_title(v, "My treasures", 42)
	var got: Array = Save.get_trophies()
	var top := HBoxContainer.new()
	top.alignment = BoxContainer.ALIGNMENT_CENTER
	top.add_theme_constant_override("separation", 30)
	v.add_child(top)
	var bed := Icon.new("bed")
	bed.custom_minimum_size = Vector2(72, 72)
	top.add_child(bed)
	var stars := Control.new()
	var total := 0
	for a in AREA_TASKS:
		total += Save.get_wins(a)
	stars.custom_minimum_size = Vector2(200, 72)
	stars.draw.connect(func():
		var shown := mini(total, 10)
		for i in shown:
			_star(stars, Vector2(20 + (i % 5) * 40, 18 + (i / 5) * 36), 14)
		if total == 0:
			stars.draw_arc(Vector2(100, 36), 20, 0, TAU, 24, Color(0.75, 0.7, 0.65), 3, true))
	top.add_child(stars)
	var areas: Array = AREA_TASKS.keys()
	var pages := ceili(areas.size() / float(PER_PAGE))
	_treasure_page = clampi(_treasure_page, 0, pages - 1)
	for a in areas.slice(_treasure_page * PER_PAGE, (_treasure_page + 1) * PER_PAGE):
		var shelf := HBoxContainer.new()
		shelf.add_theme_constant_override("separation", 10)
		shelf.alignment = BoxContainer.ALIGNMENT_CENTER
		v.add_child(shelf)
		var ai := Icon.new(a)
		ai.custom_minimum_size = Vector2(50, 50)
		shelf.add_child(ai)
		var sep := VSeparator.new()
		shelf.add_child(sep)
		for t in AREA_TASKS[a]:
			var ic := Icon.new(t)
			ic.custom_minimum_size = Vector2(48, 48)
			var have: bool = got.has(a + ":" + t)
			if have:
				ic.highlight = true
			else:
				ic.modulate = Color(1, 1, 1, 0.22)
			var line: String = LINES[t]
			ic.mouse_filter = Control.MOUSE_FILTER_STOP
			ic.gui_input.connect(func(e):
				if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
					speak(line))
			shelf.add_child(ic)
	var back := _icon_button("play", 70)
	back.tooltip_text = "Back"
	back.pressed.connect(func(): _turn_page(area_panel, func(): pick_cat(idx, true)))
	var cc := HBoxContainer.new()
	cc.alignment = BoxContainer.ALIGNMENT_CENTER
	cc.add_theme_constant_override("separation", 40)
	if pages > 1:
		cc.add_child(_page_arrow("prev", _treasure_page > 0, func():
			_treasure_page -= 1
			_turn_page(area_panel, func(): _show_treasures(idx))))
	cc.add_child(back)
	if pages > 1:
		cc.add_child(_page_arrow("next", _treasure_page < pages - 1, func():
			_treasure_page += 1
			_turn_page(area_panel, func(): _show_treasures(idx))))
	v.add_child(cc)
	back.call_deferred("grab_focus")

## The town is already built behind the title page; other places rebuild the world.
func _go_area(idx: int, a: String, resume: bool) -> void:
	if a == main.area:
		_begin(idx, resume, a)
	else:
		main.enter_area(a, idx)

func _progress_strip(area: String) -> Control:
	var done: Array = Save.get_done(area)
	var wins := Save.get_wins(area)
	var strip := Control.new()
	var order: Array = AREA_TASKS.get(area, task_order)
	var n := order.size()
	strip.custom_minimum_size = Vector2(max(n * 22, 170), 54)
	strip.draw.connect(func():
		var x0 := (strip.size.x - n * 22) / 2.0 + 11
		for i in n:
			var c := Color(0.3, 0.85, 0.35) if done.has(order[i]) else Color(0.88, 0.84, 0.78)
			strip.draw_circle(Vector2(x0 + i * 22, 10), 8, c)
			strip.draw_arc(Vector2(x0 + i * 22, 10), 8, 0, TAU, 16, Color(0.2, 0.15, 0.3), 2, true)
		var shown := mini(wins, 5)
		var sx := (strip.size.x - shown * 26) / 2.0 + 13
		for i in shown:
			_star(strip, Vector2(sx + i * 26, 38), 11)
		if wins > 5:
			strip.draw_string(ThemeDB.fallback_font, Vector2(sx + shown * 26 - 4, 46), "+", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color(1, 0.85, 0.3)))
	return strip

func _star(ci: CanvasItem, c: Vector2, r: float) -> void:
	var pts := PackedVector2Array()
	for i in 10:
		var a := -PI / 2 + i * PI / 5
		pts.append(c + Vector2(cos(a), sin(a)) * (r if i % 2 == 0 else r * 0.45))
	ci.draw_colored_polygon(pts, Color(1.0, 0.82, 0.2))

func _begin(idx: int, resume := false, area := "town") -> void:
	for p in [start_panel, area_panel]:
		if p and is_instance_valid(p):
			p.queue_free()
	start_panel = null
	area_panel = null
	get_node("Top").visible = true
	help.visible = true
	get_tree().create_timer(25.0).timeout.connect(func():
		var tw := help.create_tween()
		tw.tween_property(help, "modulate:a", 0.0, 2.0))
	main.start_game(idx)
	if resume:
		main.resume(Save.get_done(area))

# ------------------------------------------------------------ tasks

func mark_done(id: String) -> void:
	done_ids[id] = true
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
	nap_unlocked = true
	var ic: Control = icons["nap"]
	ic.modulate = Color.WHITE
	ic.highlight = true
	ic.queue_redraw()
	var tw := ic.create_tween().set_loops(4)
	tw.tween_property(ic, "scale", Vector2(1.25, 1.25), 0.3)
	tw.tween_property(ic, "scale", Vector2.ONE, 0.3)

# ------------------------------------------------------------ pause / win

func toggle_pause() -> void:
	if settings_panel:
		return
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
	var home := _icon_button("home")
	home.tooltip_text = "Back to the storybook"
	home.pressed.connect(main.go_home)
	row.add_child(home)
	var snapb := _icon_button("camera")
	snapb.tooltip_text = "Photo mode"
	snapb.pressed.connect(func():
		pause_panel.queue_free()
		pause_panel = null
		main.photo.enter())
	row.add_child(snapb)
	var gear := _icon_button("gear")
	gear.tooltip_text = "Settings"
	gear.pressed.connect(open_settings)
	row.add_child(gear)
	var quit := _icon_button("quit")
	quit.pressed.connect(func(): get_tree().quit())
	row.add_child(quit)
	play.call_deferred("grab_focus")

# ------------------------------------------------------------ settings

## Settings page (icons only): music and sound volume sliders, and a pretty/fast picture
## switch for the graphics. Opened from the pause book; changes save straight away.
func open_settings() -> void:
	_turn_page(pause_panel, _build_settings)
	pause_panel = null

func close_settings() -> void:
	var sp := settings_panel
	settings_panel = null
	if _controls_open:
		_controls_open = false
		_listen_action = ""
		help.text = Controls.help_text()
		_turn_page(sp, _build_settings)
		return
	_turn_page(sp, toggle_pause)

func open_controls() -> void:
	var sp := settings_panel
	_turn_page(sp, _build_controls)

## Buttons page: one row per action (picture, keyboard key, gamepad button). Click a chip,
## then press the new key or button. The restart button puts everything back.
func _build_controls() -> void:
	_controls_open = true
	settings_panel = _overlay()
	var v := _center_box(settings_panel)
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 30)
	grid.add_theme_constant_override("v_separation", 10)
	var gc := CenterContainer.new()
	gc.add_child(grid)
	v.add_child(gc)
	var icons_for := {"jump": "act_jump", "grab": "act_grab", "meow": "act_meow", "photo": "camera", "notepad": "notepad"}
	var first: Button = null
	for a in Controls.ACTIONS:
		var ic := Icon.new(icons_for[a])
		ic.custom_minimum_size = Vector2(70, 70)
		grid.add_child(ic)
		for pad in [false, true]:
			var chip := _chip(Controls.pad_label(a) if pad else Controls.key_label(a), pad)
			var act: String = a
			var is_pad: bool = pad
			chip.pressed.connect(func(): _start_listen(act, is_pad, chip))
			grid.add_child(chip)
			if first == null:
				first = chip
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 40)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(row)
	var reset := _icon_button("restart", 90)
	reset.tooltip_text = "Put the buttons back how they were"
	reset.pressed.connect(func():
		Controls.reset()
		Sfx.play("pop", 0.8)
		var sp := settings_panel
		settings_panel = null
		sp.queue_free()
		_build_controls())
	row.add_child(reset)
	var back := _icon_button("play", 90)
	back.tooltip_text = "Back"
	back.pressed.connect(close_settings)
	row.add_child(back)
	first.call_deferred("grab_focus")

func _chip(text: String, pad: bool) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(220, 62)
	b.add_theme_font_size_override("font_size", 26)
	for st in ["normal", "hover", "pressed", "focus"]:
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.85, 0.92, 1.0) if pad else Color(1.0, 0.9, 0.75)
		if st == "hover" or st == "focus":
			sb.bg_color = sb.bg_color.lightened(0.3)
		sb.set_corner_radius_all(18)
		sb.set_border_width_all(4 if st == "focus" else 3)
		sb.border_color = Color(1, 0.8, 0.2) if st == "focus" else Color(0.35, 0.3, 0.45)
		b.add_theme_stylebox_override(st, sb)
	b.add_theme_color_override("font_color", Color(0.25, 0.2, 0.35))
	b.add_theme_color_override("font_hover_color", Color(0.25, 0.2, 0.35))
	b.add_theme_color_override("font_focus_color", Color(0.25, 0.2, 0.35))
	b.mouse_entered.connect(b.grab_focus)
	return b

func _start_listen(action: String, pad: bool, chip: Button) -> void:
	_listen_action = action
	_listen_pad = pad
	_listen_chip = chip
	chip.text = "press a button..." if pad else "press a key..."
	Sfx.play("pop", 1.3)

func _input(e: InputEvent) -> void:
	if _listen_action == "" or not e.is_pressed() or e.is_echo():
		return
	var ok := (e is InputEventJoypadButton) if _listen_pad else (e is InputEventKey)
	if e is InputEventKey and e.physical_keycode == KEY_ESCAPE:
		ok = false  # Esc cancels, and stays the pause key
	elif not ok:
		return
	get_viewport().set_input_as_handled()
	if ok:
		Controls.bind(_listen_action, e)
		Sfx.play("ding", 1.2, -6.0)
	var a := _listen_action
	_listen_action = ""
	if is_instance_valid(_listen_chip):
		_listen_chip.text = Controls.pad_label(a) if _listen_pad else Controls.key_label(a)

func _build_settings() -> void:
	settings_panel = _overlay()
	var v := _center_box(settings_panel)
	var first: Control = null
	for row_def in [["music", "music"], ["speaker", "sfx"]]:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 24)
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		v.add_child(row)
		var ic := Icon.new(row_def[0])
		ic.custom_minimum_size = Vector2(90, 90)
		row.add_child(ic)
		var key: String = row_def[1]
		var sl := _slider(Save.get_setting(key, 1.0))
		sl.value_changed.connect(func(val: float):
			Sfx.set_volume("Music" if key == "music" else "SFX", val)
			Save.set_setting(key, val)
			if key == "sfx":
				Sfx.play("pop"))
		row.add_child(sl)
		if first == null:
			first = sl
	var qrow := HBoxContainer.new()
	qrow.add_theme_constant_override("separation", 40)
	qrow.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(qrow)
	var fast_now: bool = Save.get_setting("fast", false)
	var pretty := _icon_button("pretty", 110)
	pretty.tooltip_text = "Pretty graphics"
	var fast := _icon_button("fast", 110)
	fast.tooltip_text = "Fast graphics (for slower computers)"
	var mark := func():
		var f: bool = Save.get_setting("fast", false)
		pretty.get_child(0).highlight = not f
		fast.get_child(0).highlight = f
		pretty.get_child(0).queue_redraw()
		fast.get_child(0).queue_redraw()
	pretty.pressed.connect(func():
		Save.set_setting("fast", false)
		main.set_fast_graphics(false)
		mark.call())
	fast.pressed.connect(func():
		Save.set_setting("fast", true)
		main.set_fast_graphics(true)
		mark.call())
	qrow.add_child(pretty)
	qrow.add_child(fast)
	# Toy-diorama blur on/off (only applies with pretty graphics).
	var tilt := _icon_button("tilt", 110)
	tilt.tooltip_text = "Toy blur"
	var tilt_mark := func():
		var on: bool = Save.get_setting("tilt", false)
		tilt.get_child(0).highlight = on
		tilt.get_child(0).done = false
		tilt.modulate.a = 1.0 if on else 0.5
		tilt.get_child(0).queue_redraw()
	tilt.pressed.connect(func():
		Save.set_setting("tilt", not Save.get_setting("tilt", false))
		main.apply_settings()
		tilt_mark.call())
	qrow.add_child(tilt)
	var pad := _icon_button("pad", 110)
	pad.tooltip_text = "Buttons"
	pad.pressed.connect(open_controls)
	qrow.add_child(pad)
	tilt_mark.call()
	mark.call()
	var back := _icon_button("play", 100)
	back.tooltip_text = "Back"
	back.pressed.connect(close_settings)
	var cc := CenterContainer.new()
	cc.add_child(back)
	v.add_child(cc)
	first.call_deferred("grab_focus")

func _slider(value: float) -> HSlider:
	var sl := HSlider.new()
	sl.min_value = 0.0
	sl.max_value = 1.0
	sl.step = 0.1
	sl.value = value
	sl.custom_minimum_size = Vector2(360, 60)
	sl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var track := StyleBoxFlat.new()
	track.bg_color = Color(0.85, 0.8, 0.72)
	track.set_corner_radius_all(10)
	track.content_margin_top = 10
	track.content_margin_bottom = 10
	var fill := track.duplicate()
	fill.bg_color = Color(0.4, 0.75, 0.4)
	sl.add_theme_stylebox_override("slider", track)
	sl.add_theme_stylebox_override("grabber_area", fill)
	sl.add_theme_stylebox_override("grabber_area_highlight", fill)
	var knob := _knob_texture(Color(1.0, 0.75, 0.2))
	sl.add_theme_icon_override("grabber", knob)
	sl.add_theme_icon_override("grabber_highlight", _knob_texture(Color(1.0, 0.85, 0.35)))
	var focus := StyleBoxFlat.new()
	focus.draw_center = false
	focus.border_color = Color(1, 0.85, 0.2)
	focus.set_border_width_all(4)
	focus.set_corner_radius_all(14)
	sl.add_theme_stylebox_override("focus", focus)
	sl.mouse_entered.connect(sl.grab_focus)
	return sl

func _knob_texture(col: Color) -> ImageTexture:
	var n := 44
	var img := Image.create(n, n, false, Image.FORMAT_RGBA8)
	var c := Vector2(n / 2.0, n / 2.0)
	for y in n:
		for x in n:
			var d := Vector2(x + 0.5, y + 0.5).distance_to(c)
			if d < n / 2.0 - 1:
				img.set_pixel(x, y, col if d < n / 2.0 - 4 else Color(0.35, 0.25, 0.3))
	return ImageTexture.create_from_image(img)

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
	var home := _icon_button("home")
	home.pressed.connect(main.go_home)
	var cc := HBoxContainer.new()
	cc.alignment = BoxContainer.ALIGNMENT_CENTER
	cc.add_theme_constant_override("separation", 40)
	cc.add_child(again)
	cc.add_child(home)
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

# ------------------------------------------------------------ notepad + read aloud

func _pick_voice() -> String:
	if _voice != "":
		return _voice
	var voices := DisplayServer.tts_get_voices_for_language("en")
	if voices.is_empty():
		var all := DisplayServer.tts_get_voices()
		if not all.is_empty():
			voices = PackedStringArray([all[0]["id"]])
	if not voices.is_empty():
		_voice = voices[0]
	return _voice

func can_speak() -> bool:
	return _pick_voice() != ""

func speak(text: String) -> void:
	var v := _pick_voice()
	if v == "":
		print("No text-to-speech voice found on this computer.")
		return
	DisplayServer.tts_stop()
	DisplayServer.tts_speak(text, v, 90, 1.0, 0.9)

func read_unfinished() -> void:
	var todo: Array[String] = []
	for t in task_order:
		if done_ids.has(t):
			continue
		if t == "nap" and not nap_unlocked:
			continue
		todo.append(LINES[t])
	if todo.is_empty() and not nap_unlocked:
		speak("All done!")
	elif todo.is_empty():
		speak("All done! Great job, kitty!")
	else:
		speak("Still to do. " + ". ".join(todo) + ".")

func toggle_notepad() -> void:
	if notepad_panel:
		notepad_panel.queue_free()
		notepad_panel = null
		DisplayServer.tts_stop()
		get_tree().paused = false
		Sfx.play("pop", 0.8)
		return
	get_tree().paused = true
	Sfx.play("pop", 1.2)
	notepad_panel = _overlay()
	notepad_panel.color = Color(0.15, 0.1, 0.25, 0.4)
	var cc := CenterContainer.new()
	cc.set_anchors_preset(Control.PRESET_FULL_RECT)
	notepad_panel.add_child(cc)
	var paper := PanelContainer.new()
	var ps := StyleBoxFlat.new()
	ps.bg_color = Color(1.0, 0.98, 0.86)
	ps.set_corner_radius_all(10)
	ps.border_color = Color(0.55, 0.45, 0.35)
	ps.set_border_width_all(3)
	ps.shadow_color = Color(0, 0, 0, 0.35)
	ps.shadow_size = 12
	ps.shadow_offset = Vector2(6, 8)
	ps.content_margin_left = 70
	ps.content_margin_right = 40
	ps.content_margin_top = 46
	ps.content_margin_bottom = 26
	paper.add_theme_stylebox_override("panel", ps)
	paper.rotation_degrees = -1.5
	cc.add_child(paper)
	# Ruled lines, margin line and spiral rings drawn behind the text.
	var deco := Control.new()
	deco.mouse_filter = Control.MOUSE_FILTER_IGNORE
	deco.show_behind_parent = false
	paper.add_child(deco)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	paper.add_child(v)
	var line_h := 58.0
	var rows: Array[Control] = []
	for t in task_order:
		var row := HBoxContainer.new()
		row.custom_minimum_size = Vector2(620, line_h)
		row.add_theme_constant_override("separation", 14)
		var locked: bool = t == "nap" and not nap_unlocked
		var ic := Icon.new(t)
		ic.custom_minimum_size = Vector2(50, 50)
		ic.done = done_ids.has(t)
		if locked:
			ic.modulate = Color(1, 1, 1, 0.35)
		row.add_child(ic)
		var l := Label.new()
		l.text = LINES[t]
		l.add_theme_font_size_override("font_size", 34)
		var ink := Color(0.15, 0.2, 0.55)
		if done_ids.has(t):
			ink = Color(0.45, 0.45, 0.5)
		elif locked:
			ink = Color(0.6, 0.6, 0.7)
		l.add_theme_color_override("font_color", ink)
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		row.add_child(l)
		if done_ids.has(t):
			# Scribbled strike-through, like crossing it off with a pen.
			l.draw.connect(func():
				var w := l.get_theme_font("font").get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 34).x
				var y := l.size.y * 0.55
				l.draw_polyline(PackedVector2Array([Vector2(-4, y + 2), Vector2(w * 0.3, y - 3), Vector2(w * 0.65, y + 3), Vector2(w + 6, y - 2)]), Color(0.85, 0.2, 0.25, 0.9), 4.0, true))
		var tid: String = t
		row.gui_input.connect(func(e):
			if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
				speak(LINES[tid]))
		row.mouse_filter = Control.MOUSE_FILTER_STOP
		v.add_child(row)
		rows.append(row)
		row.item_rect_changed.connect(func(): deco.queue_redraw())
	deco.draw.connect(func():
		var ox := -ps.content_margin_left
		var oy := -ps.content_margin_top
		var w := paper.size.x
		var h := paper.size.y
		for r in rows:
			var y := r.position.y + r.size.y
			deco.draw_line(Vector2(ox + 10, y), Vector2(ox + w - 10, y), Color(0.55, 0.7, 0.95, 0.7), 2)
		deco.draw_line(Vector2(-14, oy + 4), Vector2(-14, oy + h - 4), Color(0.95, 0.45, 0.45, 0.8), 2)
		for i in 9:
			var x := ox + 40 + i * (w - 80) / 8.0
			deco.draw_circle(Vector2(x, oy + 16), 9, Color(0.35, 0.3, 0.3))
			deco.draw_circle(Vector2(x, oy + 16), 5, Color(0.75, 0.75, 0.8)))
	v.resized.connect(deco.queue_redraw)
	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 40)
	v.add_child(buttons)
	var say := _icon_button("speaker", 96)
	say.pressed.connect(read_unfinished)
	if not can_speak():
		say.modulate = Color(1, 1, 1, 0.35)
		say.tooltip_text = "No text-to-speech voice found on this computer"
	buttons.add_child(say)
	var close := _icon_button("play", 96)
	close.pressed.connect(toggle_notepad)
	buttons.add_child(close)
	say.call_deferred("grab_focus")
