extends Node
## Port of src/game/audio.ts (procedural Web Audio retro synth).
## Each effect is rendered offline once (same oscillator types, frequency and
## gain automation as the Web Audio version) into an AudioStreamWAV, then
## played through a small pool of players so effects can overlap.

const MUTED_KEY := "bamboo_cat_muted"
const RATE := 44100
const POOL_SIZE := 10
const PENTATONIC := [523.25, 587.33, 659.25, 783.99, 880.0, 1046.5]

var _muted := false
var _ad_muted := false
var _streams := {}
var _pending: Array[String] = []
var _players: Array[AudioStreamPlayer] = []
var _next_player := 0


func _ready() -> void:
	_muted = Storage.get_value(MUTED_KEY, "false") == "true"
	for i in POOL_SIZE:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_players.append(p)
	# Render progressively (one effect per frame) to avoid a startup hitch.
	_pending = ["click", "jump", "score0", "score1", "score2", "score3", "score4", "score5",
		"fish", "milestone", "crash"]
	process_mode = Node.PROCESS_MODE_ALWAYS


func _process(_delta: float) -> void:
	if _pending.is_empty():
		set_process(false)
		return
	var id: String = _pending.pop_front()
	if not _streams.has(id):
		_streams[id] = _render_effect(id)


# --------------------------------------------------------------------------
# Public API (mirrors RetroAudioEngine)
# --------------------------------------------------------------------------

func is_muted() -> bool:
	return _muted


func set_muted(mute: bool) -> void:
	_muted = mute
	Storage.set_value(MUTED_KEY, "true" if mute else "false")


func toggle_mute() -> bool:
	set_muted(not _muted)
	if not _muted:
		play_click()
	return _muted


func play_jump() -> void:
	_play("jump")


func play_score(streak_score: int) -> void:
	_play("score%d" % (streak_score % PENTATONIC.size()))


func play_fish_bonus() -> void:
	_play("fish")


func play_milestone() -> void:
	_play("milestone")


func play_crash() -> void:
	_play("crash")


func play_click() -> void:
	_play("click")


func set_ad_mute(mute: bool) -> void:
	_ad_muted = mute
	if mute:
		for p in _players:
			if p.playing:
				p.stop()


func _play(id: String) -> void:
	if _muted or _ad_muted:
		return
	if not _streams.has(id):
		_streams[id] = _render_effect(id)
	var player := _players[_next_player]
	_next_player = (_next_player + 1) % _players.size()
	player.stream = _streams[id]
	player.play()


# --------------------------------------------------------------------------
# Effect definitions — values copied 1:1 from audio.ts
# Automation event: [time, value, mode] where mode is "set" | "lin" | "exp"
# --------------------------------------------------------------------------

func _render_effect(id: String) -> AudioStreamWAV:
	var voices: Array = []
	match id:
		"jump":
			voices.append(_voice("triangle", 0.0, 0.15,
				[[0.0, 340.0, "set"], [0.085, 660.0, "exp"], [0.13, 520.0, "exp"]],
				[[0.0, 0.001, "set"], [0.012, 0.14, "lin"], [0.14, 0.001, "exp"]]))
		"fish":
			var notes := [659.25, 783.99, 1046.5, 1318.5]
			for idx in notes.size():
				var s: float = idx * 0.042
				voices.append(_voice("triangle", s, s + 0.15,
					[[s, notes[idx], "set"]],
					[[s, 0.001, "set"], [s + 0.01, 0.13, "lin"], [s + 0.14, 0.001, "exp"]]))
		"milestone":
			var notes2 := [523.25, 659.25, 783.99, 1046.5]
			for idx in notes2.size():
				var s2: float = idx * 0.06
				voices.append(_voice("square", s2, s2 + 0.21,
					[[s2, notes2[idx], "set"]],
					[[s2, 0.001, "set"], [s2 + 0.01, 0.065, "lin"], [s2 + 0.2, 0.001, "exp"]]))
		"crash":
			var noise := _voice("noise", 0.0, 0.19, [],
				[[0.0, 0.22, "set"], [0.18, 0.001, "exp"]])
			noise["filter"] = [[0.0, 900.0, "set"], [0.18, 180.0, "exp"]]
			voices.append(noise)
			voices.append(_voice("sawtooth", 0.0, 0.28,
				[[0.0, 320.0, "set"], [0.26, 95.0, "exp"]],
				[[0.0, 0.001, "set"], [0.015, 0.11, "lin"], [0.27, 0.001, "exp"]]))
		"click":
			voices.append(_voice("square", 0.0, 0.06,
				[[0.0, 620.0, "set"], [0.04, 840.0, "exp"]],
				[[0.0, 0.001, "set"], [0.006, 0.06, "lin"], [0.055, 0.001, "exp"]]))
		_:
			if id.begins_with("score"):
				var base: float = PENTATONIC[int(id.substr(5))]
				voices.append(_voice("square", 0.0, 0.19,
					[[0.0, base, "set"], [0.055, base * 1.25, "set"]],
					[[0.0, 0.001, "set"], [0.01, 0.075, "lin"], [0.18, 0.001, "exp"]]))
	return _render(voices)


