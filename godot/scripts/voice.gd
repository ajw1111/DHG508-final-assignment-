extends Node
## The voices of the game: every line is fetched from the small Python
## server (macOS `say`) and played back, one at a time, in the character's
## own voice.  The stage follows the audio: a subtitle appears when its line
## begins, and the exchange waits for the last syllable before moving on.

signal started(role: String)
signal finished(role: String)

## Each role speaks in its own register: a macOS voice for the local server,
## and a language + rate + pitch the browser can use on the hosted page.
const VOICES := {
	"harlow": {"voice": "Daniel", "pitch": 42, "shift": 1.0, "lang": "en-GB", "rate": 0.96, "speech_pitch": 0.95},
	"king": {"voice": "Grandpa (English (UK))", "pitch": 38, "shift": 1.0, "lang": "en-GB", "rate": 0.94, "speech_pitch": 0.9},
	"eic": {"voice": "Daniel", "pitch": 40, "shift": 1.0, "lang": "en-GB", "rate": 0.95, "speech_pitch": 1.0},
	"peking": {"voice": "Grandpa (English (UK))", "pitch": 34, "shift": 1.0, "lang": "en-GB", "rate": 0.9, "speech_pitch": 0.85},
	"priest": {"voice": "Grandpa (English (UK))", "pitch": 32, "shift": 1.0, "lang": "en-GB", "rate": 0.88, "speech_pitch": 0.82},
	"gloss": {"voice": "Grandpa (English (UK))", "pitch": 33, "shift": 1.0, "lang": "en-GB", "rate": 0.9, "speech_pitch": 0.84},
	"emperor": {"voice": "Tingting", "pitch": 34, "shift": 1.0, "lang": "zh-CN", "rate": 0.9, "speech_pitch": 0.8},
	"qianlong": {"voice": "Tingting", "pitch": 34, "shift": 1.0, "lang": "zh-CN", "rate": 0.9, "speech_pitch": 0.8},
	"viceroy": {"voice": "Sinji", "pitch": 44, "shift": 0.965, "lang": "yue-HK", "rate": 0.9, "speech_pitch": 0.85},
	"yamen": {"voice": "Sinji", "pitch": 44, "shift": 0.965, "lang": "yue-HK", "rate": 0.9, "speech_pitch": 0.85},
	"pun": {"voice": "Daniel", "pitch": 48, "shift": 1.0, "lang": "en-GB", "rate": 0.95, "speech_pitch": 1.1},
	"punYue": {"voice": "Sinji", "pitch": 46, "shift": 1.265, "lang": "yue-HK", "rate": 0.92, "speech_pitch": 1.05},
}

var server := "http://127.0.0.1:8123"
var enabled := true
## False once the server has failed us: the stage then paces the line itself
## instead of waiting for an audio that will never come.
var available := true

var _http: HTTPRequest
var _player: AudioStreamPlayer
var _busy := false
var _queue: Array = []
var _current := ""
var _browser := false
var spoken_count := 0
var say_count := 0
var pump_count := 0
var _js_start
var _js_end


func _ready() -> void:
	_http = HTTPRequest.new()
	_http.timeout = 30.0
	add_child(_http)
	_http.request_completed.connect(_on_done)
	_player = AudioStreamPlayer.new()
	add_child(_player)
	_player.finished.connect(_on_played)
	if OS.has_feature("web"):
		_setup_browser_speech()


func _exit_tree() -> void:
	_queue.clear()
	if _http:
		_http.cancel_request()
	if _player:
		_player.stop()


## The hosted game cannot reach the Mac's TTS server, so it borrows the
## reader's own voices — the same engine template.html used — and listens for
## the same start/end events.
func _setup_browser_speech() -> void:
	var kind := str(JavaScriptBridge.eval("typeof window.__bluevaseVoice", true))
	if kind != "object":
		push_warning("browser voice helper not found (typeof = %s)" % kind)
		_browser = false
		return
	_js_start = JavaScriptBridge.create_callback(func(_args): _browser_started(); return null)
	_js_end = JavaScriptBridge.create_callback(func(_args): _browser_ended(); return null)
	var bridge = JavaScriptBridge.get_interface("__bluevaseVoice")
	bridge.onStart = _js_start
	bridge.onEnd = _js_end
	_browser = true


