class_name MessagesApp
extends AppView

const THREAD_TOP := 106.0
const BUBBLE_WIDTH := 252.0
## Shown while someone waits for the record behind an answer.
const RECORD_APPS := {"대화": "messages", "문자": "messages", "방문 기록": "browser"}
const RECORD_TONE := Color("c96a00")
const RECORD_CHIP := "근거가 되는 기록 고르기"

var open_thread := ""

var _list: Pan
var _watch_reading: Label
var _thread_pan: Pan
var _tray: Control
var _bar: Control
var _field: Label
var _edge: Control
## How much taller the field is than one line, for words the owner left in it.
var _tall := 0.0
var _send: TouchArea
var _keys: Keyboard
var _raise := 0.0
var _raise_motion: Tween
var _draft := {}
var _typing := {}
var _dots: TypingBubble
## At a fork in the story the page darkens and the answers become a sheet of cards. A card is picked first and
## sent by a second touch.
## The player is being asked for their own name, and how far that field is lifted above the keyboard.
var _naming := false
var _name_lift := 0.0
var _veil: Control
var _picked := ""


func build() -> void:
	var made := list_page("메시지")
	_list = made["pan"]
	push(made["page"])
	refresh()


func opened(what: Dictionary) -> void:
	var tid := str(what.get("thread", ""))
	if tid != "" and tid == open_thread and pages.size() > 2:
		pop()
	if tid == "" or tid == open_thread:
		_mark_read()
		## Something read in another app may have given the player new words.
		if open_thread != "" and _draft.is_empty():
			_fill_tray()
		return
	if open_thread != "":
		pop_all()
		_forget_thread()
	_open(tid)


func left() -> void:
	if _raise > 0.0 and _draft.is_empty():
		_lift_keys(0.0)


func is_showing(tid: String) -> bool:
	return open_thread == tid and pages.size() == 2


func page_popped() -> void:
	if pages.size() > 1:
		_mark_read()
		return
	_forget_thread()
	refresh()
	os.director.stepped_away()


func refresh() -> void:
	_fill_list()
	if open_thread != "":
		_mark_read()
		_drop_stale_draft()
		_fill_tray()
		_fill_thread(true)


func set_typing(tid: String, on: bool) -> void:
	if on == _typing.get(tid, false):
		return
	_typing[tid] = on
	if open_thread != tid:
		return
	if on:
		_fill_thread(true)
	elif _dots != null and is_instance_valid(_dots):
		## Left in place while it fades. If a message is what ended it, the next fill clears it at once.
		_dots.fade_out()
		_dots = null


func _forget_thread() -> void:
	open_thread = ""
	_draft = {}
	_picked = ""
	_veil = null
	_naming = false
	_name_lift = 0.0
	_raise = 0.0


func _mark_read() -> void:
	if open_thread == "" or not os.is_reading(open_thread):
		return
	os.run.thread_by_id(open_thread)["unread"] = false
	os.clear_notices("messages", open_thread)
	os.director.thread_seen(open_thread)
	os.home.refresh()


func _fill_list() -> void:
	var content := _list.content
	for child in content.get_children().slice(1):
		child.queue_free()
	var y := 150.0
	for thread in os.run.threads_by_time():
		if thread["messages"].is_empty():
			continue
		var tid: String = thread["id"]
		var row := Ui.touch(content, Rect2(0, y, Ui.W, 80), _open.bind(tid), TouchArea.Feedback.SHADE)
		if thread["unread"]:
			Ui.panel(row, Rect2(10, 34, 11, 11), Ui.BLUE, 6)
		Ui.avatar(row, thread["name"], Vector2(54, 40), 50)
		Ui.label(row, thread["name"], Rect2(92, 10, 180, 24), 17, Ui.INK, 600)
		var day: int = CaseRuntime.day_of(thread)
		var stamp: String = thread["time"] if day == StoryClock.day else StoryClock.day_name(day)
		Ui.label(row, stamp, Rect2(Ui.W - 126, 10, 92, 24), 15, Ui.GRAY, 400, HORIZONTAL_ALIGNMENT_RIGHT)
		Ui.symbol(row, "forward", Rect2(Ui.W - 30, 15, 15, 15), Color("c4c4c8"))
		var draft := "" if thread["unread"] else os.run.draft(tid)
		var preview := Ui.para(row, thread["preview"] if draft == "" else "작성 중: " + draft, Vector2(92, 32), Ui.W - 122, 15, Ui.GRAY, 400, HORIZONTAL_ALIGNMENT_LEFT, -2)
		preview.max_lines_visible = 2
		preview.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		Ui.panel(row, Rect2(92, 79.3, Ui.W - 92, 0.7), Ui.LINE)
		y += 80.0
	if os.run is TaxiRun:
		var deleted := Ui.touch(content, Rect2(0, y, Ui.W, 56), _open_taxi_deleted, TouchArea.Feedback.SHADE)
		Ui.label(deleted, "최근 삭제된 메시지", Rect2(24, 0, Ui.W - 48, 56), 17, Ui.BLUE, 600)
		y += 56.0
	_list.set_extent(maxf(y + 60.0, Ui.H + 1.0))


