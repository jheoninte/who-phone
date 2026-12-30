class_name EndingScreen
extends TouchArea
## Story cards, and the record of endings that opens over them or from the menu.

var os: PhoneShell

var _stack: Control
var _record: Control
var _over_card := false


func setup(shell: PhoneShell) -> void:
	os = shell
	feedback = Feedback.NONE
	visible = false
	size = Vector2(Ui.W, Ui.H)
	Ui.panel(self, Rect2(0, 0, Ui.W, Ui.H), Color("08090d"))
	_stack = Ui.layer(self)
	_record = Ui.layer(self)


func present(card: Dictionary, action_text: String, action: Callable, last := false, second := "", second_action := Callable()) -> void:
	Ui.clear(_stack)
	Ui.clear(_record)
	_stack.visible = true
	visible = true
	modulate.a = 0.0
	var show := create_tween()
	show.tween_property(self, "modulate:a", 1.0, 1.1)
	var title := Ui.label(_stack, card["title"], Rect2(32, 132, Ui.W - 64, 46), 32, Color.WHITE, 600)
	_reveal(show, title)
	var pan := Pan.make(_stack, Rect2(0, 198, Ui.W, 438))
	var y := 0.0
	for part in str(card["body"]).split("\n\n"):
		var text := Ui.para(pan.content, part, Vector2(32, y), Ui.W - 64, 17, Color(0.86, 0.88, 0.93), 400, HORIZONTAL_ALIGNMENT_LEFT, 5)
		_reveal(show, text)
		y += text.size.y + 20.0
	pan.set_extent(y + 12.0)
	if str(card.get("note", "")) != "":
		_reveal(show, Ui.label(_stack, card["note"], Rect2(32, 644, Ui.W - 64, 22), 13, Color(1, 1, 1, 0.5)))
	var go := Ui.fill_button(_stack, action_text, Rect2(32, 676, Ui.W - 64, 52), Color(1, 1, 1, 0.16), func() -> void: _dismiss(action))
	_reveal(show, go)
	if last:
		var half := (Ui.W - 64) * 0.5
		_reveal(show, Ui.text_button(_stack, "다른 결말 보기", Rect2(32, 738, half, 44), Color(1, 1, 1, 0.7), open_record, 16))
		_reveal(show, Ui.text_button(_stack, "사건 목록" if second == "" else second, Rect2(32 + half, 738, half, 44), Color(1, 1, 1, 0.7), os.put_down if second == "" else func() -> void: _dismiss(second_action), 16))


func open_record() -> void:
	_over_card = visible
	_stack.visible = false
	Ui.clear(_record)
	var ids := EndingRecord.seen_in(CaseFile.current)
	Ui.label(_record, "결말 기록", Rect2(28, 72, Ui.W - 56, 46), 32, Color.WHITE, 600)
	Ui.label(_record, "%d개 중 %d개를 봤습니다." % [CaseFile.current.ending_ids().size(), ids.size()], Rect2(28, 118, Ui.W - 56, 24), 15, Color(1, 1, 1, 0.6))
	_branch(162, "그날 밤의 물음", "night", ids)
	_branch(420, "아침의 물음", "morning", ids)
	Ui.fill_button(_record, "닫기", Rect2(28, 692, Ui.W - 56, 48), Color(1, 1, 1, 0.16), _close_record)
	var links := [["처음부터 다시", os.ask_restart], ["사건 목록", os.put_down]]
	if PeopleCards.ready(CaseFile.current):
		links.append(["인물 정리", _open_people])
	var part := (Ui.W - 56) / links.size()
	for i in links.size():
		Ui.text_button(_record, links[i][0], Rect2(28 + i * part, 750, part, 44), Color(1, 1, 1, 0.6), links[i][1], 15)
	_show_record()


func _show_record() -> void:
	_record.modulate.a = 0.0
	create_tween().tween_property(_record, "modulate:a", 1.0, 0.25)
	if not visible:
		visible = true
		modulate.a = 0.0
		create_tween().tween_property(self, "modulate:a", 1.0, 0.25)


