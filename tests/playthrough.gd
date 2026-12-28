extends Node
## Plays the whole story with real pointer events and fails on the first missing step.
## godot --path . res://tests/playthrough.tscn -- [--shots=/dir] [--fast=6] [--only=edges|tour|switcher|endings|album|sender|saves|rewind]

var phone: PhoneShell
var shots := ""
var shot_count := 0
var fast := 1.0
var only := ""
var failed := false
var finished := false


func _ready() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--shots="):
			shots = arg.trim_prefix("--shots=")
		if arg.begins_with("--fast="):
			fast = float(arg.trim_prefix("--fast="))
		if arg.begins_with("--only="):
			only = arg.trim_prefix("--only=")
	AutoSave.path = "user://playthrough.save"
	AutoSave.erase()
	EndingRecord.path = "user://playthrough_endings.save"
	DirAccess.remove_absolute(EndingRecord.path)
	var tree := get_tree()
	await tree.process_frame
	tree.current_scene = null
	await load_game(tree.change_scene_to_file.bind("res://scenes/main.tscn"))
	Engine.time_scale = fast
	if only != "":
		await call(only)
	else:
		await story()
	failed = failed or not finished
	get_tree().call_group("autosave", "stop")
	DirAccess.remove_absolute(AutoSave.path)
	DirAccess.remove_absolute(EndingRecord.path)
	print("PLAYTHROUGH ", "FAILED" if failed else "OK")
	get_tree().quit(1 if failed else 0)


## The runner sits beside the game, so the game's own restart button can reload its scene.
func load_game(start: Callable) -> void:
	var old := get_tree().current_scene
	await start.call()
	while get_tree().current_scene == null or get_tree().current_scene == old:
		await get_tree().process_frame
	await get_tree().process_frame
	phone = get_tree().current_scene._phone