func _open_taxi_deleted() -> void:
	var run := os.run as TaxiRun
	if run.restored_chat_erased:
		push(_taxi_deleted_page(false))
		return
	push(lock_page("최근 삭제된 메시지", "삭제된 대화를 보려면 암호를 입력하세요.", "0922",
		"암호가 틀렸습니다.", "문자", Ui.BLUE, func() -> void:
			run.pocket_read["taxi:restored_chat"] = true
			replace_top(_taxi_deleted_page(true))))


func _taxi_deleted_page(restored: bool) -> TouchArea:
	var made := list_page("최근 삭제된 메시지", "문자")
	var scroll: Pan = made["pan"]
	var content := scroll.content
	if not restored:
		Ui.para(content, "복원할 수 있는 메시지가 없습니다.", Vector2(24, 130), Ui.W - 48, 17, Ui.GRAY)
		return made["page"]
	var conversation := """12월 23일 · 언니와의 대화

02:12  지안: 언니 나 어떡해
02:12  지안: 하린이가 숨을 안 쉬어
02:12  언니: 119 불렀어?
02:12  지안: 지금 누르려고
02:13  언니: 부르지 마. 내가 제일 빨라. 3분이면 가. 너는 거기서 나가.
02:21  언니: 탔어? 집으로 가.
02:29  언니: 지안아 답해.
02:34  언니: 하린이 폰으로 전화한 거 나야. 언니가 봤어. 이미 늦었어. 이 대화 지워."""
	var transcript := Ui.para(content, conversation, Vector2(24, 154), Ui.W - 48, 17, Ui.INK)
	var photo_top := transcript.position.y + transcript.size.y + 20.0
	PhotoScene.make(content, "taxi_room", Rect2(24, photo_top, Ui.W - 48, 260)).whole = true
	scroll.set_extent(photo_top + 290.0)
	return made["page"]


