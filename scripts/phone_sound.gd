class_name PhoneSound
extends Node
## Every phone sound is synthesised here. The only recorded audio is the owner's music in assets/music.

const RATE := 22050

## What the silent switch really mutes. Calls, the shutter and noises in the room are heard anyway.
const MUTED := ["key", "letter", "delete", "space", "lock", "unlock", "sent", "receive", "receive_here", "mail", "guide", "error", "low", "charge"]
## Seconds into the morning at which birds are heard, and a car. After that only the air is left.
const DAWN := [[2.5, "birds"], [9.0, "car"], [21.0, "birds"]]

var volume := 0.75
var silent := false

var _bank := {}
var _haptic_motion: Tween
var _voices: Array[AudioStreamPlayer] = []
var _looper: AudioStreamPlayer
var _memo: AudioStreamPlayer
## Room sound under everything else. It gives way to calls and recordings.
var _air: AudioStreamPlayer
var _dawn := []
var _dawn_for := 0.0
var _next := 0
## The song being played or paused in the music app.
var song := ""
## True while something needs the speaker to itself, such as a call. Set by the phone.
var busy := Callable()
var _song: AudioStreamPlayer
var _song_paused := false
## Seconds the song stays low so that a message or a noise outside the door is heard over it.
var _duck := 0.0


func _ready() -> void:
	for i in 6:
		var voice := AudioStreamPlayer.new()
		add_child(voice)
		_voices.append(voice)
	_looper = AudioStreamPlayer.new()
	add_child(_looper)
	_memo = AudioStreamPlayer.new()
	add_child(_memo)
	_air = AudioStreamPlayer.new()
	add_child(_air)
	_song = AudioStreamPlayer.new()
	add_child(_song)
	_song.finished.connect(stop_song)


## Alert sounds respect the silent switch and buzz instead, like the real thing.
func alert(sound: String) -> void:
	haptic("hap_tap_soft")
	play("buzz" if silent else sound)


func key(sound := "key") -> void:
	play(sound, -14.0)


func haptic(preset: String, pulses := []) -> void:
	if not GamePreferences.vibration:
		return
	var rhythm: Array = pulses if not pulses.is_empty() else SoundCues.PATTERNS.get(preset, [])
	if rhythm.is_empty() or (preset == "hap_tap_soft" and _haptic_motion and _haptic_motion.is_running()):
		return
	stop_haptic()
	_haptic_motion = create_tween()
	for beat: Array in rhythm:
		_haptic_motion.tween_callback(GamePreferences.vibrate.bind(beat[0], beat[2]))
		_haptic_motion.tween_interval((beat[0] + beat[1]) / 1000.0)


func stop_haptic() -> void:
	if _haptic_motion:
		_haptic_motion.kill()


func play(sound: String, gain := -5.0) -> void:
	if volume <= 0.01 or silent and sound in MUTED:
		return
	var voice := _voices[_next]
	_next = (_next + 1) % _voices.size()
	voice.stream = _stream(sound)
	voice.volume_db = gain + linear_to_db(volume)
	voice.play()
	if gain >= -12.0:
		_duck = maxf(_duck, voice.stream.get_length() + 0.5)


func start_loop(sound: String, gain := -6.0) -> void:
	stop_memo()
	_looper.stream = _stream(sound)
	_looper.volume_db = gain + linear_to_db(maxf(volume, 0.001))
	_looper.play()


func stop_loop() -> void:
	_looper.stop()


## A recording plays on its own channel. A ringing call cuts it off.
func play_memo(sound: String) -> void:
	_memo.stream = _stream(sound)
	_memo.volume_db = linear_to_db(maxf(volume, 0.001))
	_memo.play()


func stop_memo() -> void:
	_memo.stop()


func set_air(sound: String) -> void:
	_air.stop()
	_dawn = DAWN.duplicate() if sound == "air_morning" else []
	_dawn_for = 0.0
	if sound != "":
		_air.stream = _stream(sound)
		_air.play()


