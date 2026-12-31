class_name PhoneApp
extends AppView

const TABS := [["clock", "tabRecents"], ["person", "tabContacts"], ["keypad", "tabKeypad"]]

var _tab := 0
var _body: Control
var _tabs: Control


func build() -> void:
	if kind == "contacts":
		_tab = 1
	var node := page(Color.WHITE)
	_body = Ui.layer(node)
	_tabs = Ui.blank(node, Rect2(0, Ui.H - 86, Ui.W, 86))
	push(node)


func opened(what: Dictionary) -> void:
	if kind == "contacts":
		refresh()
		return
	os.run.missed = 0
	os.clear_notices("phone")
	os.home.refresh()
	refresh()
	if what.get("page", "") == "blocked":
		pop_all()
		_open_blocked()


func refresh() -> void:
	Ui.clear(_body)
	Ui.clear(_tabs)
	if kind == "contacts":
		_tabs.visible = false
		_contacts()
		return
	Ui.panel(_tabs, Rect2(0, 0, Ui.W, 86), Color("f7f7f9"))
	Ui.panel(_tabs, Rect2(0, 0, Ui.W, 0.7), Ui.LINE)
	for i in TABS.size():
		var tab := Ui.touch(_tabs, Rect2(i * Ui.W / 3.0, 0, Ui.W / 3.0, 60), func() -> void:
			_tab = i
			refresh())
		var tone := Ui.BLUE if i == _tab else Ui.GRAY
		Ui.symbol(tab, TABS[i][0], Rect2(tab.size.x * 0.5 - 13, 8, 26, 26), tone)
		Ui.label(tab, GamePreferences.ui("apps.phone." + str(TABS[i][1])), Rect2(0, 35, tab.size.x, 18), 11, tone, 500, HORIZONTAL_ALIGNMENT_CENTER)
	match _tab:
		0:
			_recents()
		1:
			_contacts()
		2:
			_keypad()


func _recents() -> void:
	os.director.pocket_seen("calls")
	var pan := _titled(GamePreferences.ui("apps.phone.tabRecents"))
	var y := 150.0
	if os.run is TaxiRun:
		y = group(pan.content, y, [{"title": GamePreferences.ui("apps.phone.tabVoicemail"), "sub": "하린 · 02:24 · 14초", "action": func() -> void: os.open_app("voicemail")}])
		y += 12.0
	for entry in os.run.calls:
		var who: String = entry["name"]
		var row := Ui.touch(pan.content, Rect2(0, y, Ui.W, 64), func() -> void: os.call_out(who, "", "no_answer", entry.get("person_id", "")), TouchArea.Feedback.SHADE)
		var is_missed: bool = entry["kind"] == "missed"
		Ui.avatar(row, who, Vector2(38, 32), 42, entry.get("person_id", ""))
		var count: int = entry["count"]
		Ui.label(row, who + (" (%d)" % count if count > 1 else ""), Rect2(72, 9, 200, 26), 17, Ui.RED if is_missed else Ui.INK, 600)
		Ui.label(row, GamePreferences.ui("apps.phone.status." + str(entry["kind"])) + (" · " + str(entry["long"]) if entry.has("long") else ""), Rect2(72, 33, 200, 20), 13, Ui.GRAY)
		var day: int = entry["day"]
		Ui.label(row, entry["time"] if day == StoryClock.day else "%s %s" % [StoryClock.day_name(day), entry["time"]], Rect2(Ui.W - 176, 0, 126, 64), 14, Ui.GRAY, 400, HORIZONTAL_ALIGNMENT_RIGHT)
		Ui.symbol(row, "phone", Rect2(Ui.W - 40, 21, 22, 22), Ui.BLUE)
		Ui.panel(row, Rect2(72, 63.3, Ui.W - 72, 0.7), Ui.LINE)
		y += 64.0
	if not os.run.blocked_contacts().is_empty():
		var row := Ui.touch(pan.content, Rect2(0, y, Ui.W, 56), _open_blocked, TouchArea.Feedback.SHADE)
		Ui.label(row, GamePreferences.ui("apps.phoneSettings.rows.blocked_numbers"), Rect2(20, 0, 200, 56), 16, Ui.INK)
		Ui.label(row, str(os.run.blocked_contacts().size()), Rect2(Ui.W - 100, 0, 60, 56), 16, Ui.GRAY, 400, HORIZONTAL_ALIGNMENT_RIGHT)
		Ui.symbol(row, "forward", Rect2(Ui.W - 34, 20, 16, 16), Color("c4c4c8"))
		y += 56.0
	pan.set_extent(maxf(y + 100.0, pan.size.y + 1.0))


