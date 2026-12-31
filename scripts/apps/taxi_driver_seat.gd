class_name TaxiDriverSeat
extends AppView

const PAPER := Color("f2ead9")
const PEN := Color("253d60")
const INK := Color("312c26")
const LINES := [
	{"question": "손님은 어디에서 내렸나", "answers": ["망원동 골목", "합정역 뒷길", "상수동 골목"], "right": 1,
		"wrong": ["전화에서 들은 말이다. 내가 본 것을 적어야 한다.", "", "거기는 태운 곳이다."],
		"proof": ["driver:log", "driver:front", "place:hapjeong"], "line": "손님은 합정역 뒷길에서 내렸다."},
	{"question": "전화한 사람은 내 차에 탔나", "answers": ["탔다가 걸어갔다", "타지 않았다", "둘이 같이 탔다"], "right": 1,
		"wrong": ["7분 만에 망원까지 걸을 수 있나.", "", "한 사람이었다. 거울로 봤다."],
		"proof": ["driver:umbrella", "driver:first_call", "place:walk_home"], "line": "전화한 사람은 내 차에 타지 않았다."},
	{"question": "내가 태운 손님은 누구였나", "answers": ["정하린", "임지안", "모르는 사람"], "right": 1,
		"wrong": ["전화한 사람은 처음에 그렇게 말했다.", "", "이름은 묻지 않았어도 옷은 기억난다."],
		"proof": ["selfie", "note:leave", "talk:harin"], "line": "내가 태운 손님은 임지안이었다."},
	{"question": "나에게 문자하는 사람은 누구인가", "answers": ["정하린 본인", "언니 임도경", "빨래방의 그 사람"], "right": 1,
		"wrong": ["하린은 다쳤다면서 폰을 먼저 찾는다.", "", "다른 번호였다."],
		"proof": ["mail:repair"], "line": "나에게 문자하는 사람은 임도경이다."},
]

const REAR_SEAT := {
	"cold": ["춥지 않아요?", "괜찮아요. 코트 다 말랐어요. …시동 안 켜세요?"],
	"engine": ["시동은 못 켜요.", "왜요? …아. 지워지는구나. 그럼 기사님 오늘 일 못 하시잖아요."],
	"key": ["이 열쇠는 뭐예요?", "하린이가 준 거예요. 아무 때나 오라고. 문은 번호로 열리는데, 그냥 갖고 있으래요."],
	"insurance": ["9월에는 누가 운전했어요?", "…제가요. 그렇게 적었어요."],
	"home": ["왜 집까지 안 갔어요?", "집 앞에 가면 못 내릴 것 같았어요. 이서 신발이 현관에 있거든요."],
}

var _previewing := false


func build() -> void:
	_menu()


func opened(_what: Dictionary) -> void:
	_previewing = false
	_rebuild()
	show()


func preview() -> void:
	if visible or os.locked or os.front != "":
		return
	opened({})
	_log()
	_previewing = true


func dismiss_preview() -> void:
	if _previewing:
		hide()
	_previewing = false


func _rebuild() -> void:
	pop_all()
	var old: TouchArea = pages.pop_back()
	old.queue_free()
	_menu()


func _menu() -> void:
	var made := list_page(GamePreferences.ui("case5Special.driverSeatHandle"), "", PAPER, PEN)
	var content: Control = made["pan"].content
	Ui.text_button(made["page"], GamePreferences.ui("case5Special.phoneBack"), Rect2(Ui.W - 90, 54, 72, 42), PEN, hide, 16, 600)
	var rows := [
		{"title": GamePreferences.ui("case5Special.tabLogbook"), "sub": "12월 22일과 23일 · 손으로 쓴 기록", "action": _log},
		{"title": GamePreferences.ui("case5Special.tabDashcam"), "sub": "전방 사진 · 실내 녹화 중", "action": _front_image},
	]
	var run := os.run as TaxiRun
	if run.morning and run.engine_off and run.morning_ending == "":
		rows.append({"title": GamePreferences.ui("case5Special.tabBackseat"), "sub": "지안 · 젖은 시트에 놓인 열쇠", "action": _rear_seat})
	group(content, 166, rows)
	made["pan"].set_extent(Ui.H)
	push(made["page"])


