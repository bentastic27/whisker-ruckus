extends Node
## LAN play: one cat per computer on the same home network.
##
## The host's game is in charge of which place everyone is in and of the shared task
## list. Hosts announce themselves with a UDP broadcast every second, so joining is just
## picking a picture from a list (no typing IP addresses). Each computer sends its own
## cat's position about 15 times a second; the others show it as a "puppet" cat.
## Tasks done by anyone tick off for everyone. (Props and people are still simulated on
## each computer for now.)

const Save := preload("res://scripts/save.gd")

signal hosts_changed
signal joined
signal left

const PORT := 24680
const DISC_PORT := 24681
const MAGIC := "WHISKERRUCKUS1"
const SEND_RATE := 1.0 / 15.0

var mode := ""  # "", "host" or "client"
var hosts := {}  # ip -> {name, area, t}
var players := {}  # peer id -> {color, outfit}
var _beacon: PacketPeerUDP
var _listener: PacketPeerUDP
var _beacon_t := 0.0
var _send_t := 0.0
var _world_t := 0.0
var _full_t := 0.0
var _last_sent := {}  # prop index -> position last sent

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	multiplayer.connected_to_server.connect(func():
		rpc_id(1, "_hello", Save.get_color(), Save.get_setting("outfit", ""))
		joined.emit())
	multiplayer.connection_failed.connect(leave)
	multiplayer.server_disconnected.connect(leave)

func active() -> bool:
	return mode != "" and multiplayer.has_multiplayer_peer()

func is_client() -> bool:
	return mode == "client"

func main_node() -> Node:
	return get_tree().current_scene

# ---------------------------------------------------------------- hosting / joining

func host() -> bool:
	leave()
	var peer := ENetMultiplayerPeer.new()
	if peer.create_server(PORT, 4) != OK:
		return false
	multiplayer.multiplayer_peer = peer
	mode = "host"
	_beacon = PacketPeerUDP.new()
	_beacon.set_broadcast_enabled(true)
	_beacon.set_dest_address("255.255.255.255", DISC_PORT)
	return true

func join(ip: String) -> bool:
	leave()
	var peer := ENetMultiplayerPeer.new()
	if peer.create_client(ip, PORT) != OK:
		return false
	multiplayer.multiplayer_peer = peer
	mode = "client"
	return true

func leave() -> void:
	var was := mode != ""
	if multiplayer.has_multiplayer_peer():
		multiplayer.multiplayer_peer.close()
	multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
	mode = ""
	players.clear()
	if _beacon:
		_beacon.close()
		_beacon = null
	var m := main_node()
	if m and m.has_method("clear_puppets"):
		m.clear_puppets()
	if m and m.has_method("net_release"):
		m.net_release()
	_last_sent.clear()
	if was:
		left.emit()

## Start listening for hosts on the network (the "play together" page).
func listen() -> void:
	if _listener:
		return
	_listener = PacketPeerUDP.new()
	if _listener.bind(DISC_PORT) != OK:
		_listener = null

func stop_listening() -> void:
	if _listener:
		_listener.close()
		_listener = null
	hosts.clear()

func _process(delta: float) -> void:
	if _beacon and mode == "host":
		_beacon_t -= delta
		if _beacon_t <= 0.0:
			_beacon_t = 1.0
			var m := main_node()
			var area: String = m.area if m and "area" in m else "town"
			_beacon.put_packet(("%s|%s|%s" % [MAGIC, _computer_name(), area]).to_utf8_buffer())
	if _listener:
		var changed := false
		while _listener.get_available_packet_count() > 0:
			var txt := _listener.get_packet().get_string_from_utf8()
			var ip := _listener.get_packet_ip()
			var parts := txt.split("|")
			if parts.size() >= 3 and parts[0] == MAGIC:
				if not hosts.has(ip):
					changed = true
				hosts[ip] = {"name": parts[1], "area": parts[2], "t": Time.get_ticks_msec()}
		for ip in hosts.keys():
			if Time.get_ticks_msec() - hosts[ip].t > 4000:
				hosts.erase(ip)
				changed = true
		if changed:
			hosts_changed.emit()
	if active():
		_send_t -= delta
		if _send_t <= 0.0:
			_send_t = SEND_RATE
			_send_cat()
		if mode == "host":
			_world_t -= delta
			_full_t -= delta
			if _world_t <= 0.0:
				_world_t = 0.1
				_send_world(_full_t <= 0.0)
				if _full_t <= 0.0:
					_full_t = 2.0

