class_name CameraApp
extends AppView

const FINDER := Rect2(0, 100, 390, 520)

var _scene: PhotoScene
var _roll: TouchArea
var _blink: Panel
var _torch: Panel
var _time := 0.0


func build() -> void:
	var node := page(Color.BLACK, true)
	var finder := Ui.blank(node, FINDER)
	finder.clip_contents = true
	_scene = PhotoScene.make(finder, CaseFile.current.camera["scene"], Rect2(-24, -32, 438, 584))
	(_scene.material as ShaderMaterial).set_shader_parameter("grain", 0.08)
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
	push(node)
	refresh()


func opened(_what: Dictionary) -> void:
	refresh()


func refresh() -> void:
	_scene.gain = 1.14 if os.torch_on else 0.55
	_torch.add_theme_stylebox_override("panel", Ui.box(Color("ffd60a") if os.torch_on else Color(1, 1, 1, 0.14), 18))
	Ui.clear(_roll)
	PhotoScene.make(_roll, os.run.library().back()["scene"], Rect2(0, 0, 52, 52)).radius = 9.0


func _process(delta: float) -> void:
	if os.front != "camera" or os.locked:
		return
	_time += delta
	_scene.position = Vector2(-24 + sin(_time * 0.9) * 5.0 + sin(_time * 2.3) * 1.6, -32 + cos(_time * 0.7) * 6.0)


func _shoot() -> void:
	os.sound.play("shutter", -4.0)
	Input.vibrate_handheld(20)
	os.run.add_capture()
	os.refresh_app("photos")
	_blink.modulate.a = 1.0
	create_tween().tween_property(_blink, "modulate:a", 0.0, 0.16)
	refresh()
	_roll.pivot_offset = _roll.size * 0.5
	_roll.scale = Vector2.ONE * 1.35
	create_tween().tween_property(_roll, "scale", Vector2.ONE, 0.32).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