func _browser_started() -> void:
	if _current != "":
		spoken_count += 1
		started.emit(_current)


func _browser_ended() -> void:
	var role := _current
	_current = ""
	finished.emit(role)


## Queue a line.  The stage hears `started` when its voice begins and
## `finished` when the last syllable is out.
func say(text: String, role: String = "harlow", fallback: String = "") -> void:
	if not enabled or text.strip_edges() == "":
		return
	say_count += 1
	if _browser:
		_queue.append({"text": text, "role": role, "browser": true, "fallback": fallback})
		_browser_pump()
		return
	var profile: Dictionary = VOICES.get(role, VOICES["harlow"])
	var url := "%s/api/tts?text=%s&voice=%s&pitch=%d&shift=%s" % [
		server, text.uri_encode(), str(profile["voice"]).uri_encode(),
		int(profile["pitch"]), str(profile["shift"])]
	_queue.append({"url": url, "role": role})
	_pump()


## Drop everything: a new exchange has begun.
func _browser_pump() -> void:
	if _current != "" or _queue.is_empty():
		return
	var job: Dictionary = _queue.pop_front()
	if not job.get("browser", false):
		return
	pump_count += 1
	_current = str(job["role"])
	var profile: Dictionary = VOICES.get(_current, VOICES["harlow"])
	var lang := str(profile.get("lang", "en-GB"))
	var text := str(job["text"])
	var fallback := str(job.get("fallback", ""))
	if fallback != "":
		# a machine with no Chinese voice leaves Qianlong silent: speak the
		# English the page is already showing instead
		var probe := "window.__bluevaseVoice.hasVoice ? window.__bluevaseVoice.hasVoice(%s) : true" % JSON.stringify(lang)
		var has = JavaScriptBridge.eval(probe, true)
		if has != null and not bool(has):
			text = fallback
			lang = "en-GB"
			profile = VOICES["gloss"]
	JavaScriptBridge.eval("window.__bluevaseVoice.speak(%s, %s, %s, %s);" % [
		JSON.stringify(text),
		JSON.stringify(lang),
		str(float(profile.get("rate", 0.95))),
		str(float(profile.get("speech_pitch", 1.0))),
	], false)


## Is a line being fetched or spoken right now, and whose?  The stage checks
## this before it waits, so a voice that ended while the stage was still
## setting up cannot stall the exchange for half a minute.
func busy() -> bool:
	return _current != ""


func current() -> String:
	return _current


func stop() -> void:
	_queue.clear()
	if _browser:
		JavaScriptBridge.eval("window.__bluevaseVoice.cancel();", false)
		return
	if _player.playing:
		_player.stop()
	if _current != "":
		var role := _current
		_current = ""
		finished.emit(role)


func _pump() -> void:
	if _busy or _queue.is_empty():
		return
	if _http.get_http_client_status() != HTTPClient.STATUS_DISCONNECTED:
		return
	var job: Dictionary = _queue.pop_front()
	if not job.has("url"):
		return
	_busy = true
	_current = str(job["role"])
	if _http.request(str(job["url"])) != OK:
		_drop()


func _on_done(result: int, code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	_busy = false
	if _current == "":
		# the line was dropped while it was being fetched
		_pump()
		return
	if code == 200:
		var stream := _wav_stream(body)
		if stream:
			available = true
			_player.stream = stream
			_player.play()
			started.emit(_current)
			return
	available = false
	_drop()


func _on_played() -> void:
	_drop()


func _drop() -> void:
	var role := _current
	_current = ""
	finished.emit(role)
	_pump()


func _wav_stream(body: PackedByteArray) -> AudioStreamWAV:
	if body.size() < 44:
		return null
	var rate := 22050
	var channels := 1
	var pcm := PackedByteArray()
	var offset := 12
	while offset + 8 <= body.size():
		var chunk := body.slice(offset, offset + 4).get_string_from_ascii()
		var size := int(body.decode_u32(offset + 4))
		if chunk == "fmt ":
			channels = int(body.decode_u16(offset + 10))
			rate = int(body.decode_u32(offset + 12))
		elif chunk == "data":
			pcm = body.slice(offset + 8, offset + 8 + size)
			break
		offset += 8 + size + (size & 1)
	if pcm.size() < 8:
		return null
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.stereo = channels >= 2
	stream.mix_rate = rate
	stream.data = pcm
	return stream