static func _computer_name() -> String:
	for k in ["COMPUTERNAME", "HOSTNAME"]:
		if OS.has_environment(k) and OS.get_environment(k) != "":
			return OS.get_environment(k)
	return "Cat house"

# ---------------------------------------------------------------- peers

func _on_peer_connected(id: int) -> void:
	if mode == "host":
		var m := main_node()
		if m and m.playing:
			rpc_id(id, "_go_area", m.area, m.done.keys())

func _on_peer_disconnected(id: int) -> void:
	players.erase(id)
	var m := main_node()
	if m and m.has_method("remove_puppet"):
		m.remove_puppet(id)

@rpc("any_peer", "reliable")
func _hello(color: int, outfit: String) -> void:
	var id := multiplayer.get_remote_sender_id()
	players[id] = {"color": color, "outfit": outfit}
	if mode == "host":
		# Tell everyone about everyone, so each computer can dress its puppets.
		for pid in players:
			rpc("_player_info", pid, players[pid].color, players[pid].outfit)
		rpc("_player_info", 1, Save.get_color(), Save.get_setting("outfit", ""))

@rpc("authority", "reliable")
func _player_info(id: int, color: int, outfit: String) -> void:
	if id == multiplayer.get_unique_id():
		return
	players[id] = {"color": color, "outfit": outfit}
	var m := main_node()
	if m and m.has_method("dress_puppet"):
		m.dress_puppet(id)

## The host started (or moved to) a place: everyone follows.
func host_started(area: String) -> void:
	if mode == "host" and active():
		var m := main_node()
		rpc("_go_area", area, m.done.keys())

@rpc("authority", "reliable")
func _go_area(area: String, done: Array) -> void:
	var m := main_node()
	if m == null:
		return
	m.follow_host(area, done)

## Ask the host where it is (a client that just rebuilt its world).
func want_sync() -> void:
	if mode == "client" and active():
		rpc_id(1, "_want_sync")

@rpc("any_peer", "reliable")
func _want_sync() -> void:
	var m := main_node()
	if mode == "host" and m and m.playing:
		rpc_id(multiplayer.get_remote_sender_id(), "_go_area", m.area, m.done.keys())

# ---------------------------------------------------------------- game events

func task_done(area: String, id: String) -> void:
	if active():
		rpc("_task_done", area, id)

@rpc("any_peer", "reliable")
func _task_done(area: String, id: String) -> void:
	var m := main_node()
	if m and m.area == area:
		m.complete(id, true)

func meowed(pos: Vector3) -> void:
	if active():
		rpc("_meow", pos)

@rpc("any_peer", "reliable")
func _meow(pos: Vector3) -> void:
	var m := main_node()
	if m and m.has_method("remote_meow"):
		m.remote_meow(multiplayer.get_remote_sender_id(), pos)

func _send_cat() -> void:
	var m := main_node()
	if m == null or not ("playing" in m) or not m.playing or m.cat == null:
		return
	var c: CharacterBody3D = m.cat
	rpc("_cat_state", m.area, c.global_position, c.rotation.y, Vector3(c.velocity.x, 0, c.velocity.z).length(), c.napping)

@rpc("any_peer", "unreliable_ordered")
func _cat_state(area: String, pos: Vector3, yaw: float, spd: float, napping: bool) -> void:
	# (Godot's server relay passes clients' messages on to the other clients.)
	_apply_cat(multiplayer.get_remote_sender_id(), area, pos, yaw, spd, napping)

