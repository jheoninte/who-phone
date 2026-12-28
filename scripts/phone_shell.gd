extends Control

const W := 390.0
const H := 844.0

enum Screen { LOCK, PASSCODE, EMERGENCY, MEDICAL, HOME, APP, SWITCHER }

var font: Font
var screen: Screen = Screen.LOCK
var unlocked := false
var pass_digits := ""
var pass_fails := 0
var flashlight_on := false
var silent_on := false
var current_app := ""
var open_thread := ""
var open_photo := ""
var open_note := ""
var open_mail := ""
var open_place := ""
var open_cloud := ""
var photo_album := ""
var home_page := 0
var notes_unlocked := false
var note_digits := ""
var mail_unlocked := false
var mail_digits := ""
var cloud_unlocked := false
var cloud_digits := ""
var deleted_unlocked := false
var deleted_digits := ""
var map_view: MapView
var found := {"medical": false, "unlock": false, "message": false}
var threads: Array = []
var case_run: CaseRuntime
var ending_layer: Control
var call_who: Label
var _ending_armed := false
var _choice_armed := false
var _final_seen := false

var _pressing := false
var _press_pos := Vector2.ZERO
var _press_time := 0.0
var _dragging := false
var _long_fired := false
var _home_drag := 0.0

var status_clock: Label
var lock_clock: Label
var banner: Panel
var banner_title: Label
var banner_body: Label
var call_layer: Control
var shade: ColorRect
var flash_layer: ColorRect
var menu_layer: Control
var stage: Control
var home_indicator: ColorRect

var _banner_tween: Tween
var _incoming_armed := false
var _call_visible := false


func _ready() -> void:
	custom_minimum_size = Vector2(W, H)
	size = Vector2(W, H)
	mouse_filter = Control.MOUSE_FILTER_STOP
	font = load("res://assets/fonts/NotoSansKR.ttf")
	case_run = CaseRuntime.new()
	threads = case_run.threads
	_build_chrome()
	_build_ending()
	_show_lock()
	StoryClock.minute_changed.connect(_on_minute)
	_arm_first_contact()


func _process(delta: float) -> void:
	if _pressing and not _long_fired and not _dragging:
		_press_time += delta
		if _press_time >= 0.55 and _press_pos.y <= 54.0 and _press_pos.x <= 120.0:
			_long_fired = true
			_open_menu()
	if lock_clock and screen == Screen.LOCK:
		lock_clock.text = StoryClock.clock_text()
	if status_clock:
		status_clock.text = StoryClock.clock_text()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_begin_press(event.position)
		else:
			_end_press(event.position)
	elif event is InputEventMouseMotion and _pressing:
		_move_press(event.position)
	elif event is InputEventScreenTouch:
		if event.pressed:
			_begin_press(event.position)
		else:
			_end_press(event.position)
	elif event is InputEventScreenDrag and _pressing:
		_move_press(event.position)


func _begin_press(pos: Vector2) -> void:
	_pressing = true
	_press_pos = pos
	_press_time = 0.0
	_dragging = false
	_long_fired = false
	_home_drag = 0.0


func _move_press(pos: Vector2) -> void:
	if not _pressing:
		return
	var delta := pos - _press_pos
	if delta.length() > 10.0:
		_dragging = true
	if _press_pos.y >= H - 36.0:
		_home_drag = _press_pos.y - pos.y


func _end_press(pos: Vector2) -> void:
	if not _pressing:
		return
	_pressing = false
	if _long_fired:
		return
	var delta := pos - _press_pos
	if _press_pos.y >= H - 42.0 and _home_drag > 46.0:
		_handle_home_gesture(_home_drag > 120.0)
		return
	if delta.y > 56.0 and _press_pos.y <= 70.0:
		if _press_pos.x < W * 0.55:
			_toggle_notification_center()
		else:
			_toggle_control_center()
		return
	if screen == Screen.LOCK and delta.y < -48.0:
		_show_passcode()
		return
	if screen == Screen.HOME and absf(delta.x) > 56.0 and absf(delta.x) > absf(delta.y):
		home_page = 1 if delta.x < 0.0 else 0
		_show_home()
		return
	if screen == Screen.SWITCHER and delta.y < -40.0:
		_close_current_app()
		return


func _handle_home_gesture(open_switcher: bool) -> void:
	_close_overlays()
	if screen == Screen.APP or screen == Screen.SWITCHER:
		if open_switcher and screen == Screen.APP:
			_show_switcher()
		else:
			_show_home()
	elif screen == Screen.PASSCODE or screen == Screen.EMERGENCY or screen == Screen.MEDICAL:
		if unlocked:
			_show_home()
		else:
			_show_lock()
	elif screen == Screen.LOCK:
		_show_passcode()


func _build_chrome() -> void:
	stage = Control.new()
	stage.set_anchors_preset(PRESET_FULL_RECT)
	stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(stage)

	var status := Control.new()
	status.position = Vector2(0, 0)
	status.size = Vector2(W, 54)
	status.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(status)

	status_clock = _label(StoryClock.clock_text(), 16, Color.WHITE)
	status_clock.position = Vector2(28, 16)
	status_clock.size = Vector2(80, 24)
	status.add_child(status_clock)

	var island := Panel.new()
	island.position = Vector2(128, 12)
	island.size = Vector2(134, 34)
	island.mouse_filter = Control.MOUSE_FILTER_IGNORE
	island.add_theme_stylebox_override("panel", _round(Color(0.02, 0.02, 0.03), 17))
	status.add_child(island)

	var battery := _label("46%", 13, Color.WHITE)
	battery.name = "Battery"
	battery.position = Vector2(318, 17)
	battery.size = Vector2(54, 20)
	battery.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	status.add_child(battery)

	home_indicator = ColorRect.new()
	home_indicator.color = Color(1, 1, 1, 0.85)
	home_indicator.position = Vector2(128, H - 18)
	home_indicator.size = Vector2(134, 5)
	home_indicator.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(home_indicator)

	flash_layer = ColorRect.new()
	flash_layer.color = Color(1, 1, 1, 0.0)
	flash_layer.set_anchors_preset(PRESET_FULL_RECT)
	flash_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(flash_layer)

	shade = ColorRect.new()
	shade.color = Color(0, 0, 0, 0.0)
	shade.set_anchors_preset(PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shade.visible = false
	shade.gui_input.connect(_on_shade_input)
	add_child(shade)

	_build_banner()
	_build_call()
	_build_menu()


func _build_banner() -> void:
	banner = Panel.new()
	banner.position = Vector2(12, -92)
	banner.size = Vector2(W - 24, 78)
	banner.add_theme_stylebox_override("panel", _round(Color(0.16, 0.17, 0.2, 0.96), 18))
	banner.visible = false
	add_child(banner)
	banner_title = _label("", 13, Color(0.75, 0.78, 0.84))
	banner_title.position = Vector2(16, 10)
	banner_title.size = Vector2(320, 18)
	banner.add_child(banner_title)
	banner_body = _label("", 15, Color.WHITE)
	banner_body.position = Vector2(16, 32)
	banner_body.size = Vector2(330, 36)
	banner_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	banner.add_child(banner_body)
	banner.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and ev.pressed:
			_hide_banner()
			if unlocked:
				_open_app("messages")
	)


func _build_call() -> void:
	call_layer = Control.new()
	call_layer.set_anchors_preset(PRESET_FULL_RECT)
	call_layer.visible = false
	call_layer.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(call_layer)
	var bg := ColorRect.new()
	bg.color = Color(0.07, 0.08, 0.1)
	bg.set_anchors_preset(PRESET_FULL_RECT)
	call_layer.add_child(bg)
	call_who = _label("윤재", 34, Color.WHITE)
	var who := call_who
	who.position = Vector2(0, 180)
	who.size = Vector2(W, 44)
	who.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	call_layer.add_child(who)
	var sub := _label("아이폰 · 수신 전화", 16, Color(0.75, 0.78, 0.82))
	sub.position = Vector2(0, 228)
	sub.size = Vector2(W, 24)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	call_layer.add_child(sub)
	var decline := _circle_button("거절", Color(0.89, 0.22, 0.21), Vector2(78, 680))
	decline.pressed.connect(_decline_call)
	call_layer.add_child(decline)
	var accept := _circle_button("받기", Color(0.20, 0.78, 0.35), Vector2(248, 680))
	accept.pressed.connect(_accept_call)
	call_layer.add_child(accept)