func story() -> void:
	await snap("lock_dim")
	await until("first contact arrives", func() -> bool: return not phone.lock.asleep)
	await wait(1.0)
	await snap("lock_awake")
	await swipe(Vector2(195, 700), Vector2(195, 560), 0.25, false)
	await snap("lock_half_lift")
	await swipe(Vector2(195, 560), Vector2(195, 300), 0.15)
	await wait(0.6)
	await snap("passcode")
	await digits("1111")
	await wait(0.9)
	check("wrong code keeps it locked", phone.locked)
	await tap_text("긴급")
	await snap("emergency")
	await tap_text("의료 정보")
	await wait(0.4)
	await snap("medical")
	await tap_text("완료")
	await digits("0308")
	await wait(1.0)
	check("unlocked", not phone.locked)
	await snap("home")
	await swipe(Vector2(300, 500), Vector2(60, 500), 0.2)
	await wait(0.8)
	await snap("home_page2")
	await swipe(Vector2(60, 500), Vector2(330, 500), 0.2)
	await wait(0.8)
	await tap(Vector2(57, 773))
	await wait(0.8)
	await snap("phone_recents")
	await until("call rings", func() -> bool: return phone.phone_call.visible)
	await wait(0.8)
	await snap("incoming")
	await tap_text("응답")
	await wait(2.6)
	await snap("in_call")
	await until("call ends", func() -> bool: return not phone.phone_call.visible, 40)
	await until("follow-up", banner_up)
	await wait(0.7)
	await snap("banner")
	await tap(Vector2(195, 90))
	await wait(0.9)
	check("banner opens the thread", phone.is_reading("yunjae"))
	await snap("thread")
	await tap_text("누구세요?")
	await wait(0.4)
	await snap("keyboard")
	await until("reply typed", func() -> bool: return phone.cards["messages"].view._send.visible)
	await wait(0.2)
	await tap_node(phone.cards["messages"].view._send)
	await wait(1.6)
	await snap("typing")
	await until("answered", func() -> bool: return phone.run.thread_by_id("yunjae")["messages"].back()["from"] == "them")
	await wait(0.8)
	await snap("answered")
	await edge_back()
	await wait(0.6)
	await snap("thread_list")
	await tap_text("알 수 없음")
	await wait(0.8)
	await snap("received_photos")
	await tap(Vector2(100, 330))
	await wait(0.8)
	await snap("viewer")
	if not phone.run.saw_entrance:
		await swipe(Vector2(60, 400), Vector2(320, 400), 0.15)
		await wait(0.9)
	await snap("viewer_entrance")
	check("door photo seen", phone.run.saw_entrance)
	check("a message under the open photo is not marked read", not phone.is_reading("unknown"))
	await until("final message", banner_up)
	await wait(0.8)
	await tap(Vector2(195, 90))
	await wait(1.0)
	check("final thread open", phone.is_reading("unknown"))
	await snap("final")
	await edge_back()
	await until("night card", func() -> bool: return phone.ending.visible)
	await wait(6.0)
	await snap("night_card")
	await tap_text("계속 보기")
	await wait(1.2)
	await go_home()
	await tap_text("지도")
	await wait(0.8)
	await snap("map")
	await swipe(Vector2(250, 300), Vector2(120, 200), 0.2)
	await tap_text("성미산로 맞은편")
	await wait(0.8)
	await snap("map_place")
	await tap_text("×")
	await go_home()
	await tap(Vector2(27 + 184 + 30, 773))
	await wait(0.8)
	await snap("mail")
	await tap_text("이 주소의 거주자에게")
	await wait(0.7)
	await snap("mail_locked")
	await digits("0109")
	await wait(1.0)
	check("letter open", phone.run.mail_opened)
	await snap("mail_open")
	await go_home()
	await until("choice", banner_up)
	await reply_unknown("불은 켜 둘게요.", "choice")
	await until("light ending", func() -> bool: return phone.ending.visible, 40)
	await wait(6.0)
	await snap("light_ending")
	await tap_text("다음 날 아침")
	await wait(3.4)
	await snap("morning_lock")
	check("locked again", phone.locked)
	await swipe(Vector2(195, 740), Vector2(195, 300), 0.2)
	await wait(0.5)
	await digits("0308")
	await wait(1.0)
	await tap_text("사진")
	await wait(0.8)
	await phone_open_last_photo()
	await wait(0.8)
	await snap("morning_photo")
	check("morning photo seen", phone.run.morning_photo_seen)
	await go_home()
	await tap(Vector2(27 + 184 + 30, 773))
	await wait(0.8)
	await tap_text("아침에")
	await wait(0.6)
	await go_home()
	await tap_text("클라우드")
	await wait(0.8)
	await snap("cloud")
	await tap_text("삭제된 사진")
	await wait(0.6)
	await digits("1225")
	await wait(1.0)
	await snap("cloud_open")
	check("vault open", phone.run.cloud_opened)
	await until("morning question", banner_up)
	await reply_unknown("들어갔다는 기록을 봤어요.", "morning_choice")
	await until("next day card", func() -> bool: return phone.ending.visible, 40)
	await wait(5.0)
	await snap("next_day")
	finished = true


