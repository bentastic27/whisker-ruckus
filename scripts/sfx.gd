extends Node
## Tiny synthesizer: every sound and the music loop are generated in code at startup,
## so the game ships with no audio files.

const RATE := 22050
var _streams := {}
var _players: Array[AudioStreamPlayer] = []
var music: AudioStreamPlayer
var music_sneak: AudioStreamPlayer
var _sneaky := false
var _mix_tw: Tween
const CALM_DB := -14.0
const SNEAK_DB := -11.0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	# Music -> MusicDuck -> Master (the duck bus only dips under fanfares); SFX -> Master.
	for bd in [["MusicDuck", "Master"], ["Music", "MusicDuck"], ["SFX", "Master"]]:
		if AudioServer.get_bus_index(bd[0]) == -1:
			AudioServer.add_bus()
			var i := AudioServer.bus_count - 1
			AudioServer.set_bus_name(i, bd[0])
			AudioServer.set_bus_send(i, bd[1])
	_streams["meow"] = _make(_meow, 0.45)
	_streams["bonk"] = _make(_bonk, 0.18)
	_streams["clatter"] = _make(_clatter, 0.5)
	_streams["splash"] = _make(_splash, 0.6)
	_streams["ding"] = _make(_ding, 0.9)
	_streams["flap"] = _make(_flap, 0.6)
	_streams["chime"] = _make(_chime, 0.8)
	_streams["hey"] = _make(_hey, 0.35)
	_streams["pop"] = _make(_pop, 0.12)
	_streams["jump"] = _make(_jump, 0.15)
	_streams["win"] = _make(_win, 2.2)
	_streams["purr"] = _make(_purr, 1.2)
	_streams["cluck"] = _make(_cluck, 0.35)
	_streams["cheer"] = _make(_cheer, 1.0)
	_streams["boing"] = _make(_boing, 0.35)
	_streams["page"] = _make(_page, 0.3)
	_streams["chirp"] = _make(_chirp, 0.45)
	_streams["cricket"] = _make(_cricket, 0.5)
	_streams["shutter"] = _make(_shutter, 0.32)
	_streams["whoosh"] = _make(_whoosh, 0.9)
	_streams["toot"] = _make(_toot, 1.0)
	_streams["musicbox"] = _make(_musicbox, 2.6)
	_streams["hoot"] = _make(_hoot, 1.1)
	for i in POOL:
		var p := AudioStreamPlayer.new()
		p.bus = "SFX"
		add_child(p)
		_players.append(p)
	music = AudioStreamPlayer.new()
	music.stream = _make_music()
	music.volume_db = CALM_DB
	music.bus = "Music"
	add_child(music)
	# Sneaky tiptoe layer: same tempo and length, so it stays in step with the main loop
	# and we only crossfade between them.
	music_sneak = AudioStreamPlayer.new()
	music_sneak.stream = _make_sneak()
	music_sneak.volume_db = -60.0
	music_sneak.bus = "Music"
	add_child(music_sneak)

## Cues that tell the kids they did something: never dropped for a crowd of clatters.
const IMPORTANT := ["win", "cheer", "chime", "ding"]
const POOL := 12

func play(name: String, pitch: float = 1.0, vol_db: float = 0.0) -> void:
	if not _streams.has(name):
		return
	var p := _free_player(name in IMPORTANT)
	if p == null:
		return  # every voice is an important cue already; a small sound can wait
	p.stop()
	p.stream = _streams[name]
	p.set_meta("important", name in IMPORTANT)
	p.pitch_scale = pitch * randf_range(0.95, 1.05)
	p.volume_db = vol_db
	p.play()

## An idle player if there is one. Otherwise steal the voice that has played longest,
## preferring ordinary sounds; an important cue may also replace an older important one.
func _free_player(important: bool) -> AudioStreamPlayer:
	var oldest: AudioStreamPlayer = null
	var oldest_important: AudioStreamPlayer = null
	for p in _players:
		if not p.playing:
			return p
		var pos := p.get_playback_position()
		if p.get_meta("important", false):
			if oldest_important == null or pos > oldest_important.get_playback_position():
				oldest_important = p
		elif oldest == null or pos > oldest.get_playback_position():
			oldest = p
	if oldest:
		return oldest
	return oldest_important if important else null

## Volume 0..1 for "Music" or "SFX" (0 mutes).
func set_volume(bus: String, v: float) -> void:
	var i := AudioServer.get_bus_index(bus)
	if i == -1:
		return
	AudioServer.set_bus_mute(i, v <= 0.01)
	AudioServer.set_bus_volume_db(i, linear_to_db(maxf(v, 0.01)))