func _build_menu() -> void:
	menu_layer = Control.new()
	menu_layer.set_anchors_preset(PRESET_FULL_RECT)
	menu_layer.visible = false
	add_child(menu_layer)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.45)
	dim.set_anchors_preset(PRESET_FULL_RECT)
	dim.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and ev.pressed:
			menu_layer.visible = false
	)
	menu_layer.add_child(dim)
	var card := Panel.new()
	card.position = Vector2(28, 180)
	card.size = Vector2(334, 420)
	card.add_theme_stylebox_override("panel", _round(Color(0.12, 0.13, 0.16), 22))
	menu_layer.add_child(card)
	var title := _label("수사 메뉴", 20, Color.WHITE)
	title.position = Vector2(22, 18)
	title.size = Vector2(280, 28)
	card.add_child(title)
	var clue := _label(_clue_text(), 15, Color(0.8, 0.84, 0.9))
	clue.name = "ClueLabel"
	clue.position = Vector2(22, 58)
	clue.size = Vector2(290, 64)
	clue.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	card.add_child(clue)
	var hint := _button("힌트 보기", Vector2(22, 130), Vector2(290, 48))
	hint.pressed.connect(func() -> void:
		clue.text = case_run.hint_text(unlocked)
	)
	card.add_child(hint)
	var restart := _button("처음부터", Vector2(22, 190), Vector2(290, 48))
	restart.pressed.connect(func() -> void:
		get_tree().reload_current_scene()
	)
	card.add_child(restart)
	var close := _button("닫기", Vector2(22, 250), Vector2(290, 48))
	close.pressed.connect(func() -> void:
		menu_layer.visible = false
	)
	card.add_child(close)
	var note := _label("시계를 길게 누르면 이 메뉴가 열립니다.", 13, Color(0.65, 0.68, 0.74))
	note.position = Vector2(22, 320)
	note.size = Vector2(290, 40)
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	card.add_child(note)


func _clear_stage() -> void:
	for child in stage.get_children():
		child.queue_free()
	lock_clock = null


func _show_lock() -> void:
	screen = Screen.LOCK
	_close_overlays()
	_clear_stage()
	var wall := ColorRect.new()
	wall.color = Color(0.08, 0.10, 0.16)
	wall.set_anchors_preset(PRESET_FULL_RECT)
	wall.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(wall)

	var date := _label(StoryClock.lock_date_text(), 18, Color(0.92, 0.94, 0.98))
	date.position = Vector2(0, 78)
	date.size = Vector2(W, 26)
	date.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stage.add_child(date)

	lock_clock = _label(StoryClock.clock_text(), 78, Color.WHITE)
	lock_clock.position = Vector2(0, 104)
	lock_clock.size = Vector2(W, 90)
	lock_clock.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stage.add_child(lock_clock)

	if case_run.morning:
		_lock_notification("메시지", "윤재", "서윤이 아침에도 연락이 안 돼. 폰은 아직 거기 있어?", 230)
		_lock_notification("메시지", "알 수 없음", "아침이 됐네. 불은 아직 켜져 있지.", 318)
	else:
		_lock_notification("메시지", "윤재", "서윤아 전화 좀 받아. 집 앞이야?", 230)
		_lock_notification("전화", "부재중 전화 3통", "윤재", 318)

	var hint := _label("위로 쓸어올려 잠금 해제", 14, Color(1, 1, 1, 0.72))
	hint.position = Vector2(0, 700)
	hint.size = Vector2(W, 22)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stage.add_child(hint)

	var flash := _circle_button("●", Color(0.15, 0.16, 0.2, 0.9), Vector2(28, 742))
	flash.pressed.connect(_toggle_flashlight)
	stage.add_child(flash)
	var cam := _circle_button("◉", Color(0.15, 0.16, 0.2, 0.9), Vector2(298, 742))
	cam.pressed.connect(func() -> void:
		if unlocked:
			_open_app("camera")
	)
	stage.add_child(cam)
	_set_status_light(true)


func _lock_notification(app: String, title: String, body: String, y: float) -> void:
	var card := Panel.new()
	card.position = Vector2(16, y)
	card.size = Vector2(W - 32, 76)
	card.add_theme_stylebox_override("panel", _round(Color(0.18, 0.2, 0.26, 0.82), 16))
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(card)
	var a := _label(app, 12, Color(0.75, 0.78, 0.84))
	a.position = Vector2(14, 8)
	a.size = Vector2(200, 16)
	card.add_child(a)
	var t := _label(title, 15, Color.WHITE)
	t.position = Vector2(14, 26)
	t.size = Vector2(320, 20)
	card.add_child(t)
	var b := _label(body, 14, Color(0.9, 0.92, 0.95))
	b.position = Vector2(14, 48)
	b.size = Vector2(320, 20)
	card.add_child(b)


func _show_passcode() -> void:
	screen = Screen.PASSCODE
	pass_digits = ""
	_clear_stage()
	var wall := ColorRect.new()
	wall.color = Color(0.07, 0.08, 0.11)
	wall.set_anchors_preset(PRESET_FULL_RECT)
	wall.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(wall)
	var title := _label("암호 입력", 18, Color.WHITE)
	title.name = "PassTitle"
	title.position = Vector2(0, 92)
	title.size = Vector2(W, 28)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stage.add_child(title)
	var dots := _label("○  ○  ○  ○", 22, Color.WHITE)
	dots.name = "Dots"
	dots.position = Vector2(0, 132)
	dots.size = Vector2(W, 30)
	dots.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stage.add_child(dots)
	var keys := ["1", "2", "3", "4", "5", "6", "7", "8", "9", "", "0", "지움"]
	for i in keys.size():
		var key: String = keys[i]
		if key == "":
			continue
		var col := i % 3
		var row := int(i / 3)
		var btn := _pad_key(key)
		btn.position = Vector2(48 + col * 104, 200 + row * 92)
		var captured := key
		btn.pressed.connect(func() -> void: _on_key(captured))
		stage.add_child(btn)
	var emergency := _text_button("긴급", Vector2(28, 742), Vector2(80, 36))
	emergency.pressed.connect(_show_emergency)
	stage.add_child(emergency)
	var cancel := _text_button("취소", Vector2(282, 742), Vector2(80, 36))
	cancel.pressed.connect(func() -> void:
		if unlocked:
			_show_home()
		else:
			_show_lock()
	)
	stage.add_child(cancel)
	_set_status_light(true)


func _on_key(key: String) -> void:
	_click()
	if key == "지움":
		if pass_digits.length() > 0:
			pass_digits = pass_digits.substr(0, pass_digits.length() - 1)
		_refresh_dots()
		return
	if pass_digits.length() >= 4:
		return
	pass_digits += key
	_refresh_dots()
	if pass_digits.length() == 4:
		_check_passcode()


func _refresh_dots() -> void:
	var dots := stage.get_node_or_null("Dots") as Label
	if dots == null:
		return
	var parts: Array[String] = []
	for i in 4:
		parts.append("●" if i < pass_digits.length() else "○")
	dots.text = "  ".join(parts)


func _check_passcode() -> void:
	if pass_digits == CaseData.PASSCODE:
		unlocked = true
		found["unlock"] = true
		_show_home()
		return
	pass_fails += 1
	pass_digits = ""
	_refresh_dots()
	var title := stage.get_node_or_null("PassTitle") as Label
	if title:
		title.text = "암호가 틀렸습니다"
	var dots := stage.get_node_or_null("Dots") as Control
	if dots:
		var tw := create_tween()
		tw.tween_property(dots, "position:x", 12.0, 0.05)
		tw.tween_property(dots, "position:x", -12.0, 0.05)
		tw.tween_property(dots, "position:x", 0.0, 0.05)
	if pass_fails >= 3 and title:
		title.text = "긴급에서 의료 정보를 볼 수 있습니다"


func _show_emergency() -> void:
	screen = Screen.EMERGENCY
	_clear_stage()
	var wall := ColorRect.new()
	wall.color = Color(0.05, 0.05, 0.06)
	wall.set_anchors_preset(PRESET_FULL_RECT)
	wall.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(wall)
	var title := _label("긴급 통화", 28, Color.WHITE)
	title.position = Vector2(24, 80)
	title.size = Vector2(340, 36)
	stage.add_child(title)
	var body := _label("의료 정보에는 주인과\n긴급 연락처가 적혀 있습니다.", 15, Color(0.82, 0.85, 0.9))
	body.position = Vector2(24, 128)
	body.size = Vector2(340, 56)
	body.autowrap_mode = TextServer.AUTOWRAP_OFF
	stage.add_child(body)
	var med := _button("의료 정보", Vector2(24, 220), Vector2(342, 52))
	med.pressed.connect(_show_medical)
	stage.add_child(med)
	var call := _button("112", Vector2(24, 286), Vector2(342, 52))
	call.pressed.connect(func() -> void:
		body.text = "연결할 수 없습니다. 이 번호는 이야기 안에서만 존재합니다."
	)
	stage.add_child(call)
	var back := _text_button("완료", Vector2(300, 70), Vector2(70, 32))
	back.pressed.connect(_show_passcode)
	stage.add_child(back)
	_set_status_light(true)