## Paths the main story skips.
func edges() -> void:
	await until("first contact arrives", func() -> bool: return not phone.lock.asleep)
	await wait(0.6)
	await tap_text("서윤아 전화 좀 받아. 집 앞이야?")
	await wait(0.6)
	await digits("0308")
	await wait(1.0)
	check("notification opens its thread after unlocking", phone.is_reading("yunjae"))
	phone.side_button()
	check("locked", phone.locked)
	await until("call rings while locked", func() -> bool: return phone.phone_call.visible)
	await tap_text("거절")
	await until("decline follow-up", func() -> bool: return phone.run.thread_by_id("yunjae")["preview"].begins_with("왜 안 받아"))
	check("missed call logged", phone.run.calls[0]["kind"] == "부재중")
	await swipe(Vector2(195, 740), Vector2(195, 300), 0.2)
	await wait(0.5)
	await digits("0308")
	await wait(1.0)
	check("returns to the open app", phone.front == "messages")
	await tap_text("지금 받을게요.")
	await wait(0.2)
	await go_home()
	check("unsent draft is not a reply", phone.run.replied.is_empty())
	phone.open_app("messages")
	await wait(0.6)
	await until("draft kept", func() -> bool: return phone.cards["messages"].view._send.visible)
	await tap_node(phone.cards["messages"].view._send)
	await wait(0.4)
	await go_home()
	await until("answer arrives as a banner", banner_up)
	await tap_text("메모")
	await wait(0.7)
	await tap_text("잠긴 메모")
	await wait(0.6)
	await digits("0308")
	await wait(0.6)
	check("note opened", phone.run.note_opened)
	await until("final message", func() -> bool: return phone.run.final_sent)
	await wait(0.8)
	await tap(Vector2(195, 90))
	await wait(0.8)
	await go_home()
	check("night card after leaving by the home gesture", phone.ending.visible)
	await wait(5.0)
	await tap_text("계속 보기")
	await wait(0.8)
	phone.open_app("photos")
	await wait(0.6)
	await tap_text("최근 삭제된 항목")
	await wait(0.6)
	await digits("0308")
	await wait(0.6)
	await tap(Vector2(65, 220))
	await wait(0.8)
	check("deleted photo seen", phone.run.deleted_seen)
	await snap("deleted_photo")
	await tap(Vector2(195, 400))
	await wait(0.5)
	await tap(Vector2(195, 380))
	await tap(Vector2(195, 380))
	await wait(0.6)
	await snap("zoomed")
	await go_home()
	phone.open_app("mail")
	await wait(0.6)
	await tap_text("이 주소의 거주자에게")
	await wait(0.5)
	await digits("0109")
	await until("choice", banner_up)
	await reply_unknown("경찰에 알릴게요.", "police")
	await until("police ending", func() -> bool: return phone.ending.visible)
	await wait(6.0)
	await snap("police_ending")
	check("clock moved", StoryClock.minute != 17 or StoryClock.hour != 23)
	finished = true
	StoryClock.reset()
	check("restart rewinds the clock", StoryClock.hour == 23 and StoryClock.minute == 17 and StoryClock.battery == 46)


func tour() -> void:
	phone.director._call_armed = true
	phone.lock.wake()
	phone.lock.ask_passcode({})
	await wait(0.6)
	await digits("0308")
	await wait(1.0)
	for id in ["settings", "notes", "camera", "weather", "calculator", "map", "photos"]:
		phone.open_app(id)
		await wait(0.9)
		await snap("app_" + id)
		phone.go_home()
		await wait(0.2)
		await snap("closing_" + id)
		await wait(0.5)
	phone.open_app("notes")
	await wait(0.7)
	await swipe(Vector2(195, 838), Vector2(205, 560), 0.4, false)
	await snap("home_drag")
	await wait(0.3)
	release(Vector2(205, 560))
	await wait(0.8)
	await snap("switcher")
	await swipe(Vector2(195, 400), Vector2(195, 120), 0.12)
	await wait(0.7)
	await snap("switcher_after_close")
	await swipe(Vector2(195, 838), Vector2(195, 640), 0.1)
	await wait(0.6)
	await swipe(Vector2(340, 10), Vector2(340, 130), 0.2, false)
	await snap("control_half")
	await swipe(Vector2(340, 130), Vector2(340, 400), 0.2)
	await wait(0.6)
	await snap("control")
	await swipe(Vector2(195, 700), Vector2(195, 400), 0.15)
	await wait(0.6)
	await swipe(Vector2(80, 10), Vector2(80, 500), 0.2)
	await wait(0.6)
	await snap("notices")
	await swipe(Vector2(195, 835), Vector2(195, 400), 0.15)
	await wait(0.6)
	phone.side_button()
	await wait(0.6)
	check("side button locks", phone.locked)
	await snap("locked_again")
	finished = true


func banner_up() -> bool:
	return phone._banner != null and is_instance_valid(phone._banner)


