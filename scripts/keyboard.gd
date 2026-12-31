class_name Keyboard
extends TouchArea
## Korean keyboard. type_out() plays a sentence jamo by jamo so replies look written by hand.

signal typed(text: String)
signal finished

const TALL := 296.0
const ROWS := ["ㅂㅈㄷㄱㅅㅛㅕㅑㅐㅔ", "ㅁㄴㅇㄹㅎㅗㅓㅏㅣ", "ㅋㅌㅊㅍㅠㅜㅡ"]
const LEADS := "ㄱㄲㄴㄷㄸㄹㅁㅂㅃㅅㅆㅇㅈㅉㅊㅋㅌㅍㅎ"
const VOWELS := "ㅏㅐㅑㅒㅓㅔㅕㅖㅗㅘㅙㅚㅛㅜㅝㅞㅟㅠㅡㅢㅣ"
const TAILS := " ㄱㄲㄳㄴㄵㄶㄷㄹㄺㄻㄼㄽㄾㄿㅀㅁㅂㅄㅅㅆㅇㅈㅊㅋㅌㅍㅎ"
const DOUBLE := {
	"ㄲ": "ㄱ", "ㄸ": "ㄷ", "ㅃ": "ㅂ", "ㅆ": "ㅅ", "ㅉ": "ㅈ", "ㅒ": "ㅐ", "ㅖ": "ㅔ", "ㅘ": "ㅏ", "ㅙ": "ㅐ", "ㅚ": "ㅣ",
	"ㅝ": "ㅓ", "ㅞ": "ㅔ", "ㅟ": "ㅣ", "ㅢ": "ㅣ", "ㄳ": "ㅅ", "ㄵ": "ㅈ", "ㄶ": "ㅎ", "ㄺ": "ㄱ", "ㄻ": "ㅁ", "ㄼ": "ㅂ",
	"ㄽ": "ㅅ", "ㄾ": "ㅌ", "ㄿ": "ㅍ", "ㅀ": "ㅎ", "ㅄ": "ㅅ",
}

var sound: PhoneSound

var _keys := {}
var _lit := ""
var _run: Tween
var _fade: Tween


func _init() -> void:
	super()
	feedback = Feedback.NONE
	size = Vector2(Ui.W, TALL)
	for row in ROWS.size():
		var letters: String = ROWS[row]
		var left := (Ui.W - letters.length() * 38.6) * 0.5
		for i in letters.length():
			_keys[letters[i]] = Rect2(left + i * 38.6 + 3, 10 + row * 54, 32.6, 43)
	_keys["⇧"] = Rect2(5, 118, 44, 43)
	_keys["⌫"] = Rect2(Ui.W - 49, 118, 44, 43)
	_keys["123"] = Rect2(5, 172, 88, 43)
	_keys["space"] = Rect2(99, 172, 192, 43)
	_keys["done"] = Rect2(297, 172, 88, 43)
	tapped_at.connect(func(pos: Vector2) -> void:
		for key in _keys:
			if _keys[key].grow(3).has_point(pos):
				flash(key))


func type_out(text: String) -> void:
	stop()
	var steps := _steps(text)
	_run = create_tween()
	for step in steps:
		_run.tween_callback(func() -> void:
			flash(step[1])
			typed.emit(step[0]))
		_run.tween_interval(randf_range(0.035, 0.07))
	_run.tween_callback(func() -> void: finished.emit())


func stop() -> void:
	if _run:
		_run.kill()


func flash(key: String) -> void:
	_lit = key
	queue_redraw()
	if sound:
		sound.key({"⌫": "delete", "space": "space"}.get(key, "letter"))
	if _fade:
		_fade.kill()
	_fade = create_tween()
	_fade.tween_callback(func() -> void:
		_lit = ""
		queue_redraw()).set_delay(0.09)


## Each step is [text so far, key that was hit].
static func _steps(text: String) -> Array:
	var steps := []
	var done := ""
	for letter in text:
		var code := letter.unicode_at(0) - 0xAC00
		if code < 0 or code >= 11172:
			done += letter
			steps.append([done, "space" if letter == " " else "123"])
			continue
		var lead := LEADS[code / 588]
		var vowel_at := (code / 28) % 21
		var tail := TAILS[code % 28]
		steps.append([done + lead, DOUBLE.get(lead, lead)])
		var open_block := String.chr(0xAC00 + (code / 588) * 588 + vowel_at * 28)
		steps.append([done + open_block, DOUBLE.get(VOWELS[vowel_at], VOWELS[vowel_at])])
		done += letter
		if tail != " ":
			steps.append([done, DOUBLE.get(tail, tail)])
	return steps


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("d1d3d9"))
	for key in _keys:
		var spot: Rect2 = _keys[key]
		var special: bool = str(key).length() > 1 and key != "space" or key in ["⇧", "⌫"]
		draw_style_box(Ui.box(Color(0, 0, 0, 0.28), 5), Rect2(spot.position + Vector2(0, 1.2), spot.size))
		var face := Color("abb0bb") if special else Color.WHITE
		if key == _lit:
			face = Color.WHITE if special else Color("b4b8c2")
		draw_style_box(Ui.box(face, 5), spot)
		var center := spot.get_center()
		if key == "⌫":
			_stroke([center + Vector2(-10, 0), center + Vector2(-4, -7), center + Vector2(10, -7), center + Vector2(10, 7), center + Vector2(-4, 7), center + Vector2(-10, 0)])
			_stroke([center + Vector2(0, -3), center + Vector2(6, 3)])
			_stroke([center + Vector2(6, -3), center + Vector2(0, 3)])
		elif key == "⇧":
			_stroke([center + Vector2(0, -9), center + Vector2(9, 0), center + Vector2(4, 0), center + Vector2(4, 8), center + Vector2(-4, 8), center + Vector2(-4, 0), center + Vector2(-9, 0), center + Vector2(0, -9)])
		else:
			var font_size := 21 if str(key).length() == 1 else 15
			draw_string(Ui.font(400), Vector2(spot.position.x, center.y + font_size * 0.37), {"space": GamePreferences.ui("keyboard.actions.space"), "done": GamePreferences.ui("common.done")}.get(key, key), HORIZONTAL_ALIGNMENT_CENTER, spot.size.x, font_size, Ui.INK)


func _stroke(points: PackedVector2Array) -> void:
	draw_polyline(points, Ui.INK, 1.6, true)