func _show_medical() -> void:
	screen = Screen.MEDICAL
	found["medical"] = true
	_clear_stage()
	var wall := ColorRect.new()
	wall.color = Color(0.95, 0.95, 0.97)
	wall.set_anchors_preset(PRESET_FULL_RECT)
	wall.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(wall)
	var back := _text_button("긴급 통화", Vector2(16, 62), Vector2(120, 32))
	back.add_theme_color_override("font_color", Color(0.0, 0.48, 1.0))
	back.pressed.connect(_show_emergency)
	stage.add_child(back)
	var title := _label("의료 정보", 28, Color(0.1, 0.1, 0.12))
	title.position = Vector2(20, 104)
	title.size = Vector2(340, 36)
	stage.add_child(title)
	var lines := [
		"이름  %s" % CaseData.OWNER_NAME,
		"생년월일  %s" % CaseData.BIRTHDAY_LABEL,
		"긴급 연락처  %s" % CaseData.EMERGENCY_NAME,
		"주소  %s" % CaseData.ADDRESS,
		"",
		"메모",
		"알레르기 없음.",
		"이 폰을 열었다면 기록부터 봐 주세요.",
		"생일은 잠금에 씁니다.",
	]
	var y := 160.0
	for line in lines:
		var lab := _label(line, 16, Color(0.15, 0.16, 0.18))
		lab.position = Vector2(20, y)
		lab.size = Vector2(340, 28)
		lab.autowrap_mode = TextServer.AUTOWRAP_OFF
		lab.clip_text = false
		stage.add_child(lab)
		y += 32.0 if line != "" else 12.0
	_set_status_light(false)


func _show_home() -> void:
	if _final_seen and case_run and not case_run.ended:
		_show_ending()
		return
	screen = Screen.HOME
	current_app = ""
	_close_overlays()
	_clear_stage()
	var wall := ColorRect.new()
	wall.color = Color(0.11, 0.16, 0.28) if home_page == 0 else Color(0.14, 0.13, 0.18)
	wall.set_anchors_preset(PRESET_FULL_RECT)
	wall.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(wall)
	if home_page == 0:
		_home_widget(Vector2(16, 72), Vector2(358, 92), "오늘", "성미산로 12\n비가 그친 밤")
		_home_widget(Vector2(16, 176), Vector2(170, 92), "메모", "전원을 끄지 말 것")
		_home_widget(Vector2(204, 176), Vector2(170, 92), "사진", "IMG_1843")
		_app_icon("메시지", "messages", Vector2(28, 300), Color(0.20, 0.78, 0.35))
		_app_icon("사진", "photos", Vector2(122, 300), Color(0.95, 0.62, 0.18))
		_app_icon("메모", "notes", Vector2(216, 300), Color(0.96, 0.82, 0.28))
		_app_icon("설정", "settings", Vector2(310, 300), Color(0.55, 0.58, 0.64))
	else:
		_app_icon("카메라", "camera", Vector2(28, 90), Color(0.35, 0.38, 0.44))
		_app_icon("전화", "phone", Vector2(122, 90), Color(0.20, 0.78, 0.35))
		_app_icon("지도", "map", Vector2(216, 90), Color(0.28, 0.62, 0.46))
		_app_icon("메일", "mail", Vector2(310, 90), Color(0.18, 0.46, 0.86))
		_app_icon("클라우드", "cloud", Vector2(28, 190), Color(0.42, 0.62, 0.86))
	var dots := _label("●  ○" if home_page == 0 else "○  ●", 12, Color(1, 1, 1, 0.8))
	dots.position = Vector2(0, 700)
	dots.size = Vector2(W, 18)
	dots.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stage.add_child(dots)
	var dock := Panel.new()
	dock.position = Vector2(16, 728)
	dock.size = Vector2(358, 84)
	dock.add_theme_stylebox_override("panel", _round(Color(1, 1, 1, 0.16), 24))
	dock.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(dock)
	_app_icon("전화", "phone", Vector2(36, 736), Color(0.20, 0.78, 0.35), true)
	_app_icon("메시지", "messages", Vector2(124, 736), Color(0.20, 0.78, 0.35), true)
	_app_icon("사진", "photos", Vector2(212, 736), Color(0.95, 0.62, 0.18), true)
	_app_icon("카메라", "camera", Vector2(300, 736), Color(0.35, 0.38, 0.44), true)
	_set_status_light(true)
	if not _incoming_armed:
		_incoming_armed = true
		get_tree().create_timer(6.0).timeout.connect(_maybe_incoming)


func _home_widget(pos: Vector2, size: Vector2, title: String, body: String) -> void:
	var card := Panel.new()
	card.position = pos
	card.size = size
	card.add_theme_stylebox_override("panel", _round(Color(1, 1, 1, 0.14), 20))
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(card)
	var t := _label(title, 13, Color(1, 1, 1, 0.75))
	t.position = Vector2(14, 10)
	t.size = Vector2(size.x - 28, 18)
	card.add_child(t)
	var b := _label(body, 16, Color.WHITE)
	b.position = Vector2(14, 34)
	b.size = Vector2(size.x - 28, 50)
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	card.add_child(b)


func _app_icon(title: String, app_id: String, pos: Vector2, color: Color, dock := false) -> void:
	var btn := Button.new()
	btn.position = pos
	btn.size = Vector2(56, 56) if dock else Vector2(64, 64)
	btn.text = title.substr(0, 1)
	btn.add_theme_font_override("font", font)
	btn.add_theme_font_size_override("font_size", 18)
	btn.add_theme_color_override("font_color", Color(0.12, 0.12, 0.14) if color.get_luminance() > 0.62 else Color.WHITE)
	btn.add_theme_stylebox_override("normal", _round(color, 16))
	btn.add_theme_stylebox_override("hover", _round(color.lightened(0.08), 16))
	btn.add_theme_stylebox_override("pressed", _round(color.darkened(0.08), 16))
	var captured := app_id
	btn.pressed.connect(func() -> void: _open_app(captured))
	stage.add_child(btn)
	var lab := _label(title, 11, Color.WHITE)
	lab.position = Vector2(pos.x - 10, pos.y + (58 if dock else 66))
	lab.size = Vector2(76, 16)
	lab.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lab.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(lab)


func _open_app(app_id: String) -> void:
	if not unlocked:
		return
	current_app = app_id
	open_thread = ""
	open_photo = ""
	open_note = ""
	open_mail = ""
	open_place = ""
	open_cloud = ""
	photo_album = ""
	screen = Screen.APP
	_render_app()
	if app_id == "messages":
		found["message"] = true


func _render_app() -> void:
	_clear_stage()
	var light := current_app != "camera"
	var wall := ColorRect.new()
	wall.color = Color(0.95, 0.95, 0.97) if light else Color(0.04, 0.04, 0.05)
	wall.set_anchors_preset(PRESET_FULL_RECT)
	wall.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(wall)
	match current_app:
		"messages":
			_render_messages()
		"phone":
			_render_phone()
		"photos":
			_render_photos()
		"notes":
			_render_notes()
		"settings":
			_render_settings()
		"camera":
			_render_camera()
		"map":
			_render_map()
		"mail":
			_render_mail()
		"cloud":
			_render_cloud()
		_:
			_app_header("앱", false)
	_set_status_light(not light)


func _app_header(title: String, light_text: bool) -> Button:
	var back := _text_button("홈", Vector2(12, 58), Vector2(64, 32))
	back.name = "AppBack"
	back.add_theme_color_override("font_color", Color.WHITE if light_text else Color(0.0, 0.48, 1.0))
	back.pressed.connect(_show_home)
	stage.add_child(back)
	var lab := _label(title, 20, Color.WHITE if light_text else Color(0.08, 0.08, 0.1))
	lab.position = Vector2(80, 58)
	lab.size = Vector2(230, 32)
	lab.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stage.add_child(lab)
	return back


