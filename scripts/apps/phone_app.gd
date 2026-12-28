class_name PhoneApp
extends AppView

const TABS := [["clock", "최근 통화"], ["person", "연락처"], ["keypad", "키패드"]]

var _tab := 0
var _body: Control
var _tabs: Control


func build() -> void:
	var node := page(Color.WHITE)
	_body = Ui.layer(node)
	_tabs = Ui.blank(node, Rect2(0, Ui.H - 86, Ui.W, 86))
	push(node)


func opened(_what: Dictionary) -> void:
	os.run.missed = 0
	os.clear_notices("phone")
	os.home.refresh()
	refresh()


func refresh() -> void:
	Ui.clear(_body)
	Ui.clear(_tabs)
	Ui.panel(_tabs, Rect2(0, 0, Ui.W, 86), Color("f7f7f9"))
	Ui.panel(_tabs, Rect2(0, 0, Ui.W, 0.7), Ui.LINE)
	for i in TABS.size():
		var tab := Ui.touch(_tabs, Rect2(i * Ui.W / 3.0, 0, Ui.W / 3.0, 60), func() -> void:
			_tab = i
			refresh())
		var tone := Ui.BLUE if i == _tab else Ui.GRAY
		Ui.symbol(tab, TABS[i][0], Rect2(tab.size.x * 0.5 - 13, 8, 26, 26), tone)
		Ui.label(tab, TABS[i][1], Rect2(0, 35, tab.size.x, 18), 11, tone, 500, HORIZONTAL_ALIGNMENT_CENTER)
	match _tab:
		0:
			_recents()
		1:
			_contacts()
		2:
			_keypad()


func _recents() -> void:
	var pan := _titled("최근 통화")
	var y := 150.0
	for entry in os.run.calls:
		var who: String = entry["name"]
		var row := Ui.touch(pan.content, Rect2(0, y, Ui.W, 64), func() -> void: os.call_out(who), TouchArea.Feedback.SHADE)
		var is_missed: bool = entry["kind"] == "부재중"
		Ui.avatar(row, who, Vector2(38, 32), 42)
		var count: int = entry["count"]
		Ui.label(row, who + (" (%d)" % count if count > 1 else ""), Rect2(72, 9, 200, 26), 17, Ui.RED if is_missed else Ui.INK, 600)
		Ui.label(row, {"부재중": "부재중 전화", "수신": "수신 전화", "발신": "발신 전화"}[entry["kind"]], Rect2(72, 33, 200, 20), 13, Ui.GRAY)
		var day: int = entry["day"]
		Ui.label(row, entry["time"] if day == StoryClock.day else "%s %s" % [StoryClock.day_name(day), entry["time"]], Rect2(Ui.W - 176, 0, 126, 64), 14, Ui.GRAY, 400, HORIZONTAL_ALIGNMENT_RIGHT)
		Ui.symbol(row, "phone", Rect2(Ui.W - 40, 21, 22, 22), Ui.BLUE)
		Ui.panel(row, Rect2(72, 63.3, Ui.W - 72, 0.7), Ui.LINE)
		y += 64.0
	pan.set_extent(maxf(y + 100.0, pan.size.y + 1.0))


func _contacts() -> void:
	var pan := _titled("연락처")
	var y := 150.0
	for who in ["엄마", "윤재", CaseData.EMERGENCY_NAME]:
		var row := Ui.touch(pan.content, Rect2(0, y, Ui.W, 60), _open_contact.bind(who), TouchArea.Feedback.SHADE)
		Ui.avatar(row, who, Vector2(38, 30), 40)
		Ui.label(row, who, Rect2(72, 0, 280, 60), 17, Ui.INK, 500)
		Ui.panel(row, Rect2(72, 59.3, Ui.W - 72, 0.7), Ui.LINE)
		y += 60.0
	pan.set_extent(maxf(y + 100.0, pan.size.y + 1.0))


func _open_contact(who: String) -> void:
	var node := page(Ui.PAPER)
	back_button(node, "연락처")
	Ui.avatar(node, who, Vector2(Ui.W * 0.5, 160), 96)
	Ui.label(node, who, Rect2(20, 216, Ui.W - 40, 40), 26, Ui.INK, 600, HORIZONTAL_ALIGNMENT_CENTER)
	if who == CaseData.EMERGENCY_NAME:
		var y := group(node, 284, [{"title": "집", "sub": CaseData.ADDRESS}, {"title": "추가한 날", "value": "12월 26일"}], "의료 정보의 긴급 연락처로 지정됨. 저장된 전화번호가 없습니다.")
		Ui.text_button(node, "전화번호 없음", Rect2(16, y, Ui.W - 32, 44), Ui.GRAY, func() -> void: os.sound.play("error", -16.0))
	else:
		group(node, 284, [
			{"icon": "phone", "tint": Ui.GREEN, "title": "전화", "value": "휴대전화", "action": func() -> void: os.call_out(who)},
			{"icon": "send", "tint": Ui.BLUE, "title": "메시지", "action": func() -> void:
				os.open_app("messages", {"thread": "mom" if who == "엄마" else "yunjae"})},
		])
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
