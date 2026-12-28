class_name PrologueScreen
extends Control
## A few pages before a fresh phone, so the player knows whose night this is and what to look for.

signal finished
signal left

const TALL := Vector2(390, 844)
const WIDE := Vector2(980, 640)

var pages: Array = []
var heading := ""

var _board: Control
var _wide := false
var _index := 0
var _down := false
var _origin := Vector2.ZERO
var _turned := false


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build()
	resized.connect(_fit)


func _build() -> void:
	_wide = size.x > size.y
	var space := WIDE if _wide else TALL
	if _board:
		_board.queue_free()
	_board = Ui.blank(self, Rect2(Vector2.ZERO, space))
	var page: Dictionary = pages[_index]
	var last := _index == pages.size() - 1
	if _wide:
		PhotoScene.make(_board, page["scene"], Rect2(36, 48, 420, 544)).radius = 28.0
		_copy(page, 492, 72, 448, last)
	else:
		PhotoScene.make(_board, page["scene"], Rect2(0, 0, space.x, 360)).radius = 0.0
		_copy(page, 28, 384, space.x - 56, last)
	_button("사건 목록", Rect2(16, 14, 96, 32), Color(0.05, 0.05, 0.07, 0.72), _leave)
	_fit()


func _copy(page: Dictionary, x: float, y: float, width: float, last: bool) -> void:
	Ui.label(_board, "%s  ·  %d / %d" % [heading, _index + 1, pages.size()], Rect2(x, y, width - 88, 24), 14, Color(1, 1, 1, 0.5), 600)
	var skip := _button("건너뛰기", Rect2(x + width - 88, y - 6, 88, 32), Color(1, 1, 1, 0.12), _skip)
	skip.add_theme_font_size_override("font_size", 13)
	Ui.label(_board, page["title"], Rect2(x, y + 36, width, 40), 26, Color.WHITE, 700)
	Ui.para(_board, page["body"], Vector2(x, y + 88), width, 16, Color(1, 1, 1, 0.82), 400, HORIZONTAL_ALIGNMENT_LEFT, 4)
	var dots := ""
	for i in pages.size():
		dots += "●  " if i == _index else "○  "
	Ui.label(_board, dots.strip_edges(), Rect2(x, (_board.size.y - 118), width, 24), 12, Color(1, 1, 1, 0.45), 500, HORIZONTAL_ALIGNMENT_CENTER)
	_button("폰 열기" if last else "계속", Rect2(x, _board.size.y - 78, width, 50), Ui.BLUE, _advance if not last else _open_phone)


func _advance() -> void:
	_turn(1)


func _turn(step: int) -> void:
	var next := _index + step
	if next < 0 or next >= pages.size():
		return
	_index = next
	_build()


func _skip() -> void:
	Analytics.track("prologue_skip", CaseFile.current.id, str(_index + 1))
	finished.emit()


func _open_phone() -> void:
	Analytics.track("prologue_done", CaseFile.current.id)
	finished.emit()


func _leave() -> void:
	left.emit()


## A sideways drag turns the page, including the last pages, without pressing 계속.
func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_down = true
			_origin = event.position
			_turned = false
		elif _down:
			_down = false
			if _turned:
				get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion and _down and not _turned:
		var delta: Vector2 = event.position - _origin
		if absf(delta.x) > 48.0 and absf(delta.x) > absf(delta.y):
			_turned = true
			_turn(-1 if delta.x > 0.0 else 1)
			get_viewport().set_input_as_handled()


func _fit() -> void:
	if (size.x > size.y) != _wide:
		_build()
		return
	var space := _board.size
	var zoom := minf(minf(size.x / space.x, size.y / space.y), 1.5)
	_board.scale = Vector2.ONE * zoom
	_board.position = (size - space * zoom) * 0.5


func _button(text: String, spot: Rect2, color: Color, action: Callable) -> Button:
	var button := Button.new()
	button.text = text
	button.add_theme_font_override("font", Ui.font(600))
	button.add_theme_font_size_override("font_size", 17)
	button.add_theme_color_override("font_color", Color.WHITE)
	button.add_theme_stylebox_override("normal", Ui.box(color, 14))
	button.add_theme_stylebox_override("hover", Ui.box(color.lightened(0.12), 14))
	button.add_theme_stylebox_override("pressed", Ui.box(color.darkened(0.16), 14))
	button.add_theme_stylebox_override("focus", Ui.box(Color.TRANSPARENT, 14))
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.pressed.connect(action)
	_board.add_child(button)
	button.position = spot.position
	button.size = spot.size
	return button
