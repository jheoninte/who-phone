extends "res://tools/capture_store.gd"
## Plays the free case for the App Store preview video while Godot's movie writer records it.
## The phone fills the screen as it does on a real device, and each touch leaves a soft dot.
## tools/capture_preview.sh runs the three parts side by side, then tools/compose_preview.py cuts them.
## "MARK name frame" lines in each log tell it where the scenes start.

const FPS := 30.0

var part := "lock"
var _dots: CanvasLayer
var _talk_frame := -1


func _ready() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--part="):
			part = arg.trim_prefix("--part=")
	# The movie writer takes its size from the project, so the script asks for 886x1920 there and the UI keeps its own units.
	get_window().content_scale_size = Vector2i(390, 844)
	IntroScreen.skip = true
	OS.low_processor_usage_mode = false
	_dots = CanvasLayer.new()
	_dots.layer = 100
	add_child(_dots)
	AutoSave.folder = "user://preview_capture_%s/" % part
	_wipe(AutoSave.folder)
	DirAccess.make_dir_recursive_absolute(AutoSave.folder)
	_rush(true)
	await _open("addressee")
	match part:
		"lock":
			await _lock()
		"call":
			await _call()
		"question":
			await _question()
	print("PREVIEW CAPTURE ", "FAILED" if failed else "OK")
	get_tree().quit(1 if failed else 0)


func _process(_delta: float) -> void:
	if phone == null or not is_instance_valid(phone):
		return
	_fill()
	# The call timer reads the real clock, which runs apart from the recorded one.
	if phone.phone_call._talking:
		if _talk_frame < 0:
			_talk_frame = Engine.get_process_frames()
		phone.phone_call._started = Time.get_ticks_msec() - int((Engine.get_process_frames() - _talk_frame) * 1000.0 / FPS)
	else:
		_talk_frame = -1


## The same full-screen layout main.gd uses on a touch screen, which a desktop does not report.
func _fill() -> void:
	var main := get_tree().current_scene
	var room := get_viewport().get_visible_rect().size
	var zoom := maxf(room.x / Ui.W, room.y / Ui.H)
	main._body.scale = Vector2.ONE * zoom
	main._body.position = (room - Vector2(Ui.W, Ui.H) * zoom) * 0.5
	for child in main._body.get_children():
		if child != phone:
			child.visible = false


func _lock() -> void:
	_rush(false)
	await until("lock wakes", func() -> bool: return not phone.lock.asleep)
	mark("wake")
	await wait(3.4)
	await swipe(Vector2(195, 700), Vector2(195, 330), 0.4)
	await wait(0.6)
	await tap_text("긴급")
	await wait(0.4)
	await tap_text("의료 정보")
	mark("medical")
	await wait(3.8)


func _call() -> void:
	await _unlock()
	_set_minute(18)
	_rush(false)
	mark("home")
	await wait(0.6)
	await tap(Vector2(149, 773))
	await wait(0.9)
	await tap_text("알 수 없음")
	await wait(1.3)
	await tap(Vector2(100, 300))
	mark("photo")
	await wait(1.3)
	await swipe(Vector2(70, 400), Vector2(330, 400), 0.25)
	await wait(0.6)
	_need("door photo", phone.run.saw_entrance)
	await until("call rings", func() -> bool: return phone.phone_call.visible, 40)
	mark("ring")
	await wait(2.4)
	await tap_text("응답")
	mark("answer")
	await until("third line", func() -> bool: return phone.phone_call._caption.text.begins_with("문 앞에"), 20)
	mark("line3")
	await wait(3.0)


## Skips ahead to the night's question, the way capture_store.gd reaches its choice screen.
func _question() -> void:
	await _unlock()
	_set_minute(41)
	phone.run.call_handled = true
	phone.run.mail_opened = true
	phone.run.ended = true
	phone.run.final_sent = true
	phone.open_app("messages", {"thread": "unknown"})
	await wait(1.5)
	_rush(false)
	await wait(0.5)
	mark("before")
	await wait(0.6)
	phone.show_typing("unknown", true)
	await wait(1.2)
	phone.director._offer_choice()
	mark("question")
	await wait(2.6)
	await tap_text("경찰에 알릴게요.")
	mark("choose")
	await until("typed", func() -> bool: return phone.cards["messages"].view._send.visible)
	mark("typed")
	await wait(1.8)


## Each part starts the night over, so the clock is moved on to keep the cut in order.
func _set_minute(minute: int) -> void:
	StoryClock.minute = minute - 1
	StoryClock._accum = 0.0
	StoryClock.advance()


func _unlock() -> void:
	await until("lock wakes", func() -> bool: return not phone.lock.asleep)
	phone.lock.ask_passcode({})
	await wait(0.6)
	await digits("0308")
	await wait(0.9)
	_need("unlocked", not phone.locked)


## Runs unused stretches faster and leaves them undrawn, since large frames are slow without a GPU.
func _rush(on: bool) -> void:
	RenderingServer.render_loop_enabled = not on
	Engine.time_scale = 3.0 if on else 1.0


func mark(name: String) -> void:
	print("MARK ", name, " ", Engine.get_process_frames())


func swipe(from: Vector2, to: Vector2, seconds: float) -> void:
	_button(from, true)
	var steps := maxi(int(seconds * FPS), 4)
	for i in steps:
		await get_tree().process_frame
		var event := InputEventMouseMotion.new()
		var spot := from.lerp(to, float(i + 1) / steps)
		event.position = phone.get_global_transform() * spot
		event.button_mask = MOUSE_BUTTON_MASK_LEFT
		get_viewport().push_input(event, true)
		_dot(spot, 0.18)
	_button(to, false)


func _button(pos: Vector2, down: bool) -> void:
	super(pos, down)
	if down:
		_dot(pos, 0.45)


func _dot(pos: Vector2, seconds: float) -> void:
	var dot := Panel.new()
	var style := Ui.box(Color(0.62, 0.66, 0.74, 0.5), 22)
	style.border_color = Color(1, 1, 1, 0.75)
	style.set_border_width_all(2)
	dot.add_theme_stylebox_override("panel", style)
	dot.size = Vector2(44, 44)
	dot.pivot_offset = dot.size * 0.5
	dot.position = phone.get_global_transform() * pos - dot.size * 0.5
	dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dots.add_child(dot)
	var fade := create_tween()
	fade.tween_property(dot, "modulate:a", 0.0, seconds)
	fade.tween_callback(dot.queue_free)