func reply_unknown(text: String, name: String) -> void:
	await wait(0.8)
	await tap(Vector2(195, 90))
	await wait(1.0)
	check(name + " thread open", phone.is_reading("unknown"))
	var pan: Pan = phone.cards["messages"].view._thread_pan
	check(name + " question is in view", pan.offset >= pan.limit() - 2.0)
	await snap(name)
	await tap_text(text)
	await until("typed", func() -> bool: return phone.cards["messages"].view._send.visible)
	await tap_node(phone.cards["messages"].view._send)


func phone_open_last_photo() -> void:
	var library := phone.run.library()
	var index := library.size() - 1
	await tap(Vector2(65 + (index % 3) * 131, 154 + 65 + (index / 3) * 131))


func go_home() -> void:
	await swipe(Vector2(195, 838), Vector2(195, 560), 0.12)
	await wait(0.8)
	check("home", phone.front == "")


func edge_back() -> void:
	await swipe(Vector2(6, 420), Vector2(300, 430), 0.16)


func digits(code: String) -> void:
	for digit in code:
		await tap_text(digit)
		await wait(0.05)


func wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func until(what: String, ready: Callable, limit := 30.0) -> void:
	var left := limit
	while not ready.call() and left > 0.0:
		await wait(0.1)
		left -= 0.1
	check(what, ready.call())


func check(what: String, good: bool) -> void:
	print("  ok  " if good else "  FAIL  ", what)
	if not good:
		failed = true
		await snap("fail_" + what.replace(" ", "_"))


func tap_text(text: String) -> void:
	var label := find_label(phone, text)
	if label == null:
		check("find '%s'" % text, false)
		return
	await tap_node(label)


func tap_node(node: Control) -> void:
	await tap(phone.get_global_transform().affine_inverse() * (node.get_global_transform() * (node.size * 0.5)))


## Topmost visible label whose centre is really reachable.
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
	press(pos)
	await wait(0.06)
	release(pos)
	await wait(0.25)


func swipe(from: Vector2, to: Vector2, seconds: float, let_go := true) -> void:
	if phone._mode == PhoneShell.Mode.IDLE:
		press(from)
	var steps := maxi(int(seconds * 60.0), 4)
	for i in steps:
		await get_tree().process_frame
		_motion(from.lerp(to, float(i + 1) / steps))
	if let_go:
		release(to)


func press(pos: Vector2) -> void:
	_button(pos, true)


func release(pos: Vector2) -> void:
	_button(pos, false)


func _button(pos: Vector2, down: bool) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = down
	event.position = phone.get_global_transform() * pos
	get_viewport().push_input(event, true)


func _motion(pos: Vector2) -> void:
	var event := InputEventMouseMotion.new()
	event.position = phone.get_global_transform() * pos
	event.button_mask = MOUSE_BUTTON_MASK_LEFT
	get_viewport().push_input(event, true)


func snap(name: String) -> void:
	if shots == "":
		return
	await RenderingServer.frame_post_draw
	shot_count += 1
	get_viewport().get_texture().get_image().save_png("%s/%02d_%s.png" % [shots, shot_count, name])


## Leaving the switcher by its backdrop, and the home gesture held for a moment.
func switcher() -> void:
	phone.director._call_armed = true
	phone.lock.wake()
	phone.lock.ask_passcode({})
	await wait(0.6)
	await digits("0308")
	await wait(1.0)
	await tap_text("사진")
	await wait(0.8)
	await tap(Vector2(65, 350))
	await wait(0.8)
	await swipe(Vector2(195, 838), Vector2(195, 560), 0.3, false)
	await wait(0.8)
	release(Vector2(195, 560))
	await wait(0.8)
	check("held gesture opens the switcher", phone.switching)
	await tap(Vector2(149, 773))
	await wait(0.8)
	check("backdrop goes home", phone.front == "" and not phone.switching)
	await tap(Vector2(149, 773))
	await wait(0.8)
	check("home icons still answer", phone.front == "messages")
	await swipe(Vector2(195, 838), Vector2(195, 560), 0.25)
	await wait(0.8)
	check("an unhurried swipe goes home, not to the switcher", phone.front == "" and not phone.switching)
	finished = true