func _render_messages() -> void:
	if open_thread == "":
		_app_header("메시지", false)
		var y := 108.0
		for thread in threads:
			var row := Button.new()
			row.position = Vector2(0, y)
			row.size = Vector2(W, 74)
			row.alignment = HORIZONTAL_ALIGNMENT_LEFT
			var mark := "● " if thread.get("unread", false) else ""
			row.text = "  %s%s\n  %s" % [mark, thread["name"], thread["preview"]]
			row.add_theme_font_override("font", font)
			row.add_theme_font_size_override("font_size", 15)
			row.add_theme_color_override("font_color", Color(0.1, 0.1, 0.12))
			row.add_theme_stylebox_override("normal", _flat(Color(0.95, 0.95, 0.97)))
			row.add_theme_stylebox_override("hover", _flat(Color(0.90, 0.91, 0.94)))
			row.add_theme_stylebox_override("pressed", _flat(Color(0.86, 0.88, 0.92)))
			var tid: String = thread["id"]
			row.pressed.connect(func() -> void:
				open_thread = tid
				thread["unread"] = false
				_render_app()
				_maybe_end_after_read(tid)
			)
			stage.add_child(row)
			y += 76.0
		return
	var thread := _thread_by_id(open_thread)
	thread["unread"] = false
	var back := _app_header(str(thread["name"]), false)
	back.text = "목록"
	for conn in back.pressed.get_connections():
		back.pressed.disconnect(conn["callable"])
	back.pressed.connect(func() -> void:
		open_thread = ""
		if _final_seen and not case_run.ended:
			_show_ending()
			return
		_render_app()
	)
	var replies: Array = thread["replies"]
	var scroll := ScrollContainer.new()
	scroll.position = Vector2(0, 100)
	scroll.size = Vector2(W, 500 if replies.is_empty() else 430)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	stage.add_child(scroll)
	var list := Control.new()
	var y := 8.0
	for msg in thread["messages"]:
		var mine: bool = msg["from"] == "me"
		var text := str(msg["text"])
		var bubble_h := _bubble_height(text)
		var bubble := Panel.new()
		bubble.size = Vector2(268, bubble_h)
		bubble.position = Vector2(106, y) if mine else Vector2(16, y)
		var col := Color(0.0, 0.48, 1.0) if mine else Color(0.90, 0.90, 0.92)
		bubble.add_theme_stylebox_override("panel", _round(col, 16))
		bubble.mouse_filter = Control.MOUSE_FILTER_IGNORE
		list.add_child(bubble)
		var lab := _label(text, 14, Color.WHITE if mine else Color(0.1, 0.1, 0.12))
		lab.position = Vector2(12, 6)
		lab.size = Vector2(244, bubble_h - 12)
		lab.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lab.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		bubble.add_child(lab)
		y += bubble_h + 8.0
	list.custom_minimum_size = Vector2(W, y + 12.0)
	list.size = Vector2(W, y + 12.0)
	list.mouse_filter = Control.MOUSE_FILTER_IGNORE
	scroll.add_child(list)
	_scroll_thread_to_end(scroll)
	var ry := 548.0
	for reply in replies:
		var btn := _button(str(reply["label"]), Vector2(16, ry), Vector2(358, 44))
		var captured: Dictionary = reply
		var tid := open_thread
		btn.pressed.connect(func() -> void:
			var ending := str(captured.get("ending", ""))
			var morning_end := str(captured.get("morning", ""))
			case_run.apply_reply(tid, str(captured["label"]), str(captured["answer"]), StoryClock.clock_text())
			if morning_end != "":
				case_run.choose_morning(morning_end)
				_render_app()
				get_tree().create_timer(1.4).timeout.connect(func() -> void:
					if case_run.morning_ending == morning_end:
						_show_morning_ending()
				)
				return
			if ending != "":
				case_run.choose_ending(ending, StoryClock.clock_text())
				_render_app()
				get_tree().create_timer(1.4).timeout.connect(func() -> void:
					if case_run.ending_id == ending:
						_show_branch_ending()
				)
				return
			_render_app()
			_schedule_final_if_ready()
		)
		stage.add_child(btn)
		ry += 50.0
	_maybe_end_after_read(open_thread)


func _thread_by_id(tid: String) -> Dictionary:
	return case_run.thread_by_id(tid)


func _render_phone() -> void:
	_app_header("전화", false)
	var y := 108.0
	for call in CaseData.calls():
		var row := _label("%s    %s    %s" % [call["name"], call["kind"], call["time"]], 16, Color(0.12, 0.12, 0.14))
		row.position = Vector2(20, y)
		row.size = Vector2(350, 28)
		stage.add_child(row)
		y += 40.0
	var call_btn := _button("윤재에게 전화", Vector2(24, 640), Vector2(342, 48))
	call_btn.pressed.connect(_call_yunjae)
	stage.add_child(call_btn)


func _render_photos() -> void:
	if photo_album == "deleted" and open_photo == "":
		_render_deleted_album()
		return
	if open_photo == "":
		_app_header("사진", false)
		var photos := _visible_photos()
		for i in photos.size():
			var photo: Dictionary = photos[i]
			var col := i % 3
			var row := int(i / 3)
			var tile := Button.new()
			tile.position = Vector2(8 + col * 126, 108 + row * 126)
			tile.size = Vector2(118, 118)
			tile.add_theme_stylebox_override("normal", _round(Color(0, 0, 0, 0), 8))
			tile.add_theme_stylebox_override("hover", _round(Color(1, 1, 1, 0.08), 8))
			tile.add_theme_stylebox_override("pressed", _round(Color(0, 0, 0, 0.12), 8))
			var thumb := PhotoScene.new()
			thumb.kind = str(photo["scene"])
			thumb.font = font
			thumb.position = Vector2.ZERO
			thumb.size = Vector2(118, 118)
			tile.add_child(thumb)
			var pid: String = photo["id"]
			tile.pressed.connect(func() -> void:
				open_photo = pid
				if pid == "p2":
					case_run.saw_entrance = true
					_schedule_final_if_ready()
				if pid == "p7":
					case_run.morning_photo_seen = true
					_schedule_morning_if_ready()
				_render_app()
			)
			stage.add_child(tile)
		var rows := int(ceil(float(photos.size()) / 3.0))
		var deleted := _button("최근 삭제된 항목", Vector2(24, 108 + rows * 126 + 8), Vector2(342, 48))
		deleted.pressed.connect(func() -> void:
			photo_album = "deleted"
			deleted_digits = ""
			_render_app()
		)
		stage.add_child(deleted)
		return
	var photo := _photo_by_id(open_photo)
	_app_header(str(photo["title"]), false)
	var scene := PhotoScene.new()
	scene.kind = str(photo["scene"])
	scene.font = font
	scene.position = Vector2(16, 110)
	scene.size = Vector2(358, 280)
	stage.add_child(scene)
	var info := _label("%s\n%s\n%s\n%s" % [photo["file"], photo["taken"], photo["place"], photo["caption"]], 16, Color(0.12, 0.12, 0.14))
	info.position = Vector2(20, 404)
	info.size = Vector2(350, 180)
	info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stage.add_child(info)
	var back := _button("보관함", Vector2(24, 640), Vector2(342, 48))
	back.text = "삭제된 항목" if photo_album == "deleted" else "보관함"
	back.pressed.connect(func() -> void:
		open_photo = ""
		_render_app()
	)
	stage.add_child(back)
	if photo_album == "deleted":
		case_run.deleted_seen = true


func _visible_photos() -> Array:
	var photos := CaseData.photos()
	if case_run.morning:
		photos.append(CaseData.morning_photo())
	return photos


func _photo_by_id(pid: String) -> Dictionary:
	for photo in _visible_photos():
		if photo["id"] == pid:
			return photo
	for photo in CaseData.deleted_photos():
		if photo["id"] == pid:
			return photo
	return {}


func _render_deleted_album() -> void:
	var back := _app_header("최근 삭제된 항목", false)
	back.text = "보관함"
	for conn in back.pressed.get_connections():
		back.pressed.disconnect(conn["callable"])
	back.pressed.connect(func() -> void:
		photo_album = ""
		_render_app()
	)
	if not deleted_unlocked:
		var hint := _label("최근 삭제된 항목은 잠겨 있습니다. 휴대폰 암호를 입력하세요.", 16, Color(0.15, 0.15, 0.18))
		hint.name = "DeletedHint"
		hint.position = Vector2(20, 108)
		hint.size = Vector2(350, 48)
		hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		stage.add_child(hint)
		var dots := _label(_digit_dots(deleted_digits), 20, Color(0.1, 0.1, 0.12))
		dots.name = "DeletedDots"
		dots.position = Vector2(0, 158)
		dots.size = Vector2(W, 28)
		dots.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		stage.add_child(dots)
		_add_digit_pad(196, _on_deleted_key)
		return
	var photos := CaseData.deleted_photos()
	if photos.is_empty():
		var empty := _label("최근 삭제된 항목이 없습니다.", 16, Color(0.3, 0.3, 0.34))
		empty.position = Vector2(20, 140)
		empty.size = Vector2(350, 32)
		stage.add_child(empty)
		return
	for i in photos.size():
		var photo: Dictionary = photos[i]
		var tile := Button.new()
		tile.position = Vector2(8 + (i % 3) * 126, 108)
		tile.size = Vector2(118, 118)
		tile.add_theme_stylebox_override("normal", _round(Color(0, 0, 0, 0), 8))
		tile.add_theme_stylebox_override("hover", _round(Color(1, 1, 1, 0.08), 8))
		tile.add_theme_stylebox_override("pressed", _round(Color(0, 0, 0, 0.12), 8))
		var thumb := PhotoScene.new()
		thumb.kind = str(photo["scene"])
		thumb.font = font
		thumb.position = Vector2.ZERO
		thumb.size = Vector2(118, 118)
		tile.add_child(thumb)
		var pid: String = photo["id"]
		tile.pressed.connect(func() -> void:
			open_photo = pid
			_render_app()
		)
		stage.add_child(tile)
	var note := _label("30일 안에 복구할 수 있습니다.", 14, Color(0.35, 0.36, 0.4))
	note.position = Vector2(20, 250)
	note.size = Vector2(350, 24)
	stage.add_child(note)