func _apply_cat(id: int, area: String, pos: Vector3, yaw: float, spd: float, napping: bool) -> void:
	var m := main_node()
	if m == null or not ("area" in m) or m.area != area or not m.has_method("puppet_state"):
		return
	m.puppet_state(id, pos, yaw, spd, napping)

# ---------------------------------------------------------------- shared props and people
# The host's physics is the real one. It sends where every moved prop and every grown-up
# is; the others show that, and send their cat's bumps, grabs and drops to the host.

func _send_world(full: bool) -> void:
	var m := main_node()
	if m == null or not ("playing" in m) or not m.playing or multiplayer.get_peers().is_empty():
		return
	var idx := PackedInt32Array()
	var pos := PackedVector3Array()
	var rot := PackedVector3Array()
	for i in m.net_props.size():
		var p: RigidBody3D = m.net_props[i]
		if not is_instance_valid(p) or not p.is_inside_tree():
			continue
		var gp := p.global_position
		if full or not _last_sent.has(i) or _last_sent[i].distance_to(gp) > 0.01:
			_last_sent[i] = gp
			idx.append(i)
			pos.append(gp)
			rot.append(p.global_rotation)
	var npos := PackedVector3Array()
	var nyaw := PackedFloat32Array()
	var nspd := PackedFloat32Array()
	var nstate := PackedInt32Array()
	var nface := PackedStringArray()
	for n in m.net_npcs:
		npos.append(n.global_position)
		nyaw.append(n.rotation.y)
		nspd.append(Vector3(n.velocity.x, 0, n.velocity.z).length())
		nstate.append(n.state)
		nface.append(n.face)
	rpc("_world", m.area, idx, pos, rot, npos, nyaw, nspd, nstate, nface)

@rpc("authority", "unreliable_ordered")
func _world(area: String, idx: PackedInt32Array, pos: PackedVector3Array, rot: PackedVector3Array, npos: PackedVector3Array, nyaw: PackedFloat32Array, nspd: PackedFloat32Array, nstate: PackedInt32Array, nface: PackedStringArray) -> void:
	var m := main_node()
	if m == null or not ("area" in m) or m.area != area or not m.playing:
		return
	m.net_world(idx, pos, rot, npos, nyaw, nspd, nstate, nface)

var _push_cd := {}

## Our cat bumped a prop the host owns.
func push_prop(i: int, impulse: Vector3) -> void:
	var now := Time.get_ticks_msec()
	if now < _push_cd.get(i, 0):
		return
	_push_cd[i] = now + 100
	rpc_id(1, "_push", i, impulse)

@rpc("any_peer", "reliable")
func _push(i: int, impulse: Vector3) -> void:
	var m := main_node()
	if mode == "host" and m and i < m.net_props.size():
		var p: RigidBody3D = m.net_props[i]
		# Only nudge things that aren't already moving fast, and never shove upward.
		if is_instance_valid(p) and not p.freeze and p.linear_velocity.length() < 2.5:
			p.sleeping = false
			p.apply_central_impulse(Vector3(impulse.x, clampf(impulse.y, 0.0, 0.3 * p.mass), impulse.z))

func grab_prop(i: int) -> void:
	rpc_id(1, "_grab", i)

@rpc("any_peer", "reliable")
func _grab(i: int) -> void:
	var m := main_node()
	if mode == "host" and m:
		m.net_friend_grab(multiplayer.get_remote_sender_id(), i)

func drop_prop(i: int, pos: Vector3, vel: Vector3) -> void:
	rpc_id(1, "_drop", i, pos, vel)

@rpc("any_peer", "reliable")
func _drop(i: int, pos: Vector3, vel: Vector3) -> void:
	var m := main_node()
	if mode == "host" and m:
		m.net_friend_drop(i, pos, vel)

## A grown-up on the host caught this friend's cat.
func shoo(peer: int, from: Vector3) -> void:
	if mode == "host":
		rpc_id(peer, "_shooed", from)

@rpc("authority", "reliable")
func _shooed(from: Vector3) -> void:
	var m := main_node()
	if m and m.cat and m.playing:
		m.cat.get_shooed(from)