## The endings the other runs do not reach, and the real restart button. Starts from a prepared case.
func endings() -> void:
	for want in [["문을 열게요.", "door", false], ["문을 열게요.", "open", true], ["불은 그대로 둘게요.", "stay", true]]:
		phone.director._call_armed = true
		phone.lock.wake()
		phone.lock.ask_passcode({})
		await wait(0.6)
		await digits("0308")
		await wait(1.0)
		phone.run.ended = true
		phone.run.mail_opened = true
		if want[2]:
			phone.run.choose_ending("light")
			phone.run.offer_morning()
			phone.director.message("unknown", CaseRuntime.MORNING_QUESTION)
		else:
			phone.director.check_choice()
		await until("question", func() -> bool: return banner_up() and phone.run.thread_by_id("unknown")["replies"].size() == 3)
		await reply_unknown(want[0], want[1])
		await until(want[1] + " ending", func() -> bool: return phone.ending.visible)
		await wait(6.5)
		await snap(want[1] + "_ending")
		var card := CaseData.morning_ending(want[1]) if want[2] else CaseData.ending(want[1])
		check(want[1] + " card shown", find_label(phone.ending, card["title"]) != null)
		StoryClock.hour = 1
		await tap_text("다른 결말 보기")
		await wait(0.4)
		await tap_text("처음부터 다시")
		await wait(0.4)
		await load_game(tap_text.bind("처음부터"))
		check("restart rewinds everything", StoryClock.hour == 23 and phone.locked and not phone.run.ended)
	finished = true


## Every photo in the viewer, plus the screens that show the wallpaper or the camera.
func album() -> void:
	phone.director._call_armed = true
	phone.lock.wake()
	await wait(1.0)
	await snap("lock")
	phone.lock.ask_passcode({})
	await wait(0.8)
	await snap("passcode")
	await digits("0308")
	await wait(1.6)
	await snap("home")
	phone.run.morning = true
	phone.open_app("photos")
	await wait(0.9)
	await snap("grid")
	await tap(Vector2(65, 154 + 65))
	await wait(0.9)
	for photo in phone.run.library():
		check("photo loads: " + photo["scene"], find_label(phone, photo["caption"]) != null or photo["scene"] == "paper")
		await snap("photo_" + photo["scene"])
		await swipe(Vector2(320, 400), Vector2(60, 400), 0.15)
		await wait(0.9)
	await go_home()
	check("received photos are not in the library", not phone.run.library().any(func(photo: Dictionary) -> bool: return photo["scene"] in ["door", "cable"]))
	phone.open_app("camera")
	await wait(1.0)
	await snap("camera")
	phone.toggle_torch()
	await wait(0.6)
	await snap("camera_torch")
	finished = true


## The two photos taken by someone else: view both, ask who took them, and get the longer ending.
func sender() -> void:
	phone.director._call_armed = true
	await until("first contact arrives", func() -> bool: return not phone.lock.asleep)
	await wait(0.8)
	await snap("lock")
	phone.lock.ask_passcode({"app": "messages", "thread": "unknown"})
	await wait(0.6)
	await digits("0308")
	await wait(1.4)
	await snap("thread")
	check("no question before the photos are seen", find_label(phone, "사진은 누가 찍었어요?") == null)
	await tap(Vector2(100, 330))
	await wait(0.8)
	await snap("cable")
	check("cable photo opened first", phone.run.saw_cable and not phone.run.saw_entrance)
	await swipe(Vector2(60, 400), Vector2(320, 400), 0.15)
	await wait(0.9)
	await snap("door")
	await tap_text("뒤로")
	await wait(0.8)
	check("back returns to the thread", phone.is_reading("unknown"))
	await snap("question")
	await tap_text("사진은 누가 찍었어요?")
	await until("typed", func() -> bool: return phone.cards["messages"].view._send.visible)
	await tap_node(phone.cards["messages"].view._send)
	await until("answered", func() -> bool: return phone.run.thread_by_id("unknown")["messages"].back()["text"].begins_with("폰이 놓이는"))
	await wait(0.8)
	await snap("answer")
	await tap(Vector2(100, 200))
	await wait(0.8)
	if phone.cards["messages"].view.pages.size() > 2:
		await swipe(Vector2(195, 300), Vector2(195, 640), 0.15)
		await wait(0.6)
		check("pulling the photo down returns to the thread", phone.is_reading("unknown"))
	for id in ["police", "door", "truth"]:
		phone.director._finish(CaseData.morning_ending(id) if id == "truth" else CaseData.ending(id), id)
		await wait(7.5)
		await snap("ending_" + id)
	finished = true


