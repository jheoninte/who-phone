class_name CalculatorApp
extends AppView

const KEYS := ["AC", "±", "%", "÷", "7", "8", "9", "×", "4", "5", "6", "−", "1", "2", "3", "+", "0", "", ".", "="]

var _line: Label
var _entry := "0"
var _held := 0.0
var _sign := ""
var _fresh := true


func build() -> void:
	var node := page(Color.BLACK, true)
	_line = Ui.label(node, "0", Rect2(20, 200, Ui.W - 40, 100), 72, Color.WHITE, 300, HORIZONTAL_ALIGNMENT_RIGHT)
	for i in KEYS.size():
		var key: String = KEYS[i]
		if key == "":
			continue
		var column := i % 4
		var wide := 170.0 if key == "0" else 78.0
		var node_key := Ui.touch(node, Rect2(17 + column * 92, 320 + (i / 4) * 92, wide, 78), _press.bind(key), TouchArea.Feedback.SHADE)
		node_key.shade_radius = 39.0
		node_key.shade_color = Color(1, 1, 1, 0.4)
		var tone := Ui.ORANGE if column == 3 else (Color("a5a5a5") if i < 3 else Color("333336"))
		Ui.panel(node_key, Rect2(0, 0, wide, 78), tone, 39).show_behind_parent = true
		Ui.label(node_key, key, Rect2(0, 0, 78, 78), 32 if key != "AC" else 27, Color.BLACK if i < 3 else Color.WHITE, 500, HORIZONTAL_ALIGNMENT_CENTER)
	push(node)


func _press(key: String) -> void:
	os.sound.key()
	match key:
		"AC":
			_entry = "0"
			_sign = ""
			_fresh = true
		"±":
			_entry = _tidy(-float(_entry))
		"%":
			_entry = _tidy(float(_entry) / 100.0)
		"÷", "×", "−", "+", "=":
			if _sign != "" and not _fresh:
				_entry = _tidy(_apply())
			_held = float(_entry)
			_sign = "" if key == "=" else key
			_fresh = true
		_:
			if _fresh:
				_entry = "0." if key == "." else key
				_fresh = false
			elif _entry.length() < 9 and not (key == "." and _entry.contains(".")):
				_entry = key if _entry == "0" and key != "." else _entry + key
	_line.text = _entry
	_line.add_theme_font_size_override("font_size", 72 if _entry.length() < 8 else 50)


func _apply() -> float:
	var other := float(_entry)
	match _sign:
		"÷":
			return _held / other if other != 0.0 else NAN
		"×":
			return _held * other
		"−":
			return _held - other
	return _held + other


func _tidy(value: float) -> String:
	if is_nan(value) or is_inf(value):
		return "오류"
	if is_equal_approx(value, roundf(value)) and absf(value) < 1e9:
		return str(int(roundf(value)))
	return String.num(value, 6).left(10)