func _open(tid: String) -> void:
	open_thread = tid
	_draft = {}
	_picked = ""
	_veil = null
	_naming = false
	_name_lift = 0.0
	_raise = 0.0
	var thread := os.run.thread_by_id(tid)
	var node := page(Color.WHITE)
	_thread_pan = Pan.make(node, Rect2(0, THREAD_TOP, Ui.W, 400))
	_thread_pan.tappable = false
	_tray = Ui.blank(node, Rect2(0, 0, Ui.W, 10))
	_bar = Ui.blank(node, Rect2(0, 0, Ui.W, 60))
	_keys = Keyboard.new()
	_keys.sound = os.sound
	node.add_child(_keys)
	var head := Ui.panel(node, Rect2(0, 0, Ui.W, THREAD_TOP), Color("f7f7f9"))
	Ui.panel(head, Rect2(0, THREAD_TOP - 0.7, Ui.W, 0.7), Ui.LINE)
	Ui.avatar(head, thread["name"], Vector2(Ui.W * 0.5, 66), 36)
	Ui.label(head, thread["name"], Rect2(80, 84, Ui.W - 160, 20), 12, Ui.INK, 500, HORIZONTAL_ALIGNMENT_CENTER)
	_watch_reading = null
	if tid == DormCase.WATCH_THREAD and os.run is DormRun:
		_watch_reading = Ui.label(head, "", Rect2(Ui.W - 128, 55, 113, 42), 12, Ui.BLUE, 600, HORIZONTAL_ALIGNMENT_RIGHT)
		refresh_watch_reading()
	var others := os.run.unread_count() - int(thread["unread"])
	back_button(node, str(others) if others > 0 else "")
	Ui.panel(_bar, Rect2(0, 0, Ui.W, 112), Color.WHITE)
	if thread.has("service") or os.run.thread_blocked(tid):
		## A company's number: nothing to write back to, and nobody to ring.
		var unavailable := "차단한 연락처입니다. 설정에서 해제할 수 있습니다." if os.run.thread_blocked(tid) else "이 번호로는 답장할 수 없습니다."
		Ui.label(_bar, unavailable, Rect2(0, 8, Ui.W, 38), 14, Ui.GRAY, 400, HORIZONTAL_ALIGNMENT_CENTER)
		_bar.position.y = Ui.H - 82.0
		## The writing field still exists for the rest of this page, out of sight.
		_bar = Ui.blank(Ui.blank(node, Rect2(Ui.W * 2.0, 0, 10, 10)), Rect2(0, 0, Ui.W, 60))
	else:
		if _watch_reading == null:
			var dial := Ui.touch(node, Rect2(Ui.W - 54, 54, 44, 40), func() -> void: os.call_out(thread["name"]))
			Ui.symbol(dial, "phone", Rect2(9, 8, 24, 24), Ui.BLUE)
	var plus := Ui.touch(_bar, Rect2(8, 8, 36, 38), _open_records)
	Ui.panel(plus, Rect2(2, 3, 32, 32), Color("e9e9eb"), 16)
	Ui.symbol(plus, "plus", Rect2(8, 9, 20, 20), Ui.GRAY)
	Ui.label(plus, "＋", Rect2(0, 0, 36, 38), 1, Color(0, 0, 0, 0))
	var edge := Ui.panel(_bar, Rect2(48, 8, Ui.W - 62, 38), Color.WHITE, 19)
	_edge = edge
	var border := Ui.box(Color.WHITE, 19)
	border.border_color = Color("c9c9ce")
	border.set_border_width_all(1)
	edge.add_theme_stylebox_override("panel", border)
	_field = Ui.label(_bar, "", Rect2(62, 8, Ui.W - 126, 38), 16, Ui.INK)
	_field.text_overrun_behavior = TextServer.OVERRUN_TRIM_CHAR
	_send = Ui.touch(_bar, Rect2(Ui.W - 50, 10, 34, 34), _send_draft)
	Ui.panel(_send, Rect2(1, 1, 32, 32), Ui.BLUE, 16)
	Ui.symbol(_send, "send", Rect2(7, 7, 20, 20))
	_keys.typed.connect(func(text: String) -> void: _set_field(text))
	_keys.finished.connect(func() -> void: _send.visible = true)
	push(node)
	_set_field("")
	_send.visible = false
	_fill_tray()
	_fill_thread(false)
	_layout(0.0)
	_thread_pan.to_end(false)
	_mark_read()
	_fill_list()


func refresh_watch_reading() -> void:
	if open_thread != DormCase.WATCH_THREAD or not is_instance_valid(_watch_reading):
		return
	var run := os.run as DormRun
	_watch_reading.text = "심박 %d\n걸음 %d" % [run.watch_pulse(), run.watch_steps] if run.watch_linked and not run.morning else ""


func _set_field(text: String) -> void:
	## Until the first record is sent, the empty field explains the ＋ beside it.
	var draft := os.run.draft(open_thread)
	if text == "" and draft != "":
		text = draft
	var rest := "메시지" if os.run.scene != "" or os.run.has_sent_record() or os.run.evidence().is_empty() else "＋ 를 눌러 본 기록 보내기"
	_field.text = text if text != "" else rest
	_field.add_theme_color_override("font_color", Ui.INK if text != "" else Color("b9b9bf"))
	var left := text != "" and text == draft
	var lines := Ui.measure(text, 16, 400, _field.size.x).y / Ui.measure("가", 16, 400, _field.size.x).y if left else 1.0
	_field.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY if lines > 1.5 else TextServer.AUTOWRAP_OFF
	_tall = 22.0 if lines > 1.5 else 0.0
	_field.size.y = 38.0 + _tall
	_edge.size.y = 38.0 + _tall
	_layout(_raise)


