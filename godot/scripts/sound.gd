extends Node
## The small noises of template.html, made with arithmetic instead of a
## browser: the bell between scenes, the click, the coin, the gong, and the
## two ambiences (the Bo Hai and the Canton hongs).

const RATE := 22050

var enabled := true

var _players: Array[AudioStreamPlayer] = []
var _next := 0
var _amb: AudioStreamPlayer
var _amb_kind := ""
var _cache: Dictionary = {}
var _amb_cache: Dictionary = {}


func _ready() -> void:
	for i in 8:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_players.append(p)
	_amb = AudioStreamPlayer.new()
	add_child(_amb)
	_build("bell", _bell())
	_build("click", _click())
	_build("coin", _coin())
	_build("gong", _gong())
	_amb_cache["waves"] = _noise_loop(380.0, 0.13, 0.11, 2.0)
	_amb_cache["market"] = _noise_loop(620.0, 0.045, 0.17, 2.0)


func _exit_tree() -> void:
	for p in _players:
		p.stop()
	_amb.stop()


func play(name: String) -> void:
	if not enabled:
		return
	if name in ["waves_on", "waves_off", "market_on", "market_off"]:
		_ambience(name)
		return
	if not _cache.has(name):
		return
	var p: AudioStreamPlayer = _players[_next]
	_next = (_next + 1) % _players.size()
	p.stream = _cache[name]
	p.play()


func _ambience(name: String) -> void:
	var kind := name.replace("_on", "").replace("_off", "")
	if name.ends_with("_off"):
		if _amb_kind == kind:
			_amb.stop()
			_amb_kind = ""
		return
	if not enabled:
		return
	if _amb_kind != "" and _amb_kind != kind:
		_amb.stop()
	_amb_kind = kind
	if _amb.stream != _amb_cache.get(kind, null):
		_amb.stream = _amb_cache[kind]
		_amb.play()
	elif not _amb.playing:
		_amb.play()


func _build(name: String, samples: PackedFloat32Array) -> void:
	_cache[name] = _wav(samples, false)


# ------------------------------------------------------------ synthesis ---
func _blank(seconds: float) -> PackedFloat32Array:
	var n := int(RATE * seconds)
	var buf := PackedFloat32Array()
	buf.resize(n)
	return buf


func _tone(buf: PackedFloat32Array, start: float, dur: float, freq: float, vol: float, shape := "sine", vib := 0.0) -> void:
	var first := int(start * RATE)
	var n := int(dur * RATE)
	for i in n:
		var t := float(i) / RATE
		var idx := first + i
		if idx < 0 or idx >= buf.size():
			continue
		var ph := TAU * freq * t
		var v := sin(ph)
		if shape == "triangle":
			v = 2.0 * absf(2.0 * fposmod(freq * t, 1.0) - 1.0) - 1.0
		elif shape == "saw":
			v = 2.0 * fposmod(freq * t, 1.0) - 1.0
		if vib != 0.0:
			v *= 1.0 + vib * sin(TAU * 5.0 * t)
		var env := minf(t / 0.01, 1.0) * exp(-t / maxf(dur * 0.35, 0.02))
		buf[idx] += v * env * vol


func _bell() -> PackedFloat32Array:
	var b := _blank(1.2)
	_tone(b, 0.0, 1.0, 660.0, 0.14)
	_tone(b, 0.0, 0.8, 990.0, 0.07)
	_tone(b, 0.0, 0.4, 1320.0, 0.03)
	return b


func _click() -> PackedFloat32Array:
	var b := _blank(0.12)
	_tone(b, 0.0, 0.06, 420.0, 0.16, "triangle")
	return b


func _coin() -> PackedFloat32Array:
	var b := _blank(0.4)
	_tone(b, 0.0, 0.12, 1568.0, 0.12)
	_tone(b, 0.07, 0.16, 2093.0, 0.1)
	return b


func _gong() -> PackedFloat32Array:
	var b := _blank(3.4)
	_tone(b, 0.0, 3.2, 98.0, 0.4)
	_tone(b, 0.0, 2.6, 147.0, 0.18)
	_tone(b, 0.0, 1.8, 196.0, 0.1)
	var n := int(0.5 * RATE)
	var y := 0.0
	for i in n:
		var idx := i
		if idx >= b.size():
			break
		var x := randf() * 2.0 - 1.0
		y += (x - y) * 0.15
		var env := pow(1.0 - float(i) / n, 2.0)
		b[idx] += y * env * 0.5
	return b


func _noise_loop(cutoff: float, vol: float, lfo: float, seconds: float) -> AudioStreamWAV:
	var b := _blank(seconds)
	var n := b.size()
	var y := 0.0
	var a := clampf(cutoff / (RATE * 0.5), 0.001, 1.0)
	for i in n:
		var x := randf() * 2.0 - 1.0
		y += (x - y) * a
		var t := float(i) / RATE
		var gain := vol * (1.0 + 0.45 * sin(TAU * lfo * t))
		b[i] = y * gain * 6.0
	return _wav(b, true)


func _wav(buf: PackedFloat32Array, looping: bool) -> AudioStreamWAV:
	var data := PackedByteArray()
	data.resize(buf.size() * 2)
	for i in buf.size():
		var v := int(clampf(buf[i], -1.0, 1.0) * 32767.0)
		data.encode_s16(i * 2, v)
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = RATE
	stream.stereo = false
	stream.data = data
	if looping:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_begin = 0
		stream.loop_end = buf.size()
	return stream