func start_music() -> void:
	if not music.playing:
		music.play()
		music_sneak.play()

## Crossfade to the tiptoe layer while the cat is up to something.
func set_sneaky(on: bool) -> void:
	if on == _sneaky:
		return
	_sneaky = on
	if _mix_tw and _mix_tw.is_valid():
		_mix_tw.kill()
	_mix_tw = create_tween().set_parallel()
	_mix_tw.tween_property(music, "volume_db", CALM_DB - 12.0 if on else CALM_DB, 0.6)
	_mix_tw.tween_property(music_sneak, "volume_db", SNEAK_DB if on else -60.0, 0.6)

## Short duck of the music so a prank's fanfare stands out.
var _duck_tw: Tween
func duck(t := 1.2) -> void:
	var bus := AudioServer.get_bus_index("MusicDuck")
	if bus == -1:
		return
	if _duck_tw and _duck_tw.is_valid():
		_duck_tw.kill()
	var now := AudioServer.get_bus_volume_db(bus)
	_duck_tw = create_tween()
	_duck_tw.tween_method(func(v): AudioServer.set_bus_volume_db(bus, v), now, -9.0, 0.08)
	_duck_tw.tween_interval(t)
	_duck_tw.tween_method(func(v): AudioServer.set_bus_volume_db(bus, v), -9.0, 0.0, 0.5)

func _make(fn: Callable, dur: float) -> AudioStreamWAV:
	var n := int(dur * RATE)
	var data := PackedByteArray()
	data.resize(n * 2)
	for i in n:
		var t := float(i) / RATE
		var v: float = clamp(fn.call(t, dur), -1.0, 1.0)
		data.encode_s16(i * 2, int(v * 32000.0))
	var s := AudioStreamWAV.new()
	s.format = AudioStreamWAV.FORMAT_16_BITS
	s.mix_rate = RATE
	s.data = data
	return s

func _env(t: float, dur: float, a: float = 0.01) -> float:
	return min(t / a, 1.0) * pow(max(0.0, 1.0 - t / dur), 1.5)

func _meow(t: float, d: float) -> float:
	var f := 520.0 + 320.0 * sin(PI * t / d) - 150.0 * t
	var ph := TAU * f * t
	var formant := 0.6 * sin(ph) + 0.3 * sin(2.0 * ph) + 0.15 * sin(3.0 * ph)
	return formant * _env(t, d, 0.05) * 0.6

func _bonk(t: float, d: float) -> float:
	return sin(TAU * (180.0 - 300.0 * t) * t) * _env(t, d, 0.002) * 0.9

func _clatter(t: float, d: float) -> float:
	var v := 0.0
	for k in 4:
		var tt := t - k * 0.09
		if tt > 0.0:
			v += sin(TAU * (900.0 + k * 230.0) * tt) * exp(-tt * 28.0) * 0.5
	return v + randf_range(-1, 1) * exp(-t * 10.0) * 0.15

func _splash(t: float, d: float) -> float:
	return randf_range(-1, 1) * _env(t, d, 0.01) * (0.5 + 0.3 * sin(TAU * 13.0 * t)) * 0.6

func _ding(t: float, d: float) -> float:
	return (sin(TAU * 1800.0 * t) + 0.5 * sin(TAU * 2700.0 * t)) * exp(-t * 5.0) * 0.4

## A soft rushing swell, for sledges and skating.
var _wh_last := 0.0
func _whoosh(t: float, d: float) -> float:
	# Noise through a gentle one-pole low-pass, swelling up and fading away.
	_wh_last = lerpf(_wh_last, randf_range(-1, 1), 0.12)
	return _wh_last * sin(PI * t / d) * 1.1

## A little train whistle: two soft notes, toot-toot.
func _toot(t: float, d: float) -> float:
	var half := d / 2.0
	var tt := fmod(t, half)
	var f := 620.0 if t < half else 540.0
	var breath := randf_range(-1, 1) * 0.08
	var ph := TAU * f * tt
	return (sin(ph) * 0.45 + sin(ph * 1.5) * 0.2 + breath) * _env(tt, half * 0.9, 0.03) * 0.8

## A plinky little music-box tune (our own few notes).
func _musicbox(t: float, d: float) -> float:
	var notes := [1047.0, 1319.0, 1568.0, 1319.0, 1397.0, 1175.0, 988.0, 1047.0, 1568.0, 2093.0]
	var step := 0.24
	var v := 0.0
	for k in notes.size():
		var tt := t - k * step
		if tt > 0.0 and tt < 1.2:
			v += (sin(TAU * notes[k] * tt) + 0.3 * sin(TAU * notes[k] * 2.0 * tt)) * exp(-tt * 7.0) * 0.3
	return v * _env(t, d, 0.005)