func _rear_seat() -> void:
	push(_rear_seat_page())


func _rear_seat_page() -> TouchArea:
	var run := os.run as TaxiRun
	var made := list_page(GamePreferences.ui("case5Special.tabBackseat"), GamePreferences.ui("case5Special.driverSeatHandle"), PAPER, PEN)
	var pan: Pan = made["pan"]
	var content := pan.content
	var key_photo := PhotoScene.make(content, "taxi_key", Rect2(18, 160, Ui.W - 36, 194))
	key_photo.whole = true
	var y := 375.0
	for id in run.rear_seat_answers:
		var exchange: Array = REAR_SEAT[id]
		y = _note(content, y, exchange[0], "지안: " + exchange[1], Color("fffaf0")) + 10.0
	var available := ["cold", "key"]
	if "cold" in run.rear_seat_answers:
		available.append("engine")
	if run.read_mail.has("insurance"):
		available.append("insurance")
	if run.solved("morning") or (run.inquiry_moment == "morning" and run.inquiry_step > 0):
		available.append("home")
	var rows: Array = []
	for id in available:
		if id not in run.rear_seat_answers:
			rows.append({"title": REAR_SEAT[id][0], "action": _ask_rear_seat.bind(id)})
	if not rows.is_empty():
		y = group(content, y, rows)
	pan.set_extent(maxf(y + 32.0, Ui.H))
	return made["page"]


func _ask_rear_seat(id: String) -> void:
	var run := os.run as TaxiRun
	if id in run.rear_seat_answers:
		return
	run.rear_seat_answers.append(id)
	var next := _rear_seat_page()
	replace_top(next)
	for child in next.get_children():
		if child is Pan:
			child.jump_to(child.limit())
			break


func _log() -> void:
	_previewing = false
	os.director.pocket_seen("driver:log")
	os.director.pocket_seen("driver:umbrella")
	var made := list_page(GamePreferences.ui("case5Special.tabLogbook"), GamePreferences.ui("case5Special.driverSeatHandle"), PAPER, PEN)
	var content: Control = made["pan"].content
	var y := _note(content, 158.0, "12월 22일 (화)", "01:20 어머니 한 분. 폰을 두고 나오셨다. 내 것 빌려드림.\n신호마다 다 왔다고 말해 드렸다. 요금 안 받음.", Color("fffaf0"))
	y = _note(content, y + 12.0, "12월 23일 (수)", "02:18 상수동 골목. 한 사람. 목적지 망원.\n검은 코트, 다 젖음. 우산 없음.\n한 바퀴만 돌아 달라고 함. 라디오는 켜 두라고 함.\n02:40 합정역 뒷길에서 세움. 13,400원.", Color("fffaf0"))
	y = _note(content, y + 12.0, "표지 안쪽", "블랙박스 시계 안 맞음. 배터리 간 뒤로 계속 2020년.\n실내 화면은 네 시간치만 남음. 시동 켜 두면 앞에서부터 지워짐.\n메모리 큰 걸로 바꿀 것.", Color("f7dfa0"))
	var run := os.run as TaxiRun
	var rows: Array = []
	for index in LINES.size():
		if index == 3 and not run.note_opened and index >= run.driver_lines.size():
			break
		var line: Dictionary = LINES[index]
		var text := str(run.driver_lines[index]) if index < run.driver_lines.size() else str(line["question"])
		var row := {"title": text, "value": "✓" if index < run.driver_lines.size() else ""}
		if index == run.driver_lines.size():
			row["action"] = _question.bind(index)
			row["value"] = GamePreferences.ui("case5Special.writeLog")
		rows.append(row)
	y = group(content, y + 16.0, rows)
	made["pan"].set_extent(maxf(y + 48.0, Ui.H))
	push(made["page"])


