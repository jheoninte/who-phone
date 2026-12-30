class_name NotesApp
extends AppView

var _list: Pan


func build() -> void:
	var made := list_page("메모", "", Ui.PAPER, Ui.YELLOW)
	_list = made["pan"]
	push(made["page"])
	refresh()


func opened(_what: Dictionary) -> void:
	refresh()


func page_popped() -> void:
	refresh()


func refresh() -> void:
	var content := _list.content
	for child in content.get_children().slice(1):
		child.queue_free()
	var rows := []
	for note in CaseFile.current.notes():
		var sealed: bool = note["locked"] and not os.run.note_opened
		rows.append({
			"title": note["title"],
			"sub": " ".join(str(note["when"]).split(" ").slice(0, 2)) + "   잠김" if sealed else "%s   %s" % [note["when"], str(note["body"]).get_slice("\n", 0)],
			"action": _show.bind(note),
		})
	Ui.label(content, "이전 7일", Rect2(30, 156, 200, 28), 17, Ui.INK, 700)
	group(content, 190, rows)
	_list.set_extent(Ui.H + 1.0)


func _show(note: Dictionary) -> void:
	if note["locked"] and not os.run.note_opened:
		var code := CaseFile.current.note_passcode if CaseFile.current.note_passcode != "" else CaseFile.current.passcode
		var prompt := CaseFile.current.note_prompt if CaseFile.current.note_prompt != "" else "이 메모는 잠겨 있습니다.\n휴대폰 암호를 입력하세요."
		push(lock_page(note["title"], prompt, code, "암호가 틀렸습니다.\n휴대폰 암호를 다시 입력하세요.", "메모", Ui.YELLOW, func() -> void:
			replace_top(_note_page(note))))
		return
	push(_note_page(note))


func _note_page(note: Dictionary) -> TouchArea:
	var node := page(Color.WHITE)
	back_button(node, "메모", Ui.YELLOW)
	Ui.label(node, note["when"], Rect2(0, 102, Ui.W, 22), 13, Ui.GRAY, 400, HORIZONTAL_ALIGNMENT_CENTER)
	Ui.label(node, note["title"], Rect2(20, 128, Ui.W - 40, 42), 27, Ui.INK, 700)
	var pan := Pan.make(node, Rect2(0, 172, Ui.W, Ui.H - 172))
	var body := Ui.para(pan.content, note["body"], Vector2(20, 6), Ui.W - 40, 18, Ui.INK, 400, HORIZONTAL_ALIGNMENT_LEFT, 5)
	pan.set_extent(maxf(body.size.y + 60.0, pan.size.y + 1.0))
	os.director.note_seen(note["id"])
	if note["locked"]:
		os.director.note_opened()
	return node