func _contacts() -> void:
	os.director.pocket_seen("contacts")
	var pan := _titled(GamePreferences.ui("apps.phone.tabContacts"))
	var y := 150.0
	if not CaseFile.current.my_card.is_empty():
		var mine := Ui.touch(pan.content, Rect2(0, y, Ui.W, 84), _open_mine, TouchArea.Feedback.SHADE)
		Ui.avatar(mine, CaseFile.current.owner_short, Vector2(46, 42), 58)
		Ui.label(mine, CaseFile.current.owner, Rect2(88, 18, 270, 28), 20, Ui.INK, 600)
		Ui.label(mine, "내 카드", Rect2(88, 45, 270, 20), 13, Ui.GRAY)
		Ui.panel(mine, Rect2(16, 83.3, Ui.W - 16, 0.7), Ui.LINE)
		y += 92.0
	for contact in CaseFile.current.contacts:
		var who: String = contact["name"]
		var row := Ui.touch(pan.content, Rect2(0, y, Ui.W, 60), _open_contact.bind(contact), TouchArea.Feedback.SHADE)
		Ui.avatar(row, who, Vector2(38, 30), 40, contact.get("thread", ""))
		Ui.label(row, who, Rect2(72, 0, 280, 60), 17, Ui.INK, 500)
		Ui.panel(row, Rect2(72, 59.3, Ui.W - 72, 0.7), Ui.LINE)
		y += 60.0
	if CaseFile.current.contacts_footer != "":
		Ui.label(pan.content, CaseFile.current.contacts_footer, Rect2(20, y + 16, Ui.W - 40, 22), 13, Ui.GRAY, 400, HORIZONTAL_ALIGNMENT_CENTER)
		y += 40.0
	pan.set_extent(maxf(y + 100.0, pan.size.y + 1.0))


func _open_blocked() -> void:
	var made := list_page(GamePreferences.ui("apps.phoneSettings.rows.blocked_numbers"), GamePreferences.ui("apps.phone.tabRecents"), Ui.PAPER)
	var rows := os.run.blocked_contacts().map(func(row: Dictionary) -> Dictionary:
		if not row.has("blocked_at"):
			return row
		var stamp := LifeApp.display_date_time(row["blocked_at"], false)
		return row.merged({"sub": GamePreferences.ui("apps.polish.blockedAt", {"stamp": stamp})}))
	if os.director is RoomStory:
		rows.append({"title": "차단된 문자 3개", "action": _room_blocked_texts})
		if os.run.thread_blocked("seoha"):
			rows.append({"title": "차단 해제", "action": func() -> void:
				(os.director as RoomStory).unblock_soyoung()
				pop()
				_open_blocked()})
	var y := group(made["pan"].content, 160, rows, GamePreferences.ui("apps.polish.blockedFooter"))
	made["pan"].set_extent(maxf(Ui.H, y + 28.0))
	push(made["page"])


func _room_blocked_texts() -> void:
	os.run.blocked_messages_seen = true
	var made := list_page("차단된 문자", GamePreferences.ui("apps.phoneSettings.rows.blocked_numbers"), Ui.PAPER)
	Ui.para(made["pan"].content, RoomCase.BLOCKED_TEXTS, Vector2(24, 160), Ui.W - 48, 17, Ui.INK)
	push(made["page"])

## The owner's card shows the same birthday, note and emergency contact as the medical page.
func _open_mine() -> void:
	var case := CaseFile.current
	var made := list_page("내 카드", GamePreferences.ui("apps.phone.tabContacts"), Ui.PAPER)
	var content: Control = made["pan"].content
	Ui.avatar(content, case.owner_short, Vector2(Ui.W * 0.5, 206), 104)
	Ui.label(content, case.owner, Rect2(20, 268, Ui.W - 40, 36), 26, Ui.INK, 600, HORIZONTAL_ALIGNMENT_CENTER)
	var y := group(content, 322, case.my_card["rows"])
	y = group(content, y, [{"title": case.emergency_name, "sub": case.emergency_detail}], case.my_card["footer"])
	var tall := Ui.measure(case.medical_memo, 16, 400, Ui.W - 64).y + 44.0
	var memo := Ui.panel(content, Rect2(16, y, Ui.W - 32, tall), Color.WHITE, 12)
	Ui.label(memo, "의료 메모", Rect2(16, 8, 200, 20), 13, Ui.GRAY)
	Ui.para(memo, case.medical_memo, Vector2(16, 30), Ui.W - 64, 16, Ui.INK)
	made["pan"].set_extent(maxf(y + tall + 50.0, Ui.H + 1.0))
	push(made["page"])


