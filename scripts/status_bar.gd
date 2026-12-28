class_name StatusBar
extends Control
## Clock, dynamic island, signal, Wi-Fi and battery. Never takes touches.

const WIFI := preload("res://assets/symbols/wifi.svg")

var ink := Color.WHITE:
	set(value):
		if ink != value:
			ink = value
			queue_redraw()
var show_clock := true:
	set(value):
		if show_clock != value:
			show_clock = value
			queue_redraw()
var wifi_on := true
var low_power := false

var _island: Panel
var _note: Label
var _note_icon: TextureRect
var _pulse: Tween


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	size = Vector2(Ui.W, 54)
	_island = Ui.panel(self, Rect2(Ui.W * 0.5 - 62, 11, 124, 36), Color.BLACK, 18)
	_island.clip_contents = true
	_note_icon = Ui.symbol(_island, "lock", Rect2(12, 8, 20, 20))
	_note = Ui.label(_island, "", Rect2(38, 0, 200, 36), 14, Color.WHITE, 500)
	_note.modulate.a = 0.0
	_note_icon.modulate.a = 0.0
	StoryClock.minute_changed.connect(func(_h: int, _m: int) -> void: queue_redraw())


func announce(icon: String, text: String, tint := Color.WHITE) -> void:
	_note.text = text
	_note.add_theme_color_override("font_color", tint)
	_note_icon.texture = load("res://assets/symbols/%s.svg" % icon)
	var wide := 52.0 + Ui.measure(text, 14, 500).x + 6.0
	if _pulse:
		_pulse.kill()
	_pulse = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_pulse.tween_method(_stretch, 0.0, 1.0, 0.35).set_delay(0.01)
	_pulse.tween_interval(1.3)
	_pulse.set_trans(Tween.TRANS_QUART)
	_pulse.tween_method(_stretch, 1.0, 0.0, 0.35)
	_island.set_meta("wide", maxf(wide, 132.0))


func _stretch(amount: float) -> void:
	var width := lerpf(124.0, _island.get_meta("wide", 132.0), amount)
	_island.size.x = width
	_island.position.x = (Ui.W - width) * 0.5
	_note.modulate.a = clampf(amount * 2.0 - 1.0, 0.0, 1.0)
	_note_icon.modulate.a = _note.modulate.a


func _draw() -> void:
	if show_clock:
		draw_string(Ui.font(600), Vector2(28, 35), StoryClock.clock_text(), HORIZONTAL_ALIGNMENT_CENTER, 76, 17, ink)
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
	var tone := Color("ffd60a") if low_power else (Ui.RED if level <= 20 else ink)
	draw_style_box(Ui.box(tone, 4), Rect2(shell.position, Vector2(maxf(shell.size.x * level / 100.0, 6.0), shell.size.y)))
	var number := Color.WHITE if ink.get_luminance() < 0.5 else Color.BLACK
	draw_string(Ui.font(700), Vector2(337, 33), str(level), HORIZONTAL_ALIGNMENT_CENTER, 26, 11, number)