## Replies the player can choose. They stay visible until one is really sent.
func _fill_tray() -> void:
	## A name half typed stays where it is.
	if _naming and os.run.name_asked == open_thread:
		return
	Ui.clear(_tray)
	var replies := os.run.open_replies(open_thread)
	var forked := replies.any(_decides)
	_darken(forked)
	if forked:
		_fill_fork(replies)
		return
	if _naming != (os.run.name_asked == open_thread):
		_naming = not _naming
		_bar.visible = not _naming
	if _naming:
		_fill_name()
		return
	var y := 4.0
	for reply in replies:
		var text: String = reply["label"]
		var wide := Ui.measure(text, 16).x + 32.0
		var chip := Ui.touch(_tray, Rect2(Ui.W - 14 - wide, y, wide, 38), _choose.bind(reply))
		var chosen: bool = _draft.get("label", "") == text
		var style := Ui.box(Color(Ui.BLUE, 0.12 if chosen else 0.0), 19)
		style.border_color = Ui.BLUE
		style.set_border_width_all(1)
		Ui.panel(chip, Rect2(0, 0, wide, 38), Color.WHITE, 19).add_theme_stylebox_override("panel", style)
		Ui.label(chip, text, Rect2(0, 0, wide, 38), 16, Ui.BLUE, 400, HORIZONTAL_ALIGNMENT_CENTER)
		y += 44.0
	if os.run.awaits_record(open_thread):
		## Not a bubble of the player's own, so it is not blue.
		var wide := Ui.measure(RECORD_CHIP, 16, 600).x + 58.0
		var chip := Ui.touch(_tray, Rect2(Ui.W - 14 - wide, y, wide, 38), _open_records)
		Ui.panel(chip, Rect2(0, 0, wide, 38), RECORD_TONE, 19)
		Ui.symbol(chip, "search", Rect2(15, 10, 18, 18))
		Ui.label(chip, RECORD_CHIP, Rect2(40, 0, wide - 56, 38), 16, Color.WHITE, 600)
		y += 44.0
	_tray.size.y = y
	_layout(_raise)


## Someone has asked who is holding the phone. This is the one line the player writes themselves.
func _fill_name() -> void:
	var field := LineEdit.new()
	field.max_length = 8
	field.text = EndingRecord.plate_name()
	field.placeholder_text = "이름 또는 별명"
	field.context_menu_enabled = false
	field.mouse_filter = Control.MOUSE_FILTER_IGNORE
	field.add_theme_font_override("font", Ui.font(400))
	field.add_theme_font_size_override("font_size", 17)
	field.add_theme_color_override("font_color", Ui.INK)
	field.add_theme_color_override("font_placeholder_color", Color("b9b9bf"))
	field.add_theme_color_override("caret_color", Ui.BLUE)
	for look in ["normal", "focus"]:
		var shape := Ui.box(Color.WHITE, 20)
		shape.border_color = Ui.BLUE
		shape.set_border_width_all(1)
		shape.content_margin_left = 16
		field.add_theme_stylebox_override(look, shape)
	var row := Ui.touch(_tray, Rect2(16, 6, Ui.W - 104, 42), func() -> void:
		field.grab_focus()
		field.edit())
	row.add_child(field)
	field.size = row.size
	var send := func(_typed := "") -> void:
		var name := field.text.strip_edges()
		if name != "":
			_name_done(name)
	field.text_submitted.connect(send)
	## The device's own keyboard comes up over the lower part of the screen.
	field.focus_entered.connect(func() -> void: _lift_name(300.0))
	field.focus_exited.connect(func() -> void: _lift_name(0.0))
	Ui.fill_button(_tray, "보내기", Rect2(Ui.W - 80, 6, 66, 42), Ui.BLUE, send)
	Ui.text_button(_tray, "나중에 말할게요", Rect2(16, 54, 150, 32), Ui.BLUE, func() -> void: _name_done(""), 15)
	Ui.label(_tray, "이름은 이 기기에만 저장됩니다.", Rect2(166, 54, Ui.W - 184, 32), 12, Ui.GRAY, 400, HORIZONTAL_ALIGNMENT_RIGHT)
	_tray.size.y = 96.0
	_name_lift = 0.0
	_layout(0.0)