## A soft owl call: hoo... hoo-oo.
func _hoot(t: float, d: float) -> float:
	var parts := [[0.0, 0.35, 420.0], [0.5, 0.55, 400.0]]
	var v := 0.0
	for pt in parts:
		var tt: float = t - pt[0]
		if tt > 0.0 and tt < pt[1]:
			var f: float = pt[2] * (1.0 - 0.08 * tt / pt[1])
			v += sin(TAU * f * tt) * sin(PI * tt / pt[1]) * 0.5
	return v

func _flap(t: float, d: float) -> float:
	var flutter := 0.5 + 0.5 * sin(TAU * 18.0 * t)
	return randf_range(-1, 1) * flutter * _env(t, d, 0.02) * 0.5

func _chime(t: float, d: float) -> float:
	var notes := [784.0, 988.0, 1175.0, 1568.0]
	var v := 0.0
	for k in notes.size():
		var tt := t - k * 0.09
		if tt > 0.0:
			v += sin(TAU * notes[k] * tt) * exp(-tt * 6.0) * 0.25
	return v

func _hey(t: float, d: float) -> float:
	var f := 260.0 + 120.0 * sin(PI * t / d)
	var ph := TAU * f * t
	return (0.5 * sin(ph) + 0.35 * sin(2.0 * ph) + 0.2 * sin(4.0 * ph)) * _env(t, d, 0.02) * 0.6

func _pop(t: float, d: float) -> float:
	return sin(TAU * (400.0 + 2000.0 * t) * t) * _env(t, d, 0.003) * 0.6

func _jump(t: float, d: float) -> float:
	return sin(TAU * (300.0 + 1500.0 * t) * t) * _env(t, d, 0.005) * 0.35

func _win(t: float, d: float) -> float:
	var notes := [523.0, 659.0, 784.0, 1047.0, 784.0, 1047.0]
	var v := 0.0
	for k in notes.size():
		var tt := t - k * 0.16
		if tt > 0.0:
			v += (sin(TAU * notes[k] * tt) + 0.3 * sin(TAU * notes[k] * 2.0 * tt)) * exp(-tt * 3.0) * 0.25
	return v

func _purr(t: float, d: float) -> float:
	var am := 0.5 + 0.5 * sin(TAU * 25.0 * t)
	return (randf_range(-1, 1) * 0.4 + sin(TAU * 60.0 * t)) * am * _env(t, d, 0.2) * 0.35

func _cluck(t: float, d: float) -> float:
	var v := 0.0
	for k in 2:
		var tt := t - k * 0.13
		if tt > 0.0:
			var f := 700.0 - tt * 1200.0
			v += (sin(TAU * f * tt) + 0.5 * sign(sin(TAU * f * 0.5 * tt))) * exp(-tt * 30.0) * 0.4
	return v

## Party horn toot plus a quick rising "ta-da" arpeggio, for a finished task.
func _cheer(t: float, d: float) -> float:
	var v := 0.0
	var notes := [659.0, 880.0, 1109.0, 1319.0]
	for k in notes.size():
		var tt := t - k * 0.06
		if tt > 0.0:
			var f: float = notes[k]
			v += (sin(TAU * f * tt) + 0.4 * sin(TAU * f * 1.5 * tt)) * exp(-tt * 4.0) * 0.2
	var horn_f: float = 440.0 + 220.0 * min(t * 6.0, 1.0)
	var saw := fmod(horn_f * t, 1.0) * 2.0 - 1.0
	v += saw * 0.18 * exp(-t * 5.0) * min(t / 0.02, 1.0)
	return v

## Paper page flip: a filtered noise swish that rises then falls.
var _page_lp := 0.0
func _page(t: float, d: float) -> float:
	var n := randf_range(-1, 1)
	_page_lp = lerp(_page_lp, n, 0.25 + 0.5 * sin(PI * t / d))
	return _page_lp * sin(PI * t / d) * 0.7

## A little two-note bird chirp (fast downward sweeps).
func _chirp(t: float, d: float) -> float:
	var v := 0.0
	for k in 2:
		var tt := t - k * 0.16
		if tt > 0.0 and tt < 0.12:
			var f := 4200.0 - tt * 14000.0
			v += sin(TAU * f * tt) * sin(PI * tt / 0.12) * 0.4
	return v