## Like the real thing, music ignores the silent switch and follows the volume buttons.
func play_song(title: String, stream: AudioStream, from := 0.0) -> void:
	song = title
	_song_paused = false
	_song.stream = stream
	_song.volume_db = linear_to_db(maxf(volume, 0.001))
	_song.stream_paused = false
	_song.play(from if from < stream.get_length() else 0.0)


func toggle_song() -> void:
	_song_paused = not _song_paused


func stop_song() -> void:
	song = ""
	_song.stop()


## Moves to another moment of the song. A paused song stays paused there.
func seek_song(seconds: float) -> void:
	if song == "":
		return
	_song.play(clampf(seconds, 0.0, maxf(song_length() - 0.5, 0.0)))
	_song.stream_paused = _song_paused


func song_on() -> bool:
	return song != "" and not _song_paused


func song_at() -> float:
	return _song.get_playback_position()


func song_length() -> float:
	return _song.stream.get_length() if _song.stream else 0.0


func _process(delta: float) -> void:
	if song != "":
		_song.stream_paused = _song_paused or _looper.playing or _memo.playing or (busy.is_valid() and busy.call())
		_duck = maxf(_duck - delta, 0.0)
		var goal := linear_to_db(maxf(volume, 0.001)) - (16.0 if _duck > 0.0 else 0.0)
		_song.volume_db = move_toward(_song.volume_db, goal, delta * (120.0 if _duck > 0.0 else 24.0))
	if not _dawn.is_empty() and _air.playing and _air.volume_db > -60.0:
		_dawn_for += delta
		if _dawn_for >= _dawn[0][0]:
			play(_dawn.pop_front()[1], -22.0)
	if _air.playing:
		_air.volume_db = -80.0 if _looper.playing or _memo.playing or (song != "" and not _song.stream_paused) else linear_to_db(maxf(volume, 0.001))


