class_name Shades
extends Control
## Notification centre and control centre, both pulled down with a finger.

class LevelSlider:
	extends TouchArea

	signal changed(value: float)
	var value := 0.6
	var icon: TextureRect

	func _init() -> void:
		super()
		claims = Claims.VERTICAL
		feedback = Feedback.NONE
		clip_children = CanvasItem.CLIP_CHILDREN_DISABLED

	func drag(_total: Vector2, step: Vector2) -> void:
		value = clampf(value - step.y / size.y, 0.0, 1.0)
		queue_redraw()
		changed.emit(value)

	func _draw() -> void:
		draw_style_box(Ui.box(Color(1, 1, 1, 0.2), 24), Rect2(Vector2.ZERO, size))
		var tall := size.y * value
		if tall > 2.0:
			var fill := Ui.box(Color(1, 1, 1, 0.95), minf(24.0, tall * 0.5))
			draw_style_box(fill, Rect2(0, size.y - tall, size.x, tall))
		if icon:
			icon.modulate = Color("55565c") if value > 0.18 else Color.WHITE


var os: PhoneShell
var notice_open := false
var control_open := false

var _notice: TouchArea
var _notice_pan: Pan
var _notice_clock: Label
var _notice_date: Label
var _control: TouchArea
var _glass: ColorRect
var _tiles: Control
var _motion: Tween
var _amount := 0.0


func setup(shell: PhoneShell) -> void:
	os = shell
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size = Vector2(Ui.W, Ui.H)
	_notice = _sheet()
	Ui.wallpaper(_notice)
	var veil := ColorRect.new()
	veil.color = Color(0, 0, 0, 0.18)
	veil.size = size
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_notice.add_child(veil)
	_notice_pan = Pan.make(_notice, Rect2(0, 54, Ui.W, Ui.H - 100))
	_notice_date = Ui.label(_notice_pan.content, "", Rect2(0, 22, Ui.W, 30), 20, Color.WHITE, 600, HORIZONTAL_ALIGNMENT_CENTER)
	_notice_clock = Ui.label(_notice_pan.content, "", Rect2(0, 38, Ui.W, 116), 88, Color.WHITE, 500, HORIZONTAL_ALIGNMENT_CENTER)
	_control = _sheet()
	_control.clip_contents = false
	_glass = Ui.frost(_control, Color(0.05, 0.06, 0.1, 0.66))
	_tiles = Ui.layer(_control)
	_tiles.pivot_offset = Vector2(Ui.W * 0.5, 0)
	_control.tapped.connect(close)


func any_open() -> bool:
	return notice_open or control_open


## Also true while one is being pulled or put away.
func on_screen() -> bool:
	return _notice.visible or _control.visible


func pull(control: bool, distance: float) -> void:
	if not _visible_sheet(control):
		if control:
			_fill_control()
		else:
			_fill_notices()
	(_control if control else _notice).visible = true
	_set_amount(clampf(distance / (300.0 if control else Ui.H), 0.0, 1.0), control)


func pull_end(control: bool, distance: float, speed: float) -> void:
	_settle(control, distance > 120.0 or speed > 420.0)


func push_up(distance: float) -> void:
	_set_amount(clampf(1.0 - distance / (300.0 if control_open else Ui.H), 0.0, 1.0), control_open)


func push_up_end(distance: float, speed: float) -> void:
	_settle(control_open, not (distance > 90.0 or speed < -380.0))


func close() -> void:
	if any_open():
		_settle(control_open, false)


func close_now() -> void:
	if _motion:
		_motion.kill()
	notice_open = false
	control_open = false
	_notice.visible = false
	_control.visible = false


func refresh() -> void:
	if notice_open:
		_fill_notices()


func _visible_sheet(control: bool) -> bool:
	return (_control if control else _notice).visible


func _sheet() -> TouchArea:
	var node := TouchArea.new()
	node.feedback = TouchArea.Feedback.NONE
	node.visible = false
	add_child(node)
	node.size = Vector2(Ui.W, Ui.H)
	return node


func _set_amount(value: float, control: bool) -> void:
	_amount = value
	if control:
		(_glass.material as ShaderMaterial).set_shader_parameter("amount", value)
		_tiles.modulate.a = clampf(value * 1.6 - 0.4, 0.0, 1.0)
		_tiles.scale = Vector2.ONE * lerpf(0.86, 1.0, value)
	else:
		_notice.position.y = -Ui.H * (1.0 - value)


func _settle(control: bool, open: bool) -> void:
	if _motion:
		_motion.kill()
	if control:
		control_open = open
	else:
		notice_open = open
	_motion = create_tween().set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
	_motion.tween_method(_set_amount.bind(control), _amount, 1.0 if open else 0.0, 0.38)
	if not open:
		_motion.tween_callback(func() -> void: (_control if control else _notice).visible = false)