## Cricket: a high trill pulsed in three quick bursts.
func _cricket(t: float, d: float) -> float:
	var burst := fmod(t, 0.16) < 0.09 and t < 0.48
	if not burst:
		return 0.0
	var am := 0.5 + 0.5 * sin(TAU * 60.0 * t)
	return sin(TAU * 4600.0 * t) * am * 0.25

## Camera shutter: two crisp clicks with a tiny whirr between them.
func _shutter(t: float, d: float) -> float:
	var v := 0.0
	for k in [0.0, 0.18]:
		var tt: float = t - k
		if tt > 0.0 and tt < 0.04:
			v += randf_range(-1, 1) * exp(-tt * 120.0) * 0.8
	if t > 0.04 and t < 0.18:
		v += sin(TAU * (900.0 + t * 2000.0) * t) * 0.08
	return v

## Springy cartoon boing for landings from a big jump.
func _boing(t: float, d: float) -> float:
	var f := 180.0 + 120.0 * sin(TAU * 9.0 * t) * exp(-t * 6.0) + 200.0 * t
	return sin(TAU * f * t) * _env(t, d, 0.004) * 0.5

## Tiptoe layer: staccato low plucks creeping up and down, soft ticks on the off-beats.
## Original pattern, same 32 eighth-note length and tempo as the main loop.
func _make_sneak() -> AudioStreamWAV:
	var bpm := 112.0
	var beat := 60.0 / bpm
	var steps_seq := [45, 0, 48, 0, 50, 0, 48, 0, 45, 0, 43, 0, 45, 0, 0, 0,
		45, 0, 48, 0, 51, 0, 50, 0, 48, 0, 45, 0, 43, 0, 40, 0]
	var steps := steps_seq.size()
	var step_len := beat / 2.0
	var n := int(steps * step_len * RATE)
	var data := PackedByteArray()
	data.resize(n * 2)
	for i in n:
		var t := float(i) / RATE
		var step := int(t / step_len)
		var st := t - step * step_len
		var v := 0.0
		var m: int = steps_seq[step % steps]
		if m > 0:
			var f := 440.0 * pow(2.0, (m - 69) / 12.0)
			# Plucky, very short notes: tiptoe.
			v += (sin(TAU * f * st) + 0.5 * sin(TAU * 2.0 * f * st) + 0.25 * sin(TAU * 3.0 * f * st)) * exp(-st * 22.0) * 0.45
		elif step % 2 == 1:
			v += randf_range(-1, 1) * exp(-st * 90.0) * 0.12  # soft tick
		data.encode_s16(i * 2, int(clamp(v, -1.0, 1.0) * 30000.0))
	var s := AudioStreamWAV.new()
	s.format = AudioStreamWAV.FORMAT_16_BITS
	s.mix_rate = RATE
	s.data = data
	s.loop_mode = AudioStreamWAV.LOOP_FORWARD
	s.loop_end = n
	return s

## A short, original, bouncy loop: plucked melody over a bass line.
func _make_music() -> AudioStreamWAV:
	var bpm := 112.0
	var beat := 60.0 / bpm
	# C major pentatonic melody, in eighth notes; 0 = rest. 32 steps = 4 bars.
	var mel := [72, 0, 76, 79, 76, 0, 74, 72, 69, 0, 72, 74, 76, 0, 0, 0,
		74, 0, 76, 74, 72, 0, 69, 67, 69, 72, 74, 0, 72, 0, 0, 0]
	var bass := [48, 48, 45, 45, 41, 41, 43, 43]
	var steps := mel.size()
	var step_len := beat / 2.0
	var dur := steps * step_len
	var n := int(dur * RATE)
	var data := PackedByteArray()
	data.resize(n * 2)
	for i in n:
		var t := float(i) / RATE
		var step := int(t / step_len)
		var st := t - step * step_len
		var v := 0.0
		var m: int = mel[step % steps]
		if m > 0:
			var f := 440.0 * pow(2.0, (m - 69) / 12.0)
			v += (sin(TAU * f * st) + 0.3 * sin(TAU * 2.0 * f * st)) * exp(-st * 7.0) * 0.3
		var bi := int(t / (beat * 2.0)) % bass.size()
		var bt := fmod(t, beat)
		var bf := 440.0 * pow(2.0, (bass[bi] - 69) / 12.0)
		v += sin(TAU * bf * bt) * exp(-bt * 3.0) * 0.3
		data.encode_s16(i * 2, int(clamp(v, -1.0, 1.0) * 30000.0))
	var s := AudioStreamWAV.new()
	s.format = AudioStreamWAV.FORMAT_16_BITS
	s.mix_rate = RATE
	s.data = data
	s.loop_mode = AudioStreamWAV.LOOP_FORWARD
	s.loop_end = n
	return s