func _on_deleted_key(key: String) -> void:
	_click()
	if key == "지움":
		if deleted_digits.length() > 0:
			deleted_digits = deleted_digits.substr(0, deleted_digits.length() - 1)
		_set_dots("DeletedDots", deleted_digits)
		return
	if deleted_digits.length() >= 4:
		return
	deleted_digits += key
	_set_dots("DeletedDots", deleted_digits)
	if deleted_digits.length() == 4:
		if deleted_digits == CaseData.PASSCODE:
			deleted_unlocked = true
			deleted_digits = ""
			_render_app()
			return
		deleted_digits = ""
		_set_dots("DeletedDots", deleted_digits)
		var hint := stage.get_node_or_null("DeletedHint") as Label
		if hint:
			hint.text = "암호가 틀렸습니다. 휴대폰 암호를 다시 입력하세요."


func _render_notes() -> void:
	if open_note == "":
		_app_header("메모", false)
		var y := 108.0
		for note in CaseData.notes():
			var row := _button(str(note["title"]), Vector2(16, y), Vector2(358, 52))
			var nid: String = note["id"]
			row.pressed.connect(func() -> void:
				open_note = nid
				_render_app()
			)
			stage.add_child(row)
			y += 60.0
		return
	var note := _note_by_id(open_note)
	_app_header(str(note["title"]), false)
	if note["locked"] and not notes_unlocked:
		var hint := _label("이 메모는 잠겨 있습니다. 휴대폰 암호를 입력하세요.", 16, Color(0.15, 0.15, 0.18))
		hint.name = "NoteHint"
		hint.position = Vector2(20, 108)
		hint.size = Vector2(350, 44)
		hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		stage.add_child(hint)
		var dots := _label(_note_dot_text(), 20, Color(0.1, 0.1, 0.12))
		dots.name = "NoteDots"
		dots.position = Vector2(0, 150)
		dots.size = Vector2(W, 28)
		dots.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		stage.add_child(dots)
		var keys := ["1", "2", "3", "4", "5", "6", "7", "8", "9", "", "0", "지움"]
		for i in keys.size():
			var key: String = keys[i]
			if key == "":
				continue
			var col := i % 3
			var row := int(i / 3)
			var btn := _note_key(key)
			btn.position = Vector2(72 + col * 86, 188 + row * 72)
			var captured := key
			btn.pressed.connect(func() -> void: _on_note_key(captured))
			stage.add_child(btn)
	else:
		if note["locked"]:
			case_run.note_opened = true
		var body := _label(str(note["body"]), 17, Color(0.12, 0.12, 0.14))
		body.position = Vector2(20, 120)
		body.size = Vector2(350, 280)
		body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		stage.add_child(body)
	var back := _button("목록", Vector2(24, 640), Vector2(342, 48))
	back.pressed.connect(func() -> void:
		open_note = ""
		_render_app()
	)
	stage.add_child(back)


func _note_by_id(nid: String) -> Dictionary:
	for note in CaseData.notes():
		if note["id"] == nid:
			return note
	return {}


func _render_settings() -> void:
	_app_header("설정", false)
	var lines := [
		"이름  %s의 아이폰" % CaseData.OWNER_NAME,
		"Wi-Fi  성미산로-302",
		"마지막 연결  오늘 22:51",
		"배터리  46%",
		"위치 서비스  켬",
	]
	var y := 120.0
	for line in lines:
		var lab := _label(line, 16, Color(0.12, 0.12, 0.14))
		lab.position = Vector2(20, y)
		lab.size = Vector2(350, 28)
		stage.add_child(lab)
		y += 40.0


func _render_map() -> void:
	_app_header("지도", false)
	map_view = MapView.new()
	map_view.font = font
	map_view.places = CaseData.places()
	map_view.position = Vector2(16, 104)
	map_view.size = Vector2(358, 230)
	map_view.place_selected.connect(func(place_id: String) -> void:
		open_place = place_id
		case_run.mark_place(place_id)
		_refresh_place_detail()
	)
	stage.add_child(map_view)
	var detail := _label("지점을 누르면 머문 시각이 나옵니다.", 15, Color(0.15, 0.16, 0.18))
	detail.name = "PlaceDetail"
	detail.position = Vector2(20, 338)
	detail.size = Vector2(350, 100)
	detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail.clip_text = true
	stage.add_child(detail)
	var places := CaseData.places()
	var y := 446.0
	for place in places:
		var row := Button.new()
		row.position = Vector2(16, y)
		row.size = Vector2(358, 46)
		row.alignment = HORIZONTAL_ALIGNMENT_LEFT
		row.text = "  %s    %s" % [place["name"], place["when"]]
		row.add_theme_font_override("font", font)
		row.add_theme_font_size_override("font_size", 14)
		var ink := Color(0.1, 0.1, 0.12)
		row.add_theme_color_override("font_color", ink)
		row.add_theme_color_override("font_hover_color", ink)
		row.add_theme_color_override("font_pressed_color", ink)
		row.add_theme_color_override("font_focus_color", ink)
		row.add_theme_stylebox_override("normal", _round(Color(0.90, 0.91, 0.94), 12))
		row.add_theme_stylebox_override("hover", _round(Color(0.86, 0.88, 0.92), 12))
		row.add_theme_stylebox_override("pressed", _round(Color(0.80, 0.83, 0.88), 12))
		row.add_theme_stylebox_override("focus", _round(Color(0.90, 0.91, 0.94), 12))
		var pid: String = place["id"]
		row.pressed.connect(func() -> void:
			open_place = pid
			case_run.mark_place(pid)
			if map_view:
				map_view.select_place(pid)
			_refresh_place_detail()
		)
		stage.add_child(row)
		y += 50.0
	if open_place != "":
		map_view.select_place(open_place)
		_refresh_place_detail()


func _refresh_place_detail() -> void:
	var detail := stage.get_node_or_null("PlaceDetail") as Label
	if detail == null:
		return
	var place := _place_by_id(open_place)
	if place.is_empty():
		detail.text = "지점을 누르면 머문 시각이 나옵니다."
		return
	detail.text = "%s\n%s\n%s" % [place["name"], place["when"], place["detail"]]


func _place_by_id(place_id: String) -> Dictionary:
	for place in CaseData.places():
		if place["id"] == place_id:
			return place
	return {}


