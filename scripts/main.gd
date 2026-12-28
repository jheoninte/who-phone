extends Control
## Desk and phone body. On a real phone screen the body disappears and the OS fills the display.

const BODY := Color("050506")

var _phone: PhoneShell
var _body: Control


func _ready() -> void:
	set_anchors_preset(PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_body = Ui.blank(self, Rect2(0, 0, Ui.W, Ui.H))
	_side_key(Rect2(Ui.W + 11, 236, 5, 92), func() -> void: _phone.side_button())
	_side_key(Rect2(-16, 214, 5, 56), func() -> void: _phone.nudge_volume(0.1))
	_side_key(Rect2(-16, 282, 5, 56), func() -> void: _phone.nudge_volume(-0.1))
	_side_key(Rect2(-16, 156, 5, 30), func() -> void: _phone.toggle_silent())
	Ui.panel(_body, Rect2(-14, -14, Ui.W + 28, Ui.H + 28), Color("4a4d55"), 68)
	Ui.panel(_body, Rect2(-12, -12, Ui.W + 24, Ui.H + 24), BODY, 66)
	_phone = PhoneShell.new()
	_body.add_child(_phone)
	for i in 4:
		var spot := Vector2(-2 if i % 2 == 0 else Ui.W - 54, -2 if i < 2 else Ui.H - 54)
		var corner := Ui.symbol(_body, "corner", Rect2(spot, Vector2(56, 56)))
		corner.name = "Corner%d" % i
		corner.flip_h = i % 2 == 1
		corner.flip_v = i >= 2
	_fit()
	resized.connect(_fit)


func _fit() -> void:
	var room := get_viewport_rect().size
	var full := room.x / room.y < 0.62 and DisplayServer.is_touchscreen_available()
	var edge := 0.0 if full else 22.0
	var zoom := minf(room.x / (Ui.W + edge * 2.0), room.y / (Ui.H + edge * 2.0))
	_body.scale = Vector2.ONE * zoom
	_body.position = (room - Vector2(Ui.W, Ui.H) * zoom) * 0.5
	for child in _body.get_children():
		if child != _phone:
			child.visible = not full


func _side_key(rect: Rect2, action: Callable) -> void:
	var key := Ui.panel(_body, rect, Color("5c6069"), 2)
	key.mouse_filter = Control.MOUSE_FILTER_STOP
	var reach := Control.new()
	reach.position = Vector2(-10, 0)
	reach.size = rect.size + Vector2(20, 0)
	reach.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	key.add_child(reach)
	reach.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			action.call()
			key.modulate = Color(0.6, 0.6, 0.6)
			create_tween().tween_property(key, "modulate", Color.WHITE, 0.2))
