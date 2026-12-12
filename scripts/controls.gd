extends RefCounted
## Button remapping. The defaults are set up in main._setup_input; this remembers them,
## lays the player's saved choices over them, and gives short names for the help line.
## A remap replaces every keyboard key (or every gamepad button) of that action.

const Save := preload("res://scripts/save.gd")
const ACTIONS := ["jump", "grab", "meow", "photo", "notepad"]
const PAD_NAMES := {
	JOY_BUTTON_A: "A", JOY_BUTTON_B: "B", JOY_BUTTON_X: "X", JOY_BUTTON_Y: "Y",
	JOY_BUTTON_BACK: "Back", JOY_BUTTON_GUIDE: "Home", JOY_BUTTON_START: "Start",
	JOY_BUTTON_LEFT_STICK: "L3", JOY_BUTTON_RIGHT_STICK: "R3",
	JOY_BUTTON_LEFT_SHOULDER: "LB", JOY_BUTTON_RIGHT_SHOULDER: "RB",
	JOY_BUTTON_DPAD_UP: "Up", JOY_BUTTON_DPAD_DOWN: "Down",
	JOY_BUTTON_DPAD_LEFT: "Left", JOY_BUTTON_DPAD_RIGHT: "Right",
}

static var _defaults := {}

## Call once after the default bindings exist.
static func capture_defaults() -> void:
	if not _defaults.is_empty():
		return
	for a in ACTIONS:
		_defaults[a] = InputMap.action_get_events(a).duplicate()

static func apply_saved() -> void:
	capture_defaults()
	for a in ACTIONS:
		var k: int = Save.get_setting("bind_%s_key" % a, -1)
		if k >= 0:
			var e := InputEventKey.new()
			e.physical_keycode = k as Key
			_replace(a, e)
		var j: int = Save.get_setting("bind_%s_pad" % a, -1)
		if j >= 0:
			var e2 := InputEventJoypadButton.new()
			e2.button_index = j as JoyButton
			_replace(a, e2)

## Bind a key or gamepad button to an action and save it.
static func bind(action: String, e: InputEvent) -> void:
	if e is InputEventKey:
		var k := InputEventKey.new()
		k.physical_keycode = e.physical_keycode if e.physical_keycode != 0 else e.keycode
		_replace(action, k)
		Save.set_setting("bind_%s_key" % action, int(k.physical_keycode))
	elif e is InputEventJoypadButton:
		var j := InputEventJoypadButton.new()
		j.button_index = e.button_index
		_replace(action, j)
		Save.set_setting("bind_%s_pad" % action, int(j.button_index))

static func reset() -> void:
	capture_defaults()
	for a in ACTIONS:
		InputMap.action_erase_events(a)
		for e in _defaults[a]:
			InputMap.action_add_event(a, e)
		Save.set_setting("bind_%s_key" % a, -1)
		Save.set_setting("bind_%s_pad" % a, -1)

static func _replace(action: String, e: InputEvent) -> void:
	for old in InputMap.action_get_events(action):
		if (e is InputEventKey and old is InputEventKey) or (e is InputEventJoypadButton and old is InputEventJoypadButton):
			InputMap.action_erase_event(action, old)
	InputMap.action_add_event(action, e)

static func key_label(action: String) -> String:
	var out: Array[String] = []
	for e in InputMap.action_get_events(action):
		if e is InputEventKey:
			out.append(OS.get_keycode_string(e.physical_keycode if e.physical_keycode != 0 else e.keycode))
	return " / ".join(out) if not out.is_empty() else "-"

static func pad_label(action: String) -> String:
	var out: Array[String] = []
	for e in InputMap.action_get_events(action):
		if e is InputEventJoypadButton:
			out.append(PAD_NAMES.get(e.button_index, "Button %d" % e.button_index))
	return " / ".join(out) if not out.is_empty() else "-"

## The one-line controls reminder at the bottom of the screen.
static func help_text() -> String:
	var first := func(a: String) -> String:
		return key_label(a).split(" / ")[0] + " / " + pad_label(a).split(" / ")[0]
	return "Notepad: %s    Move: WASD / arrows / stick    Jump: %s    Grab: %s    Meow: %s    Camera: Z C / right stick / right-drag    Photo: %s    Pause: Esc" % [first.call("notepad"), first.call("jump"), first.call("grab"), first.call("meow"), first.call("photo")]