func _question(index: int) -> void:
	var step: Dictionary = LINES[index]
	var made := list_page(GamePreferences.ui("case5Special.writeLog"), GamePreferences.ui("case5Special.tabLogbook"), PAPER, PEN)
	var content: Control = made["pan"].content
	var y := _note(content, 155.0, GamePreferences.ui("case5Special.tabLogbook"), step["question"], Color("fffaf0"))
	var rows: Array = []
	for choice in step["answers"].size():
		rows.append({"title": step["answers"][choice], "action": _select.bind(index, choice)})
	group(content, y + 12.0, rows)
	made["pan"].set_extent(Ui.H)
	push(made["page"])


func _select(index: int, choice: int) -> void:
	var step: Dictionary = LINES[index]
	if choice != step["right"]:
		os.alert.present(step["answers"][choice], step["wrong"][choice], [[GamePreferences.ui("case5Special.tryAgain"), Callable()]])
		return
	push(_driver_records(index, false))


func _driver_records(index: int, driver_only: bool) -> TouchArea:
	var made := list_page(GamePreferences.ui("case5Special.attachProof"), GamePreferences.ui("case5Special.writeLog"), PAPER, PEN)
	var pan: Pan = made["pan"]
	Ui.text_button(pan.content, GamePreferences.ui("case5Special.driverSeatHandle"), Rect2(16, 151, 82, 39), PEN if driver_only else Ui.GRAY,
		func() -> void: replace_top(_driver_records(index, true)), 15, 600)
	Ui.text_button(pan.content, GamePreferences.ui("evidenceDrawer.categories.all"), Rect2(108, 151, 68, 39), Ui.GRAY if driver_only else PEN,
		func() -> void: replace_top(_driver_records(index, false)), 15, 600)
	var rows: Array = []
	for item in os.run.evidence():
		if driver_only and not str(item["id"]).begins_with("driver:"):
			continue
		rows.append({"title": item["title"], "sub": item["kind"], "action": _confirm_driver_record.bind(index, item)})
	var end := group(pan.content, 198.0, rows)
	pan.set_extent(maxf(end + 40.0, Ui.H))
	return made["page"]


func _confirm_driver_record(index: int, item: Dictionary) -> void:
	os.alert.present(GamePreferences.ui("case5Special.proofForLog"), item["title"],
		[[GamePreferences.ui("common.cancel"), Callable()], [GamePreferences.ui("case5Special.useProof"), _prove.bind(index, item["id"])]])


func _prove(index: int, id: String) -> void:
	var run := os.run as TaxiRun
	if index != run.driver_lines.size() or run.evidence_item(id).is_empty():
		return
	var step: Dictionary = LINES[index]
	if id not in step["proof"]:
		os.alert.present(GamePreferences.ui("case5Special.tabLogbook"), "이 기록으로는 그 문장을 뒷받침할 수 없다.", [["근거 다시 고르기", Callable()]])
		return
	run.driver_lines.append(step["line"])
	os.sound.play("letter", -9.0)
	os.director.driver_line_confirmed(index)
	_rebuild()
	_log()
	var scroller: Pan = pages.back().get_children().filter(func(node: Node) -> bool: return node is Pan)[0]
	scroller.jump_to(scroller.limit())