func _name_done(name: String) -> void:
	_name_lift = 0.0
	os.director.name_given(name)


func _lift_name(to: float) -> void:
	if not _naming:
		return
	_name_lift = to
	_layout(0.0)


## Only these answers lead to an ending.
static func _decides(reply: Dictionary) -> bool:
	return reply.has("ending") or reply.has("morning")


func deciding() -> bool:
	return _veil != null


func _darken(on: bool) -> void:
	var node := _tray.get_parent() as Control
	_bar.visible = not on
	if on == (_veil != null):
		return
	node.set_meta("dark", on)
	if not on:
		_picked = ""
		var old := _veil
		_veil = null
		var fade := old.create_tween()
		fade.tween_property(old, "modulate:a", 0.0, 0.5)
		fade.tween_callback(old.queue_free)
		return
	_draft = {}
	_keys.stop()
	_veil = Ui.gradient(node, Rect2(0, 0, Ui.W, Ui.H), Color(0.03, 0.04, 0.08, 0.66), Color(0.03, 0.04, 0.08, 0.9))
	node.move_child(_tray, -1)
	for part: Control in [_veil, _tray]:
		part.modulate.a = 0.0
		part.create_tween().tween_property(part, "modulate:a", 1.0, 0.7)
	os.sound.play("guide", -10.0)
	Input.vibrate_handheld(70)


## The question again, large, and one wide card for every answer.
func _fill_fork(replies: Array) -> void:
	var gold := Color("e8b45a")
	var asked := ""
	for entry in os.run.thread_by_id(open_thread)["messages"]:
		if entry["from"] == "them" and str(entry["text"]) != "":
			asked = entry["text"]
	var sheet := Ui.panel(_tray, Rect2(0, 0, Ui.W, 10), Color("12141d"), 30)
	Ui.panel(sheet, Rect2(Ui.W * 0.5 - 18, 24, 36, 2), gold, 1)
	var y := 42.0
	asked = asked.replace(". ", ".\n").replace("? ", "?\n")
	y += Ui.para(sheet, asked, Vector2(30, y), Ui.W - 60, 21, Color.WHITE, 600, HORIZONTAL_ALIGNMENT_CENTER, 4).size.y + 20.0
	for reply in replies:
		var text: String = reply["label"]
		var picked := _picked == text
		var card := Ui.touch(sheet, Rect2(20, y, Ui.W - 40, 62), _touch_card.bind(reply), TouchArea.Feedback.SHADE)
		card.shade_radius = 18.0
		card.shade_color = Color(1, 1, 1, 0.12)
		var style := Ui.box(Color(gold, 0.16) if picked else Color(1, 1, 1, 0.07), 18)
		style.border_color = gold if picked else Color(1, 1, 1, 0.2)
		style.set_border_width_all(2 if picked else 1)
		var face := Ui.panel(card, Rect2(Vector2.ZERO, card.size), Color.WHITE, 18)
		face.add_theme_stylebox_override("panel", style)
		face.show_behind_parent = true
		Ui.label(card, text, Rect2(20, 0, card.size.x - 40, 62), 18, Color.WHITE, 600)
		if picked:
			Ui.panel(card, Rect2(card.size.x - 88, 14, 74, 34), gold, 17)
			Ui.label(card, "보내기", Rect2(card.size.x - 88, 14, 74, 34), 15, Color("241a08"), 700, HORIZONTAL_ALIGNMENT_CENTER)
		elif _picked != "":
			card.modulate.a = 0.42
		y += 72.0
	Ui.label(sheet, "보낸 답은 취소할 수 없습니다.", Rect2(0, y + 2, Ui.W, 22), 13, Color(1, 1, 1, 0.45), 400, HORIZONTAL_ALIGNMENT_CENTER)
	y += 60.0
	sheet.size.y = y + 30.0
	_tray.size.y = y
	_layout(0.0)