func _fill_notices() -> void:
	_notice_date.text = StoryClock.date_text()
	_notice_clock.text = StoryClock.clock_text()
	for child in _notice_pan.content.get_children():
		if child != _notice_date and child != _notice_clock:
			child.queue_free()
	var list := Ui.blank(_notice_pan.content, Rect2(12, 214, Ui.W - 24, 10))
	if os.notices.is_empty():
		Ui.label(_notice_pan.content, "새로운 알림 없음", Rect2(0, 230, Ui.W, 30), 17, Color(1, 1, 1, 0.65), 400, HORIZONTAL_ALIGNMENT_CENTER)
	else:
		Ui.label(_notice_pan.content, "알림 센터", Rect2(20, 176, 200, 30), 19, Color.WHITE, 700)
	var tall := NoticeList.stack(list, os.notices, Ui.W - 24, func(notice: Dictionary) -> void:
		close()
		os.open_app(notice["app"], notice))
	_notice_pan.set_extent(230.0 + tall)


func _fill_control() -> void:
	Ui.clear(_tiles)
	var power := Ui.touch(_tiles, Rect2(Ui.W - 62, 58, 40, 40), func() -> void: os.lock_device())
	Ui.symbol(power, "power", Rect2(8, 8, 24, 24))
	var cell := 73.0
	var step := 87.0
	var left := 28.0
	var top := 112.0
	Ui.panel(_tiles, Rect2(left, top, cell + step, cell + step), Color(1, 1, 1, 0.17), 30)
	_dot(Vector2(left + 10, top + 10), "wifi", Ui.BLUE, os.status.wifi_on, func(on: bool) -> void:
		os.status.wifi_on = on
		os.status.queue_redraw())
	_dot(Vector2(left + 84, top + 10), "bluetooth", Ui.BLUE, os.bluetooth_on, func(on: bool) -> void: os.bluetooth_on = on)
	_dot(Vector2(left + 10, top + 84), "location", Color.GRAY, false, func(_on: bool) -> void:
		os.status.announce("location", "위치 서비스 꺼짐"), true)
	_dot(Vector2(left + 84, top + 84), "phone", Ui.GREEN, true, func(_on: bool) -> void:
		os.status.announce("phone", "LTE 연결됨"), true)
	Ui.panel(_tiles, Rect2(left + step * 2, top, cell + step, cell + step), Color(1, 1, 1, 0.17), 30)
	Ui.label(_tiles, "재생 중이 아님", Rect2(left + step * 2, top, cell + step, cell + step), 15, Color(1, 1, 1, 0.7), 500, HORIZONTAL_ALIGNMENT_CENTER)
	var low := top + step * 2
	_tile(Vector2(left, low), "bell_off", os.sound.silent, Ui.RED, os.toggle_silent)
	_tile(Vector2(left + step, low), "torch", os.torch_on, Color("2b6cff"), os.toggle_torch)
	_tile(Vector2(left, low + step), "camera", false, Color.WHITE, func() -> void: _launch("camera"))
	_tile(Vector2(left + step, low + step), "keypad", false, Color.WHITE, func() -> void: _launch("calculator"))
	_slider(Rect2(left + step * 2, low, cell, cell + step), "sun", os.brightness, func(value: float) -> void: os.set_brightness(value))
	_slider(Rect2(left + step * 3, low, cell, cell + step), "speaker", os.sound.volume, func(value: float) -> void: os.sound.volume = value)


func _launch(app_id: String) -> void:
	close()
	os.open_app(app_id)


func _dot(pos: Vector2, icon: String, tint: Color, on: bool, change: Callable, fixed := false) -> void:
	var node := Ui.touch(_tiles, Rect2(pos, Vector2(66, 66)))
	var face := Ui.panel(node, Rect2(0, 0, 66, 66), tint if on else Color(1, 1, 1, 0.18), 33)
	Ui.symbol(face, icon, Rect2(19, 19, 28, 28))
	node.tapped.connect(func() -> void:
		os.sound.key()
		var next := on if fixed else not bool(node.get_meta("on", on))
		node.set_meta("on", next)
		face.add_theme_stylebox_override("panel", Ui.box(tint if next else Color(1, 1, 1, 0.18), 33))
		change.call(next))


func _tile(pos: Vector2, icon: String, on: bool, tint: Color, action: Callable) -> void:
	var node := Ui.touch(_tiles, Rect2(pos, Vector2(73, 73)))
	var paint := func(lit: bool) -> void:
		Ui.clear(node)
		Ui.panel(node, Rect2(0, 0, 73, 73), Color(1, 1, 1, 0.95) if lit else Color(1, 1, 1, 0.17), 37)
		Ui.symbol(node, icon, Rect2(22, 22, 29, 29), tint if lit else Color.WHITE)
	paint.call(on)
	node.tapped.connect(func() -> void:
		os.sound.key()
		var result: Variant = action.call()
		if result is bool:
			paint.call(result))


func _slider(rect: Rect2, icon: String, value: float, change: Callable) -> void:
	var node := LevelSlider.new()
	_tiles.add_child(node)
	node.position = rect.position
	node.size = rect.size
	node.value = value
	node.icon = Ui.symbol(node, icon, Rect2(rect.size.x * 0.5 - 14, rect.size.y - 46, 28, 28))
	node.changed.connect(change)
	node.queue_redraw()