func _front_image() -> void:
	_previewing = false
	os.director.pocket_seen("driver:front")
	var made := list_page(GamePreferences.ui("case5Special.tabDashcam"), GamePreferences.ui("case5Special.driverSeatHandle"), PAPER, PEN)
	var content: Control = made["pan"].content
	var run := os.run as TaxiRun
	var screen := Ui.panel(content, Rect2(16, 157, Ui.W - 32, 258), Color("111317"), 14)
	PhotoScene.make(screen, "taxi_street", Rect2(10, 10, screen.size.x - 20, 194)).radius = 8.0
	Ui.label(screen, GamePreferences.ui("case5Special.frontImage"), Rect2(14, 211, 190, 28), 16, Color.WHITE, 600)
	Ui.label(screen, "2020년", Rect2(223, 211, 104, 28), 14, Color("bac4d0"), 400, HORIZONTAL_ALIGNMENT_RIGHT)
	if run.morning and run.engine_off:
		group(content, 432, [{"title": GamePreferences.ui("case5Special.interior"), "sub": "시동 꺼짐 · 저장된 녹화", "action": _interior}])
	else:
		Ui.label(content, GamePreferences.ui("case5Special.recordingInterior"), Rect2(22, 435, Ui.W - 44, 26), 15, Color("a34339"), 600)
		Ui.label(content, GamePreferences.ui("case5Special.interiorAfterStop"), Rect2(22, 464, Ui.W - 44, 26), 14, INK)
	made["pan"].set_extent(Ui.H)
	push(made["page"])


func _interior() -> void:
	os.director.pocket_seen("driver:cabin_raw")
	var made := list_page(GamePreferences.ui("case5Special.interior"), GamePreferences.ui("case5Special.tabDashcam"), PAPER, PEN)
	var content: Control = made["pan"].content
	PhotoScene.make(content, "taxi_cabin_lit", Rect2(16, 156, Ui.W - 32, 201)).radius = 10.0
	Ui.label(content, "2020년 1월 4일 21:05", Rect2(20, 367, Ui.W - 40, 29), 16, PEN, 700)
	var has_log: bool = os.run.pocket_read.has("phone:wake")
	var action := _match if has_log else _open_screen_log
	group(content, 426, [{
		"title": "불빛 맞추기" if has_log else "화면 켜짐 기록 보기",
		"sub": "폰과 영상의 두 기록을 나란히 놓기" if has_log else "설정에서 화면이 켜진 때를 먼저 확인",
		"action": action,
	}])
	made["pan"].set_extent(Ui.H)
	push(made["page"])


func _open_screen_log() -> void:
	os.open_app("settings", {"page": "screen_wake"})


func show_overwritten() -> void:
	opened({})
	var made := list_page(GamePreferences.ui("case5Special.interior"), GamePreferences.ui("case5Special.driverSeatHandle"), PAPER, PEN)
	var content: Control = made["pan"].content
	PhotoScene.make(content, "taxi_cabin_empty", Rect2(16, 156, Ui.W - 32, 201)).radius = 10.0
	Ui.label(content, "보존된 첫 화면 · 03:40", Rect2(20, 370, Ui.W - 40, 26), 16, PEN, 700)
	Ui.label(content, GamePreferences.ui("case5Special.overwritten"), Rect2(20, 404, Ui.W - 40, 24), 14, INK)
	made["pan"].set_extent(Ui.H)
	push(made["page"])


func show_interior() -> void:
	opened({})
	_front_image()
	_interior()


func _match() -> void:
	var node := page(PAPER)
	var alignment := TaxiLightMatch.new()
	node.add_child(alignment)
	alignment.setup(os)
	back_button(node, GamePreferences.ui("case5Special.interior"), PEN)
	push(node)


func _note(content: Control, y: float, title: String, body: String, tone: Color) -> float:
	var sheet := Ui.panel(content, Rect2(16, y, Ui.W - 32, 20), tone, 7)
	Ui.label(sheet, title, Rect2(14, 10, Ui.W - 60, 24), 14, PEN, 700)
	var written := Ui.para(sheet, body, Vector2(14, 40), Ui.W - 60, 16, INK, 400, HORIZONTAL_ALIGNMENT_LEFT, 4)
	sheet.size.y = written.size.y + 56.0
	return y + sheet.size.y