func _render_mail() -> void:
	if open_mail == "":
		_app_header("메일", false)
		var y := 108.0
		var mails := CaseData.mails()
		if case_run.morning:
			mails.append(CaseData.morning_mail())
		for mail in mails:
			var row := Button.new()
			row.position = Vector2(0, y)
			row.size = Vector2(W, 68)
			row.alignment = HORIZONTAL_ALIGNMENT_LEFT
			var lock := "잠김 · " if mail["locked"] and not mail_unlocked else ""
			row.text = "  %s%s\n  %s" % [lock, mail["from"], mail["subject"]]
			row.add_theme_font_override("font", font)
			row.add_theme_font_size_override("font_size", 15)
			row.add_theme_color_override("font_color", Color(0.1, 0.1, 0.12))
			row.add_theme_stylebox_override("normal", _flat(Color(0.95, 0.95, 0.97)))
			row.add_theme_stylebox_override("hover", _flat(Color(0.90, 0.91, 0.94)))
			row.add_theme_stylebox_override("pressed", _flat(Color(0.86, 0.88, 0.92)))
			var mid: String = mail["id"]
			row.pressed.connect(func() -> void:
				open_mail = mid
				mail_digits = ""
				_render_app()
			)
			stage.add_child(row)
			y += 70.0
		return
	var mail := _mail_by_id(open_mail)
	if mail.is_empty():
		open_mail = ""
		_render_mail()
		return
	var back := _app_header(str(mail["subject"]), false)
	back.text = "목록"
	for conn in back.pressed.get_connections():
		back.pressed.disconnect(conn["callable"])
	back.pressed.connect(func() -> void:
		open_mail = ""
		_render_app()
	)
	if mail["locked"] and not mail_unlocked:
		var hint := _label("이 편지함은 잠겨 있습니다. 네 자리 암호를 입력하세요.", 16, Color(0.15, 0.15, 0.18))
		hint.name = "MailHint"
		hint.position = Vector2(20, 108)
		hint.size = Vector2(350, 48)
		hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		stage.add_child(hint)
		var dots := _label(_mail_dot_text(), 20, Color(0.1, 0.1, 0.12))
		dots.name = "MailDots"
		dots.position = Vector2(0, 158)
		dots.size = Vector2(W, 28)
		dots.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		stage.add_child(dots)
		var keys := ["1", "2", "3", "4", "5", "6", "7", "8", "9", "", "0", "지움"]
		for i in keys.size():
			var key: String = keys[i]
			if key == "":
				continue
			var col := i % 3
			var row := int(i / 3)
			var btn := _note_key(key)
			btn.position = Vector2(72 + col * 86, 196 + row * 72)
			var captured := key
			btn.pressed.connect(func() -> void: _on_mail_key(captured))
			stage.add_child(btn)
		return
	if mail["locked"]:
		case_run.mail_opened = true
	var meta := _label("%s\n%s" % [mail["from"], mail["time"]], 14, Color(0.35, 0.36, 0.4))
	meta.position = Vector2(20, 108)
	meta.size = Vector2(350, 44)
	stage.add_child(meta)
	var body := _label(str(mail["body"]), 16, Color(0.12, 0.12, 0.14))
	body.position = Vector2(20, 160)
	body.size = Vector2(350, 420)
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stage.add_child(body)
	if mail["locked"]:
		_schedule_choice_if_ready()
	if str(mail["id"]) == "morning":
		case_run.morning_mail_read = true
		_schedule_morning_if_ready()


func _mail_by_id(mail_id: String) -> Dictionary:
	for mail in CaseData.mails():
		if mail["id"] == mail_id:
			return mail
	if case_run.morning and mail_id == "morning":
		return CaseData.morning_mail()
	return {}


func _mail_dot_text() -> String:
	var parts: Array[String] = []
	for i in 4:
		parts.append("●" if i < mail_digits.length() else "○")
	return "  ".join(parts)


func _on_mail_key(key: String) -> void:
	_click()
	if key == "지움":
		if mail_digits.length() > 0:
			mail_digits = mail_digits.substr(0, mail_digits.length() - 1)
		_refresh_mail_dots()
		return
	if mail_digits.length() >= 4:
		return
	mail_digits += key
	_refresh_mail_dots()
	if mail_digits.length() == 4:
		if mail_digits == CaseData.MAIL_PASSCODE:
			mail_unlocked = true
			mail_digits = ""
			case_run.mail_opened = true
			_render_app()
			return
		mail_digits = ""
		_refresh_mail_dots()
		var hint := stage.get_node_or_null("MailHint") as Label
		if hint:
			hint.text = "암호가 틀렸습니다. 네 자리를 다시 입력하세요."


func _refresh_mail_dots() -> void:
	var dots := stage.get_node_or_null("MailDots") as Label
	if dots:
		dots.text = _mail_dot_text()


func _app_title(app_id: String) -> String:
	match app_id:
		"messages":
			return "메시지"
		"phone":
			return "전화"
		"photos":
			return "사진"
		"notes":
			return "메모"
		"settings":
			return "설정"
		"camera":
			return "카메라"
		"map":
			return "지도"
		"mail":
			return "메일"
		"cloud":
			return "클라우드"
		_:
			return "앱"


func _render_cloud() -> void:
	if open_cloud == "":
		_app_header("클라우드", false)
		var account := _label("%s의 백업" % CaseData.OWNER_NAME, 15, Color(0.35, 0.36, 0.4))
		account.position = Vector2(20, 104)
		account.size = Vector2(350, 24)
		stage.add_child(account)
		var y := 140.0
		for item in CaseData.cloud_files():
			var row := Button.new()
			row.position = Vector2(16, y)
			row.size = Vector2(358, 56)
			row.alignment = HORIZONTAL_ALIGNMENT_LEFT
			var lock := "잠김 · " if item["locked"] and not cloud_unlocked else ""
			row.text = "  %s%s" % [lock, item["title"]]
			row.add_theme_font_override("font", font)
			row.add_theme_font_size_override("font_size", 16)
			var ink := Color(0.1, 0.1, 0.12)
			row.add_theme_color_override("font_color", ink)
			row.add_theme_color_override("font_hover_color", ink)
			row.add_theme_color_override("font_pressed_color", ink)
			row.add_theme_color_override("font_focus_color", ink)
			row.add_theme_stylebox_override("normal", _round(Color(0.90, 0.91, 0.94), 12))
			row.add_theme_stylebox_override("hover", _round(Color(0.86, 0.88, 0.92), 12))
			row.add_theme_stylebox_override("pressed", _round(Color(0.80, 0.83, 0.88), 12))
			row.add_theme_stylebox_override("focus", _round(Color(0.90, 0.91, 0.94), 12))
			var cid: String = item["id"]
			row.pressed.connect(func() -> void:
				open_cloud = cid
				cloud_digits = ""
				_render_app()
			)
			stage.add_child(row)
			y += 66.0
		return
	var item := _cloud_by_id(open_cloud)
	var back := _app_header(str(item["title"]), false)
	back.text = "목록"
	for conn in back.pressed.get_connections():
		back.pressed.disconnect(conn["callable"])
	back.pressed.connect(func() -> void:
		open_cloud = ""
		_render_app()
	)
	if item["locked"] and not cloud_unlocked:
		var hint := _label("보안 질문\n이 주소에 처음 머문 날의 월과 일", 16, Color(0.15, 0.15, 0.18))
		hint.name = "CloudHint"
		hint.position = Vector2(20, 108)
		hint.size = Vector2(350, 52)
		hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		stage.add_child(hint)
		var dots := _label(_digit_dots(cloud_digits), 20, Color(0.1, 0.1, 0.12))
		dots.name = "CloudDots"
		dots.position = Vector2(0, 168)
		dots.size = Vector2(W, 28)
		dots.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		stage.add_child(dots)
		_add_digit_pad(210, _on_cloud_key)
		return
	if item["locked"]:
		case_run.cloud_opened = true
		_schedule_morning_if_ready()
	var body := _label(str(item["body"]), 16, Color(0.12, 0.12, 0.14))
	body.position = Vector2(20, 112)
	body.size = Vector2(350, 480)
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stage.add_child(body)


func _cloud_by_id(cloud_id: String) -> Dictionary:
	for item in CaseData.cloud_files():
		if item["id"] == cloud_id:
			return item
	return {}


func _on_cloud_key(key: String) -> void:
	_click()
	if key == "지움":
		if cloud_digits.length() > 0:
			cloud_digits = cloud_digits.substr(0, cloud_digits.length() - 1)
		_set_dots("CloudDots", cloud_digits)
		return
	if cloud_digits.length() >= 4:
		return
	cloud_digits += key
	_set_dots("CloudDots", cloud_digits)
	if cloud_digits.length() == 4:
		if cloud_digits == CaseData.CLOUD_PASSCODE:
			cloud_unlocked = true
			cloud_digits = ""
			case_run.cloud_opened = true
			_render_app()
			_schedule_morning_if_ready()
			return
		cloud_digits = ""
		_set_dots("CloudDots", cloud_digits)
		var hint := stage.get_node_or_null("CloudHint") as Label
		if hint:
			hint.text = "답이 틀렸습니다.\n이 주소에 처음 머문 날의 월과 일"


func _digit_dots(digits: String) -> String:
	var parts: Array[String] = []
	for i in 4:
		parts.append("●" if i < digits.length() else "○")
	return "  ".join(parts)


func _set_dots(node_name: String, digits: String) -> void:
	var dots := stage.get_node_or_null(node_name) as Label
	if dots:
		dots.text = _digit_dots(digits)


func _add_digit_pad(top: float, handler: Callable) -> void:
	var keys := ["1", "2", "3", "4", "5", "6", "7", "8", "9", "", "0", "지움"]
	for i in keys.size():
		var key: String = keys[i]
		if key == "":
			continue
		var col := i % 3
		var row := int(i / 3)
		var btn := _note_key(key)
		btn.position = Vector2(72 + col * 86, top + row * 72)
		var captured := key
		btn.pressed.connect(func() -> void: handler.call(captured))
		stage.add_child(btn)