func _open_people() -> void:
	Ui.clear(_record)
	Ui.label(_record, "인물 정리", Rect2(24, 64, Ui.W - 48, 46), 30, Color.WHITE, 600)
	PeopleCards.build(_record, CaseFile.current, Vector2(24, 120), Ui.W - 48, 1, 140.0, func(card: Control, text: String, spot: Rect2, _id: String) -> void:
		Ui.fill_button(card, text, spot, Color(1, 1, 1, 0.12), os.put_down))
	Ui.fill_button(_record, "닫기", Rect2(28, 742, Ui.W - 56, 48), Color(1, 1, 1, 0.16), func() -> void:
		var over := _over_card
		open_record()
		_over_card = over)
	_show_record()


## Lines the player has already read, for someone coming back after a few days. No faces, nothing new.
func open_facts() -> void:
	_over_card = visible
	_stack.visible = false
	Ui.clear(_record)
	Ui.label(_record, "확인한 사실", Rect2(28, 72, Ui.W - 56, 46), 32, Color.WHITE, 600)
	Ui.label(_record, "이 폰에서 직접 보고 들은 것만 적힙니다.", Rect2(28, 118, Ui.W - 56, 24), 15, Color(1, 1, 1, 0.6))
	var pan := Pan.make(_record, Rect2(0, 156, Ui.W, 560))
	var y := 0.0
	var who := ""
	for fact: Array in os.run.facts():
		if fact[0] != who:
			who = fact[0]
			y += 14.0 if y > 0.0 else 0.0
			Ui.label(pan.content, who, Rect2(28, y, Ui.W - 56, 26), 17, Color.WHITE, 700)
			y += 30.0
		y += Ui.para(pan.content, fact[1], Vector2(28, y), Ui.W - 56, 16, Color(0.86, 0.88, 0.93), 400, HORIZONTAL_ALIGNMENT_LEFT, 3).size.y + 8.0
	pan.set_extent(y + 20.0)
	Ui.fill_button(_record, "닫기", Rect2(28, 742, Ui.W - 56, 48), Color(1, 1, 1, 0.16), _close_record)
	_show_record()


## Unseen endings give nothing away.
func _branch(y: float, title: String, moment: String, ids: PackedStringArray) -> void:
	var replies: Array = CaseFile.current.moments[moment]["replies"]
	Ui.label(_record, title, Rect2(28, y, Ui.W - 56, 28), 17, Color.WHITE, 600)
	var card := Ui.panel(_record, Rect2(28, y + 36, Ui.W - 56, replies.size() * 46.0), Color(1, 1, 1, 0.07), 14)
	for i in replies.size():
		var ending_id := CaseFile.ending_of(replies[i])
		var known := ids.has(ending_id)
		var top := i * 46.0
		Ui.label(card, CaseFile.current.ending(ending_id)["title"] if known else "아직 보지 못한 결말", Rect2(16, top, 190, 46), 16, Color.WHITE if known else Color(1, 1, 1, 0.38), 500 if known else 400)
		if known:
			Ui.label(card, replies[i]["label"], Rect2(120, top, card.size.x - 136, 46), 13, Color(1, 1, 1, 0.55), 400, HORIZONTAL_ALIGNMENT_RIGHT)
		if i > 0:
			Ui.panel(card, Rect2(16, top, card.size.x - 16, 0.7), Color(1, 1, 1, 0.1))
	var low := y + 36.0 + card.size.y + 10.0
	if os.run.checkpoints.has(moment) and EndingRecord.can_rewind():
		Ui.fill_button(_record, "이 물음으로 돌아가기", Rect2(28, low, Ui.W - 56, 44), Ui.BLUE, os.ask_rewind.bind(moment))
	else:
		Ui.label(_record, "이번 진행에서는 아직 이 물음에 닿지 않았습니다.", Rect2(28, low, Ui.W - 56, 44), 14, Color(1, 1, 1, 0.5))


func _close_record() -> void:
	if not _over_card:
		_dismiss(Callable())
		return
	Ui.clear(_record)
	_stack.visible = true


func _reveal(show: Tween, node: Control) -> void:
	node.modulate.a = 0.0
	show.tween_property(node, "modulate:a", 1.0, 0.7)


func run_card() -> String:
	return os.run.card


func _dismiss(action: Callable) -> void:
	var card := run_card()
	if action.is_valid():
		action.call()
	if run_card() != "" and run_card() != card:
		return
	var fade := create_tween()
	fade.tween_property(self, "modulate:a", 0.0, 0.5)
	fade.tween_callback(func() -> void: visible = false)
