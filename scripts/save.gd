extends RefCounted
## Remembers progress between play sessions (user://save.cfg), so the kids can stop
## and pick up where they left off. Areas not built yet show as locked cards on the
## area picker.
##
## The file is read once and kept in memory; every change writes it back safely:
## the new data goes to save.cfg.tmp first, the old file becomes save.cfg.bak, and
## only then does the tmp file take the real name. If the game is closed or the power
## goes out mid-save, the next start finds either the new file or the .bak copy.

const AREAS := ["town", "garden", "market", "house", "park", "harbour", "bakery", "farm", "beach", "snow", "station", "toyshop", "fair", "camp"]
const PLAYABLE := ["town", "garden", "market", "house", "park", "harbour", "bakery", "farm", "beach", "snow", "station", "toyshop", "fair", "camp"]

static var path := "user://save.cfg"
static var _cache: ConfigFile = null
static var _cache_path := ""
## True when the file at `path` is known to be good (we loaded or wrote it), so it is
## safe to keep as the backup. A damaged file is thrown away instead, so it can never
## push the good backup out.
static var _main_good := false

static func _cfg() -> ConfigFile:
	if _cache == null or _cache_path != path:
		_cache = _load_best()
		_cache_path = path
	return _cache

## The newest file that loads cleanly: the save itself, else the backup, else a
## finished tmp file left by a save that stopped just before its last rename.
static func _load_best() -> ConfigFile:
	for p in [path, path + ".bak", path + ".tmp"]:
		if not FileAccess.file_exists(p):
			continue
		var cf := ConfigFile.new()
		if cf.load(p) == OK:
			_main_good = p == path
			if p != path:
				push_warning("Save file was missing or damaged; restored from %s" % p.get_file())
			return cf
		push_warning("Could not read %s, trying the backup" % p.get_file())
	_main_good = false
	return ConfigFile.new()  # fresh save

static func _write(cf: ConfigFile) -> void:
	var tmp := path + ".tmp"
	var bak := path + ".bak"
	var err := cf.save(tmp)
	if err != OK:
		push_warning("Could not save progress (%s)" % error_string(err))
		return
	# Make sure what we wrote reads back before it replaces anything.
	if ConfigFile.new().load(tmp) != OK:
		push_warning("Could not save progress (the new file did not read back)")
		return
	var real := ProjectSettings.globalize_path(path)
	var real_tmp := ProjectSettings.globalize_path(tmp)
	var real_bak := ProjectSettings.globalize_path(bak)
	if FileAccess.file_exists(path):
		if _main_good:
			if FileAccess.file_exists(bak):
				DirAccess.remove_absolute(real_bak)
			DirAccess.rename_absolute(real, real_bak)
		else:
			DirAccess.remove_absolute(real)
	err = DirAccess.rename_absolute(real_tmp, real)
	if err != OK:
		push_warning("Could not save progress (%s)" % error_string(err))
		return
	_main_good = true

static func get_done(area: String) -> Array:
	return _cfg().get_value(area, "done", []).duplicate()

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
	for p in [path, path + ".bak", path + ".tmp"]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
	_cache = null
	_main_good = false

static func get_setting(key: String, default):
	return _cfg().get_value("settings", key, default)

static func set_setting(key: String, value) -> void:
	var cf := _cfg()
	cf.set_value("settings", key, value)
	_write(cf)

## Trophies: one per task ever finished, kept forever (shown on the treasures page).
static func get_trophies() -> Array:
	return _cfg().get_value("trophies", "ids", []).duplicate()

static func add_trophy(id: String) -> bool:
	var cf := _cfg()
	var t: Array = cf.get_value("trophies", "ids", []).duplicate()
	if t.has(id):
		return false
	t.append(id)
	cf.set_value("trophies", "ids", t)
	_write(cf)
	return true
