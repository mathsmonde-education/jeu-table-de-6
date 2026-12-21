extends Node
## Autoload Audio : musique MP3 en boucle + bruitages syntetises.
## Les effets sont generes a la volee en AudioStreamWAV (aucun fichier son requis).

const RATE := 22050

var music_enabled := true

var _music: AudioStreamPlayer
var _players: Array[AudioStreamPlayer] = []
var _streams: Dictionary = {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

	_music = AudioStreamPlayer.new()
	var mp3 = load("res://assets/music.mp3")
	if mp3 is AudioStreamMP3:
		mp3.loop = true
	_music.stream = mp3
	_music.volume_db = -8.0
	add_child(_music)

	for i in 10:
		var p := AudioStreamPlayer.new()
		p.volume_db = -4.0
		add_child(p)
		_players.append(p)

	_streams["jump"] = _synth([
		{"f0": 300.0, "f1": 700.0, "dur": 0.25, "wave": "square", "vol": 0.30},
	])
	_streams["correct"] = _synth(_arp([523.0, 659.0, 784.0, 1047.0], 0.12, 0.10, 0.35, "triangle"))
	_streams["wrong"] = _synth([
		{"f0": 200.0, "f1": 80.0, "dur": 0.30, "wave": "saw", "vol": 0.30},
		{"dur": 0.20, "noise": true, "vol": 0.25},
	])
	_streams["hit"] = _synth([
		{"dur": 0.15, "noise": true, "vol": 0.45},
		{"f0": 100.0, "f1": 50.0, "dur": 0.20, "wave": "square", "vol": 0.30},
	])
	_streams["gameover"] = _synth([
		{"f0": 400.0, "f1": 200.0, "dur": 0.40, "wave": "saw", "vol": 0.30, "delay": 0.0},
		{"f0": 300.0, "f1": 150.0, "dur": 0.40, "wave": "saw", "vol": 0.30, "delay": 0.35},
		{"f0": 200.0, "f1": 80.0, "dur": 0.60, "wave": "saw", "vol": 0.30, "delay": 0.70},
	])
	_streams["victory"] = _synth(_arp(
		[523.0, 659.0, 784.0, 1047.0, 784.0, 1047.0, 1319.0], 0.20, 0.15, 0.35, "triangle"))
	_streams["diamond"] = _synth([
		{"f0": 880.0, "f1": 1320.0, "dur": 0.12, "wave": "sine", "vol": 0.30},
	])
	_streams["click"] = _synth([
		{"f0": 600.0, "f1": 600.0, "dur": 0.06, "wave": "square", "vol": 0.22},
	])
	_streams["levelup"] = _synth(_arp([523.0, 659.0, 784.0, 1047.0], 0.15, 0.10, 0.35, "triangle"))


func _arp(notes: Array, dur: float, step: float, vol: float, wave: String) -> Array:
	var specs: Array = []
	for i in notes.size():
		specs.append({
			"f0": notes[i], "f1": notes[i], "dur": dur,
			"wave": wave, "vol": vol, "delay": i * step,
		})
	return specs


func play_music() -> void:
	if music_enabled and not _music.playing:
		_music.play()


func stop_music() -> void:
	_music.stop()


func sfx(name: String) -> void:
	if not _streams.has(name):
		return
	for p in _players:
		if not p.playing:
			p.stream = _streams[name]
			p.play()
			return
	_players[0].stream = _streams[name]
	_players[0].play()


# --- Synthese ---

func _synth(notes: Array) -> AudioStreamWAV:
	var total := 0.0
	for n in notes:
		total = maxf(total, float(n.get("delay", 0.0)) + float(n.get("dur", 0.1)))
	total += 0.05
	var buffer := PackedFloat32Array()
	buffer.resize(int(total * RATE))
	buffer.fill(0.0)
	for n in notes:
		_add_note(buffer, n)
	return _to_wav(buffer)


func _add_note(buffer: PackedFloat32Array, n: Dictionary) -> void:
	var dur: float = n.get("dur", 0.1)
	var f0: float = n.get("f0", 440.0)
	var f1: float = n.get("f1", f0)
	var vol: float = n.get("vol", 0.3)
	var delay: float = n.get("delay", 0.0)
	var wave: String = n.get("wave", "sine")
	var is_noise: bool = n.get("noise", false)
	var start := int(delay * RATE)
	var length := int(dur * RATE)
	var phase := 0.0
	var lp := 0.0
	for i in length:
		var idx := start + i
		if idx >= buffer.size():
			break
		var t := float(i) / RATE
		var env := pow(1.0 - float(i) / float(length), 1.5) * minf(1.0, t / 0.008)
		var s := 0.0
		if is_noise:
			lp = lerpf(lp, randf() * 2.0 - 1.0, 0.2)
			s = lp
		else:
			var f := lerpf(f0, f1, float(i) / float(length))
			phase = fmod(phase + TAU * f / RATE, TAU)
			match wave:
				"square":
					s = signf(sin(phase))
				"saw":
					s = 2.0 * (phase / TAU - floorf(phase / TAU + 0.5))
				"triangle":
					s = 2.0 / PI * asin(sin(phase))
				_:
					s = sin(phase)
		buffer[idx] += s * vol * env


func _to_wav(buffer: PackedFloat32Array) -> AudioStreamWAV:
	var data := PackedByteArray()
	data.resize(buffer.size() * 2)
	for i in buffer.size():
		data.encode_s16(i * 2, int(clampf(buffer[i], -1.0, 1.0) * 32767.0))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = RATE
	wav.stereo = false
	wav.data = data
	return wav