func _voice(type: String, start: float, stop: float, freq: Array, gain: Array) -> Dictionary:
	return {"type": type, "start": start, "stop": stop, "freq": freq, "gain": gain}


# Evaluates a Web Audio AudioParam timeline at time t.
static func _param(events: Array, t: float) -> float:
	var n := events.size()
	if n == 0:
		return 0.0
	var i := -1
	for k in n:
		if events[k][0] <= t:
			i = k
		else:
			break
	if i == -1:
		return events[0][1]
	if i + 1 < n:
		var nxt: Array = events[i + 1]
		var mode: String = nxt[2]
		if mode != "set":
			var t0: float = events[i][0]
			var v0: float = events[i][1]
			var t1: float = nxt[0]
			var v1: float = nxt[1]
			var f := (t - t0) / (t1 - t0)
			if mode == "lin":
				return v0 + (v1 - v0) * f
			return v0 * pow(v1 / v0, f)
	return events[i][1]


static func _poly_blep(t: float, dt: float) -> float:
	if t < dt:
		t /= dt
		return t + t - t * t - 1.0
	elif t > 1.0 - dt:
		t = (t - 1.0) / dt
		return t * t + t + t + 1.0
	return 0.0


func _render(voices: Array) -> AudioStreamWAV:
	var end_time := 0.0
	for v in voices:
		end_time = maxf(end_time, v["stop"])
	var total := int(ceil(end_time * RATE)) + 1
	var mix := PackedFloat32Array()
	mix.resize(total)
	mix.fill(0.0)

	for v in voices:
		var type: String = v["type"]
		var start_i := int(v["start"] * RATE)
		var stop_i := mini(total, int(v["stop"] * RATE))
		var phase := 0.0
		# Biquad low-pass state (Web Audio default Q = 1 dB)
		var x1 := 0.0
		var x2 := 0.0
		var y1 := 0.0
		var y2 := 0.0
		var q_lin := pow(10.0, 1.0 / 20.0)
		for i in range(start_i, stop_i):
			var t := float(i) / RATE
			var g := _param(v["gain"], t)
			var s := 0.0
			if type == "noise":
				var x0 := randf() * 2.0 - 1.0
				var fc := _param(v["filter"], t)
				var w0 := TAU * fc / RATE
				var alpha := sin(w0) / (2.0 * q_lin)
				var cw := cos(w0)
				var a0 := 1.0 + alpha
				var b0 := (1.0 - cw) * 0.5 / a0
				var b1 := (1.0 - cw) / a0
				var a1 := -2.0 * cw / a0
				var a2 := (1.0 - alpha) / a0
				s = b0 * x0 + b1 * x1 + b0 * x2 - a1 * y1 - a2 * y2
				x2 = x1
				x1 = x0
				y2 = y1
				y1 = s
			else:
				var f := _param(v["freq"], t)
				var dt := f / RATE
				match type:
					"triangle":
						s = 1.0 - 4.0 * absf(phase - 0.5)
					"square":
						s = (1.0 if phase < 0.5 else -1.0)
						s += _poly_blep(phase, dt) - _poly_blep(fmod(phase + 0.5, 1.0), dt)
					"sawtooth":
						s = 2.0 * phase - 1.0 - _poly_blep(phase, dt)
				phase += dt
				phase -= floorf(phase)
			mix[i] += s * g

	var data := PackedByteArray()
	data.resize(total * 2)
	for i in total:
		data.encode_s16(i * 2, int(clampf(mix[i], -1.0, 1.0) * 32767.0))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = RATE
	wav.stereo = false
	wav.data = data
	return wav