## Closes and reopens the game at every point where the story is waiting for something.
func saves() -> void:
	phone.lock.ask_passcode({})
	await wait(0.6)
	await digits("0308")
	await wait(1.0)
	phone.toggle_silent()
	phone.run.add_capture()
	StoryClock.minute = 31
	await reopen("before the first contact")
	check("still unlocked, at home", not phone.locked and phone.front == "")
	check("clock, silent switch and photo kept", StoryClock.minute == 31 and phone.sound.silent and phone.run.captures.size() == 1)
	await until("first contact still arrives", func() -> bool: return phone.run.thread_by_id("unknown")["preview"] == CaseData.FIRST_CONTACT)
	await until("call rings", func() -> bool: return phone.phone_call.visible)
	await reopen("while ringing")
	check("not ringing right away", not phone.phone_call.visible)
	await until("he calls again", func() -> bool: return phone.phone_call.visible)
	await wait(0.6)
	await tap_text("거절")
	await reopen("before the follow-up")
	await until("follow-up arrives", func() -> bool: return phone.run.thread_by_id("yunjae")["preview"].begins_with("왜 안 받아"))
	check("missed call kept", phone.run.calls[0]["kind"] == "부재중")
	phone.open_app("messages", {"thread": "yunjae"})
	await wait(0.8)
	await tap_text("누구세요?")
	await until("typed", func() -> bool: return phone.cards["messages"].view._send.visible)
	await tap_node(phone.cards["messages"].view._send)
	await reopen("before the answer")
	check("sent reply kept", phone.run.thread_by_id("yunjae")["messages"].back()["from"] == "me")
	await until("answer arrives", func() -> bool: return phone.run.thread_by_id("yunjae")["messages"].back()["from"] == "them")
	phone.open_app("notes")
	await wait(0.7)
	await tap_text("잠긴 메모")
	await wait(0.6)
	await digits("0308")
	await wait(0.6)
	await reopen("before the final message")
	phone.open_app("notes")
	await wait(0.7)
	await tap_text("잠긴 메모")
	await wait(0.6)
	check("note stays open", find_label(phone, "윤재에게는 말하지 말 것.\n302호의 불은 내가 켜 두고 나왔다.") != null)
	await until("final message arrives", func() -> bool: return phone.run.final_sent)
	phone.side_button()
	await reopen("while locked")
	check("still locked", phone.locked)
	await until("screen lights up", func() -> bool: return not phone.lock.asleep)
	await wait(0.6)
	await snap("resumed_lock")
	phone.lock.ask_passcode({"app": "messages", "thread": "unknown"})
	await wait(0.6)
	await digits("0308")
	await until("final message read", func() -> bool: return phone.run.final_seen)
	await reopen("after reading the final message")
	await until("night card", func() -> bool: return phone.ending.visible)
	await reopen("on the night card")
	check("night card still there", phone.ending.visible)
	await wait(5.0)
	await tap_text("계속 보기")
	await wait(1.0)
	phone.open_app("mail")
	await wait(0.6)
	await tap_text("이 주소의 거주자에게")
	await wait(0.5)
	await digits("0109")
	await wait(0.8)
	await reopen("before the question")
	await until("question", func() -> bool: return phone.run.choice_offered)
	await reopen("with the question unanswered")
	phone.open_app("messages", {"thread": "unknown"})
	await wait(0.8)
	await tap_text("불은 켜 둘게요.")
	await until("typed", func() -> bool: return phone.cards["messages"].view._send.visible)
	await tap_node(phone.cards["messages"].view._send)
	await until("ending chosen", func() -> bool: return phone.run.ending_id == "light")
	await reopen("before the light ending")
	await until("light ending", func() -> bool: return phone.ending.visible)
	check("last line arrived first", phone.run.thread_by_id("unknown")["preview"] == CaseRuntime.LIGHT_TEXT)
	await wait(6.0)
	await tap_text("다음 날 아침")
	await wait(0.2)
	await reopen("in the morning")
	check("morning, locked", StoryClock.day == 28 and phone.locked and phone.run.morning and not phone.ending.visible)
	phone.lock.ask_passcode({})
	await wait(0.6)
	await digits("0308")
	await wait(1.0)
	phone.director.photo_seen("p7")
	phone.director.cloud_opened()
	phone.director.mail_seen(CaseData.morning_mail())
	await reopen("before the morning question")
	await until("morning question", func() -> bool: return phone.run.morning_asked)
	phone.open_app("messages", {"thread": "unknown"})
	await wait(0.8)
	await tap_text("들어갔다는 기록을 봤어요.")
	await until("typed", func() -> bool: return phone.cards["messages"].view._send.visible)
	await tap_node(phone.cards["messages"].view._send)
	await until("morning chosen", func() -> bool: return phone.run.morning_ending == "truth")
	await reopen("before the last card")
	await until("last card", func() -> bool: return phone.ending.visible)
	await reopen("on the last card")
	check("last card still there", phone.ending.visible and find_label(phone.ending, "다음 날") != null)
	await wait(6.0)
	await tap_text("기록 다시 보기")
	await wait(1.0)
	await reopen("after the last card")
	check("dismissed card stays away", not phone.ending.visible)
	phone.open_menu()
	await wait(0.4)
	await tap_text("처음부터")
	await wait(0.4)
	await snap("restart_warning")
	await tap_text("취소")
	check("cancel keeps the case", phone.run.morning)
	phone.open_menu()
	await wait(0.4)
	await tap_text("처음부터")
	await wait(0.4)
	await load_game(tap_text.bind("처음부터"))
	check("restart starts over", phone.locked and not phone.run.morning and StoryClock.hour == 23)
	await reopen("after a restart")
	check("restart outlives a reload", phone.locked and not phone.run.morning and phone.run.captures.is_empty())
	get_tree().call_group("autosave", "stop")
	for bad in [PackedByteArray([1, 2, 3]), "this is not a saved case".to_utf8_buffer(), var_to_bytes({"version": -1})]:
		AutoSave.store(AutoSave.path, bad)
		check("unusable file is ignored", AutoSave.read().is_empty())
	finished = true


