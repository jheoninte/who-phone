class_name PrologueScreen
extends Control
## A few pages before a fresh phone, so the player knows whose night this is and what to look for.

signal finished
signal left

const TALL := Vector2(390, 844)
const WIDE := Vector2(980, 640)
const SLOP := 10.0
const COMMIT := 0.22
const FLING := 680.0

var pages: Array = []
var heading := ""

var _board: Control
var _stage: Control
var _wide := false
var _index := 0
var _current: Control
var _incoming: Control
var _incoming_step := 0
var _down := false
var _dragging := false
var _animating := false
var _origin := Vector2.ZERO
var _last_x := 0.0
var _last_msec := 0
var _velocity := 0.0
var _drag := 0.0


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build()
	resized.connect(_fit)


func is_idle() -> bool:
	return not _dragging and not _animating


func _build() -> void:
	_wide = size.x > size.y
	var space := WIDE if _wide else TALL
	if _board:
		_board.queue_free()
	_board = Ui.blank(self, Rect2(Vector2.ZERO, space))
	_stage = Ui.blank(_board, Rect2(Vector2.ZERO, space))
	_stage.clip_contents = true
	_current = _page(_index)
	_stage.add_child(_current)
	_fit()


func _page(index: int) -> Control:
	var space := _board.size
	var page: Dictionary = pages[index]
	var last := index == pages.size() - 1
	var node := Control.new()
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.size = space
	var back := ColorRect.new()
	back.color = Color(0.05, 0.055, 0.07)
	back.size = space
	back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.add_child(back)
	if _wide:
		PhotoScene.make(node, page["scene"], Rect2(36, 48, 420, 544)).radius = 28.0
		_copy(node, page, index, 492, 72, 448, last)
	else:
		PhotoScene.make(node, page["scene"], Rect2(0, 0, space.x, 360)).radius = 0.0
		_copy(node, page, index, 28, 384, space.x - 56, last)
	_button(node, "사건 목록", Rect2(16, 14, 96, 32), Color(0.05, 0.05, 0.07, 0.72), _leave)
	return node


func _copy(node: Control, page: Dictionary, index: int, x: float, y: float, width: float, last: bool) -> void:
	Ui.label(node, "%s  ·  %d / %d" % [heading, index + 1, pages.size()], Rect2(x, y, width - 88, 24), 14, Color(1, 1, 1, 0.5), 600)
	var skip := _button(node, "건너뛰기", Rect2(x + width - 88, y - 6, 88, 32), Color(1, 1, 1, 0.12), _skip)
	skip.add_theme_font_size_override("font_size", 13)
	Ui.label(node, page["title"], Rect2(x, y + 36, width, 40), 26, Color.WHITE, 700)
	Ui.para(node, page["body"], Vector2(x, y + 88), width, 16, Color(1, 1, 1, 0.82), 400, HORIZONTAL_ALIGNMENT_LEFT, 4)
	var dots := ""
	for i in pages.size():
		dots += "●  " if i == index else "○  "
	Ui.label(node, dots.strip_edges(), Rect2(x, (node.size.y - 118), width, 24), 12, Color(1, 1, 1, 0.45), 500, HORIZONTAL_ALIGNMENT_CENTER)
	_button(node, "폰 열기" if last else "계속", Rect2(x, node.size.y - 78, width, 50), Ui.BLUE, _advance if not last else _open_phone)


func _advance() -> void:
	_turn(1)


func _turn(step: int) -> void:
	if _animating or _dragging:
		return
	var next := _index + step
	if next < 0 or next >= pages.size():
		return
	_prepare(step)
	_settle(true)


## A sideways drag follows the finger, then settles onto the next page or back.
func _input(event: InputEvent) -> void:
	if _animating:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_down = true
			_dragging = false
			_origin = event.position
			_last_x = event.position.x
			_last_msec = Time.get_ticks_msec()
			_velocity = 0.0
			_drag = 0.0
		elif _down:
			_down = false
			if _dragging:
				_release()
				get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion and _down:
		var now := Time.get_ticks_msec()
		var dt := maxf(float(now - _last_msec) / 1000.0, 0.001)
		_velocity = (event.position.x - _last_x) / dt / maxf(_board.scale.x, 0.01)
		_last_x = event.position.x
		_last_msec = now
		var delta: Vector2 = event.position - _origin
		if not _dragging and absf(delta.x) > SLOP and absf(delta.x) > absf(delta.y):
			_dragging = true
			_hold_buttons(true)
		if _dragging:
			_follow(delta.x / maxf(_board.scale.x, 0.01))
			get_viewport().set_input_as_handled()


