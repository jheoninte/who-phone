extends Node
## Captures the six store screens from the real phone UI.
## DISPLAY=:1 godot --path . --resolution 1302x2664 res://tools/capture_store.tscn -- --out=/tmp/store-raw

var phone: PhoneShell
var out := "/tmp/store-raw"
var only := ""
var failed := false


func _ready() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):
			out = arg.trim_prefix("--out=")
		if arg.begins_with("--only="):
			only = arg.trim_prefix("--only=")
	IntroScreen.skip = true
	DirAccess.make_dir_recursive_absolute(out)
	AutoSave.folder = "user://store_capture/"
	_wipe(AutoSave.folder)
	DirAccess.make_dir_recursive_absolute(AutoSave.folder)
	if only != "room":
		await _open("addressee")
		await _case_one()
	if only != "addressee":
		await _open("room")
		await _room_choice()
	print("STORE CAPTURE ", "FAILED" if failed else "OK")
	get_tree().quit(1 if failed else 0)


func _case_one() -> void:
	await until("lock wakes", func() -> bool: return phone != null and not phone.lock.asleep)
	await wait(1.0)
	await snap("01_lock")
	await swipe(Vector2(195, 700), Vector2(195, 300), 0.2)
	await wait(0.6)
	await tap_text("긴급")
	await tap_text("의료 정보")
	await wait(0.5)
	await snap("02_medical")
	await tap_text("완료")
	await digits("0308")
	await wait(1.0)
	_need("unlocked", not phone.locked)
	phone.open_app("photos")
	await wait(0.9)
	await tap(Vector2(65, 219))
	await wait(0.8)
	await snap("03_thread")
	await go_home()
	await until("call rings", func() -> bool: return phone.phone_call.visible, 40)
	await wait(0.8)
	await snap("04_call")
	for id in ["door", "police", "light"]:
		EndingRecord.add(id)
	phone.ending.open_record()
	await wait(0.6)
	await snap("06_endings")


func _room_choice() -> void:
	await until("room lock", func() -> bool: return phone != null and not phone.lock.asleep)
	await wait(0.6)
	await swipe(Vector2(195, 740), Vector2(195, 300), 0.2)
	await wait(0.5)
	await digits("1802")
	await wait(1.0)
	_need("room unlocked", not phone.locked)
	await until("wife calls", func() -> bool: return phone.phone_call.visible, 40)
	await tap_text("응답")
	await until("call ends", func() -> bool: return not phone.phone_call.visible, 40)
	await until("wife follow-up", func() -> bool: return phone.run.thread_by_id("wife")["preview"].begins_with("통화 고마워요"), 20)
	phone.open_app("messages", {"thread": "wife"})
	await wait(0.8)
	await say("폰을 보관 중입니다.")
	phone.run.saw_bar = true
	phone.run.saw_612 = true
	phone.run.saw_hidden_photo = true
	phone.run.note_opened = true
	phone.run.call_handled = true
	phone.director.progressed()
	await until("night question", func() -> bool: return phone.run.choice_offered, 40)
	phone.open_app("messages", {"thread": "unknown"})
	await wait(1.0)
	await snap("05_choice")


func _open(id: String) -> void:
	CaseShelf.remember(id)
	var tree := get_tree()
	await tree.process_frame
	var previous := tree.current_scene
	tree.current_scene = null
	if previous != null and previous != self:
		previous.queue_free()
		await tree.process_frame
	await _load(tree.change_scene_to_file.bind("res://scenes/main.tscn"))
	Engine.time_scale = 1.6
	await until("case opens", func() -> bool:
		var scene := get_tree().current_scene
		return scene != null and (scene._phone != null or scene._prologue != null))
	if get_tree().current_scene._prologue != null:
		await tap_scene("건너뛰기")
		await until("prologue ends", func() -> bool: return get_tree().current_scene._phone != null)
	phone = get_tree().current_scene._phone
	await wait(0.6)


func _load(change: Callable) -> void:
	change.call()
	await get_tree().process_frame
	await get_tree().process_frame


func say(text: String) -> void:
	await tap_text(text)
	await until("typed", func() -> bool: return phone.cards["messages"].view._send.visible)
	await tap_node(phone.cards["messages"].view._send)
	await wait(1.4)


func go_home() -> void:
	await swipe(Vector2(195, 838), Vector2(195, 560), 0.12)
	await wait(0.7)


func digits(code: String) -> void:
	for digit in code:
		await tap_text(digit)
		await wait(0.05)


func snap(name: String) -> void:
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	image.save_png("%s/%s.png" % [out, name])
	print("  saved ", name, " ", image.get_width(), "x", image.get_height())


func tap_text(text: String) -> void:
	var label := find_label(phone, text)
	if label == null:
		_need("find " + text, false)
		return
	await tap_node(label)


func tap_node(node: Control) -> void:
	await tap(phone.get_global_transform().affine_inverse() * (node.get_global_transform() * (node.size * 0.5)))


func tap_scene(text: String) -> void:
	var button := _scene_button(get_tree().current_scene, text)
	if button == null:
		_need("find " + text, false)
		return
	var spot := button.get_global_transform() * (button.size * 0.5)
	for down in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = down
		event.position = spot
		get_viewport().push_input(event, true)
		await wait(0.1)


func _scene_button(node: Node, text: String) -> Button:
	if node is Button and node.text == text and node.is_visible_in_tree():
		return node
	for child in node.get_children():
		var found := _scene_button(child, text)
		if found:
			return found
	return null


func find_label(node: Node, text: String) -> Label:
	for i in range(node.get_child_count() - 1, -1, -1):
		var child := node.get_child(i)
		if child is CanvasItem and not child.visible:
			continue
		var found := find_label(child, text)
		if found:
			return found
	if node is Label and node.text == text and node.is_visible_in_tree():
		return node
	return null


func tap(pos: Vector2) -> void:
	_button(pos, true)
	await wait(0.06)
	_button(pos, false)
	await wait(0.25)


func swipe(from: Vector2, to: Vector2, seconds: float) -> void:
	_button(from, true)
	var steps := maxi(int(seconds * 60.0), 4)
	for i in steps:
		await get_tree().process_frame
		var event := InputEventMouseMotion.new()
		event.position = phone.get_global_transform() * from.lerp(to, float(i + 1) / steps)
		event.button_mask = MOUSE_BUTTON_MASK_LEFT
		get_viewport().push_input(event, true)
	_button(to, false)


func _button(pos: Vector2, down: bool) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = down
	event.position = phone.get_global_transform() * pos
	get_viewport().push_input(event, true)


func wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func until(what: String, ready: Callable, limit := 30.0) -> void:
	var left := limit
	while not ready.call() and left > 0.0:
		await wait(0.1)
		left -= 0.1
	_need(what, ready.call())


func _need(what: String, good: bool) -> void:
	print("  ok  " if good else "  FAIL  ", what)
	if not good:
		failed = true


func _wipe(path: String) -> void:
	var dir := DirAccess.open(path)
	if dir == null:
		return
	for file in dir.get_files():
		dir.remove(file)