func _render_camera() -> void:
	_app_header("카메라", true)
	var view := ColorRect.new()
	view.color = Color(0.08, 0.09, 0.11)
	view.position = Vector2(0, 110)
	view.size = Vector2(W, 520)
	view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(view)
	var cap := _label("어두운 현관", 16, Color(1, 1, 1, 0.8))
	cap.position = Vector2(0, 340)
	cap.size = Vector2(W, 24)
	cap.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stage.add_child(cap)


func _show_switcher() -> void:
	screen = Screen.SWITCHER
	_clear_stage()
	var wall := ColorRect.new()
	wall.color = Color(0.08, 0.09, 0.12)
	wall.set_anchors_preset(PRESET_FULL_RECT)
	wall.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(wall)
	var title := _label("앱 전환", 18, Color.WHITE)
	title.position = Vector2(0, 80)
	title.size = Vector2(W, 28)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stage.add_child(title)
	var card := _button(_app_title(current_app) if current_app != "" else "홈", Vector2(70, 180), Vector2(250, 420))
	card.pressed.connect(func() -> void:
		if current_app != "":
			screen = Screen.APP
			_render_app()
		else:
			_show_home()
	)
	stage.add_child(card)
	var hint := _label("카드를 누르면 돌아가고, 아래로 쓸면 닫힙니다.", 13, Color(1, 1, 1, 0.7))
	hint.position = Vector2(20, 640)
	hint.size = Vector2(350, 40)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stage.add_child(hint)


func _close_current_app() -> void:
	current_app = ""
	_show_home()


func _toggle_notification_center() -> void:
	if shade.visible and shade.get_meta("kind", "") == "notify":
		_close_overlays()
		return
	_close_overlays()
	shade.visible = true
	shade.color = Color(0.05, 0.06, 0.08, 0.96)
	shade.mouse_filter = Control.MOUSE_FILTER_STOP
	shade.set_meta("kind", "notify")
	_shade_label("알림 센터", 28, 70)
	var ny := 128.0
	for thread in threads:
		_shade_label("메시지 · %s" % thread["name"], 16, ny)
		_shade_label(str(thread["preview"]), 15, ny + 24.0)
		ny += 72.0
	var close := _button("닫기", Vector2(24, 700), Vector2(342, 48))
	close.pressed.connect(_close_overlays)
	shade.add_child(close)


func _toggle_control_center() -> void:
	if shade.visible and shade.get_meta("kind", "") == "control":
		_close_overlays()
		return
	_close_overlays()
	shade.visible = true
	shade.color = Color(0.08, 0.09, 0.12, 0.96)
	shade.mouse_filter = Control.MOUSE_FILTER_STOP
	shade.set_meta("kind", "control")
	_shade_label("제어 센터", 22, 70)
	var close := _button("닫기", Vector2(24, 700), Vector2(342, 48))
	close.pressed.connect(_close_overlays)
	shade.add_child(close)
	var lock := _button("잠금", Vector2(24, 130), Vector2(160, 64))
	lock.pressed.connect(func() -> void:
		_close_overlays()
		_show_lock()
	)
	shade.add_child(lock)
	var flash := _button("손전등", Vector2(206, 130), Vector2(160, 64))
	flash.pressed.connect(_toggle_flashlight)
	shade.add_child(flash)
	var silent := _button("무음" if not silent_on else "무음 켜짐", Vector2(24, 210), Vector2(160, 64))
	silent.pressed.connect(func() -> void:
		silent_on = not silent_on
		_toggle_control_center()
		_toggle_control_center()
	)
	shade.add_child(silent)


func _shade_label(text: String, size: int, y: float) -> void:
	var lab := _label(text, size, Color.WHITE)
	lab.position = Vector2(24, y)
	lab.size = Vector2(340, 28)
	shade.add_child(lab)


func _close_overlays() -> void:
	if shade:
		for child in shade.get_children():
			child.queue_free()
		shade.visible = false
		shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
		shade.color = Color(0, 0, 0, 0)
	if menu_layer:
		menu_layer.visible = false


func _open_menu() -> void:
	menu_layer.visible = true
	var clue := menu_layer.find_child("ClueLabel", true, false) as Label
	if clue:
		clue.text = _clue_text()
	_click()


func _clue_text() -> String:
	var lines := case_run.clue_lines()
	if case_run.ended:
		return "사건 종료\n" + "\n".join(lines)
	if lines.is_empty():
		return "아직 맞춘 기록이 없습니다."
	return "맞춘 기록\n" + "\n".join(lines)


func _toggle_flashlight() -> void:
	flashlight_on = not flashlight_on
	flash_layer.color = Color(1, 1, 0.92, 0.28 if flashlight_on else 0.0)
	_click()


func _show_incoming_call() -> void:
	_call_visible = true
	call_layer.visible = true
	_click()


func _decline_call() -> void:
	_call_visible = false
	call_layer.visible = false
	_finish_call(false)


func _accept_call() -> void:
	_call_visible = false
	call_layer.visible = false
	_show_banner("통화", "윤재", "여보세요? 서윤이 맞지. 문 앞에 폰 두고 간다.")
	_finish_call(true)


func _finish_call(accepted: bool) -> void:
	if case_run.call_handled:
		return
	var follow := case_run.call_followup(accepted)
	get_tree().create_timer(5.0).timeout.connect(func() -> void:
		_deliver_message(str(follow["thread"]), str(follow["name"]), str(follow["text"]))
		_schedule_final_if_ready()
	)


func _call_yunjae() -> void:
	_show_banner("전화", "윤재", "신호만 가고, 받지 않습니다.")


func _deliver_message(tid: String, sender: String, text: String) -> void:
	case_run.deliver(tid, text, StoryClock.clock_text())
	_show_banner("메시지", sender, text)
	if screen == Screen.APP and current_app == "messages":
		_render_app()


func _schedule_final_if_ready() -> void:
	if _ending_armed or not case_run.can_send_final():
		return
	_ending_armed = true
	get_tree().create_timer(4.0).timeout.connect(func() -> void:
		if case_run.final_sent:
			return
		case_run.mark_final(StoryClock.clock_text())
		_show_banner("메시지", "알 수 없음", CaseRuntime.FINAL_TEXT)
		if screen == Screen.APP and current_app == "messages":
			_render_app()
	)


func _maybe_end_after_read(tid: String) -> void:
	if case_run.ended or not case_run.thread_has_final(tid):
		return
	_final_seen = true


func _build_ending() -> void:
	ending_layer = Control.new()
	ending_layer.set_anchors_preset(PRESET_FULL_RECT)
	ending_layer.visible = false
	ending_layer.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(ending_layer)
	var bg := ColorRect.new()
	bg.color = Color(0.04, 0.045, 0.06)
	bg.set_anchors_preset(PRESET_FULL_RECT)
	ending_layer.add_child(bg)
	var title := _label("그날 밤", 28, Color.WHITE)
	title.name = "EndingTitle"
	title.position = Vector2(28, 180)
	title.size = Vector2(334, 40)
	ending_layer.add_child(title)
	var body := _label("", 17, Color(0.86, 0.88, 0.92))
	body.name = "EndingBody"
	body.position = Vector2(28, 236)
	body.size = Vector2(334, 220)
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ending_layer.add_child(body)
	var again := _button("기록 다시 보기", Vector2(28, 490), Vector2(334, 48))
	again.name = "EndingAction"
	again.pressed.connect(_on_ending_action)
	ending_layer.add_child(again)
	_paint_ending("")


func _paint_ending(ending_id: String) -> void:
	var card := CaseData.ending(ending_id)
	var title := ending_layer.get_node_or_null("EndingTitle") as Label
	var body := ending_layer.get_node_or_null("EndingBody") as Label
	if title:
		title.text = str(card["title"])
	if body:
		var text := str(card["body"])
		if ending_id == "light" and case_run.cloud_opened:
			text += "\n\n클라우드에서 복구한 기록은, 창만 봤다는 편지와 맞지 않습니다."
		body.text = text
	var action := ending_layer.get_node_or_null("EndingAction") as Button
	if action:
		if ending_id == "light" and not case_run.morning:
			action.text = "다음 날 아침"
		else:
			action.text = "기록 다시 보기"


func _on_ending_action() -> void:
	ending_layer.visible = false
	if case_run.ending_id == "light" and not case_run.morning and case_run.morning_ending == "":
		_begin_morning()
		return
	_show_home()
	_schedule_choice_if_ready()


func _begin_morning() -> void:
	StoryClock.begin_morning()
	case_run.begin_morning(StoryClock.clock_text())
	unlocked = false
	_show_lock()