## Loudness of a recording in equal slices, for drawing its waveform.
func peaks(sound: String, count: int, seconds: float) -> PackedFloat32Array:
	var wav := _stream(sound)
	var total := wav.data.size() / 2
	var slice := maxi(int(seconds * wav.mix_rate / count), 1)
	var out := PackedFloat32Array()
	for i in count:
		var top := 0
		for k in range(0, slice, 7):
			top = maxi(top, absi(wav.data.decode_s16(((i * slice + k) % total) * 2)))
		out.append(top / 32767.0)
	return out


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
		## The keyboard: a letter, the key that takes one back, the long key.
		"letter":
			return _render(0.03, func(t: float) -> float:
				return ((randf() - 0.5) * 0.6 + sin(TAU * 1850.0 * t) * 0.42) * exp(-t * 230.0))
		"delete":
			return _render(0.045, func(t: float) -> float:
				return ((randf() - 0.5) * 0.4 + sin(TAU * 980.0 * t) * 0.6) * exp(-t * 150.0))
		"space":
			return _render(0.05, func(t: float) -> float:
				return ((randf() - 0.5) * 0.7 + sin(TAU * 620.0 * t) * 0.55) * exp(-t * 130.0))
		"lock":
			return _render(0.12, func(t: float) -> float:
				var late := maxf(t - 0.045, 0.0)
				return (randf() - 0.5) * exp(-t * 240.0) + (sin(TAU * 900.0 * t) * exp(-late * 110.0) * 0.6 if t > 0.045 else 0.0))
		"switch":
			return _render(0.09, func(t: float) -> float:
				var back := maxf(t - 0.028, 0.0)
				return (randf() - 0.5) * exp(-t * 420.0) * 1.2 + ((randf() - 0.5) * 0.8 + sin(TAU * 1900.0 * t) * 0.3) * exp(-back * 260.0) * (1.0 if t > 0.028 else 0.0))
		## A closed room at night, and the same room at dawn with the window letting in the street.
		"air_night":
			var still := [0.0]
			return _looped(_render(11.0, func(t: float) -> float:
				still[0] += ((randf() - 0.5) - still[0]) * 0.06
				return still[0] * 0.045 + (sin(TAU * 60.0 * t) + sin(TAU * 120.0 * t) * 0.5) * 0.0035, 11025))
		"air_morning":
			var wind := [0.0]
			return _looped(_render(9.0, func(t: float) -> float:
				wind[0] += ((randf() - 0.5) - wind[0]) * 0.09
				return wind[0] * (0.07 + 0.02 * sin(TAU * t / 9.0)), 11025))
		"station_air", "hotel_air", "dorm_air":
			var smoothed := [0.0, 0.0]
			return _looped(_render(8.0, func(t: float) -> float:
				var noise := randf() - 0.5
				smoothed[0] = lerpf(smoothed[0], noise, 0.035)
				smoothed[1] = lerpf(smoothed[1], noise, 0.25)
				if sound == "station_air":
					return smoothed[0] * 0.07 + sin(TAU * 72.0 * t) * 0.008
				if sound == "hotel_air":
					return smoothed[0] * 0.035 + sin(TAU * 120.0 * t) * 0.0035
				return (noise - smoothed[1]) * 0.031 + smoothed[0] * (0.055 + sin(TAU * t / 8.0) * 0.025), 11025))
		"taxi_cabin_air", "taxi_roof_rain":
			var motor := sound == "taxi_cabin_air"
			var air := [0.0]
			return _looped(_render(8.0, func(t: float) -> float:
				var noise := randf() - 0.5
				air[0] += (noise - air[0]) * 0.10
				var drops := maxf(0.0, absf(noise) - 0.46) * signf(noise) * 0.8
				if not motor:
					return air[0] * 0.027 + drops * 0.45
				var wipe := pow(maxf(0.0, sin(TAU * t / 2.0)), 12.0)
				return air[0] * (0.10 + wipe * 0.14) + drops * 0.35 + sin(TAU * 55.0 * t) * 0.013, 11025))
		"room_elevator":
			return _notes(1.4, [[0.0, 660.0], [0.14, 880.0], [0.38, 165.0], [0.66, 148.0], [0.95, 165.0]], 11.0)
		"room_bell":
			return _notes(1.25, [[0.0, 740.0], [0.16, 988.0], [0.33, 740.0]], 11.0)
		"dorm_knock":
			return _notes(0.9, [[0.0, 230.0], [0.0, 339.0], [0.38, 230.0], [0.38, 339.0]], 34.0)
		"taxi_horn":
			return _render(0.55, func(t: float) -> float:
				return (sin(TAU * 350.0 * t) + sin(TAU * 440.0 * t) * 0.75) * 0.16 * minf(t * 70.0, 1.0) * clampf((0.55 - t) * 12.0, 0.0, 1.0))
		"taxi_engine_start":
			return _render(1.75, func(t: float) -> float:
				var engine := sin(TAU * (34.0 + t * 12.0) * t) * 0.26 if t > 0.12 else 0.0
				var radio := (randf() - 0.5) * 0.16 if t > 0.8 and t < 1.04 else 0.0
				return (engine + radio) * minf(t * 11.0, 1.0) * clampf((1.75 - t) * 2.8, 0.0, 1.0))
		"birds":
			return _render(1.9, func(t: float) -> float:
				var sum := 0.0
				for call: Array in [[0.1, 3100.0], [0.35, 3400.0], [0.6, 3150.0], [1.35, 2700.0], [1.62, 2950.0]]:
					var into: float = t - call[0]
					if into > 0.0 and into < 0.14:
						sum += sin(TAU * (call[1] + into * 2600.0) * into) * sin(PI * into / 0.14)
				return sum * 0.4, 11025)
		"car":
			var road := [0.0]
			return _render(4.5, func(t: float) -> float:
				road[0] += ((randf() - 0.5) - road[0]) * 0.09
				return road[0] * 2.4 * pow(maxf(sin(PI * t / 4.5), 0.0), 2.0), 11025)
		"unlock":
			return _render(0.14, func(t: float) -> float:
				return sin(TAU * (700.0 + t * 3800.0) * t) * exp(-t * 34.0) * 0.4)
		"receive":
			return _notes(0.75, [[0.0, 1046.5], [0.11, 1396.9], [0.22, 1568.0]], 9.0)
		## A message in the conversation being read, a mail, and a word from the game itself.
		"receive_here":
			return _notes(0.35, [[0.0, 880.0], [0.07, 1174.66]], 16.0)
		"mail":
			return _notes(0.8, [[0.0, 1318.5], [0.16, 987.8]], 7.0)
		"guide":
			return _notes(0.9, [[0.0, 523.25], [0.0, 783.99]], 5.0)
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
		## The station at night: its shutter, its glass, shoes on a hard floor, the first train.
		"shutter_up":
			var slat := [0.0]
			return _render(2.0, func(t: float) -> float:
				slat[0] += ((randf() - 0.5) - slat[0]) * 0.5
				var rattle := pow(absf(sin(PI * t * 11.0)), 6.0)
				return (slat[0] * (0.35 + rattle * 1.3) + sin(TAU * 212.0 * t) * rattle * 0.12) * minf(t * 6.0, 1.0) * clampf((1.75 - t) * 6.0, 0.0, 1.0) + (sin(TAU * 96.0 * (t - 1.75)) * exp(-(t - 1.75) * 22.0) * 0.7 if t > 1.75 else 0.0))
		"tap":
			return _render(0.8, func(t: float) -> float:
				var into := fmod(t, 0.34)
				return (sin(TAU * 1180.0 * into) * 0.5 + sin(TAU * 2470.0 * into) * 0.25 + (randf() - 0.5) * 0.3) * exp(-into * 62.0) if t < 0.68 else 0.0)
		"steps_slow":
			return _steps(4, 0.72, 0.4, 1.0)
		"steps_back":
			return _steps(6, 0.44, 0.9, 0.25)
		"train":
			var rail := [0.0]
			return _render(4.6, func(t: float) -> float:
				rail[0] += ((randf() - 0.5) - rail[0]) * 0.05
				var near := sin(PI * clampf(t / 4.6, 0.0, 1.0))
				return (rail[0] * 2.2 + sin(TAU * 46.0 * t) * 0.16 + sin(TAU * (520.0 - t * 40.0) * t) * 0.02) * near, 11025)
		"car_door":
			return _render(0.7, func(t: float) -> float:
				return (sin(TAU * 78.0 * t) * 0.9 + sin(TAU * 143.0 * t) * 0.35) * exp(-t * 15.0) + (randf() - 0.5) * exp(-t * 55.0) * 0.8)
		"steps_run":
			return _steps(9, 0.23, 1.0, 0.25)
		"steps_rush":
			return _steps(9, 0.23, 0.25, 1.0)
		## Three knocks, evenly, by someone who said there would be three.
		"knock", "room_knock":
			var count := 2 if sound == "room_knock" else 3
			return _render(0.52 * count + 0.14, func(t: float) -> float:
				var into := fmod(t, 0.52)
				return (sin(TAU * 176.0 * into) * 0.7 + sin(TAU * 311.0 * into) * 0.3 + (randf() - 0.5) * 0.35) * exp(-into * 34.0) if t < 0.52 * count else 0.0)
		## The lock turns, then the heavy door comes away from its frame.
		"door":
			return _render(1.5, func(t: float) -> float:
				var bolt := maxf(t - 0.34, 0.0)
				var swing := maxf(t - 0.62, 0.0)
				var sum := sin(TAU * 1976.0 * t) * 0.22 * (1.0 if t < 0.1 else 0.0) + sin(TAU * 2637.0 * t) * 0.22 * (1.0 if t > 0.12 and t < 0.24 else 0.0)
				if t > 0.34:
					sum += ((randf() - 0.5) * 0.9 + sin(TAU * 420.0 * bolt) * 0.4) * exp(-bolt * 46.0)
				if t > 0.62:
					sum += (sin(TAU * (210.0 + 60.0 * swing) * swing) * 0.1 + (randf() - 0.5) * 0.14) * sin(PI * minf(swing / 0.88, 1.0))
				return sum)
		## A patrol car a few streets away, coming closer.
		"siren":
			var turn := [0.0]
			return _render(4.2, func(t: float) -> float:
				turn[0] += (760.0 + 210.0 * sin(TAU * t / 1.4)) / 11025.0
				return (sin(TAU * turn[0]) + sin(TAU * turn[0] * 2.0) * 0.3) * 0.3 * lerpf(0.12, 0.8, t / 4.2) * minf((4.2 - t) * 3.0, 1.0), 11025)
		## Picked up, put away: a hand over the microphone.
		"cloth":
			var rub := [0.0]
			return _render(0.7, func(t: float) -> float:
				rub[0] += ((randf() - 0.5) - rub[0]) * 0.3
				return rub[0] * 1.6 * sin(PI * t / 0.7) * (0.6 + 0.4 * absf(sin(t * 31.0))))
		## Recordings kept in the voice memo app. A lower rate suits a phone microphone and builds faster.
		"memo_taxi_noisy", "memo_taxi_clear":
			var masked := sound == "memo_taxi_noisy"
			var air := [0.0]
			return _render(14.0, func(t: float) -> float:
				air[0] = lerpf(air[0], randf_range(-1.0, 1.0), 0.09)
				var blade := fmod(t, 2.7)
				var wipers: float = air[0] * exp(-blade * 6.0) * 0.16 if masked else 0.0
				var knock_at := t - 7.1
				var knock := 0.0
				if knock_at >= 0.0 and knock_at < 1.4:
					var tail := fmod(knock_at, 0.48)
					knock = sin(TAU * 183.0 * tail) * exp(-tail * 32.0) * (0.09 if masked else 0.25)
				return air[0] * (0.20 if masked else 0.024) + wipers + knock, 11025)
		"memo_breath":
			var hush := [0.0, 0.0]
			return _render(9.0, func(t: float) -> float:
				hush[0] += ((randf() - 0.5) - hush[0]) * 0.32
				hush[1] += (hush[0] - hush[1]) * 0.05
				var fridge := (sin(TAU * 60.0 * t) * 0.5 + sin(TAU * 120.0 * t) + sin(TAU * 180.0 * t) * 0.3) * 0.03
				var breath: float = pow(maxf(sin(PI * t / 0.62), 0.0), 2.0) * (0.5 if int(t / 1.24) % 2 == 0 else 0.34) * (hush[0] - hush[1])
				var whisper: float = (hush[0] - hush[1]) * 1.9 * _spoken(t, [3.1, 3.32, 4.1, 4.3, 4.62, 4.84])
				var cloth: float = (hush[0] - hush[1]) * 1.1 * absf(sin(t * 19.0)) * clampf((t - 6.2) * 3.0, 0.0, 1.0) * clampf((8.7 - t) * 3.0, 0.0, 1.0)
				return fridge + (breath if t < 6.4 else breath * 0.4) + whisper + cloth, 11025)
		"memo_plate":
			var grit := [0.0]
			var words := []
			for i in 26:
				words.append(4.5 + i * 0.185 + (0.3 if i > 4 else 0.0) + (0.35 if i > 12 else 0.0))
			return _render(14.0, func(t: float) -> float:
				var noise := randf() - 0.5
				grit[0] += (noise - grit[0]) * 0.4
				var room: float = grit[0] * 0.018
				var sand: float = grit[0] * 0.62 * pow(absf(sin(PI * t * 1.7)), 0.7) * clampf((3.7 - t) * 5.0, 0.0, 1.0)
				var opened := t - 3.9
				var shut := t - 11.0
				var door: float = (sin(TAU * 88.0 * opened) * 0.5 + grit[0]) * exp(-opened * 16.0) * 0.7 if opened > 0.0 else 0.0
				door += (sin(TAU * 71.0 * shut) * 0.9 + grit[0]) * exp(-shut * 11.0) if shut > 0.0 else 0.0
				var pitch := 118.0 + sin(t * 2.3) * 9.0
				var voice := (sin(TAU * pitch * t) + sin(TAU * pitch * 2.0 * t) * 0.7 + sin(TAU * pitch * 3.0 * t) * 0.35 + sin(TAU * pitch * 5.0 * t) * 0.16) * 0.2
				return room + sand + door + voice * _spoken(t, words), 11025)
		## Three that 가영 kept: the lock at 22:15, a voice through the door, the dog on the floor.
		"memo_lock":
			var hall := [0.0]
			return _render(12.0, func(t: float) -> float:
				hall[0] += ((randf() - 0.5) - hall[0]) * 0.12
				var sum: float = hall[0] * 0.05
				for at: float in [1.0, 1.42, 1.84, 2.26, 6.6, 7.0, 7.4, 7.8]:
					var into := t - at
					if into > 0.0 and into < 0.12:
						sum += sin(TAU * 2350.0 * t) * 0.26
				for at: float in [2.9, 8.5]:
					var into := t - at
					if into > 0.0 and into < 0.6:
						sum += (0.2 if fmod(t * 420.0, 1.0) < 0.5 else -0.2) * (1.0 if fmod(into, 0.2) < 0.12 else 0.0)
				return sum, 11025)
		"memo_call":
			var hall := [0.0]
			return _render(11.0, func(t: float) -> float:
				hall[0] += ((randf() - 0.5) - hall[0]) * 0.12
				var sum: float = hall[0] * 0.05
				for at: float in [1.0, 1.5]:
					var into := t - at
					if into > 0.0:
						sum += (sin(TAU * 168.0 * into) * 0.7 + hall[0]) * exp(-into * 30.0)
				var pitch := 112.0 + sin(t * 3.1) * 7.0
				var voice := (sin(TAU * pitch * t) + sin(TAU * pitch * 2.0 * t) * 0.6 + sin(TAU * pitch * 3.0 * t) * 0.18) * 0.13
				return sum + voice * _spoken(t, [3.4, 3.62, 3.84, 6.2, 6.4, 6.62, 6.9, 7.1, 7.3]), 11025)
		"memo_paws":
			var room := [0.0]
			return _render(9.0, func(t: float) -> float:
				room[0] += ((randf() - 0.5) - room[0]) * 0.2
				var sum: float = room[0] * 0.03
				for i in 14:
					var into := t - 0.6 - i * 0.19 - (0.5 if i > 7 else 0.0)
					if into > 0.0 and into < 0.2:
						sum += (sin(TAU * 1400.0 * into) * 0.12 + (randf() - 0.5) * 0.16) * exp(-into * 70.0)
				var pant: float = pow(maxf(sin(PI * t / 0.21), 0.0), 2.0) * room[0] * 0.7 * clampf((t - 3.8) * 3.0, 0.0, 1.0) * clampf((8.4 - t) * 3.0, 0.0, 1.0)
				var pitch := 236.0 + sin(t * 4.0) * 22.0
				var voice := (sin(TAU * pitch * t) + sin(TAU * pitch * 2.0 * t) * 0.4) * 0.16
				return sum + pant + voice * _spoken(t, [5.2, 5.4, 5.62, 6.1, 6.3]), 11025)
		"memo_room_meeting":
			return _render(14.0, func(t: float) -> float:
				var noise := randf() - 0.5
				var key := fmod(t, 0.22)
				var typing := noise * exp(-key * 125.0) * 0.42 if t < 3.6 else 0.0
				var speech := sin(TAU * 212.0 * t) * _spoken(t, [4.6, 5.1, 5.35, 6.0, 6.25, 6.48]) * 0.065
				var wheel := noise * pow(absf(sin(t * 21.0)), 3.0) * clampf((t - 9.0) * 2.0, 0.0, 1.0) * clampf(13.0 - t, 0.0, 1.0) * 0.22
				return typing + speech + wheel + noise * 0.009, 11025)
		"memo_rain":
			var wet := [0.0, 0.0]
			return _looped(_render(11.0, func(t: float) -> float:
				var noise := randf() - 0.5
				wet[0] += (noise - wet[0]) * 0.22
				wet[1] = maxf(wet[1] * 0.985, randf() if randf() < 0.0012 else 0.0)
				return wet[0] * 0.42 + sin(TAU * 830.0 * t) * wet[1] * 0.16, 11025))
		## The other side is gone: three short tones. The player put the phone down: one low one.
		"end":
			return _render(0.95, func(t: float) -> float:
				var into := fmod(t, 0.32)
				return (sin(TAU * 425.0 * t) * 0.3 * minf(into * 200.0, 1.0) * clampf((0.17 - into) * 200.0, 0.0, 1.0)) if into < 0.17 else 0.0)
		"hang":
			return _notes(0.3, [[0.0, 392.0], [0.07, 293.7]], 18.0)
		"connect":
			return _render(0.16, func(t: float) -> float:
				return sin(TAU * 620.0 * t) * 0.22 * sin(PI * t / 0.16))
		## Korean busy tone: half a second on, half a second off.
		"busy":
			return _render(2.5, func(t: float) -> float:
				var into := fmod(t, 1.0)
				return (sin(TAU * 480.0 * t) + sin(TAU * 620.0 * t)) * 0.17 * minf(into * 200.0, 1.0) * clampf((0.5 - into) * 200.0, 0.0, 1.0) if into < 0.5 else 0.0)
		## What comes before a recorded announcement: the phone is off, or nobody answers.
		"announce":
			return _render(1.1, func(t: float) -> float:
				var step := int(t / 0.34)
				var into := t - step * 0.34
				return sin(TAU * [950.0, 1400.0, 1800.0][mini(step, 2)] * t) * 0.16 * minf(into * 200.0, 1.0) * clampf((0.33 - into) * 200.0, 0.0, 1.0) if step < 3 else 0.0)
		"low":
			return _notes(0.7, [[0.0, 587.3], [0.16, 440.0]], 8.0)
		"charge":
			return _notes(0.9, [[0.0, 783.99], [0.13, 1174.66]], 6.0)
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


## Syllables starting at each moment: how loud a voice is at time t.
func _spoken(t: float, moments: Array) -> float:
	for at: float in moments:
		if t >= at and t < at + 0.17:
			return sin(PI * (t - at) / 0.17)
	return 0.0


func _notes(seconds: float, notes: Array, decay: float) -> AudioStreamWAV:
	return _render(seconds, func(t: float) -> float:
		var sum := 0.0
		for note in notes:
			var age: float = t - note[0]
			if age >= 0.0 and age < 1.0:
				var turn: float = TAU * note[1] * age
				sum += (sin(turn) + sin(turn * 4.0) * 0.28 * exp(-age * 16.0)) * exp(-age * decay) * minf(age * 700.0, 1.0)
		return sum * 0.34)


func _render(seconds: float, shape: Callable, rate := RATE) -> AudioStreamWAV:
	var count := int(seconds * rate)
	var data := PackedByteArray()
	data.resize(count * 2)
	for i in count:
		data.encode_s16(i * 2, int(clampf(shape.call(float(i) / rate), -1.0, 1.0) * 30000.0))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = rate
	wav.data = data
	return wav


func _looped(wav: AudioStreamWAV) -> AudioStreamWAV:
	wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wav.loop_end = wav.data.size() / 2
	return wav
