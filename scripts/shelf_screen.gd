class_name ShelfScreen
extends Control
## The list of cases. Phones side by side on a wide window, stacked on a tall one.

signal chosen(case: CaseFile)

const TALL := Vector2(390, 844)
const WIDE := Vector2(980, 640)

var _board: Control
var _wide := false
var _pan: Pan
var _held := false
var _dragging := false
var _from := Vector2.ZERO
var _at := Vector2.ZERO
var _speed := Vector2.ZERO
var _moved_at := 0


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build()
	resized.connect(_fit)


func _build() -> void:
	_wide = size.x > size.y
	var space := WIDE if _wide else TALL
	if _board:
		_board.queue_free()
	_pan = null
	_held = false
	_dragging = false
	_board = Ui.blank(self, Rect2(Vector2.ZERO, space))
	var left := 40.0 if _wide else 24.0
	Ui.label(_board, "수신인", Rect2(left, 40, 300, 48), 34, Color.WHITE, 700)
	Ui.label(_board, "주인이 없는 폰을 열고, 무슨 일이 있었는지 맞춥니다.", Rect2(left, 88, space.x - left * 2.0, 26), 15, Color(1, 1, 1, 0.6))
	var cases := CaseShelf.cases()
	var many := cases.size() > 2
	var host: Control = _board
	var origin := 0.0
	if cases.size() > 3:
		var pan := Pan.make(_board, Rect2(0, 118, space.x, space.y - 118))
		_pan = pan
		host = pan.content
		origin = 8.0
		var rows := cases.size() if not _wide else ceili(cases.size() / 3.0)
		var row_h := 232.0 if _wide else 214.0
		pan.content.size = Vector2(space.x, origin + rows * row_h + 50.0)
		pan.set_extent(pan.content.size.y)
	for i in cases.size():
		var spot: Rect2
		if _wide and cases.size() > 3:
			var width := 292.0
			spot = Rect2(28.0 + (i % 3) * (width + 14.0), origin + floori(i / 3.0) * 232.0, width, 220)
		elif _wide:
			var width := 292.0 if many else 444.0
			spot = Rect2(28.0 + i * (width + 14.0), 148, width, 400)
		elif many:
			spot = Rect2(left, origin + (4.0 if cases.size() > 3 else 122.0) + i * 214.0, space.x - left * 2.0, 204)
		else:
			spot = Rect2(left, 134 + i * 326.0, space.x - left * 2.0, 312)
		_card(host, cases[i], spot)
	var foot := 572.0 if _wide else (768.0 if many else 790.0)
	if cases.size() > 3:
		foot = host.size.y - 44.0
	Ui.label(host, "다음 폰은 아직 도착하지 않았습니다.", Rect2(left, foot, space.x - left * 2.0, 26), 14, Color(1, 1, 1, 0.45), 400, HORIZONTAL_ALIGNMENT_LEFT if _wide else HORIZONTAL_ALIGNMENT_CENTER)
	if Analytics.collecting:
		Ui.label(host, "Google Analytics로 이용 통계를 수집합니다.", Rect2(left, foot + 25.0, space.x - left * 2.0, 20), 12, Color(1, 1, 1, 0.45), 400, HORIZONTAL_ALIGNMENT_LEFT if _wide else HORIZONTAL_ALIGNMENT_CENTER)
	_fit()


## The list sits outside the phone, so it has to scroll itself. A drag that starts
## on a button still moves the list, and the button does not fire.
func _input(event: InputEvent) -> void:
	if _pan == null or not visible:
		return
	if event is InputEventMouseButton and event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		if event.pressed and _over_pan(event.position):
			var way := -1.0 if event.button_index == MOUSE_BUTTON_WHEEL_UP else 1.0
			_pan.wheel(way * 46.0 * maxf(event.factor, 0.2))
			get_viewport().set_input_as_handled()
	elif event is InputEventPanGesture and _over_pan(event.position):
		_pan.wheel(event.delta.y * 24.0)
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed and _over_pan(event.position):
			_held = true
			_dragging = false
			_from = _pan_local(event.position)
			_at = _from
			_speed = Vector2.ZERO
			_moved_at = Time.get_ticks_usec()
			_pan.press(_from)
		elif not event.pressed and _held:
			if _dragging:
				_pan.drag_end(_at - _from, _speed)
				get_viewport().set_input_as_handled()
			_held = false
			_dragging = false
	elif event is InputEventMouseMotion and _held:
		var pos := _pan_local(event.position)
		var step := pos - _at
		if not _dragging and (pos - _from).length() > 10.0 and absf(pos.y - _from.y) >= absf(pos.x - _from.x):
			_dragging = true
			_pan.drag_begin(_from)
		if _dragging:
			var now := Time.get_ticks_usec()
			_speed = step / maxf((now - _moved_at) / 1000000.0, 0.001)
			_moved_at = now
			_pan.drag(pos - _from, step)
			_at = pos
			get_viewport().set_input_as_handled()


