extends RefCounted
## Remembers progress between play sessions (user://save.cfg), so the kids can stop
## and pick up where they left off. Only the town square is playable so far; the other
## areas show as locked cards on the area picker until they are built.

const AREAS := ["town", "garden", "market", "house"]
const PLAYABLE := ["town"]

static var path := "user://save.cfg"

static func _cfg() -> ConfigFile:
	var cf := ConfigFile.new()
	cf.load(path)  # missing file just means a fresh save
	return cf

static func _write(cf: ConfigFile) -> void:
	var err := cf.save(path)
	if err != OK:
		push_warning("Could not save progress (%s)" % error_string(err))

static func get_done(area: String) -> Array:
	return _cfg().get_value(area, "done", [])

static func get_wins(area: String) -> int:
	return int(_cfg().get_value(area, "wins", 0))

static func set_done(area: String, ids: Array) -> void:
	var cf := _cfg()
	cf.set_value(area, "done", ids.duplicate())
	_write(cf)

static func add_win(area: String) -> void:
	var cf := _cfg()
	cf.set_value(area, "wins", int(cf.get_value(area, "wins", 0)) + 1)
	cf.set_value(area, "done", [])  # next visit starts a fresh round
	_write(cf)

static func clear_progress(area: String) -> void:
	set_done(area, [])

static func get_color() -> int:
	return int(_cfg().get_value("cat", "color", 0))

static func set_color(idx: int) -> void:
	var cf := _cfg()
	cf.set_value("cat", "color", idx)
	_write(cf)

static func wipe() -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)

static func get_setting(key: String, default):
	return _cfg().get_value("settings", key, default)

static func set_setting(key: String, value) -> void:
	var cf := _cfg()
	cf.set_value("settings", key, value)
	_write(cf)
