extends Node
## Plays effects and music. Every sound was synthesised for this game.

const EFFECTS := ["bait", "beam", "bite", "bonk", "boss", "bosscatch", "break", "bubble", "burp", "buy", "catch1", "catch2", "catch3",
	"catch4", "catch5", "catch6", "catch7", "catch8", "catnip", "charged", "click", "clink", "cone", "count", "crash", "cuke", "dive",
	"drop", "escape", "fade", "fish", "go", "goo", "groundhit", "grump", "gulp", "hairball", "hop", "hover", "hurt", "jump",
	"jump2", "land", "laser", "lost", "meow", "milk", "nope", "notoy", "pop", "puff", "purr", "rise", "rockfall", "rocket", "roll",
	"shadrack", "slam", "slip", "smash", "snack", "snaptrap", "spawn", "splash", "splat", "spring", "sprint", "star1", "star2", "star3", "stomp",
	"summon", "tangle", "tap", "throw", "thud", "treat", "trip", "vanish", "wear", "whoosh", "won", "yarn", "zap", "zoomies"]

var _todo: Array = EFFECTS.duplicate()
var _voices: Array[AudioStreamPlayer] = []
var _next := 0
var _cache: Dictionary = {}
var _last: Dictionary = {}
var _band: AudioStreamPlayer
var _song := ""
var _run := 0
var _run_at := 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for bus: String in ["Music", "Fx"]:
		AudioServer.add_bus()
		AudioServer.set_bus_name(AudioServer.bus_count - 1, bus)
	for i in 14:
		var v := AudioStreamPlayer.new()
		v.bus = "Fx"
		add_child(v)
		_voices.append(v)
	_band = AudioStreamPlayer.new()
	_band.bus = "Music"
	add_child(_band)

## Reads the effects one a frame while the title screen is up, so the
## first jump of a chase doesn't have to wait for its sound.
func _process(_dt: float) -> void:
	if _todo.is_empty():
		set_process(false)
		return
	_fetch(_todo.pop_back())

func _fetch(id: String) -> void:
	if not _cache.has(id):
		var file := "res://sound/%s.wav" % id
		_cache[id] = load(file) if ResourceLoader.exists(file) else null

func apply() -> void:
	var music := AudioServer.get_bus_index("Music")
	var fx := AudioServer.get_bus_index("Fx")
	AudioServer.set_bus_mute(music, not Save.settings.music)
	AudioServer.set_bus_mute(fx, not Save.settings.sound)
	AudioServer.set_bus_volume_db(music, -9.0)
	AudioServer.set_bus_volume_db(fx, -3.0)

func play(id: String, pitch := 1.0, volume := 0.0) -> void:
	if not Save.settings.sound:
		return
	var now := Time.get_ticks_msec() * 0.001
	var gap: float = {"tap": 0.035, "treat": 0.035, "land": 0.08, "smash": 0.06, "puff": 0.06}.get(id, 0.02)
	if now - float(_last.get(id, -9.0)) < gap:
		return
	_last[id] = now
	_fetch(id)
	if _cache[id] == null:
		return
	var v := _voices[_next]
	_next = (_next + 1) % _voices.size()
	v.stream = _cache[id]
	v.pitch_scale = clampf(pitch, 0.4, 3.0)
	v.volume_db = volume
	v.play()

## Treats picked up in a row climb the scale.
func play_treat() -> void:
	var now := Time.get_ticks_msec() * 0.001
	_run = mini(9, _run + 1) if now - _run_at < 0.5 else 0
	_run_at = now
	play("treat", pow(1.0595, _run * 2))

func music(id: String) -> void:
	if _song == id:
		return
	_song = id
	var file := "res://sound/song_%s.ogg" % id
	if not ResourceLoader.exists(file):
		_band.stop()
		return
	var s: AudioStream = load(file)
	if s is AudioStreamOggVorbis:
		s.loop = true
	_band.stream = s
	_band.pitch_scale = 1.0
	_band.play()

## The band hurries along with the zoomies.
func hurry(on: bool) -> void:
	_band.pitch_scale = lerpf(_band.pitch_scale, 1.1 if on else 1.0, 0.1)

func _exit_tree() -> void:
	_band.stop()
	_band.stream = null