func _over_pan(global_pos: Vector2) -> bool:
	return _pan.get_global_rect().has_point(global_pos)


func _pan_local(global_pos: Vector2) -> Vector2:
	return _pan.get_global_transform().affine_inverse() * global_pos


func _fit() -> void:
	if (size.x > size.y) != _wide:
		_build()
		return
	var space := _board.size
	var zoom := minf(minf(size.x / space.x, size.y / space.y), 1.5)
	_board.scale = Vector2.ONE * zoom
	_board.position = (size - space * zoom) * 0.5


func _card(host: Control, case: CaseFile, spot: Rect2) -> void:
	var saved := AutoSave.read(case)
	var paper := Ui.panel(host, spot, Color("171a21"), 24)
	var compact := spot.size.y < 240.0 or spot.size.x < 340.0
	var tall := spot.size.y - (24.0 if compact else 40.0)
	var inset := 12.0 if compact else 20.0
	var phone_w := roundf(tall * Ui.W / Ui.H)
	if phone_w > spot.size.x * 0.36:
		phone_w = roundf(spot.size.x * 0.36)
		tall = phone_w * Ui.H / Ui.W
	var phone := Rect2(inset, inset, phone_w, tall)
	_phone(paper, case, phone, saved)
	var x := phone.end.x + (12.0 if compact else 20.0)
	var width := spot.size.x - x - inset
	var y := 14.0 if compact else 22.0
	Ui.label(paper, case.title, Rect2(x, y, width, 28 if compact else 34), 20 if compact else 24, Color.WHITE, 700)
	y += 30.0 if compact else 40.0
	var blurb := Ui.para(paper, case.blurb, Vector2(x, y), width, 13 if compact else (15 if _wide else 14), Color(1, 1, 1, 0.74), 400, HORIZONTAL_ALIGNMENT_LEFT, 2 if compact else 3)
	y += blurb.size.y + 6.0
	if case.notice != "" and not compact:
		Ui.para(paper, case.notice, Vector2(x, y), width, 13, Color("e0a880"))
	elif case.notice != "":
		Ui.label(paper, case.notice, Rect2(x, y, width, 18), 11, Color("e0a880"))
	var low := spot.size.y - (12.0 if compact else 20.0)
	var facts: Array[String] = [case.price]
	var seen := EndingRecord.seen_in(case).size()
	if seen > 0:
		facts.append("결말 %d/%d" % [seen, case.ending_ids().size()])
	Ui.label(paper, " · ".join(facts), Rect2(x, low - (58.0 if compact else 76.0), width, 20), 12 if compact else 13, Color(1, 1, 1, 0.55))
	_open_button(paper, "이어하기" if not saved.is_empty() else "폰 열기", Rect2(x, low - (36.0 if compact else 46.0), width, 36 if compact else 46), case)


## The lock screen as it was left, so a started case shows its own time.
func _phone(parent: Control, case: CaseFile, spot: Rect2, saved: Dictionary) -> void:
	Ui.panel(parent, spot.grow(4), Color("4a4d55"), 24)
	Ui.panel(parent, spot.grow(3), Color("050506"), 23)
	PhotoScene.make(parent, case.wallpaper, spot).radius = 20.0
	var clock: Dictionary = saved.get("clock", {"day": case.clock[0], "hour": case.clock[1], "minute": case.clock[2]})
	var zoom := spot.size.x / Ui.W
	Ui.label(parent, StoryClock.date_of(clock["day"]), Rect2(spot.position + Vector2(0, 66) * zoom, Vector2(spot.size.x, 40 * zoom)), 10, Color(1, 1, 1, 0.9), 600, HORIZONTAL_ALIGNMENT_CENTER)
	Ui.label(parent, "%d:%02d" % [clock["hour"], clock["minute"]], Rect2(spot.position + Vector2(0, 100) * zoom, Vector2(spot.size.x, 110 * zoom)), int(88 * zoom), Color(1, 1, 1, 0.95), 500, HORIZONTAL_ALIGNMENT_CENTER)


func _open_button(parent: Control, text: String, spot: Rect2, case: CaseFile) -> void:
	var button := Button.new()
	button.text = text
	button.add_theme_font_override("font", Ui.font(600))
	button.add_theme_font_size_override("font_size", 16)
	button.add_theme_stylebox_override("normal", Ui.box(Ui.BLUE, 12))
	button.add_theme_stylebox_override("hover", Ui.box(Ui.BLUE.lightened(0.12), 12))
	button.add_theme_stylebox_override("pressed", Ui.box(Ui.BLUE.darkened(0.2), 12))
	var ring := Ui.box(Color.TRANSPARENT, 14)
	ring.border_color = Color.WHITE
	ring.set_border_width_all(2)
	ring.set_expand_margin_all(3)
	button.add_theme_stylebox_override("focus", ring)
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.pressed.connect(func() -> void: chosen.emit(case))
	parent.add_child(button)
	button.position = spot.position
	button.size = spot.size