func _schedule_morning_if_ready() -> void:
	if not case_run.can_offer_morning():
		return
	get_tree().create_timer(2.4).timeout.connect(func() -> void:
		if not case_run.can_offer_morning():
			return
		case_run.offer_morning(StoryClock.clock_text())
		_show_banner("메시지", "알 수 없음", "아침 사진을 봤지. 문을 열 거야?")
		if screen == Screen.APP and current_app == "messages":
			_render_app()
	)


func _show_morning_ending() -> void:
	var card := CaseData.morning_ending(case_run.morning_ending)
	var title := ending_layer.get_node_or_null("EndingTitle") as Label
	var body := ending_layer.get_node_or_null("EndingBody") as Label
	var action := ending_layer.get_node_or_null("EndingAction") as Button
	if title:
		title.text = str(card["title"])
	if body:
		body.text = str(card["body"])
	if action:
		action.text = "기록 다시 보기"
	_close_overlays()
	ending_layer.visible = true
	_click()


func _show_ending() -> void:
	case_run.ended = true
	_present_ending("")


func _show_branch_ending() -> void:
	_present_ending(case_run.ending_id)


func _present_ending(ending_id: String) -> void:
	_close_overlays()
	if call_layer:
		call_layer.visible = false
		_call_visible = false
	_paint_ending(ending_id)
	ending_layer.visible = true
	_click()


func _schedule_choice_if_ready() -> void:
	if _choice_armed or not case_run.can_offer_choice():
		return
	_choice_armed = true
	get_tree().create_timer(3.0).timeout.connect(func() -> void:
		_choice_armed = false
		if not case_run.can_offer_choice():
			return
		if ending_layer and ending_layer.visible:
			_schedule_choice_if_ready()
			return
		case_run.offer_choice(StoryClock.clock_text())
		_show_banner("메시지", "알 수 없음", "편지를 읽었구나. 문을 열 거야?")
		if screen == Screen.APP and current_app == "messages":
			_render_app()
	)


func _note_dot_text() -> String:
	var parts: Array[String] = []
	for i in 4:
		parts.append("●" if i < note_digits.length() else "○")
	return "  ".join(parts)


func _on_note_key(key: String) -> void:
	_click()
	if key == "지움":
		if note_digits.length() > 0:
			note_digits = note_digits.substr(0, note_digits.length() - 1)
		_refresh_note_dots()
		return
	if note_digits.length() >= 4:
		return
	note_digits += key
	_refresh_note_dots()
	if note_digits.length() == 4:
		if note_digits == CaseData.PASSCODE:
			notes_unlocked = true
			note_digits = ""
			case_run.note_opened = true
			_schedule_final_if_ready()
			_render_app()
			return
		note_digits = ""
		_refresh_note_dots()
		var hint := stage.get_node_or_null("NoteHint") as Label
		if hint:
			hint.text = "암호가 틀렸습니다. 휴대폰 암호를 다시 입력하세요."


func _refresh_note_dots() -> void:
	var dots := stage.get_node_or_null("NoteDots") as Label
	if dots:
		dots.text = _note_dot_text()


func _note_key(text: String) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.size = Vector2(64, 64)
	btn.add_theme_font_override("font", font)
	btn.add_theme_font_size_override("font_size", 18 if text == "지움" else 24)
	btn.add_theme_color_override("font_color", Color(0.1, 0.1, 0.12))
	btn.add_theme_stylebox_override("normal", _round(Color(0.86, 0.87, 0.9), 32))
	btn.add_theme_stylebox_override("hover", _round(Color(0.8, 0.82, 0.86), 32))
	btn.add_theme_stylebox_override("pressed", _round(Color(0.74, 0.76, 0.8), 32))
	return btn


func _maybe_incoming() -> void:
	if unlocked and not _call_visible and screen == Screen.HOME:
		_show_incoming_call()
	elif unlocked and not _call_visible:
		get_tree().create_timer(2.0).timeout.connect(_maybe_incoming)


func _arm_first_contact() -> void:
	get_tree().create_timer(4.5).timeout.connect(func() -> void:
		if screen == Screen.LOCK:
			_show_banner("메시지", "알 수 없음", "그 주소, 불이 아직 켜져 있더라.")
	)


func _show_banner(app: String, title: String, body: String) -> void:
	banner.visible = true
	banner_title.text = "%s · %s" % [app, title]
	banner_body.text = body
	banner.position.y = -92
	if _banner_tween:
		_banner_tween.kill()
	_banner_tween = create_tween()
	_banner_tween.tween_property(banner, "position:y", 8.0, 0.28)
	_banner_tween.tween_interval(3.4)
	_banner_tween.tween_callback(_hide_banner)
	_click()


func _hide_banner() -> void:
	if banner:
		banner.visible = false
		banner.position.y = -92


func _on_minute(_hour: int, _minute: int) -> void:
	if status_clock:
		status_clock.text = StoryClock.clock_text()


func _set_status_light(light: bool) -> void:
	var col := Color.WHITE if light else Color(0.08, 0.08, 0.1)
	if status_clock:
		status_clock.add_theme_color_override("font_color", col)
	var battery := find_child("Battery", true, false) as Label
	if battery:
		battery.add_theme_color_override("font_color", col)
	if home_indicator:
		home_indicator.color = Color(1, 1, 1, 0.85) if light else Color(0.1, 0.1, 0.12, 0.8)


func _label(text: String, size: int, color: Color) -> Label:
	var lab := Label.new()
	lab.text = text
	lab.add_theme_font_override("font", font)
	lab.add_theme_font_size_override("font_size", size)
	lab.add_theme_color_override("font_color", color)
	lab.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return lab


func _button(text: String, pos: Vector2, size: Vector2) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.position = pos
	btn.size = size
	btn.add_theme_font_override("font", font)
	btn.add_theme_font_size_override("font_size", 16)
	btn.add_theme_color_override("font_color", Color.WHITE)
	btn.add_theme_stylebox_override("normal", _round(Color(0.18, 0.42, 0.86), 14))
	btn.add_theme_stylebox_override("hover", _round(Color(0.22, 0.48, 0.92), 14))
	btn.add_theme_stylebox_override("pressed", _round(Color(0.14, 0.34, 0.74), 14))
	return btn


func _text_button(text: String, pos: Vector2, size: Vector2) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.position = pos
	btn.size = size
	btn.flat = true
	btn.add_theme_font_override("font", font)
	btn.add_theme_font_size_override("font_size", 16)
	btn.add_theme_color_override("font_color", Color.WHITE)
	return btn


func _pad_key(text: String) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.size = Vector2(78, 78)
	btn.add_theme_font_override("font", font)
	btn.add_theme_font_size_override("font_size", 22 if text == "지움" else 28)
	btn.add_theme_color_override("font_color", Color.WHITE)
	btn.add_theme_stylebox_override("normal", _round(Color(1, 1, 1, 0.12), 39))
	btn.add_theme_stylebox_override("hover", _round(Color(1, 1, 1, 0.2), 39))
	btn.add_theme_stylebox_override("pressed", _round(Color(1, 1, 1, 0.32), 39))
	return btn


func _circle_button(text: String, color: Color, pos: Vector2) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.position = pos
	btn.size = Vector2(64, 64)
	btn.add_theme_font_override("font", font)
	btn.add_theme_font_size_override("font_size", 14)
	btn.add_theme_color_override("font_color", Color.WHITE)
	btn.add_theme_stylebox_override("normal", _round(color, 32))
	btn.add_theme_stylebox_override("hover", _round(color.lightened(0.08), 32))
	btn.add_theme_stylebox_override("pressed", _round(color.darkened(0.08), 32))
	return btn


func _round(color: Color, radius: int) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = color
	box.corner_radius_top_left = radius
	box.corner_radius_top_right = radius
	box.corner_radius_bottom_left = radius
	box.corner_radius_bottom_right = radius
	return box


func _flat(color: Color) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = color
	return box


var _shade_press := Vector2.ZERO


func _on_shade_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_shade_press = event.position
		elif _shade_press.y - event.position.y > 36.0 or _shade_press.distance_to(event.position) < 12.0:
			_close_overlays()
	elif event is InputEventScreenTouch:
		if event.pressed:
			_shade_press = event.position
		elif _shade_press.y - event.position.y > 36.0 or _shade_press.distance_to(event.position) < 12.0:
			_close_overlays()


func _scroll_thread_to_end(scroll: ScrollContainer) -> void:
	await get_tree().process_frame
	if is_instance_valid(scroll):
		scroll.scroll_vertical = int(scroll.get_v_scroll_bar().max_value)


func _bubble_height(text: String) -> float:
	var lines := maxi(1, ceili(float(text.length()) / 15.0))
	return 18.0 + float(lines) * 20.0


func _click() -> void:
	if silent_on:
		return
	# Short UI tick. Kept silent on the web until a licensed click sample is added.
	pass