func _open_contact(contact: Dictionary) -> void:
	var who: String = contact["name"]
	var contact_id: String = contact.get("record_id", "")
	if contact_id == "" and contact.has("thread"):
		contact_id = "contact:" + contact["thread"]
	if not contact_id.is_empty():
		os.director.pocket_seen(contact_id)
	var node := page(Ui.PAPER)
	back_button(node, GamePreferences.ui("apps.phone.tabContacts"))
	Ui.avatar(node, who, Vector2(Ui.W * 0.5, 160), 96, contact.get("thread", ""))
	Ui.label(node, who, Rect2(20, 216, Ui.W - 40, 40), 26, Ui.INK, 600, HORIZONTAL_ALIGNMENT_CENTER)
	var top := 284.0
	if contact.has("org"):
		Ui.label(node, contact["org"], Rect2(20, 254, Ui.W - 40, 22), 15, Ui.GRAY, 400, HORIZONTAL_ALIGNMENT_CENTER)
		top = 300.0
	if contact.has("closed"):
		var late := func() -> void:
			os.sound.play("error", -16.0)
			os.alert.present(who, "이른 아침이라 연결하지 않았습니다." if os.run.morning else "늦은 밤이라 연결하지 않았습니다.", [["확인", Callable()]])
		top = group(node, top, [
			{"icon": "phone", "tint": Ui.GREEN, "title": "전화", "value": "휴대전화", "action": late},
			{"icon": "send", "tint": Ui.BLUE, "title": "메시지", "action": late},
		])
	elif contact.has("rows"):
		var y := group(node, 284, contact["rows"], contact["footer"])
		Ui.text_button(node, "전화번호 없음", Rect2(16, y, Ui.W - 32, 44), Ui.GRAY, func() -> void: os.sound.play("error", -16.0))
	else:
		top = group(node, top, [
			{"icon": "phone", "tint": Ui.GREEN, "title": "전화", "value": contact.get("number", "휴대전화"), "action": func() -> void: os.call_out(who, "", "no_answer", contact.get("thread", ""))},
			{"icon": "send", "tint": Ui.BLUE, "title": "메시지", "action": func() -> void:
				os.open_app("messages", {"thread": contact["thread"]})},
		])
	if contact.has("memo"):
		var tall := Ui.measure(contact["memo"], 16, 400, Ui.W - 64).y + 44.0
		var card := Ui.panel(node, Rect2(16, top, Ui.W - 32, tall), Color.WHITE, 12)
		Ui.label(card, "메모", Rect2(16, 8, 200, 20), 13, Ui.GRAY)
		Ui.para(card, contact["memo"], Vector2(16, 30), Ui.W - 64, 16, Ui.INK)
	push(node)


func _keypad() -> void:
	var line := Ui.label(_body, "", Rect2(20, 92, Ui.W - 40, 60), 38, Ui.INK, 400, HORIZONTAL_ALIGNMENT_CENTER)
	DialPad.build(_body, 176, false, func(digit: String) -> void:
		os.sound.tone(digit)
		if line.text.length() < 12:
			line.text += digit)
	var go := Ui.touch(_body, Rect2(Ui.W * 0.5 - 37, 548, 74, 74), func() -> void:
		if line.text != "":
			os.call_out(line.text, "휴대전화", "연결할 수 없는 번호입니다"))
	Ui.panel(go, Rect2(0, 0, 74, 74), Ui.GREEN, 37)
	Ui.symbol(go, "phone", Rect2(20, 20, 34, 34))
	var erase := Ui.touch(_body, Rect2(Ui.W * 0.5 + 72, 560, 52, 52), func() -> void: line.text = line.text.left(-1))
	Ui.symbol(erase, "delete", Rect2(12, 12, 28, 28), Ui.GRAY)


func _titled(title: String) -> Pan:
	var pan := Pan.make(_body, Rect2(0, 0, Ui.W, Ui.H - 86))
	Ui.label(pan.content, title, Rect2(18, 98, Ui.W - 36, 46), 31, Ui.INK, 700)
	Ui.panel(_body, Rect2(0, 0, Ui.W, 54), Color.WHITE)
	return pan