## What closing the page and opening it again does: only the file survives.
func reopen(when: String) -> void:
	get_tree().call_group("autosave", "save")
	get_tree().call_group("autosave", "stop")
	StoryClock.reset()
	await load_game(get_tree().reload_current_scene)
	print("  --  reopened ", when)
	await wait(0.3)


## Sees all six endings in one case by going back to each question.
func rewind() -> void:
	phone.director._call_armed = true
	phone.lock.wake()
	phone.lock.ask_passcode({})
	await wait(0.6)
	await digits("0308")
	await wait(1.0)
	phone.open_menu()
	await wait(0.4)
	check("no record before the first ending", find_label(phone, "결말 기록") == null)
	await tap_text("닫기")
	phone.run.call_handled = true
	phone.run.ended = true
	phone.run.mail_opened = true
	phone.director.check_choice()
	await until("night question", func() -> bool: return phone.run.checkpoints.has("night"))
	phone.open_app("messages", {"thread": "unknown"})
	await answer("문을 열게요.", "door")
	await tap_text("다른 결말 보기")
	await wait(0.6)
	await snap("record_first")
	check("morning cannot be reached yet", find_label(phone, "이번 진행에서는 아직 이 물음에 닿지 않았습니다.") != null)
	await tap_text("닫기")
	await wait(0.3)
	check("closing returns to the card", find_label(phone.ending, "열린 문") != null and phone.ending.visible)
	await tap_text("다른 결말 보기")
	await wait(0.4)
	phone.nudge_volume(-0.35)
	var level := phone.sound.volume
	await back_to("night")
	check("only the question is left to answer", phone.run.ending_id == "" and phone.run.card == "" and phone.run.beats.is_empty())
	check("sound setting stays as it is now", is_equal_approx(phone.sound.volume, level))
	await answer("경찰에 알릴게요.", "police")
	await tap_text("기록 다시 보기")
	await wait(1.0)
	await reopen("with a question to go back to")
	phone.open_menu()
	await wait(0.4)
	await snap("menu_with_record")
	await tap_text("결말 기록")
	await wait(0.5)
	await back_to("night")
	await answer("불은 켜 둘게요.", "light", 6.0)
	await tap_text("다음 날 아침")
	await wait(3.0)
	phone.lock.ask_passcode({})
	await wait(0.6)
	await digits("0308")
	await wait(1.0)
	phone.director.photo_seen("p7")
	phone.director.cloud_opened()
	phone.director.mail_seen(CaseData.morning_mail())
	await until("morning question", func() -> bool: return phone.run.checkpoints.has("morning"))
	phone.open_app("messages", {"thread": "unknown"})
	await answer("문을 열게요.", "open")
	for next in [["불은 그대로 둘게요.", "stay"], ["들어갔다는 기록을 봤어요.", "truth"]]:
		await tap_text("다른 결말 보기")
		await wait(0.5)
		await back_to("morning")
		check("still morning", phone.run.morning and StoryClock.day == 28 and phone.run.morning_ending == "")
		await answer(next[0], next[1])
	await tap_text("다른 결말 보기")
	await wait(0.6)
	await snap("record_full")
	check("all six recorded", EndingRecord.seen().size() == EndingRecord.total() and find_label(phone, "아직 보지 못한 결말") == null)
	await back_to("night")
	check("back from the morning to the night", not phone.run.morning and StoryClock.day == 27)
	check("the morning question is still kept", phone.run.checkpoints.has("morning"))
	phone.open_menu()
	await wait(0.4)
	await tap_text("처음부터")
	await wait(0.4)
	await load_game(tap_text.bind("처음부터"))
	check("starting over keeps the record but not the questions", EndingRecord.seen().size() == 6 and phone.run.checkpoints.is_empty() and phone.locked)
	finished = true


func answer(text: String, ending: String, extra := 5.0) -> void:
	await wait(0.9)
	await tap_text(text)
	await until("typed", func() -> bool: return phone.cards["messages"].view._send.visible)
	await tap_node(phone.cards["messages"].view._send)
	await until(ending + " card", func() -> bool: return phone.ending.visible)
	check(ending + " recorded", EndingRecord.seen().has(ending))
	await wait(extra + 1.0)


func back_to(moment: String) -> void:
	var button: Label = find_buttons("이 물음으로 돌아가기")[0 if moment == "night" else -1]
	await tap_node(button)
	await wait(0.4)
	await snap("rewind_" + moment)
	await load_game(tap_text.bind("돌아가기"))
	await until("back at the %s question" % moment, func() -> bool: return phone.is_reading("unknown"))
	check("three answers again", phone.run.thread_by_id("unknown")["replies"].size() == 3)
	check("question is the last message", phone.run.thread_by_id("unknown")["messages"].back()["text"] == (CaseRuntime.CHOICE_QUESTION if moment == "night" else CaseRuntime.MORNING_QUESTION))


func find_buttons(text: String) -> Array:
	return phone.ending.find_children("*", "Label", true, false).filter(func(label: Label) -> bool: return label.text == text)