func _touch_card(reply: Dictionary) -> void:
	if _picked != reply["label"]:
		_picked = reply["label"]
		os.sound.key()
		Input.vibrate_handheld(25)
		_fill_tray()
		return
	Input.vibrate_handheld(90)
	_picked = ""
	os.director.reply_sent(open_thread, reply)


func _choose(reply: Dictionary) -> void:
	_draft = reply
	_send.visible = false
	_fill_tray()
	_lift_keys(1.0)
	_keys.type_out(reply["label"])


## A half-typed reply goes away when the conversation has moved past it.
func _drop_stale_draft() -> void:
	var replies := os.run.open_replies(open_thread)
	if _draft.is_empty() or replies.any(func(reply: Dictionary) -> bool: return reply["label"] == _draft["label"]):
		return
	_draft = {}
	_keys.stop()
	_set_field("")
	_send.visible = false
	_lift_keys(0.0)


func _open_records() -> void:
	if open_thread == "":
		return
	_draft = {}
	_keys.stop()
	_set_field("")
	_send.visible = false
	_lift_keys(0.0)
	var node := page(Ui.PAPER)
	var pan := Pan.make(node, Rect2(0, 98, Ui.W, Ui.H - 98))
	back_button(node, "메시지")
	Ui.label(node, "기록 보내기", Rect2(90, 58, Ui.W - 180, 32), 17, Ui.INK, 600, HORIZONTAL_ALIGNMENT_CENTER)
	var items := os.run.evidence()
	var y := 12.0
	if items.is_empty():
		Ui.para(pan.content, "아직 열어 본 기록이 없습니다.", Vector2(28, 24), Ui.W - 56, 16, Ui.GRAY, 400, HORIZONTAL_ALIGNMENT_CENTER)
		y = 80.0
	for item in items:
		var row := Ui.touch(pan.content, Rect2(16, y, Ui.W - 32, 72), _send_record.bind(str(item["id"])), TouchArea.Feedback.SHADE)
		Ui.panel(row, Rect2(0, 0, Ui.W - 32, 72), Color.WHITE, 14)
		if item.has("scene") and str(item["scene"]) != "":
			PhotoScene.make(row, item["scene"], Rect2(10, 10, 52, 52)).radius = 8.0
		else:
			Ui.image(row, HomeScreen.icon_asset(_app_of(item)), Rect2(12, 12, 48, 48))
		Ui.label(row, item["title"], Rect2(74, 12, Ui.W - 120, 26), 16, Ui.INK, 600)
		Ui.label(row, item["kind"], Rect2(74, 38, Ui.W - 120, 22), 13, Ui.GRAY)
		y += 80.0
	pan.set_extent(maxf(y + 24.0, pan.size.y + 1.0))
	push(node)


## The app a record comes from, so each kind wears the icon it has on the home screen.
static func _app_of(item: Dictionary) -> String:
	var app := str(item["id"]).get_slice(":", 1) if str(item["id"]).begins_with("app:") else str(RECORD_APPS.get(item["kind"], HomeScreen.NAMES.find_key(item["kind"])))
	if app == "calls":
		app = "phone"
	return app if HomeScreen.NAMES.has(app) else "notes"


func _send_record(item_id: String) -> void:
	pop()
	os.director.evidence_sent(open_thread, item_id)
	_set_field("")


func _send_draft() -> void:
	if _draft.is_empty():
		return
	var reply := _draft
	_draft = {}
	_keys.stop()
	_set_field("")
	_send.visible = false
	_lift_keys(0.0)
	os.director.reply_sent(open_thread, reply)


func _lift_keys(to: float) -> void:
	if _raise_motion:
		_raise_motion.kill()
	_raise_motion = create_tween().set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
	_raise_motion.tween_method(_layout, _raise, to, 0.38)


func _layout(raise: float) -> void:
	_raise = raise
	_keys.position.y = Ui.H - Keyboard.TALL * raise
	_bar.position.y = _keys.position.y - lerpf(82.0, 54.0, raise) - _tall
	if _naming:
		_tray.position.y = Ui.H - 34.0 - _tray.size.y - _name_lift
	else:
		_tray.position.y = Ui.H - _tray.size.y if _veil != null else _bar.position.y - _tray.size.y
	var stuck := _thread_pan.at_end()
	_thread_pan.size.y = _tray.position.y - THREAD_TOP
	if stuck or raise > 0.0:
		_thread_pan.jump_to(_thread_pan.limit())


