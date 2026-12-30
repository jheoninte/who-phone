class_name PhoneSound
extends Node
## Every phone sound is synthesised here, so the project ships no sampled audio.

const RATE := 22050

var volume := 0.75
var silent := false

var _bank := {}
var _voices: Array[AudioStreamPlayer] = []
var _looper: AudioStreamPlayer
var _next := 0


func _ready() -> void:
	for i in 6:
		var voice := AudioStreamPlayer.new()
		add_child(voice)
		_voices.append(voice)
	_looper = AudioStreamPlayer.new()
	add_child(_looper)


## Alert sounds respect the silent switch and buzz instead, like the real thing.
func alert(sound: String) -> void:
	Input.vibrate_handheld(180)
	play("buzz" if silent else sound)


func key() -> void:
	Input.vibrate_handheld(8)
	if not silent:
		play("key", -14.0)


func play(sound: String, gain := -5.0) -> void:
	if volume <= 0.01:
		return
	var voice := _voices[_next]
	_next = (_next + 1) % _voices.size()
	voice.stream = _stream(sound)
	voice.volume_db = gain + linear_to_db(volume)
	voice.play()


func start_loop(sound: String, gain := -6.0) -> void:
	_looper.stream = _stream(sound)
	_looper.volume_db = gain + linear_to_db(maxf(volume, 0.001))
	_looper.play()


func stop_loop() -> void:
	_looper.stop()


func tone(digit: String) -> void:
	play("dtmf" + digit, -15.0)


func _stream(sound: String) -> AudioStreamWAV:
	if not _bank.has(sound):
		_bank[sound] = _build(sound)
	return _bank[sound]