func _follow(distance: float) -> void:
	var step := -1 if distance > 0.0 else 1
	var next := _index + step
	if next < 0 or next >= pages.size():
		_clear_incoming()
		_drag = distance * 0.28
		_place(0.0)
		return
	if _incoming_step != step:
		_prepare(step)
	_drag = distance
	var limit := _board.size.x
	_drag = clampf(_drag, -limit, limit)
	_place(_drag)


func _prepare(step: int) -> void:
	_clear_incoming()
	_incoming_step = step
	_incoming = _page(_index + step)
	_stage.add_child(_incoming)
	_incoming.position.x = _board.size.x * step
	_place(_drag)


func _place(distance: float) -> void:
	_current.position.x = distance
	if _incoming:
		_incoming.position.x = distance + _board.size.x * _incoming_step
		_incoming.modulate.a = 0.72 + 0.28 * clampf(absf(distance) / maxf(_board.size.x * 0.45, 1.0), 0.0, 1.0)
	_current.modulate.a = 1.0 - 0.18 * clampf(absf(distance) / maxf(_board.size.x, 1.0), 0.0, 1.0)


func _release() -> void:
	_dragging = false
	_hold_buttons(false)
	var width := _board.size.x
	var flung := absf(_velocity) > FLING and signf(_velocity) != signf(_drag) and absf(_drag) > 24.0
	var far := absf(_drag) > width * COMMIT
	var step := -1 if _drag > 0.0 else 1
	var next := _index + step
	var can_turn := next >= 0 and next < pages.size() and _incoming != null
	_settle(can_turn and (far or flung))


func _settle(commit: bool) -> void:
	_animating = true
	var width := _board.size.x
	var step := _incoming_step
	var target := 0.0
	if commit and _incoming:
		target = -width * float(step)
	elif _incoming == null:
		target = 0.0
	var start := _drag if _dragging or _drag != 0.0 else _current.position.x
	var travel := absf(target - start)
	var seconds := clampf(0.18 + travel / width * 0.22, 0.2, 0.38)
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_method(func(value: float) -> void:
		_drag = value
		_place(value), start, target, seconds)
	tween.tween_callback(func() -> void:
		if commit and _incoming:
			_index += step
			_current.queue_free()
			_current = _incoming
			_incoming = null
			_incoming_step = 0
			_current.position.x = 0.0
			_current.modulate.a = 1.0
		else:
			_clear_incoming()
			_current.position.x = 0.0
			_current.modulate.a = 1.0
		_drag = 0.0
		_animating = false
		_hold_buttons(false))


func _clear_incoming() -> void:
	if _incoming:
		_incoming.queue_free()
		_incoming = null
	_incoming_step = 0


func _hold_buttons(held: bool) -> void:
	for page in [_current, _incoming]:
		if page == null:
			continue
		for child in page.get_children():
			if child is Button:
				child.disabled = held
				child.mouse_filter = Control.MOUSE_FILTER_IGNORE if held else Control.MOUSE_FILTER_STOP


func _skip() -> void:
	if _animating or _dragging:
		return
	Analytics.track("prologue_skip", CaseFile.current.id, str(_index + 1))
	finished.emit()


func _open_phone() -> void:
	if _animating or _dragging:
		return
	Analytics.track("prologue_done", CaseFile.current.id)
	finished.emit()


func _leave() -> void:
	if _animating or _dragging:
		return
	left.emit()


func _fit() -> void:
	if (size.x > size.y) != _wide:
		_build()
		return
	var space := _board.size
	var zoom := minf(minf(size.x / space.x, size.y / space.y), 1.5)
	_board.scale = Vector2.ONE * zoom
	_board.position = (size - space * zoom) * 0.5


func _button(parent: Node, text: String, spot: Rect2, color: Color, action: Callable) -> Button:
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
	parent.add_child(button)
	button.position = spot.position
	button.size = spot.size
	return button