func _fill_thread(animated: bool) -> void:
	var content := _thread_pan.content
	var before := content.get_meta("count", 0) as int
	var at_end := _thread_pan.at_end()
	var writing := _dots != null and is_instance_valid(_dots) and _dots.get_parent() == content and not _dots.is_queued_for_deletion()
	Ui.clear(content)
	_dots = null
	var messages: Array = os.run.thread_by_id(open_thread)["messages"]
	var y := 8.0
	var last_mine := -1
	for i in messages.size():
		if messages[i]["from"] == "me":
			last_mine = i
	for i in messages.size():
		var message: Dictionary = messages[i]
		if i == 0 or CaseRuntime.stamp(message) - CaseRuntime.stamp(messages[i - 1]) > 15:
			Ui.label(content, "%s %s" % [StoryClock.day_name(CaseRuntime.day_of(message)), message["time"]], Rect2(0, y + 4, Ui.W, 22), 12, Ui.GRAY, 500, HORIZONTAL_ALIGNMENT_CENTER)
			y += 32.0
		if message.has("synced_deleted"):
			Ui.label(content, "메시지가 삭제되었습니다.", Rect2(0, y + 2, Ui.W, 22), 12, Ui.GRAY, 400, HORIZONTAL_ALIGNMENT_CENTER)
			y += 32.0
			continue
		if message.has("unsent"):
			Ui.label(content, "%s님이 메시지 전송을 취소했습니다." % os.run.thread_by_id(open_thread)["name"], Rect2(0, y + 2, Ui.W, 22), 12, Ui.GRAY, 400, HORIZONTAL_ALIGNMENT_CENTER)
			y += 32.0
			continue
		var mine: bool = message["from"] == "me"
		var ends: bool = i == messages.size() - 1 or messages[i + 1]["from"] != message["from"] or CaseRuntime.stamp(messages[i + 1]) - CaseRuntime.stamp(message) > 15
		var bubble: Control
		if message.has("photo"):
			bubble = _photo(content, message, y)
		elif message.has("evidence"):
			bubble = _sent_record(content, message, y)
		else:
			bubble = _bubble(content, message["text"], mine, ends, y)
		if animated and i >= before:
			_pop_in(bubble, mine)
		y += bubble.size.y + (9.0 if ends else 3.0)
		if message.has("scheduled"):
			Ui.label(content, str(message["scheduled"]), Rect2(16, y - 4, Ui.W - 32, 18), 11, Ui.GRAY)
			y += 16.0
		elif message.has("watch_origin"):
			var sent := str(message["watch_origin"])
			if mine and i == last_mine:
				sent += " · 표시됨"
			if not mine:
				Ui.symbol(content, "clock", Rect2(16, y - 1, 12, 12), Ui.GRAY)
			var inset := 16.0 if mine else 34.0
			Ui.label(content, sent, Rect2(inset, y - 4, Ui.W - 16 - inset, 18), 11, Ui.GRAY, 400,
				HORIZONTAL_ALIGNMENT_RIGHT if mine else HORIZONTAL_ALIGNMENT_LEFT)
			y += 16.0
		elif i == last_mine:
			var answered: bool = i < messages.size() - 1 or _typing.get(open_thread, false)
			Ui.label(content, "읽음" if answered else "전송됨", Rect2(0, y - 7, Ui.W - 18, 18), 11, Ui.GRAY, 500, HORIZONTAL_ALIGNMENT_RIGHT)
			y += 16.0
	if _typing.get(open_thread, false):
		_dots = TypingBubble.make(content, Vector2(16, y))
		if not writing:
			_dots.appear()
		y += _dots.size.y + 10.0
	content.set_meta("count", messages.size())
	_thread_pan.set_extent(y + 6.0)
	if animated and (at_end or messages.size() > before and messages.back()["from"] == "me"):
		_thread_pan.to_end(true)


