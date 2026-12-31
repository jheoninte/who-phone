class_name StatusBar
extends Control
## Clock, signal, Wi-Fi and battery. Never takes touches.

const WIFI := preload("res://assets/symbols/wifi.svg")
const HEART := preload("res://assets/symbols/heart.svg")

var watch_bpm := 0:
	set(value):
		if watch_bpm != value:
			watch_bpm = value
			queue_redraw()

var ink := Color.WHITE:
	set(value):
		if ink != value:
			ink = value
			_paint_note()
			queue_redraw()
var show_clock := true:
	set(value):
		if show_clock != value:
			show_clock = value
			queue_redraw()
var android_theme := false
var _notice_states := Vector3i.ZERO
var wifi_on := true
var low_power := false

var _note: Label
var _note_icon: TextureRect
var _note_tint := Color.WHITE
var _pulse: Tween


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	size = Vector2(Ui.W, 54)
	_note_icon = Ui.symbol(self, "lock", Rect2(Ui.W * 0.5 - 78, 17, 20, 20))
	_note = Ui.label(self, "", Rect2(Ui.W * 0.5 - 54, 11, 150, 36), 14, Color.WHITE, 500, HORIZONTAL_ALIGNMENT_CENTER)
	_note.modulate.a = 0.0
	_note_icon.modulate.a = 0.0
	StoryClock.minute_changed.connect(func(_h: int, _m: int) -> void: queue_redraw())
	StoryClock.charging_changed.connect(func(_on: bool) -> void: queue_redraw())


func announce(icon: String, text: String, tint := Color.WHITE) -> void:
	_note.text = text
	_note_tint = tint
	_note_icon.texture = load("res://assets/symbols/%s.svg" % icon)
	var text_width := Ui.measure(text, 14, 500).x
	var span := 24.0 + text_width
	_note_icon.position.x = (Ui.W - span) * 0.5
	_note.position.x = _note_icon.position.x + 24.0
	_note.size.x = text_width + 4.0
	_paint_note()
	if _pulse:
		_pulse.kill()
	_pulse = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_pulse.tween_method(_fade_note, 0.0, 1.0, 0.22)
	_pulse.tween_interval(1.3)
	_pulse.tween_method(_fade_note, 1.0, 0.0, 0.28)


func _fade_note(amount: float) -> void:
	if watch_bpm > 0:
		queue_redraw()
	_note.modulate.a = amount
	_note_icon.modulate.a = amount


func _paint_note() -> void:
	var tone := ink if _note_tint == Color.WHITE else _note_tint
	_note.add_theme_color_override("font_color", tone)
	_note_icon.modulate = Color(tone, _note_icon.modulate.a)


func set_notice_states(messages: bool, missed: bool, mail: bool) -> void:
	var next := Vector3i(int(messages), int(missed), int(mail))
	if next != _notice_states:
		_notice_states = next
		queue_redraw()


func _draw_notice_icons(left: float) -> void:
	for i in 3:
		if not _notice_states[i]:
			continue
		var at := Vector2(left, 23)
		match i:
			0:
				draw_style_box(Ui.box(ink, 3), Rect2(at, Vector2(12, 9)))
				draw_colored_polygon(PackedVector2Array([at + Vector2(2, 8), at + Vector2(2, 12), at + Vector2(6, 8)]), ink)
			1:
				draw_texture_rect(preload("res://assets/symbols/missed.svg"), Rect2(at - Vector2(1, 1), Vector2(14, 14)), false, ink)
			2:
				draw_rect(Rect2(at, Vector2(12, 10)), ink, false, 1.3)
				draw_polyline(PackedVector2Array([at + Vector2(1, 1), at + Vector2(6, 5), at + Vector2(11, 1)]), ink, 1.2, true)
		left += 18


func _draw() -> void:
	if show_clock:
		draw_string(Ui.font(600), Vector2(24, 35) if android_theme else Vector2(28, 35), StoryClock.clock_text(), HORIZONTAL_ALIGNMENT_LEFT if android_theme else HORIZONTAL_ALIGNMENT_CENTER, 76, 17, ink)
	if android_theme:
		_draw_notice_icons(83.0 if show_clock else 24.0)
	if watch_bpm > 0 and show_clock and is_instance_valid(_note) and _note.modulate.a < 0.05:
		draw_texture_rect(HEART, Rect2(111, 22, 14, 14), false, ink)
		draw_string(Ui.font(600), Vector2(129, 34), str(watch_bpm), HORIZONTAL_ALIGNMENT_LEFT, -1, 13, ink)
	for i in 4:
		var tall := 5.0 + i * 2.4
		draw_style_box(Ui.box(ink if i < 3 else Color(ink, 0.32), 1), Rect2(292 + i * 4.9, 35 - tall, 3.4, tall))
	if wifi_on:
		draw_texture_rect(WIFI, Rect2(313, 18, 20, 20), false, ink)
	else:
		draw_string(Ui.font(600), Vector2(313, 34), "LTE", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, ink)
	var level := StoryClock.battery
	var shell := Rect2(337, 22, 26, 13.5)
	draw_style_box(Ui.box(Color(ink, 0.5), 4), shell)
	draw_style_box(Ui.box(Color(ink, 0.36), 1), Rect2(364, 26, 1.8, 5))
	var fed := StoryClock.charging()
	var tone := Ui.GREEN if fed else Color("ffd60a") if low_power else (Ui.RED if level <= 20 else ink)
	draw_style_box(Ui.box(tone, 4), Rect2(shell.position, Vector2(maxf(shell.size.x * level / 100.0, 6.0), shell.size.y)))
	var number := Color.WHITE if ink.get_luminance() < 0.5 else Color.BLACK
	draw_string(Ui.font(700), Vector2(337, 33), str(level), HORIZONTAL_ALIGNMENT_CENTER, 20 if fed else 26, 10 if fed and level > 99 else 11, number)
	if fed:
		draw_colored_polygon(ChargePop.bolt(Rect2(354, 24, 6.5, 9.5)), number)
