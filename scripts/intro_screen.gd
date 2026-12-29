class_name IntroScreen
extends Control
## A short film on a cold start. A tap skips it. Tests set skip so the case list stays first.

signal finished

static var seen := false
static var skip := false

var _player: VideoStreamPlayer
var _done := false


static func wanted() -> bool:
	return not seen and not skip


func _ready() -> void:
	seen = true
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var back := ColorRect.new()
	back.color = Color(0.03, 0.035, 0.047)
	back.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(back)
	_player = VideoStreamPlayer.new()
	_player.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_player.expand = true
	_player.position = Vector2.ZERO
	_player.size = size
	_player.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var stream := load("res://assets/intro.ogv")
	if stream is VideoStream:
		_player.stream = stream
		add_child(_player)
		_player.finished.connect(_finish)
		_player.play()
	else:
		_finish()
	var skip_button := Button.new()
	skip_button.text = "건너뛰기"
	skip_button.add_theme_font_override("font", Ui.font(600))
	skip_button.add_theme_font_size_override("font_size", 14)
	skip_button.add_theme_color_override("font_color", Color(1, 1, 1, 0.86))
	skip_button.add_theme_stylebox_override("normal", Ui.box(Color(0.08, 0.09, 0.12, 0.78), 14))
	skip_button.add_theme_stylebox_override("hover", Ui.box(Color(0.12, 0.12, 0.14, 0.7), 14))
	skip_button.add_theme_stylebox_override("pressed", Ui.box(Color(0.02, 0.02, 0.03, 0.7), 14))
	skip_button.add_theme_stylebox_override("focus", Ui.box(Color.TRANSPARENT, 14))
	skip_button.position = Vector2(16, 18)
	skip_button.size = Vector2(88, 32)
	skip_button.pressed.connect(_finish)
	add_child(skip_button)
	resized.connect(_place_skip.bind(skip_button))
	_place_skip(skip_button)


func _place_skip(skip_button: Button) -> void:
	if _player:
		_player.position = Vector2.ZERO
		_player.size = size
	skip_button.position = Vector2(size.x - 108, 18)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_finish()


func _finish() -> void:
	if _done:
		return
	_done = true
	if _player:
		_player.stop()
	finished.emit()
