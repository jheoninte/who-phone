class_name LockPad
extends Control
## Four-digit pad shared by the lock screen, notes, mail, cloud and the deleted album.

signal accepted
signal rejected(count: int)

const LETTERS := {"2": "ABC", "3": "DEF", "4": "GHI", "5": "JKL", "6": "MNO", "7": "PQRS", "8": "TUV", "9": "WXYZ"}

var answer := ""
var wrong_text := ""
## Wrong codes with a line of their own.
var decoys := {}
var dark := true
var tonal := false
var sound: PhoneSound
var fails := 0
## The four digits of the last wrong try, so a case can answer one decoy differently.
var last_try := ""

var _digits := ""
var _title: Label
var _dots: Control
var _delete: TouchArea
var _locked := false


func build(title: String, pad_answer: String, on_wrong: String, is_dark: bool, player: PhoneSound, key_size := 76.0, tonal_keys := false) -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	answer = pad_answer
	wrong_text = on_wrong
	dark = is_dark
	tonal = tonal_keys
	sound = player
	var ink := Color.WHITE if dark else Ui.INK
	_title = Ui.para(self, title, Vector2(24, 0), Ui.W - 48, 18, ink, 500, HORIZONTAL_ALIGNMENT_CENTER)
	_dots = Ui.blank(self, Rect2(Ui.W * 0.5 - 54, 64, 108, 16))
	_dots.draw.connect(_draw_dots)
	var gap_x := key_size + 24.0
	var gap_y := key_size + 15.0
	var left := (Ui.W - gap_x * 2.0 - key_size) * 0.5
	var order := ["1", "2", "3", "4", "5", "6", "7", "8", "9", "", "0"]
	for i in order.size():
		var digit: String = order[i]
		if digit != "":
			_key(digit, Rect2(left + (i % 3) * gap_x, 112 + (i / 3) * gap_y, key_size, key_size), gap_x, gap_y, ink)
	var delete_at := Rect2(left + 2 * gap_x, 112 + 3 * gap_y, key_size, key_size)
	var delete_hit := _hit(delete_at, gap_x, gap_y)
	_delete = Ui.touch(self, delete_hit, func() -> void:
		sound.key()
		_digits = _digits.left(-1)
		_refresh(), TouchArea.Feedback.SHADE)
	_delete.commits_on_press = true
	_delete.shade_box = Rect2(delete_at.position - delete_hit.position, delete_at.size)
	_delete.shade_radius = key_size * 0.5
	_delete.shade_color = Color(1, 1, 1, 0.28) if dark else Color(0, 0, 0, 0.12)
	Ui.symbol(_delete, "delete", Rect2(_delete.shade_box.position + Vector2(key_size * 0.5 - 15, key_size * 0.5 - 15), Vector2(30, 30)), ink)
	size = Vector2(Ui.W, 112 + 4 * gap_y)
	_refresh()


func enter(digit: String) -> void:
	if _locked or _digits.length() >= 4:
		return
	sound.key()
	sound.haptic("hap_double_tick")
	_digits += digit
	_refresh()
	if _digits.length() == 4:
		_locked = true
		create_tween().tween_callback(_judge).set_delay(0.14)


func erase() -> void:
	_digits = _digits.left(-1)
	_refresh()


func _key(digit: String, rect: Rect2, gap_x: float, gap_y: float, ink: Color) -> void:
	var hit := _hit(rect, gap_x, gap_y)
	var key := Ui.touch(self, hit, enter.bind(digit), TouchArea.Feedback.SHADE)
	key.commits_on_press = true
	key.shade_box = Rect2(rect.position - hit.position, rect.size)
	key.shade_radius = rect.size.x * 0.5
	key.shade_color = Color(1, 1, 1, 0.45) if dark else Color(0, 0, 0, 0.2)
	var tone := OsThemeManager.TILE if tonal else (Color(1, 1, 1, 0.17) if dark else Color("dedee4"))
	var face := Ui.panel(key, key.shade_box, tone, rect.size.x * 0.5)
	face.show_behind_parent = true
	var letters: String = "" if tonal else LETTERS.get(digit, "")
	var face_at := key.shade_box.position
	Ui.label(key, digit, Rect2(face_at.x, face_at.y + (6 if letters != "" else 0), rect.size.x, rect.size.y - (20 if letters != "" else 0)), int(rect.size.x * 0.43), ink, 400, HORIZONTAL_ALIGNMENT_CENTER)
	if letters != "":
		Ui.label(key, letters, Rect2(face_at.x, face_at.y + rect.size.y * 0.64, rect.size.x, 16), 10, ink, 600, HORIZONTAL_ALIGNMENT_CENTER)


## The hit box reaches the midpoint of each gap, so a tap between keys still lands on the nearer key.
func _hit(rect: Rect2, gap_x: float, gap_y: float) -> Rect2:
	var pad := Vector2((gap_x - rect.size.x) * 0.5, (gap_y - rect.size.y) * 0.5)
	return Rect2(rect.position - pad, Vector2(gap_x, gap_y))


func _judge() -> void:
	if _digits == answer:
		accepted.emit()
		return
	fails += 1
	last_try = _digits
	_title.text = decoys.get(_digits, wrong_text)
	sound.play("error", -12.0)
	sound.haptic("hap_alarm_flutter")
	var home := Ui.W * 0.5 - 54
	var shake := create_tween()
	for push in [16.0, -13.0, 9.0, -6.0, 3.0, 0.0]:
		shake.tween_property(_dots, "position:x", home + push, 0.055).set_trans(Tween.TRANS_SINE)
	shake.tween_callback(func() -> void:
		_digits = ""
		_locked = false
		_refresh()
		rejected.emit(fails))


func _refresh() -> void:
	_dots.queue_redraw()
	_delete.visible = _digits.length() > 0


func _draw_dots() -> void:
	var ink := Color.WHITE if dark else Ui.INK
	for i in 4:
		var spot := Rect2(i * 32, 1, 13, 13)
		var style := Ui.box(ink if i < _digits.length() else Color(ink, 0.0), 7)
		style.border_color = ink
		style.set_border_width_all(1)
		_dots.draw_style_box(style, spot)