func _build(sound: String) -> AudioStreamWAV:
	match sound:
		"key":
			return _render(0.035, func(t: float) -> float:
				return (randf() * 0.5 - 0.25 + sin(TAU * 1500.0 * t) * 0.5) * exp(-t * 190.0))
		"lock":
			return _render(0.12, func(t: float) -> float:
				var late := maxf(t - 0.045, 0.0)
				return (randf() - 0.5) * exp(-t * 240.0) + (sin(TAU * 900.0 * t) * exp(-late * 110.0) * 0.6 if t > 0.045 else 0.0))
		"unlock":
			return _render(0.14, func(t: float) -> float:
				return sin(TAU * (700.0 + t * 3800.0) * t) * exp(-t * 34.0) * 0.4)
		"receive":
			return _notes(0.75, [[0.0, 1046.5], [0.11, 1396.9], [0.22, 1568.0]], 9.0)
		"sent":
			return _render(0.3, func(t: float) -> float:
				return (sin(TAU * (420.0 + t * 2600.0) * t) * 0.35 + (randf() - 0.5) * 0.12) * sin(PI * t / 0.3))
		"error":
			return _render(0.3, func(t: float) -> float:
				return (0.6 if fmod(t * 92.0, 1.0) < 0.5 else -0.6) * (1.0 if fmod(t, 0.15) < 0.09 else 0.0) * 0.4)
		"buzz":
			return _render(0.42, func(t: float) -> float:
				return (sin(TAU * 148.0 * t) + sin(TAU * 296.0 * t) * 0.6) * 0.4 * minf(t * 40.0, 1.0) * clampf((0.42 - t) * 20.0, 0.0, 1.0))
		"shutter":
			return _render(0.2, func(t: float) -> float:
				var again := maxf(t - 0.085, 0.0)
				return (randf() - 0.5) * (exp(-t * 130.0) + (exp(-again * 90.0) if t > 0.085 else 0.0)))
		## What is heard from the hallway: the gate, feet on the stairs, the door lock.
		"gate":
			return _render(0.9, func(t: float) -> float:
				var latch := maxf(t - 0.16, 0.0)
				return (randf() - 0.5) * exp(-t * 60.0) * 0.5 + ((sin(TAU * 92.0 * latch) * 0.8 + sin(TAU * 233.0 * latch) * 0.25 + (randf() - 0.5) * 0.4) * exp(-latch * 9.0) if t > 0.16 else 0.0))
		"steps_up":
			return _steps(6, 0.46, 0.35, 1.0)
		"steps_down":
			return _steps(6, 0.4, 1.0, 0.2, 0.9)
		"lid":
			return _render(0.5, func(t: float) -> float:
				var stop := maxf(t - 0.24, 0.0)
				return (randf() - 0.5) * 0.16 * (1.0 if t < 0.24 else 0.0) + ((sin(TAU * 1250.0 * stop) * 0.5 + (randf() - 0.5)) * exp(-stop * 70.0) if t > 0.24 else 0.0))
		"keypad":
			return _render(1.5, func(t: float) -> float:
				var into := fmod(t, 0.5)
				return sin(TAU * 2350.0 * t) * 0.4 * minf(into * 300.0, 1.0) if into < 0.11 else 0.0)
		"end":
			return _notes(0.5, [[0.0, 480.0], [0.18, 380.0]], 12.0)
		"low":
			return _notes(0.7, [[0.0, 587.3], [0.16, 440.0]], 8.0)
		"ring":
			return _looped(_notes(3.6, [
				[0.0, 659.3], [0.15, 987.8], [0.3, 880.0], [0.45, 1318.5], [0.75, 987.8], [0.9, 880.0], [1.2, 740.0],
				[1.5, 659.3], [1.65, 987.8], [1.8, 1108.7], [1.95, 1480.0], [2.25, 1318.5], [2.55, 987.8],
			], 6.0))
		"buzzloop":
			return _looped(_render(1.7, func(t: float) -> float:
				return (sin(TAU * 148.0 * t) + sin(TAU * 296.0 * t) * 0.6) * 0.4 if t < 0.9 else 0.0))
		"ringback":
			return _looped(_render(3.0, func(t: float) -> float:
				return (sin(TAU * 440.0 * t) + sin(TAU * 480.0 * t)) * 0.2 if t < 1.0 else 0.0))
	if sound.begins_with("dtmf"):
		var keys := "123456789*0#"
		var at := maxi(keys.find(sound.trim_prefix("dtmf")), 0)
		var low: float = [697.0, 770.0, 852.0, 941.0][at / 3]
		var high: float = [1209.0, 1336.0, 1477.0][at % 3]
		return _render(0.13, func(t: float) -> float:
			return (sin(TAU * low * t) + sin(TAU * high * t)) * 0.35 * minf(t * 200.0, 1.0) * clampf((0.13 - t) * 90.0, 0.0, 1.0))
	return _render(0.02, func(_t: float) -> float: return 0.0)


## Shoes on concrete stairs, growing nearer or further away.
func _steps(count: int, gap: float, from: float, to: float, wait := 0.0) -> AudioStreamWAV:
	return _render(wait + count * gap, func(t: float) -> float:
		if t < wait:
			return 0.0
		var at := int((t - wait) / gap)
		var into := t - wait - at * gap
		var near := lerpf(from, to, float(at) / (count - 1))
		return (sin(TAU * (74.0 + (at % 2) * 9.0) * into) * 0.85 * exp(-into * 26.0) + (randf() - 0.5) * 0.45 * exp(-into * 48.0)) * near)


func _notes(seconds: float, notes: Array, decay: float) -> AudioStreamWAV:
	return _render(seconds, func(t: float) -> float:
		var sum := 0.0
		for note in notes:
			var age: float = t - note[0]
			if age >= 0.0 and age < 1.0:
				var turn: float = TAU * note[1] * age
				sum += (sin(turn) + sin(turn * 4.0) * 0.28 * exp(-age * 16.0)) * exp(-age * decay) * minf(age * 700.0, 1.0)
		return sum * 0.34)


func _render(seconds: float, shape: Callable) -> AudioStreamWAV:
	var count := int(seconds * RATE)
	var data := PackedByteArray()
	data.resize(count * 2)
	for i in count:
		data.encode_s16(i * 2, int(clampf(shape.call(float(i) / RATE), -1.0, 1.0) * 30000.0))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = RATE
	wav.data = data
	return wav


func _looped(wav: AudioStreamWAV) -> AudioStreamWAV:
	wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wav.loop_end = wav.data.size() / 2
	return wav