## Swiping in the viewer stays within the photos this conversation has received so far.
func _photo(parent: Node, message: Dictionary, y: float) -> Control:
	var known := CaseFile.current.received_photos()
	var photos := []
	var index := 0
	for entry in os.run.thread_by_id(open_thread)["messages"]:
		if entry.has("photo") and not entry.has("synced_deleted"):
			if entry == message:
				index = photos.size()
			var photo: Dictionary = known[entry["photo"]].duplicate()
			if photo["taken"] == "":
				photo["taken"] = "%s %s" % [StoryClock.date_of(CaseRuntime.day_of(entry)), entry["time"]]
			photos.append(photo)
	var spot := Rect2(16, y, 186, 248)
	var node := Ui.touch(parent, spot, func() -> void:
		PhotoViewer.open(self, photos, index, Rect2(spot.position + Vector2(0, THREAD_TOP - _thread_pan.offset), spot.size)))
	PhotoScene.make(node, photos[index]["scene"], Rect2(Vector2.ZERO, spot.size)).radius = 18.0
	return node


func _sent_record(parent: Node, message: Dictionary, y: float) -> Control:
	var item := os.run.evidence_item(str(message["evidence"]))
	var title := str(message["text"])
	if item.is_empty():
		return _bubble(parent, title, true, true, y)
	if item.has("scene") and str(item["scene"]) != "":
		var photo: Dictionary = item.get("photo", {"id": item["id"], "scene": item["scene"], "place": item["kind"], "taken": "", "caption": item["body"], "file": item["title"]})
		var spot := Rect2(Ui.W - 16 - 186, y, 186, 248)
		var node := Ui.touch(parent, spot, func() -> void:
			PhotoViewer.open(self, [photo], 0, Rect2(spot.position + Vector2(0, THREAD_TOP - _thread_pan.offset), spot.size)))
		PhotoScene.make(node, photo["scene"], Rect2(Vector2.ZERO, spot.size)).radius = 18.0
		return node
	var extent := Vector2(220, 78)
	var card := Ui.blank(parent, Rect2(Vector2(Ui.W - 16 - extent.x, y), extent))
	Ui.panel(card, Rect2(Vector2.ZERO, extent), Color("dcebff"), 16)
	Ui.image(card, HomeScreen.icon_asset(_app_of(item)), Rect2(12, 9, 17, 17))
	Ui.label(card, item["kind"], Rect2(34, 8, extent.x - 48, 18), 12, Ui.BLUE, 600)
	Ui.label(card, title, Rect2(14, 28, extent.x - 28, 24), 16, Ui.INK, 600)
	var line := str(item["body"]).get_slice("\n", 0)
	Ui.label(card, line, Rect2(14, 52, extent.x - 28, 18), 13, Ui.GRAY)
	return card


func _bubble(parent: Node, text: String, mine: bool, tail: bool, y: float) -> Control:
	var words := Ui.measure(text, 16, 400, BUBBLE_WIDTH - 28)
	var extent := Vector2(ceilf(words.x) + 29.0, words.y + 13.0)
	var node := Ui.blank(parent, Rect2(Vector2(Ui.W - 16 - extent.x if mine else 16.0, y), extent))
	var tone := Ui.BLUE if mine else Ui.BUBBLE
	if tail:
		var flick := Ui.symbol(node, "tail", Rect2(extent.x - 13 if mine else -6.0, extent.y - 19, 19, 20), tone)
		flick.flip_h = not mine
	Ui.panel(node, Rect2(Vector2.ZERO, extent), tone, 18)
	Ui.para(node, text, Vector2(14, 6), extent.x - 27, 16, Color.WHITE if mine else Ui.INK)
	return node


func _pop_in(node: Control, mine: bool) -> void:
	node.pivot_offset = Vector2(node.size.x if mine else 0.0, node.size.y)
	node.scale = Vector2.ONE * 0.6
	node.modulate.a = 0.0
	var pop_tween := node.create_tween().set_parallel().set_ease(Tween.EASE_OUT)
	pop_tween.tween_property(node, "scale", Vector2.ONE, 0.34).set_trans(Tween.TRANS_BACK)
	pop_tween.tween_property(node, "modulate:a", 1.0, 0.14)
