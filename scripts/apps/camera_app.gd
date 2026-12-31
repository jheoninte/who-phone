class_name CameraApp
extends AppView

const FINDER := Rect2(0, 100, 390, 520)

var _scene: PhotoScene
var _roll: TouchArea
## The light of the room the finder stands in. Only for cases whose camera has a dark view.
var _room: TouchArea
## The points of light on the wall. Only they waver, not the whole picture.
var _glow: Control
## The light of the phone in the hands of someone outside.
var _phone: Control
var _blink: Panel
var _torch: Panel
var _time := 0.0


func build() -> void:
	var node := page(Color.BLACK, true)
	var finder := Ui.blank(node, FINDER)
	finder.clip_contents = true
	_scene = PhotoScene.make(finder, os.run.camera_view()["scene"], Rect2(-40, -32, 438, 584))
	(_scene.material as ShaderMaterial).set_shader_parameter("grain", 0.08)
	_glow = Ui.blank(_scene, Rect2(0, 0, 1, 1))
	_glow.draw.connect(func() -> void:
		for i in 6:
			_glow.draw_circle(Vector2.ZERO, 30.0 - i * 4.6, Color(0.62, 0.3, 1.0, 0.07))
		for i in 4:
			_glow.draw_circle(Vector2(-3.4 if i % 2 == 0 else 3.4, -3.4 if i < 2 else 3.4), 2.4, Color(0.96, 0.86, 1.0)))
	_phone = Ui.blank(_scene, Rect2(Vector2(245.0 / 510.0, 345.0 / 680.0) * _scene.size, Vector2.ONE))
	_phone.visible = false
	_phone.draw.connect(func() -> void:
		for i in 7:
			_phone.draw_circle(Vector2.ZERO, 34.0 - i * 4.6, Color(0.66, 0.82, 1.0, 0.035)))
	for i in 2:
		Ui.panel(finder, Rect2(130 * (i + 1), 0, 0.7, 520), Color(1, 1, 1, 0.22))
		Ui.panel(finder, Rect2(0, 173.3 * (i + 1), 390, 0.7), Color(1, 1, 1, 0.22))
	_blink = Ui.panel(finder, Rect2(0, 0, 390, 520), Color.BLACK)
	_blink.modulate.a = 0.0
	var light := Ui.touch(node, Rect2(16, 54, 40, 40), func() -> void: os.toggle_torch())
	_torch = Ui.panel(light, Rect2(2, 2, 36, 36), Color(1, 1, 1, 0.14), 18)
	Ui.symbol(_torch, "torch", Rect2(8, 8, 20, 20))
	Ui.label(node, "사진", Rect2(0, 636, Ui.W, 26), 15, Color("ffd60a"), 600, HORIZONTAL_ALIGNMENT_CENTER)
	var shutter := Ui.touch(node, Rect2(Ui.W * 0.5 - 38, 682, 76, 76), _shoot)
	shutter.draw.connect(func() -> void: shutter.draw_arc(Vector2(38, 38), 35, 0, TAU, 64, Color.WHITE, 4, true))
	Ui.panel(shutter, Rect2(8, 8, 60, 60), Color.WHITE, 30)
	_roll = Ui.touch(node, Rect2(26, 694, 52, 52), func() -> void: os.open_app("photos"))
	_room = Ui.touch(node, Rect2(Ui.W - 118, 700, 98, 40), func() -> void:
		if _has_window():
			os.director.look_outside(not os.run.outside_on)
		else:
			os.director.room_light(os.run.room_dark))
	push(node)
	refresh()


func opened(_what: Dictionary) -> void:
	refresh()


func refresh() -> void:
	_scene.kind = os.run.camera_view()["scene"]
	_scene.gain = 1.14 if os.torch_on else (1.35 if os.run.room_dark else 0.72)
	var glow: Vector2 = os.run.camera_view().get("glow", Vector2.ZERO)
	_glow.visible = glow != Vector2.ZERO
	_glow.position = glow * _scene.size
	Ui.clear(_room)
	_room.visible = os.run.has_room_light() or _has_window()
	if _has_window():
		var on: bool = os.run.outside_on
		_scene.gain = 1.14 if os.torch_on else (1.1 if on else 0.72)
		_room.position = Vector2(Ui.W - 124, 700)
		Ui.panel(_room, Rect2(0, 0, 112, 40), Color(1, 1, 1, 0.14) if on else Color("ffd60a"), 20)
		var key := "apps.camera.lookAtCounter" if on else "apps.camera.lookOutsideWindow"
		var label := Ui.label(_room, GamePreferences.ui(key), Rect2(6, 0, 100, 40), 14, Color.WHITE if on else Color.BLACK, 600, HORIZONTAL_ALIGNMENT_CENTER)
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.max_lines_visible = 2
	elif _room.visible:
		Ui.panel(_room, Rect2(0, 0, 98, 40), Color(1, 1, 1, 0.14) if os.run.room_dark else Color("ffd60a"), 20)
		Ui.label(_room, "방 불 켜기" if os.run.room_dark else "방 불 끄기", Rect2(0, 0, 98, 40), 14, Color.WHITE if os.run.room_dark else Color.BLACK, 600, HORIZONTAL_ALIGNMENT_CENTER)
	_torch.add_theme_stylebox_override("panel", Ui.box(Color("ffd60a") if os.torch_on else Color(1, 1, 1, 0.14), 18))
	Ui.clear(_roll)
	PhotoScene.make(_roll, os.run.library().back()["scene"], Rect2(0, 0, 52, 52)).radius = 9.0


## Someone stands behind the glass, and this camera can be turned to it.
func _has_window() -> bool:
	return os.run.get("outside_open") == true and os.run.ending_id == ""


func _process(delta: float) -> void:
	if os.front != "camera" or os.locked:
		return
	_time += delta
	if os.run.room_dark:
		## The points breathe slowly, and flicker once someone is at the door.
		_glow.modulate.a = 0.8 + 0.2 * sin(_time * 2.6) if not os.run.get("at_the_door") else 0.6 + 0.4 * signf(sin(_time * 7.0) + sin(_time * 11.3))
	_phone.visible = os.run.get("outside_on") == true and os.run.outside_time < 16.0
	if _phone.visible:
		## Each word he types changes the light on his face.
		_phone.modulate.a = 0.5 + 0.5 * signf(sin(_time * 5.0) + sin(_time * 8.7))
	_scene.position = Vector2(-40 + sin(_time * 0.9) * 5.0 + sin(_time * 2.3) * 1.6, -32 + cos(_time * 0.7) * 6.0)


func _shoot() -> void:
	os.sound.play("shutter", -4.0)
	os.sound.haptic("hap_double_tick")
	os.run.add_capture()
	os.refresh_app("photos")
	_blink.modulate.a = 1.0
	create_tween().tween_property(_blink, "modulate:a", 0.0, 0.16)
	refresh()
	_roll.pivot_offset = _roll.size * 0.5
	_roll.scale = Vector2.ONE * 1.35
	create_tween().tween_property(_roll, "scale", Vector2.ONE, 0.32).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
